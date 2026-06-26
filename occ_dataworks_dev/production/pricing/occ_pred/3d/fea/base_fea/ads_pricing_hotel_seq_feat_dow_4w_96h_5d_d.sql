--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2026-03-05 11:26:49
--********************************************************************--

INSERT OVERWRITE TABLE ads_pricing_hotel_seq_feat_dow_4w_96h_5d_d PARTITION(pt='${n0d}')
select 
  hotel_bizday_id
, hotel_id
, bizday
, cityno
, areano
, hotel_inner_grade_id
, remain_hr_96h_seq
, remain_hr_ts_96h_seq
, roomcount_dow_htl_96h_seq
, otb_dow_htl_96h_seq
, occ_dow_htl_96h_seq
, roomcount_dow_city_96h_seq
, otb_dow_city_96h_seq
, occ_dow_city_96h_seq
, roomcount_dow_area_96h_seq
, otb_dow_area_96h_seq
, occ_dow_area_96h_seq
, roomcount_dow_city_brandlevel_96h_seq
, otb_dow_city_brandlevel_96h_seq
, occ_dow_city_brandlevel_96h_seq
, roomcount_dow_area_brandlevel_96h_seq
, otb_dow_area_brandlevel_96h_seq
, occ_dow_area_brandlevel_96h_seq
, rt_mktprice_dow_htl_basicroom_96h_seq
, rt_mktprice_dow_city_96h_seq
, rt_mktprice_dow_area_96h_seq
, rt_mktprice_dow_city_brandlevel_96h_seq
, rt_mktprice_dow_area_brandlevel_96h_seq
, exp_uv_l3dtr_dow_htl_hr_sum_96h_seq
, clk_uv_l3dtr_dow_htl_hr_sum_96h_seq
, exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq
, clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq
, exp_uv_l3dtr_dow_htl_hr_sum_city_96h_seq
, clk_uv_l3dtr_dow_htl_hr_sum_city_96h_seq
, exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq
, clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq
, exp_uv_l3dtr_dow_htl_hr_sum_area_96h_seq
, clk_uv_l3dtr_dow_htl_hr_sum_area_96h_seq
, exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq
, clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq
, exp_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
, clk_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
, exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
, clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
, exp_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
, clk_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
, exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
, clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
from algo_workspace_stand.ads_pricing_hotel_seq_feat_dow_4w_96h_d
where pt BETWEEN '${n0d}' and'${n5d}';