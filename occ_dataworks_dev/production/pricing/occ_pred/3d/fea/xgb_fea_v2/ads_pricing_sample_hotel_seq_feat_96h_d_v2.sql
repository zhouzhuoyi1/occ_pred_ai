WITH
mktprice_current AS (
    SELECT
        hotel_id,
        bizday,
        remain_hr_ts_96h_seq as snap_1152_seq__event_unix_time, 
        rt_mktprice_cur_htl_basicroom_96h_seq as snap_1152_seq__base_price,
        rt_mktprice_cur_area_brandlevel_96h_seq as snap_1152_seq__base_price_avg_area_grade

    FROM algo_workspace_stand.dws_rm_pricing_mktprice_seq_3d_1h_d
    WHERE pt = '${p1d}'
    and size(SPLIT(remain_hr_ts_96h_seq,';'))=97
    and size(SPLIT(rt_mktprice_cur_htl_basicroom_96h_seq,';'))=97
    and size(SPLIT(rt_mktprice_cur_area_brandlevel_96h_seq,';'))=97

),

-- 当期OTB/OCC数据
otb_occ_current AS (
    SELECT
        hotel_id,
        bizday,
        remain_hr_ts_96h_seq as real_1152_seq__event_unix_time,
        remain_hr_ts_96h_seq as snap_1152_seq__event_unix_time,
        roomcount_cur_htl_96h_seq as snap_1152_seq__room_count,
        otb_cur_htl_96h_seq as real_1152_seq__room_day_rt,

        roomcount_cur_area_96h_seq as snap_1152_seq__room_count_area,
        otb_cur_area_96h_seq as snap_1152_seq__room_day_area

    FROM algo_workspace_stand.dws_trd_pricing_otb_occ_seq_3d_1h_d
    WHERE pt = '${p1d}'
    and size(SPLIT(remain_hr_ts_96h_seq,';'))=97
    and size(SPLIT(roomcount_cur_htl_96h_seq,';'))=97
    and size(SPLIT(otb_cur_htl_96h_seq,';'))=97
),



-- 当期事件特征数据
event_current AS (
    SELECT
        hotel_id,
        bizday,
        remain_hr_ts_96h_seq as snap_1152_seq__event_unix_time,
        exp_uv_l3dtr_htl_hr_sum_96h_seq as snap_1152_seq__exposure_uv,
        clk_uv_l3dtr_htl_hr_sum_96h_seq as snap_1152_seq__click_uv,
        exp_uv_ord_prob_l3dtr_htl_hr_sum_96h_seq as snap_1152_seq__exposure_order_prob,
        clk_uv_ord_prob_l3dtr_htl_hr_sum_96h_seq as snap_1152_seq__click_order_prob

    FROM algo_workspace_stand.dws_traf_pricing_htl_event_seq_3d_1h_d
    WHERE pt = '${p1d}'
    and size(SPLIT(remain_hr_ts_96h_seq,';'))=97
    and size(SPLIT(exp_uv_l3dtr_htl_hr_sum_96h_seq,';'))=97
    and size(SPLIT(clk_uv_l3dtr_htl_hr_sum_96h_seq,';'))=97
    and size(SPLIT(exp_uv_ord_prob_l3dtr_htl_hr_sum_96h_seq,';'))=97
    and size(SPLIT(clk_uv_ord_prob_l3dtr_htl_hr_sum_96h_seq,';'))=97
),

