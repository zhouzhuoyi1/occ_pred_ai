# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

> **阅读指南**: 本文件分两大部分。
> - **第一部分「问题定义」**：项目目标、数据来源、约束、评估方式 — 这些是项目立项时就确定的内容，不会因为实验进展改变。
> - **第二部分「运行沉淀」**：实测结果、踩过的 bug、模型兼容性、当前最优 — 这些是随着实验积累出来的经验，会持续更新。

---

# 第一部分：问题定义（立项时确定，相对稳定）

## Project Overview

Hotel occupancy (OCC) prediction using time-series models. The target framework is **清华 TSlib** ([Time-Series-Library](https://github.com/thuml/Time-Series-Library))。

XGBoost/LightGBM 脚本（`xgb_*.py`、`lgb_*.py`、`experiment_*.py`）和 Chronos 脚本（`compare_*.py`）均为**参考代码**，用于理解特征和数据结构，不是生产方案。

## Task Description

### 目标
- **预测任务**: 酒店入住率（OCC）时序预测
- **预测目标**: `occ_pickup_label_htl` = 最终入住率 - 当前入住率（即从当前时刻到入住日的增量）
- **最终入住率**: `occ_final = occ_cur + pickup`，clamp 到 [0, 1]
- **预测提前量**: 提前 1/2/3 天预测（对应 `pred_len=3` 时输出的 +1d/+2d/+3d）
- **时间粒度**: 每日

### 核心挑战
- **高 OCC 稀疏**: OCC ≥ 0.95 的样本占比约 5-10%
- **时序依赖**: 入住率有明显的周周期性和节假日效应
- **跨酒店差异**: 不同酒店的入住率模式差异很大

### 评估指标
- **回归**: MAE, RMSE（在最终 OCC 上计算）
- **高入住率检测** (OCC ≥ 0.95): Precision, Recall, F1
- **规则基线**: 用过去 4 周同星期几的 pickup 均值预测

## Data Description

### 原始数据
- **来源**: Alibaba Cloud OSS，Parquet 分区文件（`pt=YYYY-MM-DD`）
- **OSS 路径**: `hz-algo-bucket-dev/external_table/dws_trd_pricing_otb_occ_1h_d_oss_long/`
- **下载脚本**: `download_oss_long.py`（下载到本地 `downloaded_data_long/`）
- **时间范围**: 2026-04-01 ~ 2026-04-27
- **核心列**: `hotel_id`, `bizday`, `remain_hr`, `otb_cur_htl`, `roomcount_cur_htl`
- **派生**: `occ = otb_cur_htl / roomcount_cur_htl`

### 时序建模单元
- **每条样本**: (hotel_id, bizday) 一对，按日期形成时序
- **输入**: bizday 前 72 小时的 `occ_cur_htl`（即 `remain_hr=72` 时的 OCC）
- **预测目标**: `occ_pickup_label_htl = occ_final - occ_cur_72h`
- **时间粒度**: 每日

### 当前使用的特征（2 个数值 + 7 个时间特征 = 9 个）
| 特征 | 说明 | 归一化 |
|------|------|--------|
| `occ_cur_htl` | 提前 72h 的当前入住率 | clamp [0,1] + 全局 z-score |
| `occ_pickup_label_htl` | pickup 目标（也作输入特征） | 全局 z-score |
| `day_of_week` | 星期几 | /6.0 |
| `is_holiday` | 是否节假日 | 0/1 |
| `days_to_holiday` | 距最近节假日天数 | /30.0 |
| `month` | 月份 | 整数 1-12 |
| `day` | 日 | 整数 1-31 |
| `weekday` | 星期几 | 整数 0-6 |
| `hour` | 小时 | 固定 0（日粒度） |

注意：FEATURE_COLS 顺序固定为 `['occ_cur_htl', 'occ_pickup_label_htl', day_of_week, is_holiday, days_to_holiday, month, day, weekday, hour]`，pickup 索引为 1。

### 数据切分（无穿越）
| 集合 | 日期范围 | 样本量 |
|------|---------|--------|
| Train | 2026-04-01 ~ 2026-04-20 
| Test | 2026-04-21 ~ 2026-04-27 

### 处理后的数据文件
| 文件 | 路径 | 说明 |
|------|------|------|
| `hotel_train_panel.csv` | `Time-Series-Library-main/dataset/hotel_occ_long/` | 训练集（13,709 酒店） |
| `hotel_test_panel.csv` | 同上 | 测试集（13,709 酒店） |
| `rule_check.csv` | 同上 | 规则基线（4 周同星期均值）评估明细 |

## ⚠️ 关键约束

### 避免数据穿越（Data Leakage）

**1. 时间切分**
- **训练集不能包含测试期数据**：必须按日期切分 train/val/test，不能用 TSlib 默认的 70/10/20 按行数切分
- **标准化只能用训练集统计量**：`StandardScaler` 只能 fit 在训练数据上，不能用全局数据
- **测试集历史窗口**：测试期的 seq_len 天历史需要从训练集末尾取，不能只用测试期数据

**2. 输入特征中的 pickup 泄漏**

输入序列窗口 `[t-27..t]` 包含 `occ_pickup_label_htl` 列，但在真实预测时点（要预测 t+1 入住日的 pickup）：
- t 入住日的 occ_cur 已知（就是今天测的）
- 但 t-1, t-2 入住日的 pickup 还**未完成**（这些日期还没到）

需要通过 `--leakage_fix` 参数（`mask` 或 `shift`）修复。

### Panel 数据的酒店边界
- 滑动窗口不能跨酒店，需要按 `hotel_id` 分组独立切序列

### OCC 范围约束
- **最终 OCC 必须在 [0, 1]**：`occ_final = clip(occ_cur + pickup, 0, 1)`
- **occ_cur 也需要 clamp**：原始数据中 `occ_cur_htl` 最大可能 > 1（异常值）

### 酒店对齐
- **train/test 必须包含相同酒店**：通过 `set(train) & set(test)` 取交集
- 过滤条件：train ≥ 30 天，test ≥ 3 天

## 本地开发数据路径

| 数据 | macOS 本地路径 | Linux OSS 路径 |
|------|--------------|---------------|
| 主数据（long） | `downloaded_data_long/` | `hz-algo-bucket-dev:.../dws_trd_pricing_otb_occ_1h_d_oss_long/` |
| 天气 | `downloaded_weather/` | `/mnt/devsample/weather_forecast_15d_oss` |
| 城市维度 | `downloaded_dim/temp_com_city_d.parquet` | `/mnt/devsample/temp_com_city_d` |
| 酒店维度 | `downloaded_dim/temp_dim_hb_com_hotel_df.parquet` | `/mnt/devsample/temp_dim_hb_com_hotel_df` |
| TSlib | `Time-Series-Library-main/` | - |
| 处理后数据 | `Time-Series-Library-main/dataset/hotel_occ_long/` | - |

## External Dependencies

- **目标**: `Time-Series-Library` (清华 TSlib)
- **数据处理**: `pandas`, `numpy`, `scikit-learn`
- **OSS 下载**: `alibabacloud_oss_v2`（需要 `ALIBABA_CLOUD_ACCESS_KEY_ID` / `ALIBABA_CLOUD_ACCESS_KEY_SECRET`，从 `.env` 文件读取）
- **参考脚本**: `xgboost`, `lightgbm`, `chronos`, `imblearn`

### 环境管理
- 使用 `uv` 管理 Python 环境（避免修改系统环境）
- TSlib 环境路径: `Time-Series-Library-main/.venv/`
- 运行命令: `cd Time-Series-Library-main && .venv/bin/python <script>`
- macOS 使用 MPS 加速（PyTorch 自动检测 `torch.backends.mps.is_available()`）

