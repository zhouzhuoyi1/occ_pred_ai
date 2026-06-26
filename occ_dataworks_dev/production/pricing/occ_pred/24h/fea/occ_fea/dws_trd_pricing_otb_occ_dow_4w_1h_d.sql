--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2025-12-25 18:01:07
--********************************************************************--

-- 全表扫描
-- set odps.sql.allow.fullscan=true;
--hive兼容
set odps.sql.hive.compatible=true;
-- 笛卡尔积
-- set odps.sql.allow.cartesian=true;
--group by 1,2,3,4 写法
-- set odps.sql.groupby.position.alias=true;

SET hive.exec.dynamic.partition.mode = nonstrict;

with dayofweek_otb as (
SELECT
  hotel_id
, remain_hr
, weekday
, roomcount_cur_htl
, otb_cur_htl
, otb_cur_htl_ota
, otb_cur_htl_b2b
, otb_cur_htl_rcp
, otb_cur_htl_app
, otb_cur_htl_fewrm_ord
, otb_cur_htl_multirm_ord
, occ_cur_htl
, occ_cur_htl_ota
, occ_cur_htl_b2b
, occ_cur_htl_rcp
, occ_cur_htl_app
, occ_cur_htl_fewrm_ord
, occ_cur_htl_multirm_ord
, occ_remain_cur_htl
, occ_remain_cur_htl_fewrm_ord
, occ_remain_cur_htl_multirm_ord
, bizday as his_bizday
, '${_bizday}' as bizday
FROM algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d
WHERE 1=1
AND pt IN (
    date_format(date_add(date('${_bizday}'), -28), 'yyyy-MM-dd'),
    date_format(date_add(date('${_bizday}'), -21), 'yyyy-MM-dd'),
    date_format(date_add(date('${_bizday}'), -14), 'yyyy-MM-dd'),
    date_format(date_add(date('${_bizday}'), -7), 'yyyy-MM-dd')
    )
AND bizday IN (
    date_format(date_add(date('${_bizday}'), -28), 'yyyy-MM-dd'),
    date_format(date_add(date('${_bizday}'), -21), 'yyyy-MM-dd'),
    date_format(date_add(date('${_bizday}'), -14), 'yyyy-MM-dd'),
    date_format(date_add(date('${_bizday}'), -7), 'yyyy-MM-dd')
    )
AND remain_hr BETWEEN 0 AND 96
)

, valid_hotel as (
  select
  hotel_id from
  (
    SELECT
    hotel_id,count(1) as cnt
    FROM dayofweek_otb
    group by hotel_id
  ) a where cnt=97*4
)

,historical_groupby AS (
-- 聚合值
  SELECT
     a.hotel_id
   , bizday
   , remain_hr
   , weekday

   , round(AVG(otb_cur_htl) ,4) AS otb_cur_htl_avg
   , round(AVG(otb_cur_htl_ota) ,4) AS otb_cur_htl_ota_avg
   , round(AVG(otb_cur_htl_b2b) ,4) AS otb_cur_htl_b2b_avg
   , round(AVG(otb_cur_htl_rcp) ,4) AS otb_cur_htl_rcp_avg
   , round(AVG(otb_cur_htl_app) ,4) AS otb_cur_htl_app_avg
   , round(AVG(otb_cur_htl_fewrm_ord) ,4) AS otb_cur_htl_fewrm_ord_avg
   , round(AVG(otb_cur_htl_multirm_ord) ,4) AS otb_cur_htl_multirm_ord_avg
   , round(AVG(occ_cur_htl) ,6) AS occ_cur_htl_avg
   , round(AVG(occ_cur_htl_ota) ,6) AS occ_cur_htl_ota_avg
   , round(AVG(occ_cur_htl_b2b) ,6) AS occ_cur_htl_b2b_avg
   , round(AVG(occ_cur_htl_rcp) ,6) AS occ_cur_htl_rcp_avg
   , round(AVG(occ_cur_htl_app) ,6) AS occ_cur_htl_app_avg
   , round(AVG(occ_cur_htl_fewrm_ord) ,6) AS occ_cur_htl_fewrm_ord_avg
   , round(AVG(occ_cur_htl_multirm_ord) ,6) AS occ_cur_htl_multirm_ord_avg
   , round(AVG(occ_remain_cur_htl) ,6) AS occ_remain_cur_htl
   , round(AVG(occ_remain_cur_htl_fewrm_ord) ,6) AS occ_remain_cur_htl_fewrm_ord
   , round(AVG(occ_remain_cur_htl_multirm_ord) ,6) AS occ_remain_cur_htl_multirm_ord

   ,bizday as pt

  from dayofweek_otb a

  inner join valid_hotel v
  on a.hotel_id=v.hotel_id

  GROUP BY a.hotel_id, bizday, weekday, remain_hr
)


insert overwrite table dws_trd_pricing_otb_occ_dow_4w_1h_d partition(pt)
select
  hotel_id
, bizday
, remain_hr
, weekday
, occ_cur_htl_avg as occ_4w_htl_dow_ldh_avg
, occ_cur_htl_fewrm_ord_avg as occ_4w_htl_dow_ldh_fewrm_ord_avg
, occ_cur_htl_multirm_ord_avg as occ_4w_htl_dow_ldh_multirm_ord_avg
, occ_remain_cur_htl as occ_remain_4w_htl_dow_ldh_avg
, occ_remain_cur_htl_fewrm_ord as occ_remain_4w_htl_dow_ldh_fewrm_ord_avg
, occ_remain_cur_htl_multirm_ord as occ_remain_4w_htl_dow_ldh_multirm_ord_avg
, pt
from historical_groupby
;




--
-- (
-- hotel_id                 STRING COMMENT '酒店编码',
-- bizday                   STRING COMMENT '营业日(yyyy-mm-dd)',
-- remain_hr                DOUBLE COMMENT '营业日结束剩余小时数',
-- weekday                  STRING COMMENT '搜索周几',
-- occ_4w_htl_dow_ldh_avg double COMMENT	'近4周_酒店&同星期&同提前期&平均_出租率',
-- occ_4w_htl_dow_ldh_fewrm_ord_avg double COMMENT	'近4周_酒店&同星期&同提前期&少房单&平均_出租率',
-- occ_4w_htl_dow_ldh_multirm_ord_avg double COMMENT	'近4周_酒店&同星期&同提前期&多房单&平均_出租率',
-- occ_remain_4w_htl_dow_ldh_avg double COMMENT	'近4周_酒店&同星期&同提前期&平均_剩余occ',
-- occ_remain_4w_htl_dow_ldh_fewrm_ord_avg double COMMENT	'近4周_酒店&同星期&同提前期&少房单&平均_剩余occ',
-- occ_remain_4w_htl_dow_ldh_multirm_ord_avg double COMMENT	'近4周_酒店&同星期&同提前期&多房单&平均_剩余occ'
-- )
