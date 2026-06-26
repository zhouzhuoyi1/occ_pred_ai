# OCC 预测效果分析 Skill

## 触发条件
当用户提到以下关键词时自动启用：
- OCC预测效果分析、occ指标分析、occ上线评估
- MAE/Precision/Recall 分析
- 版本对比、AB对比、新老版本比较
- occ_pred_tft 相关分析

---

## 1. 核心表与字段

### 1.1 预测日志表 `algo_workspace_stand.easlog_pricing_callback_log`

**用途**: 获取模型预测结果

**关键字段**:
| 字段 | 说明 |
|------|------|
| `ds` | 日期分区，格式 `yyyyMMdd` |
| `model` | 模型名称，如 `occ_pred_tft_v2`, `occ_pred_tft_v2_1` |
| `module` | 固定 `predict` |
| `request_id` | 请求ID，区分环境 |
| `itemid` | 格式 `hotel_id@bizday@remain_hr` |
| `after` | JSON字符串，预测结果在 `resultValues` 数组中 |
| `request_time` | 请求时间戳 |
| `hh` / `mm` | 小时/分钟 |

**resultValues 索引映射**:
| 索引 | 字段名 | 说明 |
|------|--------|------|
| [0] | room_count | 房间数 |
| [1] | otb_cur_htl_real | 当前酒店已售 |
| [2] | occ_cur | 当前入住率 |
| [3] | occ_cur_htl_real | 当前真实入住率 |
| [4] | occ_final_pred | Chronos最终预测 |
| [5] | occ_lower | Chronos预测下界 |
| [6] | occ_upper | Chronos预测上界 |
| [7] | pred_pickup | Chronos预测pickup |
| [8] | pred_pickup10 | pickup 10分位 |
| [9] | pred_pickup90 | pickup 90分位 |
| [10] | occ_final_pred_xgb | XGBoost预测值 |
| [11] | occ_lower_xgb | XGBoost预测下界 |
| [12] | occ_upper_xgb | XGBoost预测上界 |
| [13] | pred_pickup_xgb | XGBoost预测pickup |
| [86] | occ_pred_rm0 | RM0模型预测值 |

**标准过滤条件**:
```sql
AND module = 'predict'
AND model = '{model_name}'
-- request_id 过滤：不同版本上线方式不同，必须询问用户该版本的过滤方式
-- 常见模式示例：
--   生产环境全量:  AND request_id RLIKE '^(prod_[0-9]{8}_)?[0-9]+$'
--   AB实验(按日期): AND request_id like '%prod_20260603_%'
--   开发测试:      AND request_id like 'dev_%'
--   灰度(指定前缀): AND request_id like 'ff_v0527%'
-- 去重：每半小时取第一条
AND mm = '00'
AND MINUTE(FROM_UNIXTIME(request_time)) <= 8
```

> **重要**: request_id 的过滤方式随版本上线策略变化，生成SQL前**必须询问用户**该版本的 request_id 过滤条件。

### 1.2 真实入住率表 `algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d`

**用途**: 获取酒店真实入住率（ground truth）

**关键字段**:
| 字段 | 说明 |
|------|------|
| `pt` | 日期分区，格式 `yyyy-MM-dd` |
| `hotel_id` | 酒店ID |
| `bizday` | 营业日 |
| `remain_hr` | 剩余小时数 |
| `occ_cur_htl` | 酒店真实入住率 |

**标准过滤**:
```sql
AND remain_hr = 0  -- 取最终真实值
```

### 1.3 酒店维度表 `hz_dw_dwd.dim_hb_com_hotel_df`

**用途**: 酒店属性筛选（省份、城市、商圈等）

**关键字段**:
| 字段 | 说明 |
|------|------|
| `pt` | 日期分区 |
| `hotelno` | 酒店ID |
| `province` | 省份 |
| `cityno` | 城市编码 |
| `cityareaname` | 大区名称 |
| `regionareaname` | 省区/区域名称，可用于区域对比 |
| `trade_area_code` | 商圈编码 |
| `innerlevelcode` | 酒店等级 |
| `brandid` | 品牌ID |
| `hotelstateid` | 酒店状态（1=营业） |
| `hotelstate` | 酒店状态名称，如 `运营期（营业中）` |
| `isinternational` | 是否国际（0=国内） |

