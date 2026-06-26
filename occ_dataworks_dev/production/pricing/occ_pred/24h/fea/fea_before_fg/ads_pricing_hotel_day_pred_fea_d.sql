--@exclude_input=algo_workspace_stand.dim_time_pricing_bizday_fea_y
--@exclude_input=hz_dw_dwd.dim_hb_com_hotel_df
--@exclude_input=algo_workspace.search_hotel_poi_distance
--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2026-01-27 10:35:34
--********************************************************************--



-- 全表扫描
-- set odps.sql.allow.fullscan=true;
--hive兼容
-- set odps.sql.hive.compatible=true;
-- 笛卡尔积
-- set odps.sql.allow.cartesian=true;
--group by 1,2,3,4 写法
-- set odps.sql.groupby.position.alias=true;

-- SET hive.exec.dynamic.partition.mode = nonstrict;
/*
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
-- dws_trd_pricing_otb_occ_lstyr_d
--
-- occ_1y_htl_lstyr
with otb_fea_lstyr_biz as (
select
hotel_id
, '${pt_l0}' as bizday
, bizday_final
, bizday_begain
, remain_hr
, occ_1y_htl_lstyr_seq
-- , bizday_seq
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
    from algo_workspace_stand.dws_trd_pricing_otb_occ_lstyr_d
    where pt between '${pt_l56}' and '${pt_l1}'
    -- and hotel_id='9032250' order by bizday desc
    ) a
    ) b
where bizday_final='${pt_l1}'
and size (split(bizday_seq, ';'))=56
and remain_hr between 0 and 24
)

-- select count(1) from otb_fea_lstyr_biz;

-- 时间特征 序列
,time_fea_biz as (
select
hotel_id
, '${pt_l0}' as bizday
, bizday_final
, bizday_begain
, remain_hr
, is_holiday_seq
, weekday_seq
-- , bizday_seq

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
      from algo_workspace_stand.dim_time_pricing_bizday_fea_y
      where year='${year}'
        and bizday between '${pt_l56}' and '${pt_l1}'
      ) a
    ) b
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
from algo_workspace_stand.dws_trd_pricing_otb_occ_lstyr_d
where pt='${pt_l0}'
and bizday='${pt_l0}'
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
from algo_workspace_stand.dws_trd_pricing_otb_occ_dow_4w_map_d
where pt='${pt_l0}'
and bizday='${pt_l0}'
)

-- dws_trd_pricing_otb_occ_dow_10w_map_d
,td_fea_strategy as (
select
  hotel_id
, bizday
, occ_10w_htl_dow_ldh_avg_map
, occ_10w_city_dow_ldh_avg_map
from algo_workspace_stand.dws_trd_pricing_otb_occ_dow_10w_map_d
where pt='${pt_l0}'
and bizday='${pt_l0}'
)


-- 酒店属性
-- search_hotel_poi_distance
,tab_dim_distance as (
SELECT
  hotel_id
, '${pt_l0}' as bizday
, cast(hotel_nearest_subway_distance_2 as double)  as  hotel_subway_dist_min
, cast(hotel_nearest_trainstations_distance_2 as double)  as  hotel_trainstation_dist_min
, cast(hotel_nearest_coachstations_distance_2 as double)  as  hotel_coachstation_dist_min
, cast(hotel_nearest_airports_distance_2 as double)  as  hotel_airport_dist_min
, cast(hotel_nearest_venues_distance_2 as double)  as  hotel_venue_dist_min
, cast(hotel_nearest_scenicspots_distance_2 as double)  as  hotel_scenicspot_dist_min
, cast(hotel_nearest_hospitals_distance_2 as double)  as  hotel_hospital_dist_min
, cast(hotel_nearest_universities_distance_2 as double)  as  hotel_university_dist_min
, cast(hotel_nearest_hotpoi_distance_2 as double)  as  hotel_hotpoi_dist_min
, cast(hotel_nearest_subway_score_2 as double)  as  hotel_nearest_subway_score
, cast(hotel_nearest_trainstations_score_2 as double)  as  hotel_nearest_trainstation_score
, cast(hotel_nearest_coachstations_score_2 as double)  as  hotel_nearest_coachstation_score
, cast(hotel_nearest_airports_score_2 as double)  as  hotel_nearest_airport_score
, cast(hotel_nearest_venues_score_2 as double)  as  hotel_nearest_venue_score
, cast(hotel_nearest_scenicspots_score_2 as double)  as  hotel_nearest_scenicspot_score
, cast(hotel_nearest_hospitals_score_2 as double)  as  hotel_nearest_hospital_score
, cast(hotel_nearest_universities_score_2 as double)  as  hotel_nearest_university_score
, cast(hotel_nearest_hotpoi_score_2 as double)  as  hotel_nearest_hotpoi_score
from algo_workspace.search_hotel_poi_distance
where pt=(select max(pt) from algo_workspace.search_hotel_poi_distance where pt <= '${pt_l1}' and pt >= '${pt_l7}')
)



-- dim_hb_com_hotel_df
,tab_dim_hotel as (
SELECT
 hotelno as hotel_id
, '${pt_l0}' as bizday
,brandid as brand_id
,provinceno as provinceno
,cityno as cityno
,countyno as countyno
,trade_area_code as areano
from hz_dw_dwd.dim_hb_com_hotel_df where
pt=(select max(pt) from hz_dw_dwd.dim_hb_com_hotel_df where pt <= '${pt_l1}' and pt >= '${pt_l7}')
)

-- 时间特征
,tab_time as (
select
    bizday
    ,is_holiday as  is_holiday
    ,weekday
from algo_workspace_stand.dim_time_pricing_bizday_fea_y
where year='${year}' and bizday='${pt_l0}'
)


INSERT OVERWRITE TABLE ads_pricing_hotel_day_pred_fea_d PARTITION(pt)
select

concat_ws('@',r1.hotel_id,'${pt_l0}') as hotel_bizday_id

-- ,r1.bizday as bizday
-- ,r1.hotel_id

,a4.occ_1y_htl_lstyr_seq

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
     
,r1.occ_10w_htl_dow_ldh_avg_map
,r1.occ_10w_city_dow_ldh_avg_map

,'${pt_l0}' as pt


from td_fea_strategy r1
-- 原本全为inner join，要求所有特征都必须有。
-- 改为left join，以规则所需特征作为主表。
-- 当特征不全时。规则的结果可作为兜底。

left join otb_fea_lstyr_biz a4
on  r1.hotel_id =a4.hotel_id
and r1.bizday =a4.bizday

left join time_fea_biz a6
on r1.bizday   =a6.bizday

left join td_fea_lstyr b1
on  r1.hotel_id =b1.hotel_id
and r1.bizday =b1.bizday

left join td_fea_occmap b2
on  r1.hotel_id =b2.hotel_id
and r1.bizday =b2.bizday

left join tab_dim_distance c1
on  r1.hotel_id =c1.hotel_id
and r1.bizday =c1.bizday

left join tab_dim_hotel c2
on  r1.hotel_id =c2.hotel_id
and r1.bizday =c2.bizday

left join tab_time d1
on r1.bizday   =d1.bizday



where r1.hotel_id is not null
and r1.bizday is not null;
