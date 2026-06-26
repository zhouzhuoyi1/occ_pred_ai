with tab_pred AS (
SELECT
    request_id,
    split(itemid,'@')[0] as hotel_id,
    split(itemid,'@')[1] as bizday,
    cast(split(itemid,'@')[2] as int) as remain_hr,
    GET_JSON_OBJECT(after, '$.resultValues[0]') as room_count,
    GET_JSON_OBJECT(after, '$.resultValues[1]') as otb_cur_htl_real,
    GET_JSON_OBJECT(after, '$.resultValues[2]') as occ_cur,
    GET_JSON_OBJECT(after, '$.resultValues[3]') as occ_cur_htl_real,
    GET_JSON_OBJECT(after, '$.resultValues[4]') as occ_final_pred,
    GET_JSON_OBJECT(after, '$.resultValues[5]') as occ_lower,
    GET_JSON_OBJECT(after, '$.resultValues[6]') as occ_upper,
    GET_JSON_OBJECT(after, '$.resultValues[7]') as pred_pickup,
    GET_JSON_OBJECT(after, '$.resultValues[8]') as pred_pickup10,
    GET_JSON_OBJECT(after, '$.resultValues[9]') as pred_pickup90,
    GET_JSON_OBJECT(after, '$.resultValues[10]') as occ_final_pred_xgb,
    GET_JSON_OBJECT(after, '$.resultValues[11]') as occ_lower_xgb,
    GET_JSON_OBJECT(after, '$.resultValues[12]') as occ_upper_xgb,
    GET_JSON_OBJECT(after, '$.resultValues[13]') as pred_pickup_xgb,
    GET_JSON_OBJECT(after, '$.resultValues[86]') as occ_pred_rm0
FROM algo_workspace_stand.easlog_pricing_callback_log 
WHERE ds BETWEEN '20260601' and '20260603' 
AND `model` = 'occ_pred_tft_v2' 
-- and request_id like 'prod%'
-- and request_id RLIKE '^[0-9]+$'
and request_id RLIKE '^(prod_[0-9]{8}_)?[0-9]+$'
AND module = 'predict' 
-- and hh='09'
and mm='00'
-- and MINUTE(FROM_UNIXTIME(request_time)) <= 5
limit 100
)


,tab_real AS 
(
select 
 hotel_id
,bizday
,occ_cur_htl
from algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d 
WHERE pt BETWEEN '2026-05-18' and '2026-05-24'
and remain_hr=0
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
WHERE pt = '2026-05-24'
AND hotelstateid = 1
AND isinternational = 0
and province in ('上海市','浙江省')
)






-- 关联预测与真实值
,tab_merged AS (
SELECT *,
    -- 满房指标
    CASE WHEN chronos_pred >= 0.95 THEN 1 ELSE 0 END AS chronos_pred_full,
    CASE WHEN chronos_pred >= 0.95 AND occ_real >= 0.95 THEN 1 ELSE 0 END AS chronos_pred_full_and_real_full,
    CASE WHEN occ_real >= 0.95 THEN 1 ELSE 0 END AS real_full,
    CASE WHEN xgb_pred >= 0.95 THEN 1 ELSE 0 END AS xgb_pred_full,
    CASE WHEN xgb_pred >= 0.95 AND occ_real >= 0.95 THEN 1 ELSE 0 END AS xgb_pred_full_and_real_full,
    -- T字段
    CASE WHEN remain_hr BETWEEN 25 AND 48 THEN 'T+1'
         WHEN remain_hr BETWEEN 49 AND 72 THEN 'T+2'
    END AS T

from
(
SELECT
    p.hotel_id,
    v.province,
    p.bizday,
    p.remain_hr,
    -- Chronos预测值 = occ_cur + pred_pickup
    CAST(p.occ_cur AS DOUBLE) + CAST(p.pred_pickup AS DOUBLE) AS chronos_pred,
    -- XGBoost预测值 = occ_pred_rm0
    CAST(p.occ_final_pred_xgb AS DOUBLE) AS xgb_pred,
    CAST(p.occ_pred_rm0 AS DOUBLE) AS final_pred,
    -- 真实值
    r.occ_cur_htl AS occ_real,
    -- 预测误差
    (CAST(p.occ_cur AS DOUBLE) + CAST(p.pred_pickup AS DOUBLE)) - r.occ_cur_htl AS chronos_err,
    CAST(p.occ_final_pred_xgb AS DOUBLE) - r.occ_cur_htl AS xgb_err,
    CAST(p.occ_pred_rm0 AS DOUBLE) - r.occ_cur_htl AS final_err
    FROM tab_pred p
LEFT JOIN tab_real r
    ON p.hotel_id = r.hotel_id 
    AND p.bizday = r.bizday

INNER join tab_valid v on p.hotel_id=v.hotel_id
) a 
)

