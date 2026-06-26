--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2026-01-24 18:11:37
--********************************************************************--


--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2025-12-30 11:10:35
--********************************************************************--

-- 全表扫描
set odps.sql.allow.fullscan=true;
--hive兼容
set odps.sql.hive.compatible=true;
-- 笛卡尔积
-- set odps.sql.allow.cartesian=true;
--group by 1,2,3,4 写法
set odps.sql.groupby.position.alias=true;

SET hive.exec.dynamic.partition.mode = nonstrict;
/*
-- 56seq
-- -- dws_traf_pricing_htl_all_fea_3d_d
exp_uv_l3dtr_htl_hr_sum
clk_uv_l3dtr_htl_hr_sum
exp_uv_ord_prob_l3dtr_htl_hr_sum
clk_uv_ord_prob_l3dtr_htl_hr_sum
exp_uv_rtd_htl_hr_sum
clk_uv_rtd_htl_hr_sum
exp_uv_ord_prob_rtd_htl_hr_sum
clk_uv_ord_prob_rtd_htl_hr_sum

-- dws_trd_pricing_otb_occ_biz_3d_1h_d
occ_cur_htl
occ_cur_htl_fewrm_ord
occ_cur_htl_multirm_ord
occ_remain_cur_htl
occ_remain_cur_htl_fewrm_ord
occ_remain_cur_htl_multirm_ord

-- dws_rm_pricing_mktprice_biz_1h_d
rt_mktprice_cur_htl_basicroom
rt_mktprice_cur_htl_basicroom_circle
rt_mktprice_l0d_htl_basicroom
rt_mktprice_l0d_htl_basicroom_circle

-- dws_trd_pricing_otb_occ_lstyr_d
occ_1y_htl_lstyr

-- dws_trd_pricing_otb_occ_dow_4w_1h_d
occ_4w_htl_dow_ldh_avg
occ_4w_htl_dow_ldh_fewrm_ord_avg
occ_4w_htl_dow_ldh_multirm_ord_avg
occ_remain_4w_htl_dow_ldh_avg
occ_remain_4w_htl_dow_ldh_fewrm_ord_avg
occ_remain_4w_htl_dow_ldh_multirm_ord_avg

-- today
-- dws_trd_pricing_otb_occ_lstyr_d
-- dws_trd_pricing_otb_occ_dow_4w_map_d


-- 酒店属性
-- search_hotel_poi_distance
-- select * from hz_dw_dwd.dim_hb_com_hotel_df where
-- pt=(select max(pt) from hz_dw_dwd.dim_hb_com_hotel_df where pt <= '${pt_l1}')


-- 日期特征
week_day
is_holiday

 */