**标准过滤**:
```sql
AND hotelstateid = 1
AND isinternational = 0
```

**调价链路区域筛选示例**:
```sql
AND cityareaname = '上海大区'
AND hotelstate = '运营期（营业中）'
AND regionareaname IN ('上海大区浦东省区', '上海大区浦西省区')
```

### 1.4 RMS AI定价白名单表 `hz_dw_dwd.dim_hb_mkt_rms_ai_pricing_whitelist_df`

**用途**: 限定参与 RMS AI 智能定价/自动涨价评估的酒店样本，常与酒店维度表 INNER JOIN 形成 `hotel_filter`。

**关键字段**:
| 字段 | 说明 |
|------|------|
| `dt` | 日期分区/生效日期 |
| `hotel_id` | 酒店ID |

**标准用法**:
```sql
INNER JOIN hz_dw_dwd.dim_hb_mkt_rms_ai_pricing_whitelist_df b
  ON a.hotelno = b.hotel_id
 AND b.dt BETWEEN '${min_startdate}' AND '${max_enddate}'
```

### 1.5 人工审批涨价明细表 `hz_dw_dwd.dwd__rms_admin_r_rms_authdb_approve_apply_detail_di`

**用途**: 获取人工调价明细，用于统计人工涨价触达的酒店-营业日、提前天数和涨价次数。

**关键字段**:
| 字段 | 说明 |
|------|------|
| `createym` | 创建月份/分区过滤字段 |
| `approve_id` | 审批单ID，用于关联审批信息表 |
| `hotel_id` | 酒店ID |
| `bizday` | 营业日 |
| `update_time` | 审批/调价更新时间 |
| `old_price` | 原价 |
| `new_price` | 新价 |

**标准过滤与计算**:
```sql
AND a.createym >= '${createym}'
AND a.new_price > a.old_price
AND a.bizday BETWEEN '${startdate}' AND '${enddate}'
AND SUBSTR(CAST(a.update_time AS STRING), 1, 10) >= '${online_startdate}'
AND DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd') BETWEEN 0 AND 2
```

### 1.6 人工审批单状态表 `hz_dw_dwd.dwd__rms_admin_r_rms_authdb_approve_apply_info_di`

**用途**: 获取人工审批单状态，配合人工审批涨价明细表过滤已通过/已生效审批。

**关键字段**:
| 字段 | 说明 |
|------|------|
| `createym` | 创建月份/分区过滤字段 |
| `approve_id` | 审批单ID |
| `state` | 审批状态，`2` 表示 SQL 示例中的有效状态 |

**标准关联与过滤**:
```sql
JOIN hz_dw_dwd.dwd__rms_admin_r_rms_authdb_approve_apply_info_di b
  ON a.approve_id = b.approve_id
AND b.createym >= '${createym}'
AND b.state = 2
```

### 1.7 AI自动涨价统计表 `hz_dw_ads.ads_hb_smart_pricing_hotel_income_statistics_1d`

**用途**: 获取 AI 自动涨价记录，用于统计 AI 涨价触达、提前天数以及涨价时入住率。

**关键字段**:
| 字段 | 说明 |
|------|------|
| `dt` | 日期分区 |
| `hotel_id` | 酒店ID |
| `bizday` | 营业日 |
| `auto_rise_price_time` | AI 自动涨价时间 |
| `rise_price_time_occ` | 涨价发生时入住率 |

**标准过滤与计算**:
```sql
AND a.bizday BETWEEN '${startdate}' AND '${enddate}'
AND a.dt BETWEEN '${startdate}' AND '${enddate}'
AND SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) >= '${online_startdate}'
AND DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd') BETWEEN 0 AND 2
```

### 1.8 3日OCC真实OTB表 `algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d`

**用途**: 在全链路涨价效果评估中获取酒店-营业日最终 OTB 入住率，作为“应涨价/满房命中”的真实依据之一。

