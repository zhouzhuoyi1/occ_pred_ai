-- 创建结果表
-- CREATE TABLE IF NOT EXISTS dws_check_occ_result_diff_allhour_d
-- (
--   bizday              STRING COMMENT '业务日期',
--   fea_hour            STRING COMMENT '特征小时',
--   ds                  STRING COMMENT '数据日期',
--   hh                  STRING COMMENT '小时',
--   mm                  STRING COMMENT '分钟',
--   request_time        STRING COMMENT '请求时间',
--   cnt                 BIGINT COMMENT '记录数',
--   yun_pred_temp_mae   DOUBLE COMMENT '云端预测临时模型MAE',
--   yun_pred_mae        DOUBLE COMMENT '云端预测模型MAE',
--   idc_pred_mae        DOUBLE COMMENT 'IDC预测模型MAE',
--   yun_rule_pred_mae   DOUBLE COMMENT '云端规则预测MAE',
--   idc_rule_pred_mae   DOUBLE COMMENT 'IDC规则预测MAE',
--   pred_temp_final_diff DOUBLE COMMENT '预测临时模型差异',
--   pred_final_diff     DOUBLE COMMENT '预测模型差异',
--   yun_pred_temp_final_avg DOUBLE COMMENT '云端预测临时模型平均值',
--   yun_pred_final_avg  DOUBLE COMMENT '云端预测模型平均值',
--   idc_pred_final_avg  DOUBLE COMMENT 'IDC预测模型平均值',
--   rule_pred_final_diff DOUBLE COMMENT '规则预测差异',
--   yun_rule_final_avg  DOUBLE COMMENT '云端规则预测平均值',
--   idc_rule_final_avg  DOUBLE COMMENT 'IDC规则预测平均值'
-- )
-- PARTITIONED BY (pt STRING COMMENT '分区字段，格式为yyyyMMdd')
-- ;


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

      -- and request_id like '%prepub%'
      -- limit 10
      
      -- and request_id='53b39a01-da09-46f2-b5d3-3af0caa247bb'
      -- and SPLIT(itemid,'@')[0]='2005405'
      -- AND hh='17'
      -- and mm='00'
      -- limit 100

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
      -- and mm='00'
      AND model='occ_pred_tft_v1'
      AND module='predict'
      and request_id not like '%prepub%'
      -- and SPLIT(itemid,'@')[0]='8916098'
      -- and hh='15'
      -- LIMIT 10
  ) t1
)t2
)




,tab_rule as 
(
SELECT 
CASE 
  WHEN remain_hour = 1 THEN pred_1
  WHEN remain_hour = 2 THEN pred_2
  WHEN remain_hour = 3 THEN pred_3
  WHEN remain_hour = 4 THEN pred_4
  WHEN remain_hour = 5 THEN pred_5
  WHEN remain_hour = 6 THEN pred_6
  WHEN remain_hour = 7 THEN pred_7
  WHEN remain_hour = 8 THEN pred_8
  WHEN remain_hour = 9 THEN pred_9
  WHEN remain_hour = 10 THEN pred_10
  WHEN remain_hour = 11 THEN pred_11
  WHEN remain_hour = 12 THEN pred_12
  WHEN remain_hour = 13 THEN pred_13
  WHEN remain_hour = 14 THEN pred_14
  WHEN remain_hour = 15 THEN pred_15
  WHEN remain_hour = 16 THEN pred_16
  WHEN remain_hour = 17 THEN pred_17
  WHEN remain_hour = 18 THEN pred_18
  WHEN remain_hour = 19 THEN pred_19
  WHEN remain_hour = 20 THEN pred_20
  WHEN remain_hour = 21 THEN pred_21
  WHEN remain_hour = 22 THEN pred_22
  WHEN remain_hour = 23 THEN pred_23
  WHEN remain_hour = 24 THEN pred_24
  ELSE NULL -- 可选的兜底，当 remain_hour 不在 1-24 范围时返回 NULL
END as pred_final,remain_hour as remain_hr,
* from algo_workspace_stand.price_model_predict_72h_total
where vsesion='otb_diff_combo_24h_sh_mc'
and observe_date>='${bizday}'
and bizday>='${bizday}'

)