-- --------- --------- --------- --------- --------- --------- --------- --------- --------- --------- -------
-- dws_traf_pricing_htl_all_fea_3d_d
--
-- exp_uv_l3dtr_htl_hr_sum
-- clk_uv_l3dtr_htl_hr_sum
-- exp_uv_ord_prob_l3dtr_htl_hr_sum
-- clk_uv_ord_prob_l3dtr_htl_hr_sum
-- exp_uv_rtd_htl_hr_sum
-- clk_uv_rtd_htl_hr_sum
-- exp_uv_ord_prob_rtd_htl_hr_sum
-- clk_uv_ord_prob_rtd_htl_hr_sum
with event_fea_biz as (
select * from
(
  select
   hotel_id
  ,bizday as bizday_final
  ,min(bizday) OVER (PARTITION BY hotel_id, remain_hr) as bizday_begain
  ,remain_hr
  ,concat_ws(';',COLLECT_LIST(COALESCE(cast(round(exp_uv_l3dtr_htl_hr_sum,4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as exp_uv_l3dtr_htl_hr_sum_seq
  ,concat_ws(';',COLLECT_LIST(COALESCE(cast(round(clk_uv_l3dtr_htl_hr_sum,4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as clk_uv_l3dtr_htl_hr_sum_seq
  ,concat_ws(';',COLLECT_LIST(COALESCE(cast(round(exp_uv_ord_prob_l3dtr_htl_hr_sum,4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as exp_uv_ord_prob_l3dtr_htl_hr_sum_seq
  ,concat_ws(';',COLLECT_LIST(COALESCE(cast(round(clk_uv_ord_prob_l3dtr_htl_hr_sum,4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as clk_uv_ord_prob_l3dtr_htl_hr_sum_seq
  ,concat_ws(';',COLLECT_LIST(COALESCE(cast(round(exp_uv_rtd_htl_hr_sum,4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as exp_uv_rtd_htl_hr_sum_seq
  ,concat_ws(';',COLLECT_LIST(COALESCE(cast(round(clk_uv_rtd_htl_hr_sum,4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as clk_uv_rtd_htl_hr_sum_seq
  ,concat_ws(';',COLLECT_LIST(COALESCE(cast(round(exp_uv_ord_prob_rtd_htl_hr_sum,4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as exp_uv_ord_prob_rtd_htl_hr_sum_seq
  ,concat_ws(';',COLLECT_LIST(COALESCE(cast(round(clk_uv_ord_prob_rtd_htl_hr_sum,4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as clk_uv_ord_prob_rtd_htl_hr_sum_seq

  ,concat_ws(';',COLLECT_LIST(cast(bizday as string)) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as bizday_seq
  from
  (
    select
     hotel_id
    ,bizday
    ,remain_hr
    ,exp_uv_l3dtr_htl_hr_sum
    ,clk_uv_l3dtr_htl_hr_sum
    ,exp_uv_ord_prob_l3dtr_htl_hr_sum
    ,clk_uv_ord_prob_l3dtr_htl_hr_sum
    ,exp_uv_rtd_htl_hr_sum
    ,clk_uv_rtd_htl_hr_sum
    ,exp_uv_ord_prob_rtd_htl_hr_sum
    ,clk_uv_ord_prob_rtd_htl_hr_sum
    from dws_traf_pricing_htl_all_fea_3d_d
    where pt between '${pt_l56}' and '${pt_l1}'
--     and hotel_id='0100006'
  ) a
) a where bizday_final='${pt_l1}'
and size(split(bizday_seq, ';'))=56
and remain_hr between 0 and 24
)



-- dws_trd_pricing_otb_occ_biz_3d_1h_d
--
-- occ_cur_htl
-- occ_cur_htl_fewrm_ord
-- occ_cur_htl_multirm_ord
-- occ_remain_cur_htl
-- occ_remain_cur_htl_fewrm_ord
-- occ_remain_cur_htl_multirm_ord
,otb_fea_biz as (
select *
from
    (
    select
    hotel_id
        , bizday as bizday_final
        , min (bizday) OVER (PARTITION BY hotel_id, remain_hr) as bizday_begain
        , remain_hr
        , concat_ws(';', COLLECT_LIST(COALESCE (cast (round(occ_cur_htl, 4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as occ_cur_htl_seq
        , concat_ws(';', COLLECT_LIST(COALESCE (cast (round(occ_cur_htl_fewrm_ord, 4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as occ_cur_htl_fewrm_ord_seq
        , concat_ws(';', COLLECT_LIST(COALESCE (cast (round(occ_cur_htl_multirm_ord, 4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as occ_cur_htl_multirm_ord_seq
        , concat_ws(';', COLLECT_LIST(COALESCE (cast (round(occ_remain_cur_htl, 4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as occ_remain_cur_htl_seq
        , concat_ws(';', COLLECT_LIST(COALESCE (cast (round(occ_remain_cur_htl_fewrm_ord, 4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as occ_remain_cur_htl_fewrm_ord_seq
        , concat_ws(';', COLLECT_LIST(COALESCE (cast (round(occ_remain_cur_htl_multirm_ord, 4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as occ_remain_cur_htl_multirm_ord_seq

        , concat_ws(';', COLLECT_LIST(cast (bizday as string)) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as bizday_seq
    from
    (
    select
    hotel_id
        , bizday
        , remain_hr

        , occ_cur_htl
        , occ_cur_htl_fewrm_ord
        , occ_cur_htl_multirm_ord
        , occ_remain_cur_htl
        , occ_remain_cur_htl_fewrm_ord
        , occ_remain_cur_htl_multirm_ord

    from dws_trd_pricing_otb_occ_biz_3d_1h_d
    where pt between '${pt_l56}' and '${pt_l1}'
    -- and hotel_id='0100006'
    ) a
    ) a
where bizday_final='${pt_l1}'
and size (split(bizday_seq, ';'))=56
and remain_hr between 0 and 24
)



-- dws_rm_pricing_mktprice_biz_1h_d
--
-- rt_mktprice_cur_htl_basicroom
-- rt_mktprice_cur_htl_basicroom_circle
-- rt_mktprice_l0d_htl_basicroom
-- rt_mktprice_l0d_htl_basicroom_circle

,price_fea_biz as (
select *
from
    (
    select
    hotel_id
        , bizday as bizday_final
        , min (bizday) OVER (PARTITION BY hotel_id, remain_hr) as bizday_begain
        , remain_hr
        , concat_ws(';', COLLECT_LIST(COALESCE (cast (round(rt_mktprice_cur_htl_basicroom, 4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as rt_mktprice_cur_htl_basicroom_seq
        , concat_ws(';', COLLECT_LIST(COALESCE (cast (round(rt_mktprice_cur_htl_basicroom_circle, 4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as rt_mktprice_cur_htl_basicroom_circle_seq
        , concat_ws(';', COLLECT_LIST(COALESCE (cast (round(rt_mktprice_l0d_htl_basicroom, 4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as rt_mktprice_l0d_htl_basicroom_seq
        , concat_ws(';', COLLECT_LIST(COALESCE (cast (round(rt_mktprice_l0d_htl_basicroom_circle, 4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as rt_mktprice_l0d_htl_basicroom_circle_seq

        , concat_ws(';', COLLECT_LIST(cast (bizday as string)) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as bizday_seq
    from
    (
    select
    hotel_id
        , bizday
        , remain_hr
        , rt_mktprice_cur_htl_basicroom
        , rt_mktprice_cur_htl_basicroom_circle
        , rt_mktprice_l0d_htl_basicroom
        , rt_mktprice_l0d_htl_basicroom_circle
    from dws_rm_pricing_mktprice_biz_1h_d
    where pt between '${pt_l56}' and '${pt_l1}'
    -- and hotel_id='0100006'
    ) a
    ) a
where bizday_final='${pt_l1}'
and size (split(bizday_seq, ';'))=56
and remain_hr between 0 and 24
)




-- dws_trd_pricing_otb_occ_lstyr_d
--
-- occ_1y_htl_lstyr
,otb_fea_lstyr_biz as (
select *
from
    (
    select
    hotel_id
        , bizday as bizday_final
        , min (bizday) OVER (PARTITION BY hotel_id, remain_hr) as bizday_begain
        , remain_hr
        , concat_ws(';', COLLECT_LIST(COALESCE (cast (round(occ_1y_htl_lstyr, 4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as occ_1y_htl_lstyr_seq
        , concat_ws(';', COLLECT_LIST(cast (bizday as string)) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as bizday_seq
    from
    (
    select
    hotel_id
        , bizday
        , 0 as remain_hr
        , occ_1y_htl_lstyr
    from dws_trd_pricing_otb_occ_lstyr_d
    where pt between '${pt_l56}' and '${pt_l1}'
    -- and hotel_id='0100006'
    ) a
    ) a
where bizday_final='${pt_l1}'
and size (split(bizday_seq, ';'))=56
and remain_hr between 0 and 24
)


-- dws_trd_pricing_otb_occ_dow_4w_1h_d
--
-- occ_4w_htl_dow_ldh_avg
-- occ_4w_htl_dow_ldh_fewrm_ord_avg
-- occ_4w_htl_dow_ldh_multirm_ord_avg
-- occ_remain_4w_htl_dow_ldh_avg
-- occ_remain_4w_htl_dow_ldh_fewrm_ord_avg
-- occ_remain_4w_htl_dow_ldh_multirm_ord_avg

,otb_fea_dow_biz as (
select *
from
    (
    select
    hotel_id
        , bizday as bizday_final
        , min (bizday) OVER (PARTITION BY hotel_id, remain_hr) as bizday_begain
        , remain_hr
        , concat_ws(';', COLLECT_LIST(COALESCE (cast (round(occ_4w_htl_dow_ldh_avg, 4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as occ_4w_htl_dow_ldh_avg_seq
        , concat_ws(';', COLLECT_LIST(COALESCE (cast (round(occ_4w_htl_dow_ldh_fewrm_ord_avg, 4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as occ_4w_htl_dow_ldh_fewrm_ord_avg_seq
        , concat_ws(';', COLLECT_LIST(COALESCE (cast (round(occ_4w_htl_dow_ldh_multirm_ord_avg, 4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as occ_4w_htl_dow_ldh_multirm_ord_avg_seq
        , concat_ws(';', COLLECT_LIST(COALESCE (cast (round(occ_remain_4w_htl_dow_ldh_avg, 4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as occ_remain_4w_htl_dow_ldh_avg_seq
        , concat_ws(';', COLLECT_LIST(COALESCE (cast (round(occ_remain_4w_htl_dow_ldh_fewrm_ord_avg, 4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as occ_remain_4w_htl_dow_ldh_fewrm_ord_avg_seq
        , concat_ws(';', COLLECT_LIST(COALESCE (cast (round(occ_remain_4w_htl_dow_ldh_multirm_ord_avg, 4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as occ_remain_4w_htl_dow_ldh_multirm_ord_avg_seq

        , concat_ws(';', COLLECT_LIST(cast (bizday as string)) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as bizday_seq
    from
    (
    select
    hotel_id
        , bizday
        , remain_hr
        , occ_4w_htl_dow_ldh_avg
        , occ_4w_htl_dow_ldh_fewrm_ord_avg
        , occ_4w_htl_dow_ldh_multirm_ord_avg
        , occ_remain_4w_htl_dow_ldh_avg
        , occ_remain_4w_htl_dow_ldh_fewrm_ord_avg
        , occ_remain_4w_htl_dow_ldh_multirm_ord_avg
    from dws_trd_pricing_otb_occ_dow_4w_1h_d
    where pt between '${pt_l56}' and '${pt_l1}'
    -- and hotel_id='0100006'
    ) a
    ) a
where bizday_final='${pt_l1}'
and size (split(bizday_seq, ';'))=56
and remain_hr between 0 and 24
)


-- 时间特征 序列
,time_fea_biz as (
select *
from
    (
    select
    hotel_id
        , bizday as bizday_final
        , min (bizday) OVER (PARTITION BY hotel_id, remain_hr) as bizday_begain
        , remain_hr
        , concat_ws(';', COLLECT_LIST(COALESCE (cast (round(is_holiday, 4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as is_holiday_seq
        , concat_ws(';', COLLECT_LIST(COALESCE (cast (round(weekday, 4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as weekday_seq

        , concat_ws(';', COLLECT_LIST(cast (bizday as string)) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as bizday_seq
    from
      (
      select
          '0' as hotel_id
          , bizday
          , 0 as remain_hr
          ,is_holiday as  is_holiday
          ,weekday
      from dim_time_pricing_bizday_fea
      where bizday between '${pt_l56}' and '${pt_l1}'
      ) a
    ) a
where bizday_final='${pt_l1}'
and size (split(bizday_seq, ';'))=56
and remain_hr between 0 and 24
)




-- dws_trd_pricing_otb_occ_lstyr_d
,td_fea_lstyr as (
select
hotel_id
, bizday
, occ_1y_htl_lstyr
from dws_trd_pricing_otb_occ_lstyr_d
where pt='${pt_l0}'
)



-- dws_trd_pricing_otb_occ_dow_4w_map_d
,td_fea_occmap as (
select
  hotel_id
, bizday
, occ_4w_htl_dow_ldh_avg_map
, occ_4w_htl_dow_ldh_fewrm_ord_avg_map
, occ_4w_htl_dow_ldh_multirm_ord_avg_map
, occ_remain_4w_htl_dow_ldh_avg_map
, occ_remain_4w_htl_dow_ldh_fewrm_ord_avg_map
, occ_remain_4w_htl_dow_ldh_multirm_ord_avg_map
from dws_trd_pricing_otb_occ_dow_4w_map_d
where pt='${pt_l0}'
)

-- 酒店属性
-- search_hotel_poi_distance
,tab_dim_distance as (
SELECT
  hotel_id
, hotel_nearest_subway_distance_2  as  hotel_subway_dist_min
, hotel_nearest_trainstations_distance_2  as  hotel_trainstation_dist_min
, hotel_nearest_coachstations_distance_2  as  hotel_coachstation_dist_min
, hotel_nearest_airports_distance_2  as  hotel_airport_dist_min
, hotel_nearest_venues_distance_2  as  hotel_venue_dist_min
, hotel_nearest_scenicspots_distance_2  as  hotel_scenicspot_dist_min
, hotel_nearest_hospitals_distance_2  as  hotel_hospital_dist_min
, hotel_nearest_universities_distance_2  as  hotel_university_dist_min
, hotel_nearest_hotpoi_distance_2  as  hotel_hotpoi_dist_min
, hotel_nearest_subway_score_2  as  hotel_nearest_subway_score
, hotel_nearest_trainstations_score_2  as  hotel_nearest_trainstation_score
, hotel_nearest_coachstations_score_2  as  hotel_nearest_coachstation_score
, hotel_nearest_airports_score_2  as  hotel_nearest_airport_score
, hotel_nearest_venues_score_2  as  hotel_nearest_venue_score
, hotel_nearest_scenicspots_score_2  as  hotel_nearest_scenicspot_score
, hotel_nearest_hospitals_score_2  as  hotel_nearest_hospital_score
, hotel_nearest_universities_score_2  as  hotel_nearest_university_score
, hotel_nearest_hotpoi_score_2  as  hotel_nearest_hotpoi_score
from algo_workspace.search_hotel_poi_distance
where pt=(select max(pt) from algo_workspace.search_hotel_poi_distance where pt <= '${pt_l1}')
)



-- dim_hb_com_hotel_df
,tab_dim_hotel as (
SELECT
 hotelno as hotel_id
,brandid as brand_id
,provinceno as provinceno
,cityno as cityno
,countyno as countyno
,trade_area_code as areano
from hz_dw_dwd.dim_hb_com_hotel_df where
pt=(select max(pt) from hz_dw_dwd.dim_hb_com_hotel_df where pt <= '${pt_l1}')
)

-- 时间特征
,tab_time as (
select
    bizday
    ,is_holiday as  is_holiday
    ,weekday
from dim_time_pricing_bizday_fea
where bizday='${pt_l1}'
)




-- event_fea_biz
-- otb_fea_biz
-- price_fea_biz
-- otb_fea_lstyr_biz
-- otb_fea_dow_biz
-- time_fea_biz
--
-- td_fea_lstyr
-- td_fea_occmap
--
-- tab_dim_distance
-- tab_dim_hotel
--
-- tab_time
INSERT OVERWRITE TABLE dws_hotel_pricing_pred_all_fea_d PARTITION(pt)
select
 a1.bizday_final as bizday
,a1.hotel_id
,a1.remain_hr

,a1.exp_uv_l3dtr_htl_hr_sum_seq
,a1.clk_uv_l3dtr_htl_hr_sum_seq
,a1.exp_uv_ord_prob_l3dtr_htl_hr_sum_seq
,a1.clk_uv_ord_prob_l3dtr_htl_hr_sum_seq
,a1.exp_uv_rtd_htl_hr_sum_seq
,a1.clk_uv_rtd_htl_hr_sum_seq
,a1.exp_uv_ord_prob_rtd_htl_hr_sum_seq
,a1.clk_uv_ord_prob_rtd_htl_hr_sum_seq

,a2.occ_cur_htl_seq
,a2.occ_cur_htl_fewrm_ord_seq
,a2.occ_cur_htl_multirm_ord_seq
,a2.occ_remain_cur_htl_seq
,a2.occ_remain_cur_htl_fewrm_ord_seq
,a2.occ_remain_cur_htl_multirm_ord_seq

,a3.rt_mktprice_cur_htl_basicroom_seq
,a3.rt_mktprice_cur_htl_basicroom_circle_seq
,a3.rt_mktprice_l0d_htl_basicroom_seq
,a3.rt_mktprice_l0d_htl_basicroom_circle_seq

,a4.occ_1y_htl_lstyr_seq

,a5.occ_4w_htl_dow_ldh_avg_seq
,a5.occ_4w_htl_dow_ldh_fewrm_ord_avg_seq
,a5.occ_4w_htl_dow_ldh_multirm_ord_avg_seq
,a5.occ_remain_4w_htl_dow_ldh_avg_seq
,a5.occ_remain_4w_htl_dow_ldh_fewrm_ord_avg_seq
,a5.occ_remain_4w_htl_dow_ldh_multirm_ord_avg_seq

,a6.is_holiday_seq
,a6.weekday_seq

,b1.occ_1y_htl_lstyr

,b2.occ_4w_htl_dow_ldh_avg_map
,b2.occ_4w_htl_dow_ldh_fewrm_ord_avg_map
,b2.occ_4w_htl_dow_ldh_multirm_ord_avg_map
,b2.occ_remain_4w_htl_dow_ldh_avg_map
,b2.occ_remain_4w_htl_dow_ldh_fewrm_ord_avg_map
,b2.occ_remain_4w_htl_dow_ldh_multirm_ord_avg_map

,c1.hotel_subway_dist_min
,c1.hotel_trainstation_dist_min
,c1.hotel_coachstation_dist_min
,c1.hotel_airport_dist_min
,c1.hotel_venue_dist_min
,c1.hotel_scenicspot_dist_min
,c1.hotel_hospital_dist_min
,c1.hotel_university_dist_min
,c1.hotel_hotpoi_dist_min
,c1.hotel_nearest_subway_score
,c1.hotel_nearest_trainstation_score
,c1.hotel_nearest_coachstation_score
,c1.hotel_nearest_airport_score
,c1.hotel_nearest_venue_score
,c1.hotel_nearest_scenicspot_score
,c1.hotel_nearest_hospital_score
,c1.hotel_nearest_university_score
,c1.hotel_nearest_hotpoi_score

,c2.brand_id
,c2.provinceno
,c2.cityno
,c2.countyno
,c2.areano

,d1.is_holiday
,d1.weekday

,'${pt_l0}' as pt

from event_fea_biz a1

inner join otb_fea_biz a2
on  a1.hotel_id =a2.hotel_id
-- and a1.bizday_final   =a2.bizday_final
and a1.remain_hr=a2.remain_hr
    
inner join price_fea_biz a3
on  a1.hotel_id =a3.hotel_id
-- and a1.bizday_final   =a3.bizday_final
and a1.remain_hr=a3.remain_hr   
    
inner join otb_fea_lstyr_biz a4
on  a1.hotel_id =a4.hotel_id
-- and a1.bizday_final   =a4.bizday_final
    
inner join otb_fea_dow_biz a5
on  a1.hotel_id =a5.hotel_id
-- and a1.bizday_final   =a5.bizday_final

inner join time_fea_biz a6
on a1.bizday_final   =a6.bizday_final
    
inner join td_fea_lstyr b1
on  a1.hotel_id =b1.hotel_id

inner join td_fea_occmap b2
on  a1.hotel_id =b2.hotel_id

inner join tab_dim_distance c1
on  a1.hotel_id =c1.hotel_id

inner join tab_dim_hotel c2
on  a1.hotel_id =c2.hotel_id

inner join tab_time d1
on a1.bizday_final   =d1.bizday
;