-- -- 按bizday和remain_hr分组计算MAE、均值和满房指标（阈值 >= 0.95）
-- SELECT
--     province,
--     bizday,
--     remain_hr,
--     COUNT(1) AS sample_cnt,
--     round(AVG(ABS(xgb_err)),6) AS xgb_mae,
--     round(AVG(ABS(chronos_err)),6) AS chronos_mae,
--     round(AVG(ABS(final_err)),6) AS final_mae,
--     round(AVG(occ_real),6) AS occ_real_avg,
--     round(AVG(xgb_pred),6) AS xgb_pred_avg,
--     round(AVG(chronos_pred),6) AS chronos_pred_avg,
--     round(AVG(final_pred),6) AS final_pred_avg,
--     -- Chronos满房指标（使用预计算字段）
--     SUM(chronos_pred_full) AS chronos_pred_full_cnt,
--     SUM(real_full) AS chronos_real_full_cnt,
--     SUM(chronos_pred_full_and_real_full) AS chronos_tp,
--     round(SUM(chronos_pred_full_and_real_full) * 1.0 /
--           NULLIF(SUM(chronos_pred_full), 0), 4) AS chronos_prec,
--     round(SUM(chronos_pred_full_and_real_full) * 1.0 /
--           NULLIF(SUM(real_full), 0), 4) AS chronos_recall,
--     round(2.0 * SUM(chronos_pred_full_and_real_full) * 1.0 /
--           NULLIF(SUM(chronos_pred_full) + SUM(real_full), 0), 4) AS chronos_f1,
--     -- XGBoost满房指标（使用预计算字段）
--     SUM(xgb_pred_full) AS xgb_pred_full_cnt,
--     SUM(xgb_pred_full_and_real_full) AS xgb_tp,
--     round(SUM(xgb_pred_full_and_real_full) * 1.0 /
--           NULLIF(SUM(xgb_pred_full), 0), 4) AS xgb_prec,
--     round(SUM(xgb_pred_full_and_real_full) * 1.0 /
--           NULLIF(SUM(real_full), 0), 4) AS xgb_recall,
--     round(2.0 * SUM(xgb_pred_full_and_real_full) * 1.0 /
--           NULLIF(SUM(xgb_pred_full) + SUM(real_full), 0), 4) AS xgb_f1
-- FROM tab_merged
-- WHERE occ_real IS NOT NULL
-- GROUP BY province, bizday, remain_hr
-- ORDER BY province, bizday, remain_hr;



-- 按hotel_id去重后的满房统计（一家酒店在一个T内只算一次）
,tab_full_hotel AS (
SELECT
    province,
    bizday,
    T,
    -- MAE和预测均值（直接聚合）
    AVG(ABS(xgb_err)) AS xgb_mae_raw,
    AVG(ABS(chronos_err)) AS chronos_mae_raw,
    AVG(ABS(final_err)) AS final_mae_raw,
    AVG(occ_real) AS occ_real_avg_raw,
    AVG(xgb_pred) AS xgb_pred_avg_raw,
    AVG(chronos_pred) AS chronos_pred_avg_raw,
    AVG(final_pred) AS final_pred_avg_raw,
    COUNT(1) AS sample_cnt,
    -- Chronos：每家酒店取最大预测值和最大真实值（如果任一小时满房则该酒店该T算满房）
    MAX(chronos_pred_full) AS chronos_pred_full,
    MAX(real_full) AS chronos_real_full,
    MAX(chronos_pred_full_and_real_full) AS chronos_pred_full_and_real_full,
    -- XGBoost
    MAX(xgb_pred_full) AS xgb_pred_full,
    MAX(xgb_pred_full_and_real_full) AS xgb_pred_full_and_real_full
FROM tab_merged
WHERE occ_real IS NOT NULL AND T IS NOT NULL
GROUP BY province, bizday, hotel_id, T
)

