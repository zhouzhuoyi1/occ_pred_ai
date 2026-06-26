-- =====================================================
-- 酒店综合特征序列汇总表
-- 将市场价格特征、OTB/OCC数据、历史事件特征等多张表合并
-- dws_trd_pricing_otb_occ_dow_seq_3d_1h_d
-- 关联表 dws_rm_pricing_mktprice_dow_seq_3d_1h_d,
--       dws_traf_pricing_htl_event_dow_seq_3d_1h_d
-- MaxCompute兼容语法
-- =====================================================

WITH
-- 历史同期OTB/OCC数据
otb_occ_dow AS (
    SELECT
        hotel_id,
        bizday,
        cityno,
        areano,
        hotel_inner_grade_id,
        -- 历史同期OTB/OCC特征序列
        remain_hr_96h_seq,
        remain_hr_ts_96h_seq,
        roomcount_dow_htl_96h_seq,
        otb_dow_htl_96h_seq,
        occ_dow_htl_96h_seq,
        roomcount_dow_city_96h_seq,
        otb_dow_city_96h_seq,
        occ_dow_city_96h_seq,
        roomcount_dow_area_96h_seq,
        otb_dow_area_96h_seq,
        occ_dow_area_96h_seq,
        roomcount_dow_city_brandlevel_96h_seq,
        otb_dow_city_brandlevel_96h_seq,
        occ_dow_city_brandlevel_96h_seq,
        roomcount_dow_area_brandlevel_96h_seq,
        otb_dow_area_brandlevel_96h_seq,
        occ_dow_area_brandlevel_96h_seq
    FROM algo_workspace_stand.dws_trd_pricing_otb_occ_dow_seq_3d_1h_d
    WHERE pt = '${n6d}'
),

-- 历史同期价格数据
mktprice_dow AS (
    SELECT
        hotel_id,
        bizday,
        cityno,
        areano,
        hotel_inner_grade_id,
        -- 历史同期价格特征序列
        remain_hr_96h_seq,
        remain_hr_ts_96h_seq,
        rt_mktprice_dow_htl_basicroom_96h_seq,
        rt_mktprice_dow_city_96h_seq,
        rt_mktprice_dow_area_96h_seq,
        rt_mktprice_dow_city_brandlevel_96h_seq,
        rt_mktprice_dow_area_brandlevel_96h_seq
    FROM algo_workspace_stand.dws_rm_pricing_mktprice_dow_seq_3d_1h_d
    WHERE pt = '${n6d}'
),

-- 历史同期事件特征数据
event_dow AS (
    SELECT
        hotel_id,
        bizday,
        cityno,
        areano,
        hotel_inner_grade_id,
        -- 历史同期事件特征序列
        remain_hr_96h_seq,
        remain_hr_ts_96h_seq,
        exp_uv_l3dtr_dow_htl_hr_sum_96h_seq,
        clk_uv_l3dtr_dow_htl_hr_sum_96h_seq,
        exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq,
        clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq,
        exp_uv_l3dtr_dow_htl_hr_sum_city_96h_seq,
        clk_uv_l3dtr_dow_htl_hr_sum_city_96h_seq,
        exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq,
        clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq,
        exp_uv_l3dtr_dow_htl_hr_sum_area_96h_seq,
        clk_uv_l3dtr_dow_htl_hr_sum_area_96h_seq,
        exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq,
        clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq,
        exp_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq,
        clk_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq,
        exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq,
        clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq,
        exp_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq,
        clk_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq,
        exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq,
        clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
    FROM algo_workspace_stand.dws_traf_pricing_htl_event_dow_seq_3d_1h_d
    WHERE pt = '${n6d}'
)

