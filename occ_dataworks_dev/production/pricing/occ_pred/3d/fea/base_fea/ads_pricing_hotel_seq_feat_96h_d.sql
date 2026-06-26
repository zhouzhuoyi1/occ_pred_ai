-- =====================================================
-- 酒店综合特征序列汇总表
-- 将市场价格特征、OTB/OCC数据、历史事件特征等多张表合并
-- 主表：dws_rm_pricing_mktprice_seq_3d_1h_d
-- 关联表：dws_trd_pricing_otb_occ_seq_3d_1h_d, dws_trd_pricing_otb_occ_dow_seq_3d_1h_d,
--       dws_rm_pricing_mktprice_dow_seq_3d_1h_d, dws_traf_pricing_htl_event_seq_3d_1h_d,
--       dws_traf_pricing_htl_event_dow_seq_3d_1h_d
-- MaxCompute兼容语法
-- =====================================================

WITH
-- 主表数据
main_data AS (
    SELECT
        hotel_id,
        bizday,
        cityno,
        areano,
        hotel_inner_grade_id,
        -- 价格特征序列
        remain_hr_96h_seq,
        remain_hr_ts_96h_seq,
        rt_mktprice_cur_htl_basicroom_96h_seq,
        rt_mktprice_cur_city_96h_seq,
        rt_mktprice_cur_area_96h_seq,
        rt_mktprice_cur_city_brandlevel_96h_seq,
        rt_mktprice_cur_area_brandlevel_96h_seq
    FROM algo_workspace_stand.dws_rm_pricing_mktprice_seq_3d_1h_d
    WHERE pt = '${p1d}'
),

-- 当期OTB/OCC数据
otb_occ_current AS (
    SELECT
        hotel_id,
        bizday,
        cityno,
        areano,
        hotel_inner_grade_id,
        -- OTB/OCC特征序列
        remain_hr_96h_seq,
        remain_hr_ts_96h_seq,
        roomcount_cur_htl_96h_seq,
        otb_cur_htl_96h_seq,
        occ_cur_htl_96h_seq,
        roomcount_cur_city_96h_seq,
        otb_cur_city_96h_seq,
        occ_cur_city_96h_seq,
        roomcount_cur_area_96h_seq,
        otb_cur_area_96h_seq,
        occ_cur_area_96h_seq,
        roomcount_cur_city_brandlevel_96h_seq,
        otb_cur_city_brandlevel_96h_seq,
        occ_cur_city_brandlevel_96h_seq,
        roomcount_cur_area_brandlevel_96h_seq,
        otb_cur_area_brandlevel_96h_seq,
        occ_cur_area_brandlevel_96h_seq
    FROM algo_workspace_stand.dws_trd_pricing_otb_occ_seq_3d_1h_d
    WHERE pt = '${p1d}'
),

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
    WHERE pt = '${p1d}'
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
    WHERE pt = '${p1d}'
),

-- 当期事件特征数据
event_current AS (
    SELECT
        hotel_id,
        bizday,
        cityno,
        areano,
        hotel_inner_grade_id,
        -- 当期事件特征序列
        remain_hr_96h_seq,
        remain_hr_ts_96h_seq,
        exp_uv_l3dtr_htl_hr_sum_96h_seq,
        clk_uv_l3dtr_htl_hr_sum_96h_seq,
        exp_uv_ord_prob_l3dtr_htl_hr_sum_96h_seq,
        clk_uv_ord_prob_l3dtr_htl_hr_sum_96h_seq,
        exp_uv_l3dtr_htl_hr_sum_city_96h_seq,
        clk_uv_l3dtr_htl_hr_sum_city_96h_seq,
        exp_uv_ord_prob_l3dtr_htl_hr_sum_city_96h_seq,
        clk_uv_ord_prob_l3dtr_htl_hr_sum_city_96h_seq,
        exp_uv_l3dtr_htl_hr_sum_area_96h_seq,
        clk_uv_l3dtr_htl_hr_sum_area_96h_seq,
        exp_uv_ord_prob_l3dtr_htl_hr_sum_area_96h_seq,
        clk_uv_ord_prob_l3dtr_htl_hr_sum_area_96h_seq,
        exp_uv_l3dtr_htl_hr_sum_city_brandlevel_96h_seq,
        clk_uv_l3dtr_htl_hr_sum_city_brandlevel_96h_seq,
        exp_uv_ord_prob_l3dtr_htl_hr_sum_city_brandlevel_96h_seq,
        clk_uv_ord_prob_l3dtr_htl_hr_sum_city_brandlevel_96h_seq,
        exp_uv_l3dtr_htl_hr_sum_area_brandlevel_96h_seq,
        clk_uv_l3dtr_htl_hr_sum_area_brandlevel_96h_seq,
        exp_uv_ord_prob_l3dtr_htl_hr_sum_area_brandlevel_96h_seq,
        clk_uv_ord_prob_l3dtr_htl_hr_sum_area_brandlevel_96h_seq
    FROM algo_workspace_stand.dws_traf_pricing_htl_event_seq_3d_1h_d
    WHERE pt = '${p1d}'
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
    WHERE pt = '${p1d}'
)

