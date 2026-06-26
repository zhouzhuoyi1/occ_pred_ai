--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2026-01-27 11:02:28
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
-- 56seq
-- dws_traf_pricing_htl_all_fea_3d_d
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
rt_mktprice_l0d_htl_basicroom_final
rt_mktprice_l0d_htl_basicroom_circle_final


-- dws_trd_pricing_otb_occ_dow_4w_1h_d
occ_4w_htl_dow_ldh_avg
occ_4w_htl_dow_ldh_fewrm_ord_avg
occ_4w_htl_dow_ldh_multirm_ord_avg
occ_remain_4w_htl_dow_ldh_avg
occ_remain_4w_htl_dow_ldh_fewrm_ord_avg
occ_remain_4w_htl_dow_ldh_multirm_ord_avg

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
select
  hotel_id
, bizday_final
, bizday_begain
, remain_hr
, exp_uv_l3dtr_htl_hr_sum_seq
, clk_uv_l3dtr_htl_hr_sum_seq
, exp_uv_ord_prob_l3dtr_htl_hr_sum_seq
, clk_uv_ord_prob_l3dtr_htl_hr_sum_seq
, exp_uv_rtd_htl_hr_sum_seq
, clk_uv_rtd_htl_hr_sum_seq
, exp_uv_ord_prob_rtd_htl_hr_sum_seq
, clk_uv_ord_prob_rtd_htl_hr_sum_seq
from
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
    from algo_workspace_stand.dws_traf_pricing_htl_all_fea_3d_d
    where pt between '${pt_l56}' and '${pt_l1}'
    -- and hotel_id='9029805'
  ) a
) b
where bizday_final='${pt_l1}'
and size(split(bizday_seq, ';'))=56
and remain_hr between 0 and 25
)


-- select count(1)/26 from event_fea_biz; --12363

-- dws_trd_pricing_otb_occ_biz_3d_1h_d
--
-- occ_cur_htl
-- occ_cur_htl_fewrm_ord
-- occ_cur_htl_multirm_ord
-- occ_remain_cur_htl
-- occ_remain_cur_htl_fewrm_ord
-- occ_remain_cur_htl_multirm_ord
,otb_fea_biz as (
select
hotel_id
, bizday_final
, bizday_begain
, remain_hr
, occ_cur_htl_seq
, occ_cur_htl_fewrm_ord_seq
, occ_cur_htl_multirm_ord_seq
, occ_remain_cur_htl_seq
, occ_remain_cur_htl_fewrm_ord_seq
, occ_remain_cur_htl_multirm_ord_seq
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

    from algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d
    where pt between '${pt_l56}' and '${pt_l1}'
    -- and hotel_id='9029805'
    ) a
    ) b
where bizday_final='${pt_l1}'
and size (split(bizday_seq, ';'))=56
and remain_hr between 0 and 24
)

-- select count(1)/25 from otb_fea_biz; -- 13377

-- dws_rm_pricing_mktprice_biz_1h_d
--
-- rt_mktprice_cur_htl_basicroom
-- rt_mktprice_cur_htl_basicroom_circle
-- rt_mktprice_l0d_htl_basicroom_final
-- rt_mktprice_l0d_htl_basicroom_circle_final