-- =====================================================
-- 主查询：关联所有特征表
-- =====================================================
INSERT OVERWRITE TABLE ads_pricing_hotel_seq_feat_dow_4w_96h_d PARTITION(pt)
SELECT
    CONCAT_WS('@',odow.hotel_id,odow.bizday) as hotel_bizday_id,
    odow.hotel_id,
    odow.bizday,
    odow.cityno,
    odow.areano,
    odow.hotel_inner_grade_id,

    odow.remain_hr_96h_seq,
    odow.remain_hr_ts_96h_seq,

    -- 历史同期OTB/OCC特征序列
    odow.roomcount_dow_htl_96h_seq,
    odow.otb_dow_htl_96h_seq,
    odow.occ_dow_htl_96h_seq,
    odow.roomcount_dow_city_96h_seq,
    odow.otb_dow_city_96h_seq,
    odow.occ_dow_city_96h_seq,
    odow.roomcount_dow_area_96h_seq,
    odow.otb_dow_area_96h_seq,
    odow.occ_dow_area_96h_seq,
    odow.roomcount_dow_city_brandlevel_96h_seq,
    odow.otb_dow_city_brandlevel_96h_seq,
    odow.occ_dow_city_brandlevel_96h_seq,
    odow.roomcount_dow_area_brandlevel_96h_seq,
    odow.otb_dow_area_brandlevel_96h_seq,
    odow.occ_dow_area_brandlevel_96h_seq,

    -- 历史同期价格特征序列
    mpdow.rt_mktprice_dow_htl_basicroom_96h_seq,
    mpdow.rt_mktprice_dow_city_96h_seq,
    mpdow.rt_mktprice_dow_area_96h_seq,
    mpdow.rt_mktprice_dow_city_brandlevel_96h_seq,
    mpdow.rt_mktprice_dow_area_brandlevel_96h_seq,

    -- 历史同期事件特征序列
    edow.exp_uv_l3dtr_dow_htl_hr_sum_96h_seq,
    edow.clk_uv_l3dtr_dow_htl_hr_sum_96h_seq,
    edow.exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq,
    edow.clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq,
    edow.exp_uv_l3dtr_dow_htl_hr_sum_city_96h_seq,
    edow.clk_uv_l3dtr_dow_htl_hr_sum_city_96h_seq,
    edow.exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq,
    edow.clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq,
    edow.exp_uv_l3dtr_dow_htl_hr_sum_area_96h_seq,
    edow.clk_uv_l3dtr_dow_htl_hr_sum_area_96h_seq,
    edow.exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq,
    edow.clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq,
    edow.exp_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq,
    edow.clk_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq,
    edow.exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq,
    edow.clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq,
    edow.exp_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq,
    edow.clk_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq,
    edow.exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq,
    edow.clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq,

    '${n6d}' AS pt

from otb_occ_dow odow
     
LEFT JOIN mktprice_dow mpdow
        ON odow.hotel_id = mpdow.hotel_id
        AND odow.bizday = mpdow.bizday
        AND odow.remain_hr_ts_96h_seq = mpdow.remain_hr_ts_96h_seq

LEFT JOIN event_dow edow
        ON odow.hotel_id = edow.hotel_id
        AND odow.bizday = edow.bizday
        AND odow.remain_hr_ts_96h_seq = edow.remain_hr_ts_96h_seq

where 1=1
and odow.remain_hr_96h_seq is not null
and odow.remain_hr_ts_96h_seq is not null
and odow.roomcount_dow_htl_96h_seq is not null
and odow.otb_dow_htl_96h_seq is not null
and odow.occ_dow_htl_96h_seq is not null
and odow.roomcount_dow_city_96h_seq is not null
and odow.otb_dow_city_96h_seq is not null
and odow.occ_dow_city_96h_seq is not null
and odow.roomcount_dow_area_96h_seq is not null
and odow.otb_dow_area_96h_seq is not null
and odow.occ_dow_area_96h_seq is not null
and odow.roomcount_dow_city_brandlevel_96h_seq is not null
and odow.otb_dow_city_brandlevel_96h_seq is not null
and odow.occ_dow_city_brandlevel_96h_seq is not null
and odow.roomcount_dow_area_brandlevel_96h_seq is not null
and odow.otb_dow_area_brandlevel_96h_seq is not null
and odow.occ_dow_area_brandlevel_96h_seq is not null
and mpdow.rt_mktprice_dow_htl_basicroom_96h_seq is not null
and mpdow.rt_mktprice_dow_city_96h_seq is not null
and mpdow.rt_mktprice_dow_area_96h_seq is not null
and mpdow.rt_mktprice_dow_city_brandlevel_96h_seq is not null
and mpdow.rt_mktprice_dow_area_brandlevel_96h_seq is not null
and edow.exp_uv_l3dtr_dow_htl_hr_sum_96h_seq is not null
and edow.clk_uv_l3dtr_dow_htl_hr_sum_96h_seq is not null
and edow.exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq is not null
and edow.clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq is not null
and edow.exp_uv_l3dtr_dow_htl_hr_sum_city_96h_seq is not null
and edow.clk_uv_l3dtr_dow_htl_hr_sum_city_96h_seq is not null
and edow.exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq is not null
and edow.clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq is not null
and edow.exp_uv_l3dtr_dow_htl_hr_sum_area_96h_seq is not null
and edow.clk_uv_l3dtr_dow_htl_hr_sum_area_96h_seq is not null
and edow.exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq is not null
and edow.clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq is not null
and edow.exp_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq is not null
and edow.clk_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq is not null
and edow.exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq is not null
and edow.clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq is not null
and edow.exp_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq is not null
and edow.clk_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq is not null
and edow.exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq is not null
and edow.clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq is not null
;