,tab_pred as 
(
SELECT  
CASE 
  WHEN remain_hour = 1 THEN pred_1
  WHEN remain_hour = 2 THEN pred_2
  WHEN remain_hour = 3 THEN pred_3
  WHEN remain_hour = 4 THEN pred_4
  WHEN remain_hour = 5 THEN pred_5
  WHEN remain_hour = 6 THEN pred_6
  WHEN remain_hour = 7 THEN pred_7
  WHEN remain_hour = 8 THEN pred_8
  WHEN remain_hour = 9 THEN pred_9
  WHEN remain_hour = 10 THEN pred_10
  WHEN remain_hour = 11 THEN pred_11
  WHEN remain_hour = 12 THEN pred_12
  WHEN remain_hour = 13 THEN pred_13
  WHEN remain_hour = 14 THEN pred_14
  WHEN remain_hour = 15 THEN pred_15
  WHEN remain_hour = 16 THEN pred_16
  WHEN remain_hour = 17 THEN pred_17
  WHEN remain_hour = 18 THEN pred_18
  WHEN remain_hour = 19 THEN pred_19
  WHEN remain_hour = 20 THEN pred_20
  WHEN remain_hour = 21 THEN pred_21
  WHEN remain_hour = 22 THEN pred_22
  WHEN remain_hour = 23 THEN pred_23
  WHEN remain_hour = 24 THEN pred_24
  ELSE NULL -- 可选的兜底，当 remain_hour 不在 1-24 范围时返回 NULL
END as pred_final,remain_hour as remain_hr,
* from algo_workspace_stand.price_model_predict_72h_biz
where version='final_shanghai_v2_fix'
and bizday>='${bizday}'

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
,avg(abs(c.pred_final - d.occ_cur_htl)) as idc_pred_mae

,avg(abs(a.rule_pred_final - d.occ_cur_htl)) as yun_rule_pred_mae
,avg(abs(b.pred_final - d.occ_cur_htl)) as idc_rule_pred_mae

,avg(abs(a.pred_temp_final - c.pred_final)) as pred_temp_final_diff
,avg(abs(a.pred_final - c.pred_final)) as pred_final_diff

,avg(d.occ_cur_htl) as real_final_avg
,avg(a.pred_temp_final) as yun_pred_temp_final_avg
,avg(a.pred_final) as yun_pred_final_avg
,avg(c.pred_final) as idc_pred_final_avg

,avg(abs(a.rule_pred_final - b.pred_final)) as rule_pred_final_diff
,avg(a.rule_pred_final) as yun_rule_final_avg
,avg(b.pred_final) as idc_rule_final_avg

from tab_yun a 
inner JOIN tab_rule b 
on a.hotel_id=b.hotelno
and a.remain_hr=b.remain_hr
AND a.bizday=b.bizday

inner JOIN tab_pred c
on a.hotel_id=c.hotelno
and a.remain_hr=c.remain_hr
and a.bizday=c.bizday

left JOIN tab_real d
on a.hotel_id=d.hotel_id
and a.bizday=d.bizday

inner join tab_occ_check e
on a.hotel_id=e.hotel_id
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
,avg(cnt) as cnt
,round(avg(yun_pred_mae),4) as yun_pred_mae
,round(avg(idc_pred_mae),4) as idc_pred_mae
,round(avg(pred_final_diff),4) as pred_final_diff
,round(avg(yun_rule_pred_mae),4) as yun_rule_pred_mae
,round(avg(idc_rule_pred_mae),4) as idc_rule_pred_mae
,round(avg(rule_pred_final_diff),4) as rule_pred_final_diff
,round(avg(real_final_avg),4) as real_final_avg
,round(avg(yun_pred_final_avg),4) as yun_pred_final_avg
,round(avg(idc_pred_final_avg),4) as idc_pred_final_avg
,round(avg(yun_rule_final_avg),4) as yun_rule_final_avg
,round(avg(idc_rule_final_avg),4) as idc_rule_final_avg
from tab_final 
where 1=1
-- and cnt>100
group by bizday
order by bizday


-- ,tab_hotel as (
-- SELECT 
-- e.*
-- from tab_yun a 
-- inner JOIN tab_rule b 
-- on a.hotel_id=b.hotelno
-- and a.remain_hr=b.remain_hr
-- AND a.bizday=b.bizday

-- inner JOIN tab_pred c
-- on a.hotel_id=c.hotelno
-- and a.remain_hr=c.remain_hr
-- and a.bizday=c.bizday

-- left JOIN tab_real d
-- on a.hotel_id=d.hotel_id
-- and a.bizday=d.bizday

-- inner join tab_occ_check e
-- on a.hotel_id=e.hotel_id
-- and a.remain_hr=e.remain_hr
-- and a.request_id=e.request_id
-- and a.bizday=e.bizday

-- where a.pred_final is not null
-- and (a.pred_final <> 1 AND a.rule_pred_final <> 1 AND a.pred_final = a.rule_pred_final)
-- -- and a.pred_temp_final<>a.pred_1_temp
-- -- and e.occ_cur_htl_seq is not NULL 
-- -- and e.occ_cur_htl_seq not like '%-1999999%'
-- -- and e.rt_mktprice_cur_htl_basicroom_seq not like '%300;300;300%'
-- -- and e.rt_mktprice_cur_htl_basicroom_circle_seq not like '%300;300;300%'
-- -- and e.rt_mktprice_l0d_htl_basicroom_final_seq not like '%300;300;300%'
-- -- and e.rt_mktprice_l0d_htl_basicroom_circle_final_seq not like '%300;300;300%'
-- -- and e.occ_cur_htl_multirm_ord_seq not like '%0;0;0%'
-- -- and e.exp_uv_l3dtr_htl_hr_sum_seq not like '%0;0;0%'
-- -- and e.clk_uv_l3dtr_htl_hr_sum_seq not like '%0;0;0%'
-- -- and e.exp_uv_ord_prob_l3dtr_htl_hr_sum_seq not like '%0;0;0%'
-- -- and e.clk_uv_ord_prob_l3dtr_htl_hr_sum_seq not like '%0;0;0%'
-- -- and e.occ_4w_htl_dow_ldh_multirm_ord_avg_seq not like '%0;0;0%'
-- -- and e.occ_remain_4w_htl_dow_ldh_multirm_ord_avg_seq not like '%0;0;0%'
-- -- and e.occ_1y_htl_lstyr_seq not like '%0;0;0%'
-- -- and e.occ_remain_cur_htl_multirm_ord_seq not like '%0;0;0%'
-- -- and e.exp_uv_rtd_htl_hr_sum_seq not like '%0;0;0%'
-- -- and e.clk_uv_rtd_htl_hr_sum_seq not like '%0;0;0%'
-- -- and e.exp_uv_ord_prob_rtd_htl_hr_sum_seq not like '%0;0;0%'
-- -- and e.clk_uv_ord_prob_rtd_htl_hr_sum_seq not like '%0;0;0%'
-- )


-- select a.*, b.* from 
-- hz_dw_dwd.dim_hb_com_hotel_df a 
-- INNER join tab_hotel b
-- on a.hotelno=b.hotel_id
--  WHERE a.pt = '${p1d}'
-- ;