-- =====================================================
-- 主查询：关联所有特征表
-- =====================================================
INSERT OVERWRITE TABLE ads_pricing_hotel_seq_feat_96h_d PARTITION(pt)
SELECT
    CONCAT_WS('@',m.hotel_id,m.bizday) as hotel_bizday_id,
    m.hotel_id,
    m.bizday,
    m.cityno,
    m.areano,
    m.hotel_inner_grade_id,

    -- 价格特征序列（主表）
    m.remain_hr_96h_seq,
    m.remain_hr_ts_96h_seq,
    m.rt_mktprice_cur_htl_basicroom_96h_seq,
    m.rt_mktprice_cur_city_96h_seq,
    m.rt_mktprice_cur_area_96h_seq,
    m.rt_mktprice_cur_city_brandlevel_96h_seq,
    m.rt_mktprice_cur_area_brandlevel_96h_seq,

    -- 当期OTB/OCC特征序列
    ocurr.roomcount_cur_htl_96h_seq,
    ocurr.otb_cur_htl_96h_seq,
    ocurr.occ_cur_htl_96h_seq,
    ocurr.roomcount_cur_city_96h_seq,
    ocurr.otb_cur_city_96h_seq,
    ocurr.occ_cur_city_96h_seq,
    ocurr.roomcount_cur_area_96h_seq,
    ocurr.otb_cur_area_96h_seq,
    ocurr.occ_cur_area_96h_seq,
    ocurr.roomcount_cur_city_brandlevel_96h_seq,
    ocurr.otb_cur_city_brandlevel_96h_seq,
    ocurr.occ_cur_city_brandlevel_96h_seq,
    ocurr.roomcount_cur_area_brandlevel_96h_seq,
    ocurr.otb_cur_area_brandlevel_96h_seq,
    ocurr.occ_cur_area_brandlevel_96h_seq,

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

    -- 当期事件特征序列
    ecurr.exp_uv_l3dtr_htl_hr_sum_96h_seq,
    ecurr.clk_uv_l3dtr_htl_hr_sum_96h_seq,
    ecurr.exp_uv_ord_prob_l3dtr_htl_hr_sum_96h_seq,
    ecurr.clk_uv_ord_prob_l3dtr_htl_hr_sum_96h_seq,
    ecurr.exp_uv_l3dtr_htl_hr_sum_city_96h_seq,
    ecurr.clk_uv_l3dtr_htl_hr_sum_city_96h_seq,
    ecurr.exp_uv_ord_prob_l3dtr_htl_hr_sum_city_96h_seq,
    ecurr.clk_uv_ord_prob_l3dtr_htl_hr_sum_city_96h_seq,
    ecurr.exp_uv_l3dtr_htl_hr_sum_area_96h_seq,
    ecurr.clk_uv_l3dtr_htl_hr_sum_area_96h_seq,
    ecurr.exp_uv_ord_prob_l3dtr_htl_hr_sum_area_96h_seq,
    ecurr.clk_uv_ord_prob_l3dtr_htl_hr_sum_area_96h_seq,
    ecurr.exp_uv_l3dtr_htl_hr_sum_city_brandlevel_96h_seq,
    ecurr.clk_uv_l3dtr_htl_hr_sum_city_brandlevel_96h_seq,
    ecurr.exp_uv_ord_prob_l3dtr_htl_hr_sum_city_brandlevel_96h_seq,
    ecurr.clk_uv_ord_prob_l3dtr_htl_hr_sum_city_brandlevel_96h_seq,
    ecurr.exp_uv_l3dtr_htl_hr_sum_area_brandlevel_96h_seq,
    ecurr.clk_uv_l3dtr_htl_hr_sum_area_brandlevel_96h_seq,
    ecurr.exp_uv_ord_prob_l3dtr_htl_hr_sum_area_brandlevel_96h_seq,
    ecurr.clk_uv_ord_prob_l3dtr_htl_hr_sum_area_brandlevel_96h_seq,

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

    '${p1d}' AS pt
FROM main_data m
         LEFT JOIN otb_occ_current ocurr
                   ON m.hotel_id = ocurr.hotel_id
                       AND m.bizday = ocurr.bizday
                       AND m.remain_hr_ts_96h_seq = ocurr.remain_hr_ts_96h_seq
         LEFT JOIN otb_occ_dow odow
                   ON m.hotel_id = odow.hotel_id
                       AND m.bizday = odow.bizday
                       AND m.remain_hr_ts_96h_seq = odow.remain_hr_ts_96h_seq
         LEFT JOIN mktprice_dow mpdow
                   ON m.hotel_id = mpdow.hotel_id
                       AND m.bizday = mpdow.bizday
                       AND m.remain_hr_ts_96h_seq = mpdow.remain_hr_ts_96h_seq
         LEFT JOIN event_current ecurr
                   ON m.hotel_id = ecurr.hotel_id
                       AND m.bizday = ecurr.bizday
                       AND m.remain_hr_ts_96h_seq = ecurr.remain_hr_ts_96h_seq
         LEFT JOIN event_dow edow
                   ON m.hotel_id = edow.hotel_id
                       AND m.bizday = edow.bizday
                       AND m.remain_hr_ts_96h_seq = edow.remain_hr_ts_96h_seq
;
-- 错了错了 pt和bizday要对齐。dow和cur分开。
