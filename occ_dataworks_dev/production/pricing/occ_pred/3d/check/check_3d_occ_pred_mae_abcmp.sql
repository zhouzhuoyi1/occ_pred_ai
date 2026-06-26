WITH tab_pred_v2 AS (
SELECT
    request_id,hh,mm,
    split(itemid,'@')[0] as hotel_id,
    split(itemid,'@')[1] as bizday,
    cast(split(itemid,'@')[2] as int) as remain_hr,
    GET_JSON_OBJECT(after, '$.resultValues[2]') as occ_cur,
    GET_JSON_OBJECT(after, '$.resultValues[7]') as pred_pickup,
    GET_JSON_OBJECT(after, '$.resultValues[10]') as occ_final_pred_xgb,
    GET_JSON_OBJECT(after, '$.resultValues[86]') as occ_pred_rm0
FROM algo_workspace_stand.easlog_pricing_callback_log
WHERE ds BETWEEN '20260611' and '20260617'
AND module = 'predict'
AND `model` = 'occ_pred_tft_v2'
AND request_id RLIKE '^(prod_[0-9]{8}_)?[0-9]+$'
AND MINUTE(FROM_UNIXTIME(request_time)) <= 8
AND mm='00'
)

,tab_pred_v2_1 AS (
SELECT
    request_id,hh,mm,
    split(itemid,'@')[0] as hotel_id,
    split(itemid,'@')[1] as bizday,
    cast(split(itemid,'@')[2] as int) as remain_hr,
    GET_JSON_OBJECT(after, '$.resultValues[2]') as occ_cur,
    GET_JSON_OBJECT(after, '$.resultValues[7]') as pred_pickup,
    GET_JSON_OBJECT(after, '$.resultValues[10]') as occ_final_pred_xgb,
    GET_JSON_OBJECT(after, '$.resultValues[86]') as occ_pred_rm0
FROM algo_workspace_stand.easlog_pricing_callback_log
WHERE ds BETWEEN '20260611' and '20260617'
AND module = 'predict'
AND `model` = 'occ_pred_tft_v2_1'
AND request_id like '%prod_20260603_%'
AND MINUTE(FROM_UNIXTIME(request_time)) <= 8
AND mm='00'
)

,tab_real AS (
SELECT
    hotel_id,
    bizday,
    occ_cur_htl
FROM algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d
WHERE pt BETWEEN '2026-05-29' and '2026-06-30'
AND remain_hr=0
)

,tab_valid as (
SELECT
    province,
    hotelno AS hotel_id,
    cityno,
    trade_area_code as areano,
    innerlevelcode as hotel_inner_grade_id,
    brandid as brandid
FROM hz_dw_dwd.dim_hb_com_hotel_df
WHERE pt = '2026-05-31'
AND hotelstateid = 1
AND isinternational = 0
AND province in ('上海市','浙江省')
)