,price_fea_biz as (
select
hotel_id
, bizday_final
, bizday_begain
, remain_hr
, rt_mktprice_cur_htl_basicroom_seq
, rt_mktprice_cur_htl_basicroom_circle_seq
, rt_mktprice_l0d_htl_basicroom_final_seq
, rt_mktprice_l0d_htl_basicroom_circle_final_seq
from
    (
    select
          hotel_id
        , bizday as bizday_final
        , min (bizday) OVER (PARTITION BY hotel_id, remain_hr) as bizday_begain
        , remain_hr
        , concat_ws(';', COLLECT_LIST(COALESCE (cast (round(rt_mktprice_cur_htl_basicroom, 4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as rt_mktprice_cur_htl_basicroom_seq
        , concat_ws(';', COLLECT_LIST(COALESCE (cast (round(rt_mktprice_cur_htl_basicroom_circle, 4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as rt_mktprice_cur_htl_basicroom_circle_seq
        , concat_ws(';', COLLECT_LIST(COALESCE (cast (round(rt_mktprice_l0d_htl_basicroom_final, 4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as rt_mktprice_l0d_htl_basicroom_final_seq
        , concat_ws(';', COLLECT_LIST(COALESCE (cast (round(rt_mktprice_l0d_htl_basicroom_circle_final, 4) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as rt_mktprice_l0d_htl_basicroom_circle_final_seq

        , concat_ws(';', COLLECT_LIST(cast (bizday as string)) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as bizday_seq
    from
    (
    select
    hotel_id
        , bizday
        , remain_hr
        , rt_mktprice_cur_htl_basicroom
        , rt_mktprice_cur_htl_basicroom_circle
        , rt_mktprice_l0d_htl_basicroom_final
        , rt_mktprice_l0d_htl_basicroom_circle_final
    from algo_workspace_stand.dws_rm_pricing_mktprice_biz_1h_d
    where pt between '${pt_l56}' and '${pt_l1}'
    -- and hotel_id='9029805'
    ) a
    ) b
where bizday_final='${pt_l1}'
and size (split(bizday_seq, ';'))=56
and remain_hr between 0 and 24
)

-- select count(1)/25 from price_fea_biz; -- 11979


-- dws_trd_pricing_otb_occ_dow_4w_1h_d
--
-- occ_4w_htl_dow_ldh_avg
-- occ_4w_htl_dow_ldh_fewrm_ord_avg
-- occ_4w_htl_dow_ldh_multirm_ord_avg
-- occ_remain_4w_htl_dow_ldh_avg
-- occ_remain_4w_htl_dow_ldh_fewrm_ord_avg
-- occ_remain_4w_htl_dow_ldh_multirm_ord_avg


,otb_fea_dow_biz as (
select
  hotel_id
, bizday_final
, bizday_begain
, remain_hr
, occ_4w_htl_dow_ldh_avg_seq
, occ_4w_htl_dow_ldh_fewrm_ord_avg_seq
, occ_4w_htl_dow_ldh_multirm_ord_avg_seq
, occ_remain_4w_htl_dow_ldh_avg_seq
, occ_remain_4w_htl_dow_ldh_fewrm_ord_avg_seq
, occ_remain_4w_htl_dow_ldh_multirm_ord_avg_seq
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
    from algo_workspace_stand.dws_trd_pricing_otb_occ_dow_4w_1h_d
    where pt between '${pt_l56}' and '${pt_l1}'
    -- and hotel_id='9029805'
    ) a
    ) b
where bizday_final='${pt_l1}'
and size (split(bizday_seq, ';'))=56
and remain_hr between 0 and 24
)

-- select count(1)/25 from otb_fea_dow_biz; --13201

INSERT OVERWRITE TABLE ads_pricing_hotel_day_hour_pred_fea_d PARTITION(pt)
select
 concat_ws('@',a1.hotel_id,'${pt_l0}',cast(cast(a1.remain_hr as int) as string)) as hotel_bizday_hour_id
,concat_ws('@',a1.hotel_id,'${pt_l0}') as hotel_bizday_id

-- ,a1.bizday_final as bizday
-- ,a1.hotel_id
-- ,a1.remain_hr

,a2.exp_uv_l3dtr_htl_hr_sum_seq
,a2.clk_uv_l3dtr_htl_hr_sum_seq
,a2.exp_uv_ord_prob_l3dtr_htl_hr_sum_seq
,a2.clk_uv_ord_prob_l3dtr_htl_hr_sum_seq
,a2.exp_uv_rtd_htl_hr_sum_seq
,a2.clk_uv_rtd_htl_hr_sum_seq
,a2.exp_uv_ord_prob_rtd_htl_hr_sum_seq
,a2.clk_uv_ord_prob_rtd_htl_hr_sum_seq

,a1.occ_cur_htl_seq
,a1.occ_cur_htl_fewrm_ord_seq
,a1.occ_cur_htl_multirm_ord_seq
,a1.occ_remain_cur_htl_seq
,a1.occ_remain_cur_htl_fewrm_ord_seq
,a1.occ_remain_cur_htl_multirm_ord_seq

,a3.rt_mktprice_cur_htl_basicroom_seq
,a3.rt_mktprice_cur_htl_basicroom_circle_seq
,a3.rt_mktprice_l0d_htl_basicroom_final_seq
,a3.rt_mktprice_l0d_htl_basicroom_circle_final_seq


,a5.occ_4w_htl_dow_ldh_avg_seq
,a5.occ_4w_htl_dow_ldh_fewrm_ord_avg_seq
,a5.occ_4w_htl_dow_ldh_multirm_ord_avg_seq
,a5.occ_remain_4w_htl_dow_ldh_avg_seq
,a5.occ_remain_4w_htl_dow_ldh_fewrm_ord_avg_seq
,a5.occ_remain_4w_htl_dow_ldh_multirm_ord_avg_seq
,'${pt_l0}' as pt


from otb_fea_biz a1

left join event_fea_biz a2
on  a1.hotel_id =a2.hotel_id
and a1.bizday_final   =a2.bizday_final
and a1.remain_hr=a2.remain_hr-1

left join price_fea_biz a3
on  a1.hotel_id =a3.hotel_id
and a1.bizday_final   =a3.bizday_final
and a1.remain_hr=a3.remain_hr

left join otb_fea_dow_biz a5
on  a1.hotel_id =a5.hotel_id
and a1.bizday_final   =a5.bizday_final
and a1.remain_hr=a5.remain_hr

where a1.hotel_id is not null
and a1.bizday_final is not null
and  a1.remain_hr is not null
;