dow_seq as (
SELECT 
 hotel_id
,bizday
,cityno
,areano
,hotel_inner_grade_id
,remain_hr_96h_seq
,remain_hr_ts_96h_seq
,roomcount_dow_htl_96h_seq
,otb_dow_htl_96h_seq
,occ_dow_htl_96h_seq
,roomcount_dow_city_96h_seq
,otb_dow_city_96h_seq
,occ_dow_city_96h_seq
,roomcount_dow_area_96h_seq
,otb_dow_area_96h_seq
,occ_dow_area_96h_seq
,roomcount_dow_city_brandlevel_96h_seq
,otb_dow_city_brandlevel_96h_seq
,occ_dow_city_brandlevel_96h_seq
,roomcount_dow_area_brandlevel_96h_seq
,otb_dow_area_brandlevel_96h_seq
,occ_dow_area_brandlevel_96h_seq
,rt_mktprice_dow_htl_basicroom_96h_seq
,rt_mktprice_dow_city_96h_seq
,rt_mktprice_dow_area_96h_seq
,rt_mktprice_dow_city_brandlevel_96h_seq
,rt_mktprice_dow_area_brandlevel_96h_seq
,exp_uv_l3dtr_dow_htl_hr_sum_96h_seq
,clk_uv_l3dtr_dow_htl_hr_sum_96h_seq
,exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq
,clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq
,exp_uv_l3dtr_dow_htl_hr_sum_city_96h_seq
,clk_uv_l3dtr_dow_htl_hr_sum_city_96h_seq
,exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq
,clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq
,exp_uv_l3dtr_dow_htl_hr_sum_area_96h_seq
,clk_uv_l3dtr_dow_htl_hr_sum_area_96h_seq
,exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq
,clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq
,exp_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
,clk_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
,exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
,clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
,exp_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
,clk_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
,exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
,clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
,pt

from algo_workspace_stand.ads_pricing_hotel_seq_feat_dow_4w_96h_d
WHERE pt = '${p1d}'
and size(split(remain_hr_96h_seq,';'))=97
and size(split(remain_hr_ts_96h_seq,';'))=97
and size(split(roomcount_dow_htl_96h_seq,';'))=97
and size(split(otb_dow_htl_96h_seq,';'))=97
and size(split(occ_dow_htl_96h_seq,';'))=97
and size(split(roomcount_dow_city_96h_seq,';'))=97
and size(split(otb_dow_city_96h_seq,';'))=97
and size(split(occ_dow_city_96h_seq,';'))=97
and size(split(roomcount_dow_area_96h_seq,';'))=97
and size(split(otb_dow_area_96h_seq,';'))=97
and size(split(occ_dow_area_96h_seq,';'))=97
and size(split(roomcount_dow_city_brandlevel_96h_seq,';'))=97
and size(split(otb_dow_city_brandlevel_96h_seq,';'))=97
and size(split(occ_dow_city_brandlevel_96h_seq,';'))=97
and size(split(roomcount_dow_area_brandlevel_96h_seq,';'))=97
and size(split(otb_dow_area_brandlevel_96h_seq,';'))=97
and size(split(occ_dow_area_brandlevel_96h_seq,';'))=97
and size(split(rt_mktprice_dow_htl_basicroom_96h_seq,';'))=97
and size(split(rt_mktprice_dow_city_96h_seq,';'))=97
and size(split(rt_mktprice_dow_area_96h_seq,';'))=97
and size(split(rt_mktprice_dow_city_brandlevel_96h_seq,';'))=97
and size(split(rt_mktprice_dow_area_brandlevel_96h_seq,';'))=97
and size(split(exp_uv_l3dtr_dow_htl_hr_sum_96h_seq,';'))=97
and size(split(clk_uv_l3dtr_dow_htl_hr_sum_96h_seq,';'))=97
and size(split(exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq,';'))=97
and size(split(clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq,';'))=97
and size(split(exp_uv_l3dtr_dow_htl_hr_sum_city_96h_seq,';'))=97
and size(split(clk_uv_l3dtr_dow_htl_hr_sum_city_96h_seq,';'))=97
and size(split(exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq,';'))=97
and size(split(clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq,';'))=97
and size(split(exp_uv_l3dtr_dow_htl_hr_sum_area_96h_seq,';'))=97
and size(split(clk_uv_l3dtr_dow_htl_hr_sum_area_96h_seq,';'))=97
and size(split(exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq,';'))=97
and size(split(clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq,';'))=97
and size(split(exp_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq,';'))=97
and size(split(clk_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq,';'))=97
and size(split(exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq,';'))=97
and size(split(clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq,';'))=97
and size(split(exp_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq,';'))=97
and size(split(clk_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq,';'))=97
and size(split(exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq,';'))=97
and size(split(clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq,';'))=97
)

