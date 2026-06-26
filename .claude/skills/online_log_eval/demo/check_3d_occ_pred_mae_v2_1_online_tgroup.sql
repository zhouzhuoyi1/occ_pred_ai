-- v2_1 vs v2 MAE对比（按t_group汇总，不做hotel_id inner join）
-- ds=20260611~20260613, bizday=2026-06-12~2026-06-14, province=上海市

WITH tab_pred_v2 AS (
    SELECT
        request_id, hh, mm,
        split(itemid,'@')[0] as hotel_id,
        split(itemid,'@')[1] as bizday,
        cast(split(itemid,'@')[2] as int) as remain_hr,
        GET_JSON_OBJECT(after, '$.resultValues[2]') as occ_cur,
        GET_JSON_OBJECT(after, '$.resultValues[7]') as pred_pickup,
        GET_JSON_OBJECT(after, '$.resultValues[10]') as occ_final_pred_xgb,
        GET_JSON_OBJECT(after, '$.resultValues[86]') as occ_pred_rm0
    FROM algo_workspace_stand.easlog_pricing_callback_log
    WHERE ds BETWEEN '20260611' AND '20260613'
      AND module = 'predict'
      AND `model` = 'occ_pred_tft_v2'
      AND request_id RLIKE '^(prod_[0-9]{8}_)?[0-9]+$'
      AND MINUTE(FROM_UNIXTIME(request_time)) <= 8
      AND mm = '00'
)

,tab_pred_v21 AS (
    SELECT
        request_id, hh, mm,
        split(itemid,'@')[0] as hotel_id,
        split(itemid,'@')[1] as bizday,
        cast(split(itemid,'@')[2] as int) as remain_hr,
        GET_JSON_OBJECT(after, '$.resultValues[2]') as occ_cur,
        GET_JSON_OBJECT(after, '$.resultValues[7]') as pred_pickup,
        GET_JSON_OBJECT(after, '$.resultValues[10]') as occ_final_pred_xgb,
        GET_JSON_OBJECT(after, '$.resultValues[86]') as occ_pred_rm0
    FROM algo_workspace_stand.easlog_pricing_callback_log
    WHERE ds BETWEEN '20260611' AND '20260613'
      AND module = 'predict'
      AND `model` = 'occ_pred_tft_v2_1'
      AND request_id like '%prod_20260603_%'
      AND request_id not like '%prod_20260603_test%'
      AND MINUTE(FROM_UNIXTIME(request_time)) <= 8
      AND mm = '00'
)

,tab_real AS (
    SELECT hotel_id, bizday, occ_cur_htl
    FROM algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d
    WHERE pt BETWEEN '2026-06-01' AND '2026-06-30'
      AND remain_hr = 0
)

,tab_valid AS (
    SELECT province, hotelno AS hotel_id
    FROM hz_dw_dwd.dim_hb_com_hotel_df
    WHERE pt = '2026-06-11'
      AND hotelstateid = 1
      AND isinternational = 0
      AND province = '上海市'
)

,tab_merged_v2 AS (
    SELECT
        'v2' AS model_label,
        p.hotel_id,
        p.bizday,
        p.remain_hr,
        CAST(p.occ_cur AS DOUBLE) + CAST(p.pred_pickup AS DOUBLE) AS chronos_pred,
        CAST(p.occ_final_pred_xgb AS DOUBLE) AS xgb_pred,
        CAST(p.occ_pred_rm0 AS DOUBLE) AS rm0_pred,
        (CAST(p.occ_cur AS DOUBLE) + CAST(p.pred_pickup AS DOUBLE) + CAST(p.occ_final_pred_xgb AS DOUBLE)) / 2 AS ensemble_pred,
        r.occ_cur_htl AS occ_real
    FROM tab_pred_v2 p
        INNER JOIN tab_valid v ON p.hotel_id = v.hotel_id
        LEFT JOIN tab_real r ON p.hotel_id = r.hotel_id AND p.bizday = r.bizday
    WHERE p.bizday BETWEEN '2026-06-12' AND '2026-06-14'
)

,tab_merged_v21 AS (
    SELECT
        'v2_1' AS model_label,
        p.hotel_id,
        p.bizday,
        p.remain_hr,
        CAST(p.occ_cur AS DOUBLE) + CAST(p.pred_pickup AS DOUBLE) AS chronos_pred,
        CAST(p.occ_final_pred_xgb AS DOUBLE) AS xgb_pred,
        CAST(p.occ_pred_rm0 AS DOUBLE) AS rm0_pred,
        (CAST(p.occ_cur AS DOUBLE) + CAST(p.pred_pickup AS DOUBLE) + CAST(p.occ_final_pred_xgb AS DOUBLE)) / 2 AS ensemble_pred,
        r.occ_cur_htl AS occ_real
    FROM tab_pred_v21 p
        INNER JOIN tab_valid v ON p.hotel_id = v.hotel_id
        LEFT JOIN tab_real r ON p.hotel_id = r.hotel_id AND p.bizday = r.bizday
    WHERE p.bizday BETWEEN '2026-06-12' AND '2026-06-14'
)

,tab_all AS (
    SELECT * FROM tab_merged_v2
    UNION ALL
    SELECT * FROM tab_merged_v21
)

,tab_with_tgroup AS (
    SELECT
        model_label,
        hotel_id,
        bizday,
        remain_hr,
        CASE
            WHEN FLOOR(remain_hr / 24) = 0 THEN 't0'
            WHEN FLOOR(remain_hr / 24) = 1 THEN 't1'
            WHEN FLOOR(remain_hr / 24) = 2 THEN 't2'
        END AS t_group,
        chronos_pred, xgb_pred, rm0_pred, ensemble_pred, occ_real
    FROM tab_all
    WHERE occ_real IS NOT NULL
)

-- 按 model_label + t_group 汇总MAE
SELECT
    model_label,
    t_group,
    COUNT(1) AS sample_cnt,
    COUNT(DISTINCT hotel_id) AS hotel_cnt,
    round(AVG(ABS(rm0_pred - occ_real)), 6) AS rm0_mae,
    round(AVG(ABS(xgb_pred - occ_real)), 6) AS xgb_mae,
    round(AVG(ABS(chronos_pred - occ_real)), 6) AS chronos_mae,
    round(AVG(ABS(ensemble_pred - occ_real)), 6) AS ensemble_mae,
    round(AVG(occ_real), 6) AS occ_real_avg
FROM tab_with_tgroup
WHERE t_group IS NOT NULL
GROUP BY model_label, t_group
ORDER BY model_label, t_group;
