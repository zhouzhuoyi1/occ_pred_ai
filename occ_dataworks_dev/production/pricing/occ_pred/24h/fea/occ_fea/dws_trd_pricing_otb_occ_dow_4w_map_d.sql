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

-- SET hive.exec.dynamic.partition.mode = nonstrict;


with dayofweek_otb_hotel as (
select
  a.hotel_id
, a.bizday
, a.weekday

,concat_ws(chr(29), collect_list( concat( cast(cast(remain_hr as int) as string),  ':'  ,  COALESCE(cast(round(occ_4w_htl_dow_ldh_avg,4) as string), 'null') ) ) ) as occ_4w_htl_dow_ldh_avg_map
,concat_ws(chr(29), collect_list( concat( cast(cast(remain_hr as int) as string),  ':'  ,  COALESCE(cast(round(occ_4w_htl_dow_ldh_fewrm_ord_avg,4) as string), 'null') ) ) ) as occ_4w_htl_dow_ldh_fewrm_ord_avg_map
,concat_ws(chr(29), collect_list( concat( cast(cast(remain_hr as int) as string),  ':'  ,  COALESCE(cast(round(occ_4w_htl_dow_ldh_multirm_ord_avg,4) as string), 'null') ) ) ) as occ_4w_htl_dow_ldh_multirm_ord_avg_map
,concat_ws(chr(29), collect_list( concat( cast(cast(remain_hr as int) as string),  ':'  ,  COALESCE(cast(round(occ_remain_4w_htl_dow_ldh_avg,4) as string), 'null') ) ) ) as occ_remain_4w_htl_dow_ldh_avg_map
,concat_ws(chr(29), collect_list( concat( cast(cast(remain_hr as int) as string),  ':'  ,  COALESCE(cast(round(occ_remain_4w_htl_dow_ldh_fewrm_ord_avg,4) as string), 'null') ) ) ) as occ_remain_4w_htl_dow_ldh_fewrm_ord_avg_map
,concat_ws(chr(29), collect_list( concat( cast(cast(remain_hr as int) as string),  ':'  ,  COALESCE(cast(round(occ_remain_4w_htl_dow_ldh_multirm_ord_avg,4) as string), 'null') ) ) ) as occ_remain_4w_htl_dow_ldh_multirm_ord_avg_map

,a.bizday as pt
from algo_workspace_stand.dws_trd_pricing_otb_occ_dow_4w_1h_d a
where pt='${_bizday}'
group by a.hotel_id, a.bizday, a.weekday
)

insert overwrite table dws_trd_pricing_otb_occ_dow_4w_map_d partition(pt)
select 
hotel_id
,bizday
,weekday
,occ_4w_htl_dow_ldh_avg_map
,occ_4w_htl_dow_ldh_fewrm_ord_avg_map
,occ_4w_htl_dow_ldh_multirm_ord_avg_map
,occ_remain_4w_htl_dow_ldh_avg_map
,occ_remain_4w_htl_dow_ldh_fewrm_ord_avg_map
,occ_remain_4w_htl_dow_ldh_multirm_ord_avg_map
,pt
 from dayofweek_otb_hotel