-- =====================================================
-- 主查询：关联所有特征表
-- =====================================================
INSERT OVERWRITE TABLE ads_pricing_sample_hotel_seq_feat_96h_d_v2 PARTITION(pt)
SELECT
 m.hotel_id
,m.bizday
,m.cityno
,m.areano
,m.hotel_inner_grade_id
,m.remain_hr_96h_seq
,m.remain_hr_ts_96h_seq
,m.roomcount_dow_htl_96h_seq
,m.otb_dow_htl_96h_seq
,m.occ_dow_htl_96h_seq
,m.roomcount_dow_city_96h_seq
,m.otb_dow_city_96h_seq
,m.occ_dow_city_96h_seq
,m.roomcount_dow_area_96h_seq
,m.otb_dow_area_96h_seq
,m.occ_dow_area_96h_seq
,m.roomcount_dow_city_brandlevel_96h_seq
,m.otb_dow_city_brandlevel_96h_seq
,m.occ_dow_city_brandlevel_96h_seq
,m.roomcount_dow_area_brandlevel_96h_seq
,m.otb_dow_area_brandlevel_96h_seq
,m.occ_dow_area_brandlevel_96h_seq
,m.rt_mktprice_dow_htl_basicroom_96h_seq
,m.rt_mktprice_dow_city_96h_seq
,m.rt_mktprice_dow_area_96h_seq
,m.rt_mktprice_dow_city_brandlevel_96h_seq
,m.rt_mktprice_dow_area_brandlevel_96h_seq
,m.exp_uv_l3dtr_dow_htl_hr_sum_96h_seq
,m.clk_uv_l3dtr_dow_htl_hr_sum_96h_seq
,m.exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq
,m.clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq
,m.exp_uv_l3dtr_dow_htl_hr_sum_city_96h_seq
,m.clk_uv_l3dtr_dow_htl_hr_sum_city_96h_seq
,m.exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq
,m.clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq
,m.exp_uv_l3dtr_dow_htl_hr_sum_area_96h_seq
,m.clk_uv_l3dtr_dow_htl_hr_sum_area_96h_seq
,m.exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq
,m.clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq
,m.exp_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
,m.clk_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
,m.exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
,m.clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
,m.exp_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
,m.clk_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
,m.exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
,m.clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq

,ocurr.snap_1152_seq__event_unix_time
,ocurr.real_1152_seq__event_unix_time
,ocurr.snap_1152_seq__room_count
,ocurr.real_1152_seq__room_day_rt

,pcurr.snap_1152_seq__base_price
,pcurr.snap_1152_seq__base_price_avg_area_grade

,ecurr.snap_1152_seq__exposure_uv
,ecurr.snap_1152_seq__click_uv
,ecurr.snap_1152_seq__exposure_order_prob
,ecurr.snap_1152_seq__click_order_prob

,ocurr.snap_1152_seq__room_count_area
,ocurr.snap_1152_seq__room_day_area
,'${p1d}' AS pt
FROM dow_seq m

         LEFT JOIN otb_occ_current ocurr
                   ON m.hotel_id = ocurr.hotel_id
                       AND m.bizday = ocurr.bizday

         LEFT JOIN event_current ecurr
                   ON m.hotel_id = ecurr.hotel_id
                       AND m.bizday = ecurr.bizday

         LEFT JOIN mktprice_current pcurr
                   ON m.hotel_id = pcurr.hotel_id
                       AND m.bizday = pcurr.bizday

;