**关键字段**:
| 字段 | 说明 |
|------|------|
| `pt` | 日期分区 |
| `hotel_id` | 酒店ID |
| `bizday` | 营业日 |
| `remain_hr` | 剩余小时数 |
| `occ_cur_htl` | 当前酒店入住率，`remain_hr=0` 时为最终 OTB |

**标准过滤**:
```sql
AND bizday BETWEEN '${startdate}' AND '${enddate}'
AND pt BETWEEN '${startdate}' AND '${enddate}'
AND remain_hr = 0
```

### 1.9 酒店销售间夜表 `hz_dw_dws.dws_hb_trd_hotel_sale_1d`

**用途**: 在全链路涨价效果评估中用夜审口径计算最终入住率，作为“应涨价/满房命中”的真实依据之一。

**关键字段**:
| 字段 | 说明 |
|------|------|
| `pt` | 日期分区 |
| `hotel_id` | 酒店ID |
| `bizday` | 营业日 |
| `overnight_room_night_1d` | 夜审间夜数 |
| `room_cnt_1d` | 房量 |

**标准计算**:
```sql
overnight_room_night_1d * 1.00 / room_cnt_1d AS occ
```

**标准过滤**:
```sql
AND bizday BETWEEN '${startdate}' AND '${enddate}'
AND pt >= '${createym}'
```

---

## 2. 预测值计算规则

### 2.1 各模型预测值组合

| 预测名称 | 计算公式 | 说明 |
|----------|----------|------|
| chronos_pred | occ_cur + pred_pickup | Chronos时序模型预测 |
| xgb_pred | occ_final_pred_xgb | XGBoost模型预测 |
| rm0_pred | occ_pred_rm0 | RM0模型预测 |
| ensemble_pred | (chronos_pred + xgb_pred) / 2 | 集成预测 |

### 2.2 误差计算

```sql
-- 各模型误差 = 预测值 - 真实值(occ_cur_htl)
chronos_err = chronos_pred - occ_cur_htl
xgb_err = xgb_pred - occ_cur_htl
rm0_err = rm0_pred - occ_cur_htl
ensemble_err = ensemble_pred - occ_cur_htl
```

---

## 3. 指标定义

### 3.1 MAE (Mean Absolute Error)

```sql
AVG(ABS(pred_err))  -- 按 group by 维度聚合
```

### 3.2 满房 Precision & Recall

**满房阈值**: 默认 `0.95`，可通过参数 `${pred_occ_hold}` 调整

**真实满房判定**: `occ_real >= real_occ_hold`（默认0.95）
**预测满房判定**: `pred >= pred_occ_hold`（可与真实阈值不同，用于调优）

#### 方案A: 逐小时级别统计

```sql
-- Precision = TP / (TP + FP)
SUM(CASE WHEN pred >= threshold AND occ_real >= 0.95 THEN 1 ELSE 0 END)
  / NULLIF(SUM(CASE WHEN pred >= threshold THEN 1 ELSE 0 END), 0)

-- Recall = TP / (TP + FN)
SUM(CASE WHEN pred >= threshold AND occ_real >= 0.95 THEN 1 ELSE 0 END)
  / NULLIF(SUM(CASE WHEN occ_real >= 0.95 THEN 1 ELSE 0 END), 0)

-- F1 = 2 * P * R / (P + R)
2.0 * SUM(tp) / NULLIF(SUM(pred_full) + SUM(real_full), 0)
```

#### 方案B: 酒店-营业日去重统计（推荐）

**去重逻辑**: 同一酒店同一营业日在同一T组内，只要任一小时满房即算满房

```sql
-- Step 1: 标记满房flag
CASE WHEN pred >= threshold THEN 1 ELSE 0 END AS pred_full_flag
CASE WHEN occ_real >= 0.95 THEN 1 ELSE 0 END AS real_full_flag

-- Step 2: 按hotel_id + bizday + T组去重，取MAX
GROUP BY hotel_id, bizday, t_group  -- MAX(pred_full_flag), MAX(real_full_flag)

-- Step 3: 按bizday聚合后，再汇总计算P/R
-- 逐bizday聚合
SUM(real_full_flag) AS real_full_bizday_cnt
SUM(pred_full_flag) AS pred_full_bizday_cnt
SUM(CASE WHEN real_full_flag=1 AND pred_full_flag=1 THEN 1 ELSE 0 END) AS tp

-- 最终P/R
SUM(tp) / SUM(pred_full_bizday_cnt) AS precision
SUM(tp) / SUM(real_full_bizday_cnt) AS recall
```