,tab_merged AS (
SELECT
    p2.hotel_id,
    v.province,
    p2.bizday,
    p2.remain_hr,

    -- v2 预测
    CAST(p2.occ_cur AS DOUBLE) + CAST(p2.pred_pickup AS DOUBLE) AS chronos_pred_v2,
    CAST(p2.occ_final_pred_xgb AS DOUBLE) AS xgb_pred_v2,
    CAST(p2.occ_pred_rm0 AS DOUBLE) AS rm0_pred_v2,
    (CAST(p2.occ_cur AS DOUBLE) + CAST(p2.pred_pickup AS DOUBLE) + CAST(p2.occ_final_pred_xgb AS DOUBLE))/2 AS ensemble_pred_v2,

    -- v2_1 预测
    CAST(p21.occ_cur AS DOUBLE) + CAST(p21.pred_pickup AS DOUBLE) AS chronos_pred_v21,
    CAST(p21.occ_final_pred_xgb AS DOUBLE) AS xgb_pred_v21,
    CAST(p21.occ_pred_rm0 AS DOUBLE) AS rm0_pred_v21,
    (CAST(p21.occ_cur AS DOUBLE) + CAST(p21.pred_pickup AS DOUBLE) + CAST(p21.occ_final_pred_xgb AS DOUBLE))/2 AS ensemble_pred_v21,

    -- 真实值
    r.occ_cur_htl AS occ_real,

    -- v2 误差
    (CAST(p2.occ_cur AS DOUBLE) + CAST(p2.pred_pickup AS DOUBLE)) - r.occ_cur_htl AS chronos_err_v2,
    CAST(p2.occ_final_pred_xgb AS DOUBLE) - r.occ_cur_htl AS xgb_err_v2,
    CAST(p2.occ_pred_rm0 AS DOUBLE) - r.occ_cur_htl AS rm0_err_v2,
    (CAST(p2.occ_cur AS DOUBLE) + CAST(p2.pred_pickup AS DOUBLE) + CAST(p2.occ_final_pred_xgb AS DOUBLE))/2 - r.occ_cur_htl AS ensemble_err_v2,

    -- v2_1 误差
    (CAST(p21.occ_cur AS DOUBLE) + CAST(p21.pred_pickup AS DOUBLE)) - r.occ_cur_htl AS chronos_err_v21,
    CAST(p21.occ_final_pred_xgb AS DOUBLE) - r.occ_cur_htl AS xgb_err_v21,
    CAST(p21.occ_pred_rm0 AS DOUBLE) - r.occ_cur_htl AS rm0_err_v21,
    (CAST(p21.occ_cur AS DOUBLE) + CAST(p21.pred_pickup AS DOUBLE) + CAST(p21.occ_final_pred_xgb AS DOUBLE))/2 - r.occ_cur_htl AS ensemble_err_v21

FROM tab_pred_v2 p2
INNER JOIN tab_pred_v2_1 p21
    ON p2.hotel_id = p21.hotel_id
    AND p2.bizday = p21.bizday
    AND p2.remain_hr = p21.remain_hr
LEFT JOIN tab_real r
    ON p2.hotel_id = r.hotel_id
    AND p2.bizday = r.bizday
INNER JOIN tab_valid v ON p2.hotel_id = v.hotel_id
where  p2.bizday BETWEEN '2026-06-12' and '2026-06-17'
)

