--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2026-03-12 15:34:15
--********************************************************************--
INSERT OVERWRITE table dws_sample_pricing_callback_log_occ_pred_tft_v1_fg_d partition(pt='${pt}')

SELECT
     SPLIT(itemid,'@')[0] as hotel_id,
     SPLIT(itemid,'@')[1] as bizday,
     cast(SPLIT(itemid,'@')[2] as int) as remain_hr,
     itemid,request_time,`model`,module,ds,hh,mm

    -- ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"3d_ago_start_ts"')],'[\"]','') as 3d_ago_start_ts
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"areano"')],'[\"]','') as areano
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"brand_id"')],'[\"]','') as brand_id
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"cityno"')],'[\"]','') as cityno
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"clk_uv_l3dtr_htl_hr_sum"')],'[\"]','') as clk_uv_l3dtr_htl_hr_sum
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"clk_uv_l3dtr_htl_hr_sum_seq"')],'[\"]','') as clk_uv_l3dtr_htl_hr_sum_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"clk_uv_ord_prob_l3dtr_htl_hr_sum"')],'[\"]','') as clk_uv_ord_prob_l3dtr_htl_hr_sum
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"clk_uv_ord_prob_l3dtr_htl_hr_sum_seq"')],'[\"]','') as clk_uv_ord_prob_l3dtr_htl_hr_sum_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"clk_uv_ord_prob_rtd_htl_hr_sum_seq"')],'[\"]','') as clk_uv_ord_prob_rtd_htl_hr_sum_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"clk_uv_rtd_htl_hr_sum_seq"')],'[\"]','') as clk_uv_rtd_htl_hr_sum_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"countyno"')],'[\"]','') as countyno
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"exp_uv_l3dtr_htl_hr_sum"')],'[\"]','') as exp_uv_l3dtr_htl_hr_sum
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"exp_uv_l3dtr_htl_hr_sum_seq"')],'[\"]','') as exp_uv_l3dtr_htl_hr_sum_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"exp_uv_ord_prob_l3dtr_htl_hr_sum"')],'[\"]','') as exp_uv_ord_prob_l3dtr_htl_hr_sum
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"exp_uv_ord_prob_l3dtr_htl_hr_sum_seq"')],'[\"]','') as exp_uv_ord_prob_l3dtr_htl_hr_sum_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"exp_uv_ord_prob_rtd_htl_hr_sum_seq"')],'[\"]','') as exp_uv_ord_prob_rtd_htl_hr_sum_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"exp_uv_rtd_htl_hr_sum_seq"')],'[\"]','') as exp_uv_rtd_htl_hr_sum_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"hotel_airport_dist_min"')],'[\"]','') as hotel_airport_dist_min
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"hotel_coachstation_dist_min"')],'[\"]','') as hotel_coachstation_dist_min
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"hotel_hospital_dist_min"')],'[\"]','') as hotel_hospital_dist_min
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"hotel_hotpoi_dist_min"')],'[\"]','') as hotel_hotpoi_dist_min
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"hotel_nearest_airport_score"')],'[\"]','') as hotel_nearest_airport_score
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"hotel_nearest_coachstation_score"')],'[\"]','') as hotel_nearest_coachstation_score
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"hotel_nearest_hospital_score"')],'[\"]','') as hotel_nearest_hospital_score
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"hotel_nearest_hotpoi_score"')],'[\"]','') as hotel_nearest_hotpoi_score
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"hotel_nearest_scenicspot_score"')],'[\"]','') as hotel_nearest_scenicspot_score
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"hotel_nearest_subway_score"')],'[\"]','') as hotel_nearest_subway_score
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"hotel_nearest_trainstation_score"')],'[\"]','') as hotel_nearest_trainstation_score
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"hotel_nearest_university_score"')],'[\"]','') as hotel_nearest_university_score
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"hotel_nearest_venue_score"')],'[\"]','') as hotel_nearest_venue_score
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"hotel_scenicspot_dist_min"')],'[\"]','') as hotel_scenicspot_dist_min
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"hotel_subway_dist_min"')],'[\"]','') as hotel_subway_dist_min
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"hotel_trainstation_dist_min"')],'[\"]','') as hotel_trainstation_dist_min
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"hotel_university_dist_min"')],'[\"]','') as hotel_university_dist_min
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"hotel_venue_dist_min"')],'[\"]','') as hotel_venue_dist_min
    ,cast(REGEXP_REPLACE(values_array[-1+array_position(names_array,'"is_holiday"')],'[\"]','') as int) as is_holiday
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"is_holiday_seq"')],'[\"]','') as is_holiday_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm0"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm0
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm1"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm1
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm10"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm10
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm11"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm11
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm12"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm12
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm13"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm13
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm14"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm14
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm15"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm15
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm16"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm16
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm17"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm17
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm18"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm18
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm19"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm19
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm2"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm2
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm20"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm20
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm21"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm21
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm22"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm22
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm23"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm23
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm24"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm24
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm25"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm25
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm26"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm26
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm27"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm27
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm28"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm28
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm29"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm29
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm3"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm3
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm30"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm30
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm31"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm31
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm32"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm32
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm33"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm33
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm34"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm34
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm35"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm35
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm36"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm36
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm37"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm37
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm38"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm38
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm39"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm39
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm4"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm4
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm40"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm40
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm41"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm41
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm42"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm42
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm43"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm43
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm44"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm44
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm45"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm45
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm46"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm46
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm47"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm47
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm48"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm48
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm5"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm5
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm6"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm6
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm7"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm7
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm8"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm8
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_city_dow_ldh_avg_rm9"')],'[\"]','') as occ_10w_city_dow_ldh_avg_rm9
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm0"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm0
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm1"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm1
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm10"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm10
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm11"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm11
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm12"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm12
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm13"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm13
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm14"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm14
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm15"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm15
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm16"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm16
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm17"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm17
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm18"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm18
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm19"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm19
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm2"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm2
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm20"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm20
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm21"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm21
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm22"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm22
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm23"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm23
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm24"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm24
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm25"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm25
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm26"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm26
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm27"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm27
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm28"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm28
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm29"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm29
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm3"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm3
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm30"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm30
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm31"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm31
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm32"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm32
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm33"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm33
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm34"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm34
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm35"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm35
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm36"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm36
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm37"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm37
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm38"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm38
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm39"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm39
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm4"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm4
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm40"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm40
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm41"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm41
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm42"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm42
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm43"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm43
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm44"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm44
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm45"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm45
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm46"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm46
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm47"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm47
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm48"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm48
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm5"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm5
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm6"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm6
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm7"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm7
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm8"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm8
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rm9"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rm9
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_10w_htl_dow_ldh_avg_rmcur"')],'[\"]','') as occ_10w_htl_dow_ldh_avg_rmcur
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_1y_htl_lstyr"')],'[\"]','') as occ_1y_htl_lstyr
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_1y_htl_lstyr_seq"')],'[\"]','') as occ_1y_htl_lstyr_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_4w_htl_dow_ldh_avg"')],'[\"]','') as occ_4w_htl_dow_ldh_avg
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_4w_htl_dow_ldh_avg_seq"')],'[\"]','') as occ_4w_htl_dow_ldh_avg_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_4w_htl_dow_ldh_fewrm_ord_avg"')],'[\"]','') as occ_4w_htl_dow_ldh_fewrm_ord_avg
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_4w_htl_dow_ldh_fewrm_ord_avg_seq"')],'[\"]','') as occ_4w_htl_dow_ldh_fewrm_ord_avg_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_4w_htl_dow_ldh_multirm_ord_avg"')],'[\"]','') as occ_4w_htl_dow_ldh_multirm_ord_avg
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_4w_htl_dow_ldh_multirm_ord_avg_seq"')],'[\"]','') as occ_4w_htl_dow_ldh_multirm_ord_avg_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl"')],'[\"]','') as occ_cur_htl
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_fewrm_ord"')],'[\"]','') as occ_cur_htl_fewrm_ord
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_fewrm_ord_seq"')],'[\"]','') as occ_cur_htl_fewrm_ord_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_multirm_ord"')],'[\"]','') as occ_cur_htl_multirm_ord
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_multirm_ord_seq"')],'[\"]','') as occ_cur_htl_multirm_ord_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_p10h"')],'[\"]','') as occ_cur_htl_p10h
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_p11h"')],'[\"]','') as occ_cur_htl_p11h
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_p12h"')],'[\"]','') as occ_cur_htl_p12h
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_p13h"')],'[\"]','') as occ_cur_htl_p13h
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_p14h"')],'[\"]','') as occ_cur_htl_p14h
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_p15h"')],'[\"]','') as occ_cur_htl_p15h
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_p16h"')],'[\"]','') as occ_cur_htl_p16h
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_p17h"')],'[\"]','') as occ_cur_htl_p17h
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_p18h"')],'[\"]','') as occ_cur_htl_p18h
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_p19h"')],'[\"]','') as occ_cur_htl_p19h
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_p1h"')],'[\"]','') as occ_cur_htl_p1h
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_p20h"')],'[\"]','') as occ_cur_htl_p20h
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_p21h"')],'[\"]','') as occ_cur_htl_p21h
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_p22h"')],'[\"]','') as occ_cur_htl_p22h
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_p23h"')],'[\"]','') as occ_cur_htl_p23h
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_p24h"')],'[\"]','') as occ_cur_htl_p24h
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_p2h"')],'[\"]','') as occ_cur_htl_p2h
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_p3h"')],'[\"]','') as occ_cur_htl_p3h
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_p4h"')],'[\"]','') as occ_cur_htl_p4h
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_p5h"')],'[\"]','') as occ_cur_htl_p5h
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_p6h"')],'[\"]','') as occ_cur_htl_p6h
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_p7h"')],'[\"]','') as occ_cur_htl_p7h
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_p8h"')],'[\"]','') as occ_cur_htl_p8h
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_p9h"')],'[\"]','') as occ_cur_htl_p9h
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_seq"')],'[\"]','') as occ_cur_htl_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_remain_4w_htl_dow_ldh_avg"')],'[\"]','') as occ_remain_4w_htl_dow_ldh_avg
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_remain_4w_htl_dow_ldh_avg_seq"')],'[\"]','') as occ_remain_4w_htl_dow_ldh_avg_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_remain_4w_htl_dow_ldh_fewrm_ord_avg"')],'[\"]','') as occ_remain_4w_htl_dow_ldh_fewrm_ord_avg
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_remain_4w_htl_dow_ldh_fewrm_ord_avg_seq"')],'[\"]','') as occ_remain_4w_htl_dow_ldh_fewrm_ord_avg_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_remain_4w_htl_dow_ldh_multirm_ord_avg"')],'[\"]','') as occ_remain_4w_htl_dow_ldh_multirm_ord_avg
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_remain_4w_htl_dow_ldh_multirm_ord_avg_seq"')],'[\"]','') as occ_remain_4w_htl_dow_ldh_multirm_ord_avg_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_remain_cur_htl_fewrm_ord_seq"')],'[\"]','') as occ_remain_cur_htl_fewrm_ord_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_remain_cur_htl_multirm_ord_seq"')],'[\"]','') as occ_remain_cur_htl_multirm_ord_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_remain_cur_htl_seq"')],'[\"]','') as occ_remain_cur_htl_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"provinceno"')],'[\"]','') as provinceno
    -- ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"remain_hour"')],'[\"]','') as remain_hour
    -- ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"request_time"')],'[\"]','') as request_time
    -- ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"room_count"')],'[\"]','') as room_count
    -- ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"room_count_area"')],'[\"]','') as room_count_area
    -- ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"room_day_large_order"')],'[\"]','') as room_day_large_order
    -- ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"room_day_remain_count"')],'[\"]','') as room_day_remain_count
    -- ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"room_day_small_order"')],'[\"]','') as room_day_small_order
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"rt_mktprice_cur_htl_basicroom"')],'[\"]','') as rt_mktprice_cur_htl_basicroom
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"rt_mktprice_cur_htl_basicroom_circle"')],'[\"]','') as rt_mktprice_cur_htl_basicroom_circle
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"rt_mktprice_cur_htl_basicroom_circle_seq"')],'[\"]','') as rt_mktprice_cur_htl_basicroom_circle_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"rt_mktprice_cur_htl_basicroom_seq"')],'[\"]','') as rt_mktprice_cur_htl_basicroom_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"rt_mktprice_l0d_htl_basicroom_circle_final_seq"')],'[\"]','') as rt_mktprice_l0d_htl_basicroom_circle_final_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"rt_mktprice_l0d_htl_basicroom_final_seq"')],'[\"]','') as rt_mktprice_l0d_htl_basicroom_final_seq
    -- ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"today_start_ts"')],'[\"]','') as today_start_ts
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"weekday"')],'[\"]','') as `weekday`
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"weekday_seq"')],'[\"]','') as weekday_seq
FROM
(
  
    SELECT
      itemid,
      split(REGEXP_REPLACE(GET_JSON_OBJECT(after, '$.resultNames'), '^\\[|\\]$', ''),',') AS names_array,
      split(REGEXP_REPLACE(GET_JSON_OBJECT(after, '$.resultValues'), '^\\[|\\]$', ''),',') AS values_array,
      -- GET_JSON_OBJECT(`after`, '$.resultNames') AS resultNames_str,
      -- GET_JSON_OBJECT(`after`, '$.resultValues') AS resultValues_str,
      FROM_UNIXTIME(request_time) as request_time,model,module,ds,hh,mm
    FROM algo_workspace_stand.easlog_pricing_callback_log
    WHERE ds = '${ds}' 
      AND model='occ_pred_tft_v1'
      AND module='fg'
      and request_id not like '%prepub%'
      -- and mm='00'
      -- limit 10
) t2