with tab_pred AS (
SELECT
    request_id,hh,mm,
    case when (request_id like 'prod_20260603_%') and request_id not like '%prod_20260603_test%' then 'prob'
    when request_id like 'prod_20260603_test%' then 'kongpao'
    -- when request_id like 'ff_v0527%' then 'dev'
    else 'other' 
    end as env,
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
WHERE ds BETWEEN '20260611' and '20260617' 
-- WHERE ds BETWEEN '20260529' and '20260529' 
AND `model` = 'occ_pred_tft_v2_1' 

  AND request_id like '%prod_20260603_%'
--   AND request_id not like '%prod_20260603_test%'

-- and (request_id like '%test%')
-- and request_id like 'ff_v0527%'

-- AND `model` = 'occ_pred_tft_v2' 
-- and request_id RLIKE '^(prod_[0-9]{8}_)?[0-9]+$'
and mm='00'

AND module = 'predict' 
-- and hh='01'

-- and MINUTE(FROM_UNIXTIME(request_time)) <= 5
)


-- -- 立即查看当下的diff
-- SELECT
-- bizday,remain_hr,hh,mm,env
-- ,count(1) as cnt
-- ,avg(occ_cur) as occ_cur
-- ,avg(occ_cur_htl_real) as occ_cur_htl_real
-- ,avg(occ_final_pred) as occ_final_pred
-- ,avg(occ_final_pred_xgb) as occ_final_pred_xgb
-- ,avg(occ_pred_rm0) as occ_pred_rm0
-- ,avg(abs(occ_final_pred-occ_final_pred_xgb)) as diff
-- from tab_pred
-- GROUP BY
--  bizday,remain_hr,hh,mm,env
-- ;


,tab_real AS 
(
select 
 hotel_id
,bizday
,occ_cur_htl
from algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d 
WHERE pt BETWEEN '2026-05-29' and '2026-06-30'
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
WHERE pt = '2026-05-31'
AND hotelstateid = 1
AND isinternational = 0
and province in ('上海市','浙江省')
)

-- 关联预测与真实值
,tab_merged AS (
SELECT
    p.hotel_id,
    v.province,
    p.bizday,
    p.remain_hr,
    p.env,
    CAST(p.occ_cur AS DOUBLE) + CAST(p.pred_pickup AS DOUBLE) AS chronos_pred,
    CAST(p.occ_final_pred_xgb AS DOUBLE) AS xgb_pred,
    CAST(p.occ_pred_rm0 AS DOUBLE) AS rm0_pred,

    (CAST(p.occ_cur AS DOUBLE) + CAST(p.pred_pickup AS DOUBLE)+CAST(p.occ_final_pred_xgb AS DOUBLE))/2 as  ensemble_pred,
    -- 真实值
    r.occ_cur_htl AS occ_real,
    -- 预测误差
    (CAST(p.occ_cur AS DOUBLE) + CAST(p.pred_pickup AS DOUBLE)) - r.occ_cur_htl AS chronos_err,
    CAST(p.occ_final_pred_xgb AS DOUBLE) - r.occ_cur_htl AS xgb_err,
    CAST(p.occ_pred_rm0 AS DOUBLE) - r.occ_cur_htl AS rm0_err,
    (CAST(p.occ_cur AS DOUBLE) + CAST(p.pred_pickup AS DOUBLE)+CAST(p.occ_final_pred_xgb AS DOUBLE))/2  - r.occ_cur_htl as  ensemble_err
FROM tab_pred p
LEFT JOIN tab_real r
    ON p.hotel_id = r.hotel_id 
    AND p.bizday = r.bizday

INNER join tab_valid v on p.hotel_id=v.hotel_id
)

-- 按bizday和remain_hr分组计算MAE和均值
SELECT
env,
province,
    bizday,
    remain_hr,
    COUNT(1) AS sample_cnt,
    round(AVG(ABS(rm0_err)),6) AS xgb_mae,
    round(AVG(ABS(xgb_err)),6) AS xgb_mae,
    round(AVG(ABS(chronos_err)),6) AS chronos_mae,
    round(AVG(ABS(ensemble_err)),6) AS ensemble_mae,
    
    round(AVG(occ_real),6) AS occ_real_avg,
    round(AVG(rm0_pred),6) AS occ_pred_avg,
    round(AVG(xgb_pred),6) AS xgb_pred_avg,
    round(AVG(chronos_pred),6) AS chronos_pred_avg,
    round(AVG(ensemble_pred),6) AS ensemble_pred_avg
FROM tab_merged
WHERE occ_real IS NOT NULL
GROUP BY bizday, remain_hr,province,env
ORDER BY env,province,bizday, remain_hr;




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