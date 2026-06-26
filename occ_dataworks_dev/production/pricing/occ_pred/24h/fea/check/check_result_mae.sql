with tab_occ_check as (
  SELECT
  request_id,
     SPLIT(itemid,'@')[0] as hotel_id,
     SPLIT(itemid,'@')[1] as bizday,
     cast(SPLIT(itemid,'@')[2] as int) as remain_hr,
     itemid,request_time,`model`,module,ds,hh,mm

    
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl"')],'[\"]','') as occ_cur_htl
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_real"')],'[\"]','') as occ_cur_htl_real
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"request_time"')],'[\"]','') as fea_request_time
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"real_time"')],'[\"]','') as fea_real_time
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_seq"')],'[\"]','') as occ_cur_htl_seq

    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"rt_mktprice_cur_htl_basicroom_seq"')],'[\"]','') as rt_mktprice_cur_htl_basicroom_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"rt_mktprice_cur_htl_basicroom_circle_seq"')],'[\"]','') as rt_mktprice_cur_htl_basicroom_circle_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"rt_mktprice_l0d_htl_basicroom_final_seq"')],'[\"]','') as rt_mktprice_l0d_htl_basicroom_final_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"rt_mktprice_l0d_htl_basicroom_circle_final_seq"')],'[\"]','') as rt_mktprice_l0d_htl_basicroom_circle_final_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_multirm_ord_seq"')],'[\"]','') as occ_cur_htl_multirm_ord_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"exp_uv_l3dtr_htl_hr_sum_seq"')],'[\"]','') as exp_uv_l3dtr_htl_hr_sum_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"clk_uv_l3dtr_htl_hr_sum_seq"')],'[\"]','') as clk_uv_l3dtr_htl_hr_sum_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"exp_uv_ord_prob_l3dtr_htl_hr_sum_seq"')],'[\"]','') as exp_uv_ord_prob_l3dtr_htl_hr_sum_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"clk_uv_ord_prob_l3dtr_htl_hr_sum_seq"')],'[\"]','') as clk_uv_ord_prob_l3dtr_htl_hr_sum_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_4w_htl_dow_ldh_multirm_ord_avg_seq"')],'[\"]','') as occ_4w_htl_dow_ldh_multirm_ord_avg_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_remain_4w_htl_dow_ldh_multirm_ord_avg_seq"')],'[\"]','') as occ_remain_4w_htl_dow_ldh_multirm_ord_avg_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_1y_htl_lstyr_seq"')],'[\"]','') as occ_1y_htl_lstyr_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_remain_cur_htl_multirm_ord_seq"')],'[\"]','') as occ_remain_cur_htl_multirm_ord_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"exp_uv_rtd_htl_hr_sum_seq"')],'[\"]','') as exp_uv_rtd_htl_hr_sum_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"clk_uv_rtd_htl_hr_sum_seq"')],'[\"]','') as clk_uv_rtd_htl_hr_sum_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"exp_uv_ord_prob_rtd_htl_hr_sum_seq"')],'[\"]','') as exp_uv_ord_prob_rtd_htl_hr_sum_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"clk_uv_ord_prob_rtd_htl_hr_sum_seq"')],'[\"]','') as clk_uv_ord_prob_rtd_htl_hr_sum_seq

    
    
FROM
(
  SELECT
  request_id,
    itemid,
    regexp_extract_all(
      REGEXP_REPLACE(resultNames_str, '^\\[|\\]$', ''),
      '(\\[\\d+(?:,\\d+)*\\]|"[^"]*"|\\d+\\.?\\d*|null)',  -- 增加 null 匹配
      0) AS names_array,
    regexp_extract_all(
      REGEXP_REPLACE(resultValues_str, '^\\[|\\]$', ''),
      '(\\[\\d+(?:,\\d+)*\\]|"[^"]*"|\\d+\\.?\\d*|null)',  -- 增加 null 匹配
      0) AS values_array,
    request_time,model,module,ds,hh,mm
  FROM (
    SELECT
    request_id,
      itemid,
      GET_JSON_OBJECT(`after`, '$.resultNames') AS resultNames_str,
      GET_JSON_OBJECT(`after`, '$.resultValues') AS resultValues_str,
      FROM_UNIXTIME(request_time) as request_time,model,module,ds,hh,mm
    FROM algo_workspace_stand.easlog_pricing_callback_log
    WHERE ds >= '${ds}' 
      -- AND hh='${hh}'
      -- and mm='00'
      AND model='occ_pred_tft_v1'
      AND module='fg' 
      and request_id not like '%prepub%'
  ) t1
) t2

)



,tab_yun as (
SELECT 
request_id,
SPLIT(itemid,'@')[0] as hotel_id
,SPLIT(itemid,'@')[1] as bizday
,SPLIT(itemid,'@')[2] as fea_hour
,request_time,model,module,ds,hh,mm
,24-cast(hh as int) as remain_hr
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
    request_time,model,module,ds,hh,mm
  FROM (
    SELECT
    request_id,
      itemid,
      GET_JSON_OBJECT(`after`, '$.resultNames') AS resultNames_str,
      GET_JSON_OBJECT(`after`, '$.resultValues') AS resultValues_str,
      FROM_UNIXTIME(request_time) as request_time,model,module,ds,hh,mm
    FROM algo_workspace_stand.easlog_pricing_callback_log
    WHERE ds >= '${ds}'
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
WHERE pt>='${bizday}'
and remain_hr=0
)

-- -- INSERT  OVERWRITE TABLE  dws_check_occ_result_diff_allhour_d PARTITION(pt='${bizday}')
,tab_final as (
SELECT 
 a.bizday
,a.fea_hour
,a.ds
,a.hh
,a.mm
,a.request_time
,count(1) as cnt

,avg(abs(a.pred_temp_final - d.occ_cur_htl)) as yun_pred_temp_mae
,avg(abs(a.pred_final - d.occ_cur_htl)) as yun_pred_mae
,avg(abs(a.rule_pred_final - d.occ_cur_htl)) as yun_rule_pred_mae

,avg(d.occ_cur_htl) as real_final_avg
,avg(a.pred_temp_final) as yun_pred_temp_final_avg
,avg(a.pred_final) as yun_pred_final_avg


,avg(a.rule_pred_final) as yun_rule_final_avg

from tab_yun a 

left JOIN tab_real d
on a.hotel_id=d.hotel_id
and a.bizday=d.bizday

inner join tab_occ_check e
on  a.hotel_id=e.hotel_id
and a.remain_hr=e.remain_hr
and a.request_id=e.request_id
and a.bizday=e.bizday

-- where a.pred_final is not null
-- and NOT (a.pred_final <> 1 AND a.rule_pred_final <> 1 AND a.pred_final = a.rule_pred_final)
-- and a.pred_temp_final<>a.pred_1_temp
-- and e.occ_cur_htl_seq is not NULL 
-- and e.occ_cur_htl_seq not like '%-1999999%'
-- and e.rt_mktprice_cur_htl_basicroom_seq not like '%300;300;300%'
-- and e.rt_mktprice_cur_htl_basicroom_circle_seq not like '%300;300;300%'
-- and e.rt_mktprice_l0d_htl_basicroom_final_seq not like '%300;300;300%'
-- and e.rt_mktprice_l0d_htl_basicroom_circle_final_seq not like '%300;300;300%'
-- and e.occ_cur_htl_multirm_ord_seq not like '%0;0;0%'
-- and e.exp_uv_l3dtr_htl_hr_sum_seq not like '%0;0;0%'
-- and e.clk_uv_l3dtr_htl_hr_sum_seq not like '%0;0;0%'
-- and e.exp_uv_ord_prob_l3dtr_htl_hr_sum_seq not like '%0;0;0%'
-- and e.clk_uv_ord_prob_l3dtr_htl_hr_sum_seq not like '%0;0;0%'
-- and e.occ_4w_htl_dow_ldh_multirm_ord_avg_seq not like '%0;0;0%'
-- and e.occ_remain_4w_htl_dow_ldh_multirm_ord_avg_seq not like '%0;0;0%'
-- and e.occ_1y_htl_lstyr_seq like '%0;0;0%'
-- and e.occ_remain_cur_htl_multirm_ord_seq not like '%0;0;0%'
-- and e.exp_uv_rtd_htl_hr_sum_seq not like '%0;0;0%'
-- and e.clk_uv_rtd_htl_hr_sum_seq not like '%0;0;0%'
-- and e.exp_uv_ord_prob_rtd_htl_hr_sum_seq not like '%0;0;0%'
-- and e.clk_uv_ord_prob_rtd_htl_hr_sum_seq not like '%0;0;0%'


group by  a.bizday
,a.fea_hour
,a.ds
,a.hh
,a.mm
,a.request_time
order by a.bizday,request_time
)


select
bizday
,hh
,sum(cnt) as cnt
,round(avg(yun_pred_mae),4) as yun_pred_mae
,round(avg(yun_rule_pred_mae),4) as yun_rule_pred_mae
,round(avg(real_final_avg),4) as real_final_avg
,round(avg(yun_pred_final_avg),4) as yun_pred_final_avg
,round(avg(yun_rule_final_avg),4) as yun_rule_final_avg
from tab_final 
where 1=1
-- and cnt>100
group by bizday,hh
order by bizday,hh;