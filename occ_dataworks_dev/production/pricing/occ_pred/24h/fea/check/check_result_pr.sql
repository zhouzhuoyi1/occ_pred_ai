with tab_yun as (
SELECT 
request_id,
SPLIT(itemid,'@')[0] as hotel_id
,SPLIT(itemid,'@')[1] as bizday
,SPLIT(itemid,'@')[2] as fea_hour
,request_time,model,module,ds,hh,mm
,24-cast(hh as int) as remain_hr

,REGEXP_REPLACE(featureValues_str[-1+array_position(featureNames_str,'"occ_cur_htl"')],'[\"]','')      as occ_cur_htl
,REGEXP_REPLACE(featureValues_str[-1+array_position(featureNames_str,'"occ_cur_htl_real"')],'[\"]','') as occ_cur_htl_real
,REGEXP_REPLACE(featureValues_str[-1+array_position(featureNames_str,'"occ_cur_htl_p1h"')],'[\"]','')  as occ_cur_htl_p1h
,REGEXP_REPLACE(featureValues_str[-1+array_position(featureNames_str,'"occ_cur_htl_p4h"')],'[\"]','')  as occ_cur_htl_p4h

,REGEXP_REPLACE(values_array[-1+array_position(names_array,concat('"pred_',cast(24-cast(hh as int) as STRING),'_temp','"'))],'[\"]','') as pred_temp_final
,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"pred_1_temp"')],'[\"]','') as pred_1_temp
,REGEXP_REPLACE(values_array[-1+array_position(names_array,concat('"pred_',cast(24-cast(hh as int) as STRING),'"'))],'[\"]','') as pred_final
,REGEXP_REPLACE(values_array[-1+array_position(names_array,concat('"rule_pred_',cast(24-cast(hh as int) as STRING),'"'))],'[\"]','') as rule_pred_final
from (
SELECT
request_id,
    itemid,
    -- 拆分特征名称和值
    SPLIT(REGEXP_REPLACE(resultNames_str, '[\\[\\]]', ''), ',') AS names_array,
    SPLIT(REGEXP_REPLACE(resultValues_str, '[\\[\\]]', ''), ',') AS values_array,

    SPLIT(REGEXP_REPLACE(featureNames_str, '[\\[\\]]', ''), ',') AS featureNames_str,
    SPLIT(REGEXP_REPLACE(featureValues_str, '[\\[\\]]', ''), ',') AS featureValues_str,
    request_time,model,module,ds,hh,mm
  FROM (
    SELECT
    request_id,
      itemid,
      GET_JSON_OBJECT(`after`, '$.resultNames') AS resultNames_str,
      GET_JSON_OBJECT(`after`, '$.resultValues') AS resultValues_str,
      GET_JSON_OBJECT(`before`, '$.featureNames') AS featureNames_str,
      GET_JSON_OBJECT(`before`, '$.featureValues') AS featureValues_str,
      FROM_UNIXTIME(request_time) as request_time,model,module,ds,hh,mm
    FROM algo_workspace_stand.easlog_pricing_callback_log
    WHERE ds BETWEEN  '${ds}' and '${ds_today}'
    -- where ds='20260518' and hh='12'
      AND model='occ_pred_tft_v1'
      AND module='predict'
      and request_id not like '%prepub%'
  ) t1
)t2
)

,tab_real AS 
(
select 
 hotel_id
,bizday
,remain_hr
,occ_cur_htl
from algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d 
WHERE pt BETWEEN '${bizday}' and '${bizday_today}'
and remain_hr=0
)

,tab_final as (
SELECT 
 a.bizday
,a.fea_hour
,a.ds
,a.hh
-- ,a.mm
-- ,a.request_time
,count(1) as cnt

,avg(a.occ_cur_htl) as occ_cur_htl
,avg(a.occ_cur_htl_real) as occ_cur_htl_real
,avg(a.occ_cur_htl_real-a.occ_cur_htl) as cur_pickup
,avg(a.occ_cur_htl_real-a.occ_cur_htl_p1h) as pick_up_1h
,avg(a.occ_cur_htl_real-a.occ_cur_htl_p4h) as pick_up_4h

,avg(abs(a.pred_temp_final - d.occ_cur_htl)) as yun_pred_temp_mae
,avg(abs(a.pred_final - d.occ_cur_htl)) as yun_pred_mae
,avg(abs(a.rule_pred_final - d.occ_cur_htl)) as yun_rule_pred_mae



,avg(d.occ_cur_htl) as real_final_avg
,avg(a.pred_temp_final) as yun_pred_temp_final_avg
,avg(a.pred_final) as yun_pred_final_avg
,avg(a.rule_pred_final) as yun_rule_final_avg

-- 满房预测统计
,avg(case when a.pred_final >= 0.95 then a.occ_cur_htl end) as pred_full_cur_occ
,avg(case when a.pred_final >= 0.95 then a.occ_cur_htl_real end) as pred_full_cur_occ_real
,avg(case when a.pred_final >= 0.95 then a.occ_cur_htl_real-a.occ_cur_htl end) as pred_full_cur_pickup
,avg(case when a.pred_final >= 0.95 then a.occ_cur_htl_real-a.occ_cur_htl_p1h end) as pred_full_pick_up_1h
,avg(case when a.pred_final >= 0.95 then a.occ_cur_htl_real-a.occ_cur_htl_p4h end) as pred_full_pick_up_4h
,sum(case when a.pred_final >= 0.95 then 1 else 0 end) as pred_full_cnt
,sum(case when d.occ_cur_htl >= 0.95 then 1 else 0 end) as real_full_cnt
,sum(case when a.pred_final >= 0.95 and d.occ_cur_htl >= 0.95 then 1 else 0 end) as both_full_cnt
,avg(case when a.pred_final >= 0.95 and d.occ_cur_htl >= 0.95 then 1.0
         when a.pred_final >= 0.95 and d.occ_cur_htl < 0.95 then 0.0 end) as precision_rate
,avg(case when d.occ_cur_htl >= 0.95 and a.pred_final >= 0.95 then 1.0
         when d.occ_cur_htl >= 0.95 and a.pred_final < 0.95 then 0.0 end) as recall_rate

from tab_yun a 

left JOIN tab_real d
on a.hotel_id=d.hotel_id
and a.bizday=d.bizday

group by  a.bizday
,a.fea_hour
,a.ds
,a.hh
-- ,a.mm
-- ,a.request_time
order by a.bizday
)


select
bizday
,hh
,avg(cnt) as cnt

,round(avg(occ_cur_htl),4) as occ_cur_htl
,round(avg(occ_cur_htl_real),4) as occ_cur_htl_real
,round(avg(cur_pickup),4) as cur_pickup
,round(avg(pick_up_1h),4) as pick_up_1h
,round(avg(pick_up_4h),4) as pick_up_4h

,round(avg(yun_pred_mae),4) as yun_pred_mae
,round(avg(yun_rule_pred_mae),4) as yun_rule_pred_mae
,round(avg(real_final_avg),4) as real_final_avg
,round(avg(yun_pred_final_avg),4) as yun_pred_final_avg
,round(avg(yun_rule_final_avg),4) as yun_rule_final_avg

,round(avg(pred_full_cur_occ),4) as pred_full_cur_occ
,round(avg(pred_full_cur_occ_real),4) as pred_full_cur_occ_real
,round(avg(pred_full_cur_pickup),4) as pred_full_cur_pickup
,round(avg(pred_full_pick_up_1h),4) as pred_full_pick_up_1h
,round(avg(pred_full_pick_up_4h),4) as pred_full_pick_up_4h

,round(avg(pred_full_cnt),4) as pred_full_cnt
,round(avg(real_full_cnt),4) as real_full_cnt
,round(avg(both_full_cnt),4) as both_full_cnt
,round(avg(precision_rate),4) as precision_rate
,round(avg(recall_rate),4) as recall_rate

from tab_final 
where 1=1
and cnt>10
group by bizday,hh
order by bizday,hh;






-- SELECT 
-- request_id,
-- SPLIT(itemid,'@')[0] as hotel_id
-- ,SPLIT(itemid,'@')[1] as bizday
-- ,SPLIT(itemid,'@')[2] as fea_hour
-- ,request_time,model,module,ds,hh,mm
-- ,24-cast(hh as int) as remain_hr
-- ,REGEXP_REPLACE(values_array[-1+array_position(names_array,concat('"pred_',cast(24-cast(hh as int) as STRING),'_temp','"'))],'[\"]','') as pred_temp_final
-- ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"pred_1_temp"')],'[\"]','') as pred_1_temp
-- ,REGEXP_REPLACE(values_array[-1+array_position(names_array,concat('"pred_',cast(24-cast(hh as int) as STRING),'"'))],'[\"]','') as pred_final
-- ,REGEXP_REPLACE(values_array[-1+array_position(names_array,concat('"rule_pred_',cast(24-cast(hh as int) as STRING),'"'))],'[\"]','') as rule_pred_final
-- from (
-- SELECT
-- request_id,
--     itemid,
--     -- 拆分特征名称和值
--     SPLIT(REGEXP_REPLACE(resultNames_str, '[\\[\\]]', ''), ',') AS names_array,
--     SPLIT(REGEXP_REPLACE(resultValues_str, '[\\[\\]]', ''), ',') AS values_array,
--     request_time,model,module,ds,hh,mm
--   FROM (
--     SELECT
--     request_id,
--       itemid,
--       GET_JSON_OBJECT(`after`, '$.resultNames') AS resultNames_str,
--       GET_JSON_OBJECT(`after`, '$.resultValues') AS resultValues_str,
--       FROM_UNIXTIME(request_time) as request_time,model,module,ds,hh,mm
--     FROM algo_workspace_stand.easlog_pricing_callback_log
--     WHERE ds='20260518'
--       AND model='occ_pred_tft_v1'
--       AND module='predict'
--       and request_id not like '%prepub%'
--       and SPLIT(itemid,'@')[0] in (
--         '9025394',
--         '9028246',
--         '2000632',
--         '9033248',
--         '9029230',
--         '9015024',
--         '9014970',
--         '9027251')
--   ) t1
-- )t2;