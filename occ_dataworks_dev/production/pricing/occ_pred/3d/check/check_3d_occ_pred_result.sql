with tab_a as (
select
channel,
a.hotel_id,
a.bizday,
a.remain_hr,
a.hh,
a.mm,

  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"room_count"')],'[\"]','')        AS room_count,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"otb_cur_htl_real"')],'[\"]','') AS otb_cur_htl_real,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_cur"')],'[\"]','')           AS occ_cur,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_cur_htl_real"')],'[\"]','')  AS occ_cur_htl_real,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_final_pred"')],'[\"]','')     AS occ_final_pred,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_lower"')],'[\"]','')          AS occ_lower,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_upper"')],'[\"]','')         AS occ_upper,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"pred_pickup"')],'[\"]','')        AS pred_pickup,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"pred_pickup10"')],'[\"]','')     AS pred_pickup10,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"pred_pickup90"')],'[\"]','')     AS pred_pickup90,

  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_final_pred_xgb"')],'[\"]','') AS occ_final_pred_xgb,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_lower_xgb"')],'[\"]','')      AS occ_lower_xgb,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_upper_xgb"')],'[\"]','')     AS occ_upper_xgb,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"pred_pickup_xgb"')],'[\"]','')    AS pred_pickup_xgb,

  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm72"')],'[\"]','')     AS occ_pred_rm72,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm71"')],'[\"]','')     AS occ_pred_rm71,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm70"')],'[\"]','')     AS occ_pred_rm70,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm69"')],'[\"]','')     AS occ_pred_rm69,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm68"')],'[\"]','')     AS occ_pred_rm68,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm67"')],'[\"]','')     AS occ_pred_rm67,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm66"')],'[\"]','')     AS occ_pred_rm66,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm65"')],'[\"]','')     AS occ_pred_rm65,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm64"')],'[\"]','')     AS occ_pred_rm64,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm63"')],'[\"]','')     AS occ_pred_rm63,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm62"')],'[\"]','')     AS occ_pred_rm62,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm61"')],'[\"]','')     AS occ_pred_rm61,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm60"')],'[\"]','')     AS occ_pred_rm60,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm59"')],'[\"]','')     AS occ_pred_rm59,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm58"')],'[\"]','')     AS occ_pred_rm58,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm57"')],'[\"]','')     AS occ_pred_rm57,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm56"')],'[\"]','')     AS occ_pred_rm56,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm55"')],'[\"]','')     AS occ_pred_rm55,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm54"')],'[\"]','')     AS occ_pred_rm54,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm53"')],'[\"]','')     AS occ_pred_rm53,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm52"')],'[\"]','')     AS occ_pred_rm52,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm51"')],'[\"]','')     AS occ_pred_rm51,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm50"')],'[\"]','')     AS occ_pred_rm50,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm49"')],'[\"]','')     AS occ_pred_rm49,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm48"')],'[\"]','')     AS occ_pred_rm48,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm47"')],'[\"]','')     AS occ_pred_rm47,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm46"')],'[\"]','')     AS occ_pred_rm46,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm45"')],'[\"]','')     AS occ_pred_rm45,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm44"')],'[\"]','')     AS occ_pred_rm44,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm43"')],'[\"]','')     AS occ_pred_rm43,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm42"')],'[\"]','')     AS occ_pred_rm42,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm41"')],'[\"]','')     AS occ_pred_rm41,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm40"')],'[\"]','')     AS occ_pred_rm40,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm39"')],'[\"]','')     AS occ_pred_rm39,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm38"')],'[\"]','')     AS occ_pred_rm38,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm37"')],'[\"]','')     AS occ_pred_rm37,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm36"')],'[\"]','')     AS occ_pred_rm36,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm35"')],'[\"]','')     AS occ_pred_rm35,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm34"')],'[\"]','')     AS occ_pred_rm34,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm33"')],'[\"]','')     AS occ_pred_rm33,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm32"')],'[\"]','')     AS occ_pred_rm32,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm31"')],'[\"]','')     AS occ_pred_rm31,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm30"')],'[\"]','')     AS occ_pred_rm30,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm29"')],'[\"]','')     AS occ_pred_rm29,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm28"')],'[\"]','')     AS occ_pred_rm28,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm27"')],'[\"]','')     AS occ_pred_rm27,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm26"')],'[\"]','')     AS occ_pred_rm26,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm25"')],'[\"]','')     AS occ_pred_rm25,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm24"')],'[\"]','')     AS occ_pred_rm24,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm23"')],'[\"]','')     AS occ_pred_rm23,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm22"')],'[\"]','')     AS occ_pred_rm22,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm21"')],'[\"]','')     AS occ_pred_rm21,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm20"')],'[\"]','')     AS occ_pred_rm20,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm19"')],'[\"]','')     AS occ_pred_rm19,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm18"')],'[\"]','')     AS occ_pred_rm18,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm17"')],'[\"]','')     AS occ_pred_rm17,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm16"')],'[\"]','')     AS occ_pred_rm16,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm15"')],'[\"]','')     AS occ_pred_rm15,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm14"')],'[\"]','')     AS occ_pred_rm14,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm13"')],'[\"]','')     AS occ_pred_rm13,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm12"')],'[\"]','')     AS occ_pred_rm12,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm11"')],'[\"]','')     AS occ_pred_rm11,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm10"')],'[\"]','')     AS occ_pred_rm10,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm9"')],'[\"]','')      AS occ_pred_rm9,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm8"')],'[\"]','')      AS occ_pred_rm8,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm7"')],'[\"]','')      AS occ_pred_rm7,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm6"')],'[\"]','')      AS occ_pred_rm6,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm5"')],'[\"]','')      AS occ_pred_rm5,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm4"')],'[\"]','')      AS occ_pred_rm4,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm3"')],'[\"]','')      AS occ_pred_rm3,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm2"')],'[\"]','')      AS occ_pred_rm2,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm1"')],'[\"]','')      AS occ_pred_rm1,
  REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm0"')],'[\"]','')      AS occ_pred_rm0


from
(
SELECT
split(itemid,'@')[0] as hotel_id,
split(itemid,'@')[1] as bizday,
cast(split(itemid,'@')[2] as int) as remain_hr,
case when request_id like '%prod_20260603_test%' then 'dev'
     when request_id like 'prod_20260603_%' then 'online'
     end as channel,
hh,mm,
split(REGEXP_REPLACE(GET_JSON_OBJECT(after, '$.resultNames'), '^\\[|\\]$', ''),',') AS names_array,
split(REGEXP_REPLACE(GET_JSON_OBJECT(after, '$.resultValues'), '^\\[|\\]$', ''),',') AS values_array
FROM algo_workspace_stand.easlog_pricing_callback_log 
WHERE ds BETWEEN '20260611' and '20260614'
-- AND `model` = 'occ_pred_tft_v2_1' 
-- AND request_id like '%prod_20260603_%'


AND `model` = 'occ_pred_tft_v2' 
AND request_id like '%prod_20260603_%'

AND module = 'predict' 
-- and hh>='11'
-- and hh in ('00','01')
and mm='00'
) a
)

,tab_real as (
select hotel_id,bizday,remain_hr,occ_cur_htl from algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d
WHERE pt BETWEEN '2026-06-12' and '2026-06-16'
and remain_hr=0
)


-- SELECT 
-- a.bizday,a.remain_hr
-- ,count(1) as hotel_cnt
-- ,avg(occ_cur) as occ_cur

-- ,avg(abs(occ_cur_htl - occ_final_pred)) as chronos_mae
-- ,avg(abs(occ_cur_htl - occ_final_pred_xgb)) as xgb_mae

-- ,avg(occ_cur_htl) as  occ_final_real
-- ,avg(occ_final_pred) as occ_final_pred_chronos
-- ,avg(occ_final_pred_xgb) as occ_final_pred_xgb

-- from 
-- (select * from tab_a
--  where 1=1
-- -- and channel='dev'
-- and occ_final_pred_xgb>0
-- -- and hh>='12'
-- )a
-- inner JOIN tab_real b
-- on a.hotel_id = b.hotel_id
-- and a.bizday=b.bizday
-- group by a.bizday,a.remain_hr
-- ;



SELECT 
channel,bizday,remain_hr,hh,mm
,count(1) as hotel_cnt
,count(distinct hotel_id) as hotel_cnt
,avg(occ_cur) as occ_cur
,avg(occ_final_pred) as occ_final_pred_chronos
,avg(occ_final_pred_xgb) as occ_final_pred_xgb
,avg(occ_pred_rm0) as occ_pred_rm0
,avg(occ_pred_rm1) as occ_pred_rm1
from ( select * from tab_a  where 1=1
-- and channel='dev'
and occ_final_pred_xgb>0
)
GROUP BY channel,bizday,remain_hr,hh,mm
ORDER BY channel,bizday,remain_hr,hh,mm;




-- SELECT
-- module,hh,mm
-- ,count(1)
-- FROM algo_workspace_stand.easlog_pricing_callback_log 
-- WHERE ds='20260509'
-- AND `model` = 'occ_pred_tft_v2' 
-- -- AND module = 'predict' 
-- and itemid like '%2026-05-10%'
-- -- and mm='00'
-- and hh in ('12','13')


-- GROUP BY module,hh,mm;



select 
module,hh,count(DISTINCT hotel_id),count(1)
from
(
SELECT
module,hh,mm,
split(itemid,'@')[0] as hotel_id
FROM algo_workspace_stand.easlog_pricing_callback_log 
WHERE ds='20260509'
AND `model` = 'occ_pred_tft_v2' 
and itemid like '%2026-05-10%'
and hh in ('12','13')
) a

GROUP BY module,hh;



SELECT
*
FROM algo_workspace_stand.easlog_pricing_callback_log 
WHERE ds='20260509'
AND `model` = 'occ_pred_tft_v2' 
and module='predict'
and itemid like '%2026-05-10%'
and hh in ('13')
limit 10;

