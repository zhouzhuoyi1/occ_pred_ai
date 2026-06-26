--@exclude_input=hz_dw_dwd.dim_hb_com_hotel_df
--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2026-02-02 13:21:03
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



-- 全表扫描
-- set odps.sql.allow.fullscan=true;
--hive兼容
set odps.sql.hive.compatible=true;
-- 笛卡尔积
-- set odps.sql.allow.cartesian=true;
--group by 1,2,3,4 写法
-- set odps.sql.groupby.position.alias=true;

SET hive.exec.dynamic.partition.mode = nonstrict;


with tab_dim_hotel as (
SELECT
 hotelno as hotel_id
,brandid as brand_id
,provinceno as provinceno
,cityno as cityno
,countyno as countyno
,trade_area_code as areano
,hotelstateid
,isinternational
from hz_dw_dwd.dim_hb_com_hotel_df where
pt=(select max(pt) from hz_dw_dwd.dim_hb_com_hotel_df where pt <= '${p1d}' and pt >= '${p7d}')
-- and hotelstateid = 1 AND isinternational = 0
)


,tab_total as (
select
  a.hotel_id
, a.bizday
, b.cityno
, b.hotelstateid
, b.isinternational
, a.occ_10w_htl_dow_ldh_avg
, a.bizday as pt
, a.remain_hr
from algo_workspace_stand.dws_trd_pricing_otb_occ_dow_10w_1h_d a
left join tab_dim_hotel b
on a.hotel_id=b.hotel_id
where pt='${_bizday}'
)

,hotel_map as (
select
  hotel_id
, bizday
, cityno
, concat_ws(chr(29), collect_list( concat( cast(cast(remain_hr as int) as string),  ':'  ,  COALESCE(cast(round(occ_10w_htl_dow_ldh_avg,4) as string), 'null') ) ) ) as occ_10w_htl_dow_ldh_avg_map

, bizday as pt
from tab_total
where pt='${_bizday}'
group by hotel_id,cityno,bizday
)


,city_map as (
select
  bizday
, cityno
, concat_ws(chr(29), collect_list( concat( cast(cast(remain_hr as int) as string),  ':'  ,  COALESCE(cast(round(avg_occ_10w_city,4) as string), 'null') ) ) ) as occ_10w_city_dow_ldh_avg_map
, bizday as pt
from
    (
    select
      bizday
    , cityno
    , remain_hr
    , avg(occ_10w_htl_dow_ldh_avg) as avg_occ_10w_city  -- 对同一城市的相同remain_hr取平均值
    from tab_total
    where pt='${_bizday}'
    and hotelstateid = 1 AND isinternational = 0 -- 只计算有效的酒店
    group by bizday, cityno, remain_hr  -- 按业务日、城市、小时分组求平均
) a
group by cityno,bizday
)



, dayofweek_otb_hotel as(
select
  a.hotel_id
, a.bizday
, a.cityno
, a.occ_10w_htl_dow_ldh_avg_map
, b.occ_10w_city_dow_ldh_avg_map
, a.pt
from
hotel_map a
left join city_map b
on a.cityno=b.cityno
and a.bizday=b.bizday
)


insert overwrite table dws_trd_pricing_otb_occ_dow_10w_map_d partition(pt)
select
  hotel_id
, bizday
, occ_10w_htl_dow_ldh_avg_map
, cityno
, occ_10w_city_dow_ldh_avg_map
, pt
from dayofweek_otb_hotel;