-- 按province, bizday, T分组计算MAE、均值和满房指标（阈值 >= 0.95）
SELECT
    province,
    bizday,
    T,
    SUM(sample_cnt) AS sample_cnt,
    -- MAE直接求整体均值
    round(AVG(xgb_mae_raw),6) AS xgb_mae,
    round(AVG(chronos_mae_raw),6) AS chronos_mae,
    round(AVG(final_mae_raw),6) AS final_mae,
    round(AVG(occ_real_avg_raw),6) AS occ_real_avg,
    round(AVG(xgb_pred_avg_raw),6) AS xgb_pred_avg,
    round(AVG(chronos_pred_avg_raw),6) AS chronos_pred_avg,
    round(AVG(final_pred_avg_raw),6) AS final_pred_avg,
    -- Chronos满房指标（基于酒店去重）
    SUM(chronos_pred_full) AS chronos_pred_full_cnt,
    SUM(chronos_real_full) AS chronos_real_full_cnt,
    SUM(chronos_pred_full_and_real_full) AS chronos_tp,
    round(SUM(chronos_pred_full_and_real_full) * 1.0 /
          NULLIF(SUM(chronos_pred_full), 0), 4) AS chronos_prec,
    round(SUM(chronos_pred_full_and_real_full) * 1.0 /
          NULLIF(SUM(chronos_real_full), 0), 4) AS chronos_recall,
    round(2.0 * SUM(chronos_pred_full_and_real_full) * 1.0 /
          NULLIF(SUM(chronos_pred_full) + SUM(chronos_real_full), 0), 4) AS chronos_f1,
    -- XGBoost满房指标（基于酒店去重）
    SUM(xgb_pred_full) AS xgb_pred_full_cnt,
    SUM(xgb_pred_full_and_real_full) AS xgb_tp,
    round(SUM(xgb_pred_full_and_real_full) * 1.0 /
          NULLIF(SUM(xgb_pred_full), 0), 4) AS xgb_prec,
    round(SUM(xgb_pred_full_and_real_full) * 1.0 /
          NULLIF(SUM(chronos_real_full), 0), 4) AS xgb_recall,
    round(2.0 * SUM(xgb_pred_full_and_real_full) * 1.0 /
          NULLIF(SUM(xgb_pred_full) + SUM(chronos_real_full), 0), 4) AS xgb_f1
FROM tab_full_hotel
GROUP BY province, bizday, T
ORDER BY province, bizday, T;





-- -- 关联预测与真实值
-- ,tab_merged AS (
-- SELECT
--     p.hotel_id,
--     v.province,
--     p.bizday,
--     p.remain_hr,
--     -- Chronos预测值 = occ_cur + pred_pickup
--     CAST(p.occ_cur AS DOUBLE) + CAST(p.pred_pickup AS DOUBLE) AS chronos_pred,
--     -- XGBoost预测值 = occ_pred_rm0
--     CAST(p.occ_final_pred_xgb AS DOUBLE) AS xgb_pred,

--     CAST(p.occ_pred_rm0 AS DOUBLE) AS final_pred,
--     -- 真实值
--     r.occ_cur_htl AS occ_real,
--     -- 预测误差
--     (CAST(p.occ_cur AS DOUBLE) + CAST(p.pred_pickup AS DOUBLE)) - r.occ_cur_htl AS chronos_err,
--     CAST(p.occ_final_pred_xgb AS DOUBLE) - r.occ_cur_htl AS xgb_err,
--     CAST(p.occ_pred_rm0 AS DOUBLE) - r.occ_cur_htl AS final_err
-- FROM tab_pred p
-- LEFT JOIN tab_real r
--     ON p.hotel_id = r.hotel_id 
--     AND p.bizday = r.bizday

-- INNER join tab_valid v on p.hotel_id=v.hotel_id
-- )