### 3.3 T组划分

| T组 | remain_hr范围 | 含义 |
|-----|--------------|------|
| t0 | 0-23 | 当日 |
| t1 | 24-47 | T+1 |
| t2 | 48-71 | T+2 |

```sql
CASE
  WHEN FLOOR(remain_hr / 24) = 0 THEN 't0'
  WHEN FLOOR(remain_hr / 24) = 1 THEN 't1'
  WHEN FLOOR(remain_hr / 24) = 2 THEN 't2'
END AS t_group
```

---

## 4. 分析场景与模板

### 4.1 单版本MAE分析
- **模板**: `templates/single_mae.sql`
- **用途**: 评估单个版本的MAE表现
- **参数**: model_name, ds_range, province_filter

### 4.2 单版本P/R分析
- **模板**: `templates/single_pr.sql`
- **用途**: 评估单个版本的满房Precision/Recall
- **参数**: model_name, ds_range, province_filter, full_room_threshold

### 4.3 AB对比MAE分析
- **模板**: `templates/abcmp_mae.sql`
- **用途**: 新老版本MAE对比，计算MAE差异
- **参数**: model_old, model_new, ds_range, province_filter

### 4.4 AB对比P/R分析
- **模板**: `templates/abcmp_pr.sql`
- **用途**: 新老版本满房P/R对比
- **参数**: model_old, model_new, ds_range, province_filter, thresholds

---

## 5. 使用流程

### 新版本上线评估步骤

1. **确认参数**:
   - 新版本model名称（如 `occ_pred_tft_v3`）
   - 上线日期范围
   - 对比的老版本model名称
   - 省份范围（默认上海市、浙江省）
   - 满房阈值（默认0.95）

2. **单版本MAE分析**: 使用 `templates/single_mae.sql`，填入参数执行

3. **单版本P/R分析**: 使用 `templates/single_pr.sql`，填入参数执行

4. **AB对比MAE**: 使用 `templates/abcmp_mae.sql`，对比新老版本MAE差异

5. **AB对比P/R**: 使用 `templates/abcmp_pr.sql`，对比新老版本满房识别能力

6. **输出结论**: MAE是否降低、P/R是否提升、是否有特定T组/省份退化

### 参数速查

| 参数 | 说明 | 默认值 | 示例 |
|------|------|--------|------|
| model_name | 模型名称 | - | occ_pred_tft_v2_1 |
| ds_start | 日志起始日期 | - | 20260604 |
| ds_end | 日志结束日期 | - | 20260608 |
| real_start | 真实值起始日期 | - | 2026-05-29 |
| real_end | 真实值结束日期 | - | 2026-06-30 |
| hotel_pt | 酒店维度表日期 | - | 2026-05-31 |
| provinces | 省份列表 | 上海市,浙江省 | '上海市','浙江省' |
| real_occ_hold | 真实满房阈值 | 0.95 | 0.95 |
| pred_occ_hold | 预测满房阈值 | 0.95 | 0.95 |
| request_filter | 请求过滤方式 | prod | prod / ab_test |

---

## 6. 注意事项

1. **去重策略**: 必须使用 `mm='00'` + `MINUTE <= 8` 或 `MINUTE <= 15`（AB实验流量少时可放宽），避免同一条预测被多次计算
2. **真实值范围**: `dws_trd_pricing_otb_occ_1h_d` 的 pt 范围需覆盖所有预测的 bizday，且要等到 bizday 结束后才有 remain_hr=0 的数据
3. **AB对比的INNER JOIN**: 对比分析时两个版本必须 INNER JOIN，确保比较的是同一样本集
4. **满房P/R推荐去重方案**: 使用酒店-营业日去重（方案B），避免同一酒店多小时重复计数
5. **MAE差异解读**: diff 为负值表示新版本MAE更低（更优）
