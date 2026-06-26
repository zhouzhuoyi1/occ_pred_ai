-- ============================================================
-- 单版本 P/R 分析模板
-- 用途: 评估单个OCC预测版本的满房Precision/Recall
-- 采用酒店-营业日去重方案（推荐）
-- ============================================================

-- 【参数配置区 - 请修改以下值】
-- %MODEL_NAME%     = 模型名称，如 occ_pred_tft_v2_1
-- %DS_START%       = 日志起始日期，如 20260604
-- %DS_END%         = 日志结束日期，如 20260608
-- %REAL_START%     = 真实值起始日期，如 2026-05-29
-- %REAL_END%       = 真实值结束日期，如 2026-06-30
-- %HOTEL_PT%       = 酒店维度表日期，如 2026-05-31
-- %PROVINCES%      = 省份列表，如 '上海市','浙江省'
-- %REAL_OCC_HOLD%  = 真实满房阈值，如 0.95
-- %PRED_OCC_HOLD%  = 预测满房阈值，如 0.95
-- %REQUEST_FILTER% = prod / ab
-- %AB_BIZDATE%     = AB实验日期(仅ab模式)

WITH tab_pred AS (
    SELECT
        request_id, hh, mm,
        split(itemid,'@')[0] AS hotel_id,
        split(itemid,'@')[1] AS bizday,
        cast(split(itemid,'@')[2] AS int) AS remain_hr,
        GET_JSON_OBJECT(after, '$.resultValues[2]') AS occ_cur,
        GET_JSON_OBJECT(after, '$.resultValues[7]') AS pred_pickup,
        GET_JSON_OBJECT(after, '$.resultValues[10]') AS occ_final_pred_xgb,
        GET_JSON_OBJECT(after, '$.resultValues[86]') AS occ_pred_rm0
    FROM algo_workspace_stand.easlog_pricing_callback_log
    WHERE ds BETWEEN '%DS_START%' AND '%DS_END%'
      AND module = 'predict'
      AND `model` = '%MODEL_NAME%'
      AND request_id RLIKE '^(prod_[0-9]{8}_)?[0-9]+$'
      AND mm = '00'
      AND MINUTE(FROM_UNIXTIME(request_time)) <= 8
)

, tab_real AS (
    SELECT
        hotel_id,
        bizday,
        occ_cur_htl
    FROM algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d
    WHERE pt BETWEEN '%REAL_START%' AND '%REAL_END%'
      AND remain_hr = 0
)

, tab_valid AS (
    SELECT
        province,
        hotelno AS hotel_id
    FROM hz_dw_dwd.dim_hb_com_hotel_df
    WHERE pt = '%HOTEL_PT%'
      AND hotelstateid = 1
      AND isinternational = 0
      AND province IN (%PROVINCES%)
)

, tab_merged AS (
    SELECT
        p.hotel_id,
        v.province,
        p.bizday,
        p.remain_hr,
        CAST(p.occ_pred_rm0 AS DOUBLE) AS rm0_pred,
        r.occ_cur_htl AS occ_real
    FROM tab_pred p
    LEFT JOIN tab_real r
        ON p.hotel_id = r.hotel_id
        AND p.bizday = r.bizday
    INNER JOIN tab_valid v
        ON p.hotel_id = v.hotel_id
)

, tab_full_flag AS (
    SELECT
        m.*,
        CASE
            WHEN FLOOR(m.remain_hr / 24) = 0 THEN 't0'
            WHEN FLOOR(m.remain_hr / 24) = 1 THEN 't1'
            WHEN FLOOR(m.remain_hr / 24) = 2 THEN 't2'
        END AS t_group,
        CASE WHEN m.occ_real >= %REAL_OCC_HOLD% THEN 1 ELSE 0 END AS real_full_flag,
        CASE WHEN m.rm0_pred >= %PRED_OCC_HOLD% THEN 1 ELSE 0 END AS rm0_full_flag
    FROM tab_merged m
)

-- 如需分析其他预测模型，取消注释以下UNION并添加对应flag
, tab_model_flag AS (
    SELECT t_group, province, hotel_id, bizday, 'rm0_pred' AS model_name, real_full_flag, rm0_full_flag AS pred_full_flag FROM tab_full_flag
    -- UNION ALL
    -- SELECT t_group, province, hotel_id, bizday, 'xgb_pred' AS model_name, real_full_flag, xgb_full_flag AS pred_full_flag FROM tab_full_flag
    -- UNION ALL
    -- SELECT t_group, province, hotel_id, bizday, 'chronos_pred' AS model_name, real_full_flag, chronos_full_flag AS pred_full_flag FROM tab_full_flag
    -- UNION ALL
    -- SELECT t_group, province, hotel_id, bizday, 'ensemble_pred' AS model_name, real_full_flag, ensemble_full_flag AS pred_full_flag FROM tab_full_flag
)

-- 按酒店-营业日去重（同一酒店同一bizday同一T组取MAX）
, tab_hotel_bizday_flag AS (
    SELECT
        t_group,
        province,
        hotel_id,
        bizday,
        model_name,
        MAX(real_full_flag) AS real_full_flag,
        MAX(pred_full_flag) AS pred_full_flag
    FROM tab_model_flag
    GROUP BY t_group, province, hotel_id, bizday, model_name
)

-- 按bizday聚合
, tab_bizday_agg AS (
    SELECT
        t_group,
        province,
        model_name,
        bizday,
        COUNT(1) AS bizday_cnt,
        SUM(real_full_flag) AS real_full_bizday_cnt,
        SUM(pred_full_flag) AS pred_full_bizday_cnt,
        SUM(CASE WHEN real_full_flag = 1 AND pred_full_flag = 1 THEN 1 ELSE 0 END) AS true_positive_bizday_cnt
    FROM tab_hotel_bizday_flag
    GROUP BY t_group, province, model_name, bizday
)

-- 汇总计算P/R
SELECT
    t_group,
    province,
    model_name,
    SUM(real_full_bizday_cnt) AS real_full_cnt,
    SUM(pred_full_bizday_cnt) AS pred_full_cnt,
    SUM(true_positive_bizday_cnt) AS tp_cnt,
    round(SUM(true_positive_bizday_cnt) / NULLIF(SUM(pred_full_bizday_cnt), 0), 4) AS precision,
    round(SUM(true_positive_bizday_cnt) / NULLIF(SUM(real_full_bizday_cnt), 0), 4) AS recall,
    round(2.0 * SUM(true_positive_bizday_cnt) / NULLIF(SUM(pred_full_bizday_cnt) + SUM(real_full_bizday_cnt), 0), 4) AS f1
FROM tab_bizday_agg
GROUP BY t_group, province, model_name
ORDER BY t_group, province, model_name;
