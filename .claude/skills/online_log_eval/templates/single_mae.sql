-- ============================================================
-- 单版本 MAE 分析模板
-- 用途: 评估单个OCC预测版本的MAE表现
-- 参数说明见下方占位符
-- ============================================================

-- 【参数配置区 - 请修改以下值】
-- %MODEL_NAME%     = 模型名称，如 occ_pred_tft_v2_1
-- %DS_START%       = 日志起始日期，如 20260604
-- %DS_END%         = 日志结束日期，如 20260608
-- %REAL_START%     = 真实值起始日期，如 2026-05-29
-- %REAL_END%       = 真实值结束日期，如 2026-06-30
-- %HOTEL_PT%       = 酒店维度表日期，如 2026-05-31
-- %PROVINCES%      = 省份列表，如 '上海市','浙江省'
-- %REQUEST_FILTER% = 请求过滤: prod=生产环境, ab=AB实验
-- %AB_BIZDATE%     = AB实验日期(仅ab模式)，如 20260603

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
      -- 请求过滤（二选一）
      -- 生产环境:
      AND request_id RLIKE '^(prod_[0-9]{8}_)?[0-9]+$'
      -- AB实验:
      -- AND request_id like '%%prod_%AB_BIZDATE%_%%'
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
        hotelno AS hotel_id,
        cityno,
        trade_area_code AS areano,
        innerlevelcode AS hotel_inner_grade_id,
        brandid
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
        -- 各模型预测值
        CAST(p.occ_cur AS DOUBLE) + CAST(p.pred_pickup AS DOUBLE) AS chronos_pred,
        CAST(p.occ_final_pred_xgb AS DOUBLE) AS xgb_pred,
        CAST(p.occ_pred_rm0 AS DOUBLE) AS rm0_pred,
        (CAST(p.occ_cur AS DOUBLE) + CAST(p.pred_pickup AS DOUBLE) + CAST(p.occ_final_pred_xgb AS DOUBLE)) / 2 AS ensemble_pred,
        -- 真实值
        r.occ_cur_htl AS occ_real,
        -- 各模型误差
        (CAST(p.occ_cur AS DOUBLE) + CAST(p.pred_pickup AS DOUBLE)) - r.occ_cur_htl AS chronos_err,
        CAST(p.occ_final_pred_xgb AS DOUBLE) - r.occ_cur_htl AS xgb_err,
        CAST(p.occ_pred_rm0 AS DOUBLE) - r.occ_cur_htl AS rm0_err,
        (CAST(p.occ_cur AS DOUBLE) + CAST(p.pred_pickup AS DOUBLE) + CAST(p.occ_final_pred_xgb AS DOUBLE)) / 2 - r.occ_cur_htl AS ensemble_err
    FROM tab_pred p
    LEFT JOIN tab_real r
        ON p.hotel_id = r.hotel_id
        AND p.bizday = r.bizday
    INNER JOIN tab_valid v
        ON p.hotel_id = v.hotel_id
)

-- 按省份、bizday、remain_hr分组计算MAE
SELECT
    province,
    bizday,
    remain_hr,
    COUNT(1) AS sample_cnt,
    -- MAE
    round(AVG(ABS(rm0_err)), 6) AS rm0_mae,
    round(AVG(ABS(xgb_err)), 6) AS xgb_mae,
    round(AVG(ABS(chronos_err)), 6) AS chronos_mae,
    round(AVG(ABS(ensemble_err)), 6) AS ensemble_mae,
    -- 均值
    round(AVG(occ_real), 6) AS occ_real_avg,
    round(AVG(rm0_pred), 6) AS rm0_pred_avg,
    round(AVG(xgb_pred), 6) AS xgb_pred_avg,
    round(AVG(chronos_pred), 6) AS chronos_pred_avg,
    round(AVG(ensemble_pred), 6) AS ensemble_pred_avg
FROM tab_merged
WHERE occ_real IS NOT NULL
GROUP BY province, bizday, remain_hr
ORDER BY province, bizday, remain_hr;