SELECT
    province,
    bizday,
    remain_hr,
    COUNT(1) AS sample_cnt,

    -- v2 MAE
    round(AVG(ABS(rm0_err_v2)),6) AS rm0_mae_v2,
    round(AVG(ABS(xgb_err_v2)),6) AS xgb_mae_v2,
    round(AVG(ABS(chronos_err_v2)),6) AS chronos_mae_v2,
    round(AVG(ABS(ensemble_err_v2)),6) AS ensemble_mae_v2,

    -- v2_1 MAE
    round(AVG(ABS(rm0_err_v21)),6) AS rm0_mae_v21,
    round(AVG(ABS(xgb_err_v21)),6) AS xgb_mae_v21,
    round(AVG(ABS(chronos_err_v21)),6) AS chronos_mae_v21,
    round(AVG(ABS(ensemble_err_v21)),6) AS ensemble_mae_v21,

    -- MAE差异 (v2_1 - v2, 负值表示v2_1更优)
    round(AVG(ABS(chronos_err_v21)) - AVG(ABS(chronos_err_v2)),6) AS chronos_mae_diff,
    round(AVG(ABS(xgb_err_v21)) - AVG(ABS(xgb_err_v2)),6) AS xgb_mae_diff,
    round(AVG(ABS(ensemble_err_v21)) - AVG(ABS(ensemble_err_v2)),6) AS ensemble_mae_diff,

    round(AVG(occ_real),6) AS occ_real_avg,

    -- v2 预测均值
    round(AVG(rm0_pred_v2),6) AS rm0_pred_avg_v2,
    round(AVG(xgb_pred_v2),6) AS xgb_pred_avg_v2,
    round(AVG(chronos_pred_v2),6) AS chronos_pred_avg_v2,
    round(AVG(ensemble_pred_v2),6) AS ensemble_pred_avg_v2,

    -- v2_1 预测均值
    round(AVG(rm0_pred_v21),6) AS rm0_pred_avg_v21,
    round(AVG(xgb_pred_v21),6) AS xgb_pred_avg_v21,
    round(AVG(chronos_pred_v21),6) AS chronos_pred_avg_v21,
    round(AVG(ensemble_pred_v21),6) AS ensemble_pred_avg_v21

    -- -- ========== 满房(>=0.95) 准确率/召回率 ==========
    -- -- 真正满房数 & 预测满房数
    -- SUM(CASE WHEN occ_real >= 0.95 THEN 1 ELSE 0 END) AS real_full_cnt,

    -- -- v2 各预测满房数 & TP
    -- SUM(CASE WHEN chronos_pred_v2 >= ${chronos_pred_v2_thre} THEN 1 ELSE 0 END) AS chronos_pred_full_cnt_v2,
    -- SUM(CASE WHEN chronos_pred_v2 >= ${chronos_pred_v2_thre} AND occ_real >= 0.95 THEN 1 ELSE 0 END) AS chronos_tp_v2,
    -- SUM(CASE WHEN xgb_pred_v2 >= ${xgb_pred_v2_thre} THEN 1 ELSE 0 END) AS xgb_pred_full_cnt_v2,
    -- SUM(CASE WHEN xgb_pred_v2 >= ${xgb_pred_v2_thre} AND occ_real >= 0.95 THEN 1 ELSE 0 END) AS xgb_tp_v2,
    -- SUM(CASE WHEN ensemble_pred_v2 >= ${ensemble_pred_v2_thre} THEN 1 ELSE 0 END) AS ensemble_pred_full_cnt_v2,
    -- SUM(CASE WHEN ensemble_pred_v2 >= ${ensemble_pred_v2_thre} AND occ_real >= 0.95 THEN 1 ELSE 0 END) AS ensemble_tp_v2,
    -- SUM(CASE WHEN rm0_pred_v2 >= ${rm0_pred_v2_thre} THEN 1 ELSE 0 END) AS rm0_pred_full_cnt_v2,
    -- SUM(CASE WHEN rm0_pred_v2 >= ${rm0_pred_v2_thre} AND occ_real >= 0.95 THEN 1 ELSE 0 END) AS rm0_tp_v2,

    -- -- v2_1 各预测满房数 & TP
    -- SUM(CASE WHEN chronos_pred_v21 >= ${chronos_pred_v21_thre} THEN 1 ELSE 0 END) AS chronos_pred_full_cnt_v21,
    -- SUM(CASE WHEN chronos_pred_v21 >= ${chronos_pred_v21_thre} AND occ_real >= 0.95 THEN 1 ELSE 0 END) AS chronos_tp_v21,
    -- SUM(CASE WHEN xgb_pred_v21 >= ${xgb_pred_v21_thre} THEN 1 ELSE 0 END) AS xgb_pred_full_cnt_v21,
    -- SUM(CASE WHEN xgb_pred_v21 >= ${xgb_pred_v21_thre} AND occ_real >= 0.95 THEN 1 ELSE 0 END) AS xgb_tp_v21,
    -- SUM(CASE WHEN ensemble_pred_v21 >= ${ensemble_pred_v21_thre} THEN 1 ELSE 0 END) AS ensemble_pred_full_cnt_v21,
    -- SUM(CASE WHEN ensemble_pred_v21 >= ${ensemble_pred_v21_thre} AND occ_real >= 0.95 THEN 1 ELSE 0 END) AS ensemble_tp_v21,
    -- SUM(CASE WHEN rm0_pred_v21 >= ${rm0_pred_v21_thre} THEN 1 ELSE 0 END) AS rm0_pred_full_cnt_v21,
    -- SUM(CASE WHEN rm0_pred_v21 >= ${rm0_pred_v21_thre} AND occ_real >= 0.95 THEN 1 ELSE 0 END) AS rm0_tp_v21,

    -- -- v2 准确率 & 召回率
    -- round(SUM(CASE WHEN chronos_pred_v2 >= ${chronos_pred_v2_thre} AND occ_real >= 0.95 THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN occ_real >= 0.95 THEN 1 ELSE 0 END), 0), 4) AS chronos_recall_v2,
    -- round(SUM(CASE WHEN chronos_pred_v2 >= ${chronos_pred_v2_thre} AND occ_real >= 0.95 THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN chronos_pred_v2 >= ${chronos_pred_v2_thre} THEN 1 ELSE 0 END), 0), 4) AS chronos_precision_v2,
    -- round(SUM(CASE WHEN xgb_pred_v2 >= ${xgb_pred_v2_thre} AND occ_real >= 0.95 THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN xgb_pred_v2 >= ${xgb_pred_v2_thre} THEN 1 ELSE 0 END), 0), 4) AS xgb_precision_v2,
    -- round(SUM(CASE WHEN xgb_pred_v2 >= ${xgb_pred_v2_thre} AND occ_real >= 0.95 THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN occ_real >= 0.95 THEN 1 ELSE 0 END), 0), 4) AS xgb_recall_v2,
    -- round(SUM(CASE WHEN ensemble_pred_v2 >= ${ensemble_pred_v2_thre} AND occ_real >= 0.95 THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN ensemble_pred_v2 >= ${ensemble_pred_v2_thre} THEN 1 ELSE 0 END), 0), 4) AS ensemble_precision_v2,
    -- round(SUM(CASE WHEN ensemble_pred_v2 >= ${ensemble_pred_v2_thre} AND occ_real >= 0.95 THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN occ_real >= 0.95 THEN 1 ELSE 0 END), 0), 4) AS ensemble_recall_v2,
    -- round(SUM(CASE WHEN rm0_pred_v2 >= ${rm0_pred_v2_thre} AND occ_real >= 0.95 THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN rm0_pred_v2 >= ${rm0_pred_v2_thre} THEN 1 ELSE 0 END), 0), 4) AS rm0_precision_v2,
    -- round(SUM(CASE WHEN rm0_pred_v2 >= ${rm0_pred_v2_thre} AND occ_real >= 0.95 THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN occ_real >= 0.95 THEN 1 ELSE 0 END), 0), 4) AS rm0_recall_v2,

    -- -- v2_1 准确率 & 召回率
    -- round(SUM(CASE WHEN chronos_pred_v21 >= ${chronos_pred_v21_thre} AND occ_real >= 0.95 THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN chronos_pred_v21 >= ${chronos_pred_v21_thre} THEN 1 ELSE 0 END), 0), 4) AS chronos_precision_v21,
    -- round(SUM(CASE WHEN chronos_pred_v21 >= ${chronos_pred_v21_thre} AND occ_real >= 0.95 THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN occ_real >= 0.95 THEN 1 ELSE 0 END), 0), 4) AS chronos_recall_v21,
    -- round(SUM(CASE WHEN xgb_pred_v21 >= ${xgb_pred_v21_thre} AND occ_real >= 0.95 THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN xgb_pred_v21 >= ${xgb_pred_v21_thre} THEN 1 ELSE 0 END), 0), 4) AS xgb_precision_v21,
    -- round(SUM(CASE WHEN xgb_pred_v21 >= ${xgb_pred_v21_thre} AND occ_real >= 0.95 THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN occ_real >= 0.95 THEN 1 ELSE 0 END), 0), 4) AS xgb_recall_v21,
    -- round(SUM(CASE WHEN ensemble_pred_v21 >= ${ensemble_pred_v21_thre} AND occ_real >= 0.95 THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN ensemble_pred_v21 >= ${ensemble_pred_v21_thre} THEN 1 ELSE 0 END), 0), 4) AS ensemble_precision_v21,
    -- round(SUM(CASE WHEN ensemble_pred_v21 >= ${ensemble_pred_v21_thre} AND occ_real >= 0.95 THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN occ_real >= 0.95 THEN 1 ELSE 0 END), 0), 4) AS ensemble_recall_v21,
    -- round(SUM(CASE WHEN rm0_pred_v21 >= ${rm0_pred_v21_thre} AND occ_real >= 0.95 THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN rm0_pred_v21 >= ${rm0_pred_v21_thre} THEN 1 ELSE 0 END), 0), 4) AS rm0_precision_v21,
    -- round(SUM(CASE WHEN rm0_pred_v21 >= ${rm0_pred_v21_thre} AND occ_real >= 0.95 THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN occ_real >= 0.95 THEN 1 ELSE 0 END), 0), 4) AS rm0_recall_v21

FROM tab_merged
WHERE occ_real IS NOT NULL
GROUP BY bizday, remain_hr, province
ORDER BY province, bizday, remain_hr;


-- select count(distinct hotel_id) from 
-- hz_dw_ads.ads_hb_smart_pricing_hotel_feature_snapshot_1d
-- where pt='2026-01-27'
-- limit 10;