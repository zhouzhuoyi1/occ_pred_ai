# OCC 预测分析 Skill 使用说明

## 概述

本 Skill 用于 OCC 预测模型的效果分析，包含：
- `skill.md` — 分析口径文档（表结构、字段映射、指标公式、注意事项）
- `templates/` — 4个参数化SQL模板，替换占位符即可执行

## 新版本上线评估流程

### 第1步：确认参数

| 参数 | 说明 | 示例 |
|------|------|------|
| 新版本model | 上线的新模型名称 | occ_pred_tft_v3 |
| 老版本model | 对比基准模型 | occ_pred_tft_v2_1 |
| 上线日期 | 新版本开始产生日志的日期 | 20260615 |
| 分析日期范围 | 日志ds范围 | 20260615 ~ 20260619 |
| 省份 | 分析范围 | 上海市、浙江省 |
| 满房阈值 | 真实/预测满房判定值 | 0.95 |
| 请求过滤方式 | prod=生产环境, ab=AB实验 | prod |

### 第2步：选择模板并替换占位符

根据分析目标选择模板：

| 分析目标 | 模板文件 |
|----------|----------|
| 单版本MAE | `templates/single_mae.sql` |
| 单版本P/R | `templates/single_pr.sql` |
| AB对比MAE | `templates/abcmp_mae.sql` |
| AB对比P/R | `templates/abcmp_pr.sql` |

打开模板文件，将顶部 `【参数配置区】` 中的 `%占位符%` 替换为实际值。

**替换示例**（以 single_mae.sql 为例）：

```
%MODEL_NAME%  → occ_pred_tft_v3
%DS_START%    → 20260615
%DS_END%      → 20260619
%REAL_START%  → 2026-06-10
%REAL_END%    → 2026-06-30
%HOTEL_PT%    → 2026-06-15
%PROVINCES%   → '上海市','浙江省'
```

AB对比模板额外需要：

```
%MODEL_OLD%         → occ_pred_tft_v2_1
%MODEL_NEW%         → occ_pred_tft_v3
%FILTER_OLD%        → RLIKE '^(prod_[0-9]{8}_)?[0-9]+$'
%FILTER_NEW%        → like '%%prod_20260615_%%'
```

P/R模板额外需要：

```
%REAL_OCC_HOLD%     → 0.95
%PRED_OCC_HOLD%     → 0.95
```

### 第3步：执行SQL并解读结果

**MAE解读**：
- MAE越低越好
- AB对比中 `mae_diff` 为**负值**表示新版本更优

**P/R解读**：
- Precision = 预测满房中真正满房的比例（越高误报越少）
- Recall = 实际满房中被预测到的比例（越高漏报越少）
- F1 = Precision和Recall的调和平均

**T组说明**：
- t0: 当日（remain_hr 0-23）
- t1: T+1（remain_hr 24-47）
- t2: T+2（remain_hr 48-71）

### 第4步：输出结论

对比新老版本，关注：
1. MAE是否降低
2. P/R是否提升
3. 是否有特定T组或省份退化

## 快捷方式

直接告诉我分析需求，我会根据 skill.md 口径自动替换模板参数并生成完整SQL。例如：

> "帮我分析 occ_pred_tft_v3 上线效果，对比 v2_1，日期 6/15-6/19，省份上海浙江"
> "帮我分析 occ_pred_tft_v2_1 上线效果，对比 v2，日期6/11-6/13,营业日为6/12-6/14，省份上海。注意这次分析不要用hotel_id去inner join，而是对比上海下两个不同条件筛选出来的酒店的指标对比"

> "分析 v2_1 的满房 P/R，阈值0.95，日期6/4-6/8"

## 注意事项

1. **真实值日期范围**：`dws_trd_pricing_otb_occ_1h_d` 的 pt 范围必须覆盖预测的 bizday，且 bizday 需已过完（否则无 remain_hr=0 的真实值）
2. **AB对比样本一致性**：两个版本通过 hotel_id + bizday + remain_hr INNER JOIN，保证比较的是同一样本集
3. **AB实验流量较少时**：新版本的 `MINUTE` 过滤可放宽到15（老版本保持8）
4. **P/R去重方案**：模板默认使用酒店-营业日去重（同一酒店同一bizday同一T组取MAX），避免重复计数
5. **满房阈值可调**：预测阈值 `pred_occ_hold` 可与真实阈值 `real_occ_hold` 不同，用于调优P/R平衡点