-- -- 按bizday和remain_hr分组计算MAE和均值
-- SELECT
-- province,
--     bizday,
--     remain_hr,
--     COUNT(1) AS sample_cnt,
--     round(AVG(ABS(xgb_err)),6) AS xgb_mae,
--     round(AVG(ABS(chronos_err)),6) AS chronos_mae,
--     round(AVG(occ_real),6) AS occ_real_avg,
--     round(AVG(xgb_pred),6) AS xgb_pred_avg,
--     round(AVG(chronos_pred),6) AS chronos_pred_avg
-- FROM tab_merged
-- WHERE occ_real IS NOT NULL
-- GROUP BY bizday, remain_hr,province
-- ORDER BY province,bizday, remain_hr;


-- -- 按bizday和remain_hr分组计算MAE、均值和满房指标（阈值 >= 0.95）
-- SELECT
--     province,
--     bizday,
--     remain_hr,
--     COUNT(1) AS sample_cnt,
--     round(AVG(ABS(xgb_err)),6) AS xgb_mae,
--     round(AVG(ABS(chronos_err)),6) AS chronos_mae,
--     round(AVG(ABS(final_err)),6) AS final_mae,
--     round(AVG(occ_real),6) AS occ_real_avg,
--     round(AVG(xgb_pred),6) AS xgb_pred_avg,
--     round(AVG(chronos_pred),6) AS chronos_pred_avg,
--     round(AVG(final_pred),6) AS final_pred_avg,
--     -- Chronos满房指标
--     SUM(CASE WHEN chronos_pred >= 0.95 THEN 1 ELSE 0 END) AS chronos_pred_full_cnt,
--     SUM(CASE WHEN occ_real >= 0.95 THEN 1 ELSE 0 END) AS chronos_real_full_cnt,
--     SUM(CASE WHEN chronos_pred >= 0.95 AND occ_real >= 0.95 THEN 1 ELSE 0 END) AS chronos_tp,
--     round(SUM(CASE WHEN chronos_pred >= 0.95 AND occ_real >= 0.95 THEN 1 ELSE 0 END) * 1.0 /
--           NULLIF(SUM(CASE WHEN chronos_pred >= 0.95 THEN 1 ELSE 0 END), 0), 4) AS chronos_prec,
--     round(SUM(CASE WHEN chronos_pred >= 0.95 AND occ_real >= 0.95 THEN 1 ELSE 0 END) * 1.0 /
--           NULLIF(SUM(CASE WHEN occ_real >= 0.95 THEN 1 ELSE 0 END), 0), 4) AS chronos_recall,
--     round(2.0 * SUM(CASE WHEN chronos_pred >= 0.95 AND occ_real >= 0.95 THEN 1 ELSE 0 END) * 1.0 /
--           NULLIF(SUM(CASE WHEN chronos_pred >= 0.95 THEN 1 ELSE 0 END) +
--                  SUM(CASE WHEN occ_real >= 0.95 THEN 1 ELSE 0 END), 0), 4) AS chronos_f1,
--     -- XGBoost满房指标
--     SUM(CASE WHEN xgb_pred >= 0.95 THEN 1 ELSE 0 END) AS xgb_pred_full_cnt,
--     SUM(CASE WHEN occ_real >= 0.95 THEN 1 ELSE 0 END) AS xgb_real_full_cnt,
--     SUM(CASE WHEN xgb_pred >= 0.95 AND occ_real >= 0.95 THEN 1 ELSE 0 END) AS xgb_tp,
--     round(SUM(CASE WHEN xgb_pred >= 0.95 AND occ_real >= 0.95 THEN 1 ELSE 0 END) * 1.0 /
--           NULLIF(SUM(CASE WHEN xgb_pred >= 0.95 THEN 1 ELSE 0 END), 0), 4) AS xgb_prec,
--     round(SUM(CASE WHEN xgb_pred >= 0.95 AND occ_real >= 0.95 THEN 1 ELSE 0 END) * 1.0 /
--           NULLIF(SUM(CASE WHEN occ_real >= 0.95 THEN 1 ELSE 0 END), 0), 4) AS xgb_recall,
--     round(2.0 * SUM(CASE WHEN xgb_pred >= 0.95 AND occ_real >= 0.95 THEN 1 ELSE 0 END) * 1.0 /
--           NULLIF(SUM(CASE WHEN xgb_pred >= 0.95 THEN 1 ELSE 0 END) +
--                  SUM(CASE WHEN occ_real >= 0.95 THEN 1 ELSE 0 END), 0), 4) AS xgb_f1
-- FROM tab_merged
-- WHERE occ_real IS NOT NULL
-- GROUP BY province, bizday, remain_hr
-- ORDER BY province, bizday, remain_hr;




