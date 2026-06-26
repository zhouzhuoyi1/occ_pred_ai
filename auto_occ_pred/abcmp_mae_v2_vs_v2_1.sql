-- ============================================================
-- AB对比 MAE 分析 - occ_pred_tft_v2 vs occ_pred_tft_v2_1
-- 日志日期: 20260611-20260615
-- 营业日: 2026-06-12 到 2026-06-16
-- 省份: 上海市
-- ============================================================

WITH tab_pred_old AS (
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
    WHERE ds BETWEEN '20260611' AND '20260615'
      AND module = 'predict'
      AND `model` = 'occ_pred_tft_v2'
      AND request_id RLIKE '^(prod_[0-9]{8}_)?[0-9]+$'
      AND mm = '00'
      AND MINUTE(FROM_UNIXTIME(request_time)) <= 8
)

, tab_pred_new AS (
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
    WHERE ds BETWEEN '20260611' AND '20260615'
      AND module = 'predict'
      AND `model` = 'occ_pred_tft_v2_1'
      AND request_id like '%prod_20260603_test%'
      AND mm = '00'
      AND MINUTE(FROM_UNIXTIME(request_time)) <= 8
)

, tab_real AS (
    SELECT
        hotel_id,
        bizday,
        occ_cur_htl
    FROM algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d
    WHERE pt BETWEEN '2026-06-12' AND '2026-06-16'
      AND remain_hr = 0
)

, tab_valid AS (
    SELECT
        province,
        hotelno AS hotel_id
    FROM hz_dw_dwd.dim_hb_com_hotel_df
    WHERE pt = '20260615'
      AND hotelstateid = 1
      AND isinternational = 0
      AND province IN ('上海市')
)

, tab_merged AS (
    SELECT
        p_old.hotel_id,
        v.province,
        p_old.bizday,
        p_old.remain_hr,
        -- 老版本预测
        CAST(p_old.occ_cur AS DOUBLE) + CAST(p_old.pred_pickup AS DOUBLE) AS chronos_pred_old,
        CAST(p_old.occ_final_pred_xgb AS DOUBLE) AS xgb_pred_old,
        CAST(p_old.occ_pred_rm0 AS DOUBLE) AS rm0_pred_old,
        (CAST(p_old.occ_cur AS DOUBLE) + CAST(p_old.pred_pickup AS DOUBLE) + CAST(p_old.occ_final_pred_xgb AS DOUBLE)) / 2 AS ensemble_pred_old,
        -- 新版本预测
        CAST(p_new.occ_cur AS DOUBLE) + CAST(p_new.pred_pickup AS DOUBLE) AS chronos_pred_new,
        CAST(p_new.occ_final_pred_xgb AS DOUBLE) AS xgb_pred_new,
        CAST(p_new.occ_pred_rm0 AS DOUBLE) AS rm0_pred_new,
        (CAST(p_new.occ_cur AS DOUBLE) + CAST(p_new.pred_pickup AS DOUBLE) + CAST(p_new.occ_final_pred_xgb AS DOUBLE)) / 2 AS ensemble_pred_new,
        -- 真实值
        r.occ_cur_htl AS occ_real,
        -- 老版本误差
        (CAST(p_old.occ_cur AS DOUBLE) + CAST(p_old.pred_pickup AS DOUBLE)) - r.occ_cur_htl AS chronos_err_old,
        CAST(p_old.occ_final_pred_xgb AS DOUBLE) - r.occ_cur_htl AS xgb_err_old,
        CAST(p_old.occ_pred_rm0 AS DOUBLE) - r.occ_cur_htl AS rm0_err_old,
        (CAST(p_old.occ_cur AS DOUBLE) + CAST(p_old.pred_pickup AS DOUBLE) + CAST(p_old.occ_final_pred_xgb AS DOUBLE)) / 2 - r.occ_cur_htl AS ensemble_err_old,
        -- 新版本误差
        (CAST(p_new.occ_cur AS DOUBLE) + CAST(p_new.pred_pickup AS DOUBLE)) - r.occ_cur_htl AS chronos_err_new,
        CAST(p_new.occ_final_pred_xgb AS DOUBLE) - r.occ_cur_htl AS xgb_err_new,
        CAST(p_new.occ_pred_rm0 AS DOUBLE) - r.occ_cur_htl AS rm0_err_new,
        (CAST(p_new.occ_cur AS DOUBLE) + CAST(p_new.pred_pickup AS DOUBLE) + CAST(p_new.occ_final_pred_xgb AS DOUBLE)) / 2 - r.occ_cur_htl AS ensemble_err_new
    FROM tab_pred_old p_old
    INNER JOIN tab_pred_new p_new
        ON p_old.hotel_id = p_new.hotel_id
        AND p_old.bizday = p_new.bizday
        AND p_old.remain_hr = p_new.remain_hr
    LEFT JOIN tab_real r
        ON p_old.hotel_id = r.hotel_id
        AND p_old.bizday = r.bizday
    INNER JOIN tab_valid v
        ON p_old.hotel_id = v.hotel_id
)

SELECT
    province,
    bizday,
    remain_hr,
    COUNT(1) AS sample_cnt,

    -- 老版本 MAE
    round(AVG(ABS(rm0_err_old)), 6) AS rm0_mae_old,
    round(AVG(ABS(xgb_err_old)), 6) AS xgb_mae_old,
    round(AVG(ABS(chronos_err_old)), 6) AS chronos_mae_old,
    round(AVG(ABS(ensemble_err_old)), 6) AS ensemble_mae_old,

    -- 新版本 MAE
    round(AVG(ABS(rm0_err_new)), 6) AS rm0_mae_new,
    round(AVG(ABS(xgb_err_new)), 6) AS xgb_mae_new,
    round(AVG(ABS(chronos_err_new)), 6) AS chronos_mae_new,
    round(AVG(ABS(ensemble_err_new)), 6) AS ensemble_mae_new,

    -- MAE差异 (new - old, 负值=新版本更优)
    round(AVG(ABS(chronos_err_new)) - AVG(ABS(chronos_err_old)), 6) AS chronos_mae_diff,
    round(AVG(ABS(xgb_err_new)) - AVG(ABS(xgb_err_old)), 6) AS xgb_mae_diff,
    round(AVG(ABS(rm0_err_new)) - AVG(ABS(rm0_err_old)), 6) AS rm0_mae_diff,
    round(AVG(ABS(ensemble_err_new)) - AVG(ABS(ensemble_err_old)), 6) AS ensemble_mae_diff,

    round(AVG(occ_real), 6) AS occ_real_avg
FROM tab_merged
WHERE occ_real IS NOT NULL
GROUP BY province, bizday, remain_hr
ORDER BY province, bizday, remain_hr;
