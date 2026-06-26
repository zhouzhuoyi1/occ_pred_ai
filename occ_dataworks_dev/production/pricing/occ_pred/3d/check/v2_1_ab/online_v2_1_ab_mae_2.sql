-- v2_1 上线效果分析（MAE）: 使用tab_pred_v2和tab_pred_v21 inner join对比
-- 日期: ds=20260611~20260613, 营业日 bizday=2026-06-12~2026-06-14, 省份=上海市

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
    WHERE ds BETWEEN '20260611' AND '20260621'
      AND module = 'predict'
    AND `model` = 'occ_pred_tft_v2'
    AND request_id RLIKE '^(prod_[0-9]{8}_)?[0-9]+'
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
WHERE ds BETWEEN '20260611' AND '20260621'
  AND module = 'predict'
  AND `model` = 'occ_pred_tft_v2_1'
  AND request_id like '%prod_20260603_%'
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
WHERE pt = '2026-06-01'
  AND hotelstateid = 1
  AND isinternational = 0
  AND province = '上海市'
    )

-- v2和v2_1模型对比（inner join相同酒店和业务日期）
    ,tab_merged AS (
SELECT
    p2.hotel_id,
    p2.bizday,
    p2.remain_hr,
    -- v2模型预测
    CAST(p2.occ_cur AS DOUBLE) + CAST(p2.pred_pickup AS DOUBLE) AS chronos_pred_v2,
    CAST(p2.occ_final_pred_xgb AS DOUBLE) AS xgb_pred_v2,
    CAST(p2.occ_pred_rm0 AS DOUBLE) AS rm0_pred_v2,
    (CAST(p2.occ_cur AS DOUBLE) + CAST(p2.pred_pickup AS DOUBLE) + CAST(p2.occ_final_pred_xgb AS DOUBLE)) / 2 AS ensemble_pred_v2,
    -- v2_1模型预测
    CAST(p21.occ_cur AS DOUBLE) + CAST(p21.pred_pickup AS DOUBLE) AS chronos_pred_v21,
    CAST(p21.occ_final_pred_xgb AS DOUBLE) AS xgb_pred_v21,
    CAST(p21.occ_pred_rm0 AS DOUBLE) AS rm0_pred_v21,
    (CAST(p21.occ_cur AS DOUBLE) + CAST(p21.pred_pickup AS DOUBLE) + CAST(p21.occ_final_pred_xgb AS DOUBLE)) / 2 AS ensemble_pred_v21,
    -- 真实值
    r.occ_cur_htl AS occ_real
FROM tab_pred_v2 p2
    INNER JOIN tab_pred_v21 p21 ON p2.hotel_id = p21.hotel_id 
        AND p2.bizday = p21.bizday 
        AND p2.remain_hr = p21.remain_hr
    INNER JOIN tab_valid v ON p2.hotel_id = v.hotel_id
    LEFT JOIN tab_real r ON p2.hotel_id = r.hotel_id AND p2.bizday = r.bizday
WHERE p2.bizday BETWEEN '2026-06-12' AND '2026-06-21'
    )

SELECT
bizday,
    remain_hr,
    COUNT(DISTINCT bizday) AS bizday_cnt,
    COUNT(1) AS sample_cnt,
    COUNT(DISTINCT hotel_id) AS hotel_cnt,
    -- v2模型MAE
    round(AVG(ABS(rm0_pred_v2 - occ_real)), 6) AS rm0_mae_v2,
    round(AVG(ABS(xgb_pred_v2 - occ_real)), 6) AS xgb_mae_v2,
    round(AVG(ABS(chronos_pred_v2 - occ_real)), 6) AS chronos_mae_v2,
    round(AVG(ABS(ensemble_pred_v2 - occ_real)), 6) AS ensemble_mae_v2,
    -- v2_1模型MAE
    round(AVG(ABS(rm0_pred_v21 - occ_real)), 6) AS rm0_mae_v21,
    round(AVG(ABS(xgb_pred_v21 - occ_real)), 6) AS xgb_mae_v21,
    round(AVG(ABS(chronos_pred_v21 - occ_real)), 6) AS chronos_mae_v21,
    round(AVG(ABS(ensemble_pred_v21 - occ_real)), 6) AS ensemble_mae_v21
FROM tab_merged
WHERE occ_real IS NOT NULL
GROUP BY bizday,remain_hr
ORDER BY bizday,remain_hr;