-- SELECT 
-- bizday
-- ,remain_hr
-- ,count(1)
-- ,sum(case WHEN occ_pred_rm7>=0.99 then 1 else 0 end) as rm7_99_cnt
-- ,sum(case WHEN occ_pred_rm7>=0.98 then 1 else 0 end) as rm7_98_cnt
-- ,sum(case WHEN occ_pred_rm7>=0.97 then 1 else 0 end) as rm7_97_cnt
-- ,sum(case WHEN occ_pred_rm7>=0.96 then 1 else 0 end) as rm7_96_cnt
-- ,sum(case WHEN occ_pred_rm7>=0.95 then 1 else 0 end) as rm7_95_cnt
-- ,sum(case WHEN occ_pred_rm7>=0.94 then 1 else 0 end) as rm7_94_cnt
-- ,sum(case WHEN occ_pred_rm7>=0.93 then 1 else 0 end) as rm7_93_cnt
-- ,sum(case WHEN occ_pred_rm7>=0.92 then 1 else 0 end) as rm7_92_cnt
-- ,sum(case WHEN occ_pred_rm7>=0.91 then 1 else 0 end) as rm7_91_cnt
-- ,sum(case WHEN occ_pred_rm7>=0.90 then 1 else 0 end) as rm7_90_cnt
-- ,avg(occ_pred_rm7) as occ_pred_rm7
-- ,avg(occ_pred_rm0) as occ_pred_rm0
-- from
-- (

-- SELECT
--     request_id,
--     request_time,
--     split(itemid,'@')[0] as hotel_id,
--     split(itemid,'@')[1] as bizday,
--     cast(split(itemid,'@')[2] as int) as remain_hr,
--     GET_JSON_OBJECT(after, '$.resultValues[0]') as room_count,
--     GET_JSON_OBJECT(after, '$.resultValues[1]') as otb_cur_htl_real,
--     GET_JSON_OBJECT(after, '$.resultValues[2]') as occ_cur,
--     GET_JSON_OBJECT(after, '$.resultValues[3]') as occ_cur_htl_real,
--     GET_JSON_OBJECT(after, '$.resultValues[4]') as occ_final_pred,
--     GET_JSON_OBJECT(after, '$.resultValues[5]') as occ_lower,
--     GET_JSON_OBJECT(after, '$.resultValues[6]') as occ_upper,
--     GET_JSON_OBJECT(after, '$.resultValues[7]') as pred_pickup,
--     GET_JSON_OBJECT(after, '$.resultValues[8]') as pred_pickup10,
--     GET_JSON_OBJECT(after, '$.resultValues[9]') as pred_pickup90,
--     GET_JSON_OBJECT(after, '$.resultValues[10]') as occ_final_pred_xgb,
--     GET_JSON_OBJECT(after, '$.resultValues[11]') as occ_lower_xgb,
--     GET_JSON_OBJECT(after, '$.resultValues[12]') as occ_upper_xgb,
--     GET_JSON_OBJECT(after, '$.resultValues[13]') as pred_pickup_xgb,
--     GET_JSON_OBJECT(after, '$.resultValues[79]') as occ_pred_rm7,
--     GET_JSON_OBJECT(after, '$.resultValues[86]') as occ_pred_rm0
-- FROM algo_workspace_stand.easlog_pricing_callback_log 
-- WHERE ds BETWEEN '20260518' and '20260518' 
-- AND `model` = 'occ_pred_tft_v2' 
-- -- and request_id like '%test%'
-- and request_id RLIKE '^[0-9]+$'
-- AND module = 'predict' 
-- and split(itemid,'@')[0]='9011601'
-- and split(itemid,'@')[1]='2026-05-19'




-- ) a
-- where occ_pred_rm0>=0.99 
-- GROUP BY bizday,remain_hr
-- ;