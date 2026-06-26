-- 云上云下离线特征对比
with tab_a as 
(
 SELECT
     SPLIT(itemid,'@')[0] as hotel_id,
     SPLIT(itemid,'@')[1] as bizday,
     hh as `hour`,
     cast(SPLIT(itemid,'@')[2] as int) as remain_hr,
     itemid,request_time,`model`,module,ds,hh,mm

    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"3d_ago_start_ts"')],'[\"]','') as 3d_ago_start_ts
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
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"is_holiday"')],'[\"]','') as is_holiday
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
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"remain_hour"')],'[\"]','') as remain_hour
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"request_time"')],'[\"]','') as request_time_fea
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"room_count"')],'[\"]','') as room_count
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"room_count_area"')],'[\"]','') as room_count_area
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"room_day_large_order"')],'[\"]','') as room_day_large_order
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"room_day_remain_count"')],'[\"]','') as room_day_remain_count
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"room_day_small_order"')],'[\"]','') as room_day_small_order
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"rt_mktprice_cur_htl_basicroom"')],'[\"]','') as rt_mktprice_cur_htl_basicroom
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"rt_mktprice_cur_htl_basicroom_circle"')],'[\"]','') as rt_mktprice_cur_htl_basicroom_circle
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"rt_mktprice_cur_htl_basicroom_circle_seq"')],'[\"]','') as rt_mktprice_cur_htl_basicroom_circle_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"rt_mktprice_cur_htl_basicroom_seq"')],'[\"]','') as rt_mktprice_cur_htl_basicroom_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"rt_mktprice_l0d_htl_basicroom_circle_final_seq"')],'[\"]','') as rt_mktprice_l0d_htl_basicroom_circle_final_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"rt_mktprice_l0d_htl_basicroom_final_seq"')],'[\"]','') as rt_mktprice_l0d_htl_basicroom_final_seq
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"today_start_ts"')],'[\"]','') as today_start_ts
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"weekday"')],'[\"]','') as `weekday`
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"weekday_seq"')],'[\"]','') as weekday_seq
FROM
(
  SELECT
    itemid,
    -- -- 拆分特征名称和值
    regexp_extract_all(
      REGEXP_REPLACE(resultNames_str, '^\\[|\\]$', ''),
      '(\\[\\d+(?:,\\d+)*\\]|"[^"]*"|\\d+\\.?\\d*|null)',  -- 增加 null 匹配
      0) AS names_array,
    regexp_extract_all(
      REGEXP_REPLACE(resultValues_str, '^\\[|\\]$', ''),
      '(\\[\\d+(?:,\\d+)*\\]|"[^"]*"|\\d+\\.?\\d*|null)',  -- 增加 null 匹配
      0) AS values_array,
    request_time,model,module,ds,hh,mm
  FROM (
    SELECT
      itemid,
      GET_JSON_OBJECT(`after`, '$.resultNames') AS resultNames_str,
      GET_JSON_OBJECT(`after`, '$.resultValues') AS resultValues_str,
      FROM_UNIXTIME(request_time) as request_time,model,module,ds,hh,mm
    FROM algo_workspace_stand.easlog_pricing_callback_log
    WHERE ds = '${ds}'  
      AND model='occ_pred_tft_v1'
      AND module='fg'
  ) t1
) t2
)




, yun_fea as (
SELECT 
 hotel_id
,request_time
,request_time_fea
,bizday
,hh
,remain_hr
,mm
,split(occ_cur_htl_seq,';')[55] as occ_cur_htl
,split(occ_cur_htl_fewrm_ord_seq,';')[55] as occ_cur_htl_fewrm_ord
,split(occ_cur_htl_multirm_ord_seq,';')[55] as occ_cur_htl_multirm_ord
,split(exp_uv_l3dtr_htl_hr_sum_seq,';')[55] as exp_uv_l3dtr_htl_hr_sum
,split(clk_uv_l3dtr_htl_hr_sum_seq,';')[55] as clk_uv_l3dtr_htl_hr_sum
,split(exp_uv_ord_prob_l3dtr_htl_hr_sum_seq,';')[55] as exp_uv_ord_prob_l3dtr_htl_hr_sum
,split(clk_uv_ord_prob_l3dtr_htl_hr_sum_seq,';')[55] as clk_uv_ord_prob_l3dtr_htl_hr_sum
,split(rt_mktprice_cur_htl_basicroom_seq,';')[55] as rt_mktprice_cur_htl_basicroom
,split(rt_mktprice_cur_htl_basicroom_circle_seq,';')[55] as rt_mktprice_cur_htl_basicroom_circle
,split(occ_4w_htl_dow_ldh_avg_seq,';')[55] as occ_4w_htl_dow_ldh_avg
,split(occ_4w_htl_dow_ldh_fewrm_ord_avg_seq,';')[55] as occ_4w_htl_dow_ldh_fewrm_ord_avg
,split(occ_4w_htl_dow_ldh_multirm_ord_avg_seq,';')[55] as occ_4w_htl_dow_ldh_multirm_ord_avg
,split(occ_remain_4w_htl_dow_ldh_avg_seq,';')[55] as occ_remain_4w_htl_dow_ldh_avg
,split(occ_remain_4w_htl_dow_ldh_fewrm_ord_avg_seq,';')[55] as occ_remain_4w_htl_dow_ldh_fewrm_ord_avg
,split(occ_remain_4w_htl_dow_ldh_multirm_ord_avg_seq,';')[55] as occ_remain_4w_htl_dow_ldh_multirm_ord_avg
,split(occ_1y_htl_lstyr_seq,';')[55] as occ_1y_htl_lstyr
,split(is_holiday_seq,';')[55] as is_holiday
,split(weekday_seq,';')[55] as weekday

,split(occ_remain_cur_htl_seq,';')[55] as occ_remain_cur_htl
,split(occ_remain_cur_htl_fewrm_ord_seq,';')[55] as occ_remain_cur_htl_fewrm_ord
,split(occ_remain_cur_htl_multirm_ord_seq,';')[55] as occ_remain_cur_htl_multirm_ord
,split(exp_uv_rtd_htl_hr_sum_seq,';')[55] as exp_uv_rtd_htl_hr_sum
,split(clk_uv_rtd_htl_hr_sum_seq,';')[55] as clk_uv_rtd_htl_hr_sum
,split(exp_uv_ord_prob_rtd_htl_hr_sum_seq,';')[55] as exp_uv_ord_prob_rtd_htl_hr_sum
,split(clk_uv_ord_prob_rtd_htl_hr_sum_seq,';')[55] as clk_uv_ord_prob_rtd_htl_hr_sum
,split(rt_mktprice_l0d_htl_basicroom_final_seq,';')[55] as rt_mktprice_l0d_htl_basicroom_final
,split(rt_mktprice_l0d_htl_basicroom_circle_final_seq,';')[55] as rt_mktprice_l0d_htl_basicroom_circle_final

from tab_a
)




,idc_fea as (

select 
 hotelno
,remain_hour as remain_hr
,otb_l24h
,idv_3_otb_hotel_l24h
,bb_3_otb_hotel_l24h
,cumulative_exposure_cnt_dist_hotel_l24h
,cumulative_click_cnt_dist_hotel_l24h
,cum_exp_user_order_prob_sum_hotel_l24h
,cum_clk_user_order_prob_sum_hotel_l24h
,marketprice_basic_l24h
,marketprice_basic_competc_l24h
,otb_avg_hotel_l24h
,idv_3_otb_avg_hotel_l24h
,bb_3_otb_avg_hotel_l24h
,last_day_otb_avg_hotel
,last_day_idv_3_otb_avg_hotel
,last_day_bb_3_otb_avg_hotel
,last_y_otb
,last_day_idv_3_otb_hotel
,last_day_bb_3_otb_hotel
,last_day_cumulative_exposure_cnt_dist_hotel
,last_day_cumulative_click_cnt_dist_hotel
,last_day_cum_exp_user_order_prob_sum_hotel
,last_day_cum_clk_user_order_prob_sum_hotel
,marketprice_basic
,marketprice_basic_competc

from algo_workspace_stand.price_v0730_predict_fea_sh_mc 
where bizday='${p1d}'
)



select 
bizday,request_time,request_time_fea,is_holiday,weekday
,count(1) as cnt
,round(avg(abs(occ_cur_htl - otb_l24h)), 4) as occ_cur_htl_mae
,round(avg(abs(occ_cur_htl_fewrm_ord - idv_3_otb_hotel_l24h)), 4) as occ_cur_htl_fewrm_ord_mae
,round(avg(abs(occ_cur_htl_multirm_ord - bb_3_otb_hotel_l24h)), 4) as occ_cur_htl_multirm_ord_mae
,round(avg(abs(exp_uv_l3dtr_htl_hr_sum - cumulative_exposure_cnt_dist_hotel_l24h)), 4) as exp_uv_l3dtr_htl_hr_sum_mae
,round(avg(abs(clk_uv_l3dtr_htl_hr_sum - cumulative_click_cnt_dist_hotel_l24h)), 4) as clk_uv_l3dtr_htl_hr_sum_mae
,round(avg(abs(exp_uv_ord_prob_l3dtr_htl_hr_sum - cum_exp_user_order_prob_sum_hotel_l24h)), 4) as exp_uv_ord_prob_l3dtr_htl_hr_sum_mae
,round(avg(abs(clk_uv_ord_prob_l3dtr_htl_hr_sum - cum_clk_user_order_prob_sum_hotel_l24h)), 4) as clk_uv_ord_prob_l3dtr_htl_hr_sum_mae
,round(avg(abs(rt_mktprice_cur_htl_basicroom - marketprice_basic_l24h)), 4) as rt_mktprice_cur_htl_basicroom_mae
,round(avg(abs(rt_mktprice_cur_htl_basicroom_circle - marketprice_basic_competc_l24h)), 4) as rt_mktprice_cur_htl_basicroom_circle_mae
,round(avg(abs(occ_4w_htl_dow_ldh_avg - otb_avg_hotel_l24h)), 4) as occ_4w_htl_dow_ldh_avg_mae
,round(avg(abs(occ_4w_htl_dow_ldh_fewrm_ord_avg - idv_3_otb_avg_hotel_l24h)), 4) as occ_4w_htl_dow_ldh_fewrm_ord_avg_mae
,round(avg(abs(occ_4w_htl_dow_ldh_multirm_ord_avg - bb_3_otb_avg_hotel_l24h)), 4) as occ_4w_htl_dow_ldh_multirm_ord_avg_mae
,round(avg(abs(occ_remain_4w_htl_dow_ldh_avg - last_day_otb_avg_hotel)), 4) as occ_remain_4w_htl_dow_ldh_avg_mae
,round(avg(abs(occ_remain_4w_htl_dow_ldh_fewrm_ord_avg - last_day_idv_3_otb_avg_hotel)), 4) as occ_remain_4w_htl_dow_ldh_fewrm_ord_avg_mae
,round(avg(abs(occ_remain_4w_htl_dow_ldh_multirm_ord_avg - last_day_bb_3_otb_avg_hotel)), 4) as occ_remain_4w_htl_dow_ldh_multirm_ord_avg_mae
,round(avg(abs(occ_1y_htl_lstyr - last_y_otb)), 4) as occ_1y_htl_lstyr_mae
-- ,round(avg(abs(occ_remain_cur_htl_fewrm_ord - last_day_idv_3_otb_hotel)), 4) as occ_remain_cur_htl_fewrm_ord_mae
-- ,round(avg(abs(occ_remain_cur_htl_multirm_ord - last_day_bb_3_otb_hotel)), 4) as occ_remain_cur_htl_multirm_ord_mae
-- ,round(avg(abs(exp_uv_rtd_htl_hr_sum - last_day_cumulative_exposure_cnt_dist_hotel)), 4) as exp_uv_rtd_htl_hr_sum_mae
-- ,round(avg(abs(clk_uv_rtd_htl_hr_sum - last_day_cumulative_click_cnt_dist_hotel)), 4) as clk_uv_rtd_htl_hr_sum_mae
-- ,round(avg(abs(exp_uv_ord_prob_rtd_htl_hr_sum - last_day_cum_exp_user_order_prob_sum_hotel)), 4) as exp_uv_ord_prob_rtd_htl_hr_sum_mae
-- ,round(avg(abs(clk_uv_ord_prob_rtd_htl_hr_sum - last_day_cum_clk_user_order_prob_sum_hotel)), 4) as clk_uv_ord_prob_rtd_htl_hr_sum_mae
-- ,round(avg(abs(rt_mktprice_l0d_htl_basicroom_final - marketprice_basic)), 4) as rt_mktprice_l0d_htl_basicroom_final_mae
-- ,round(avg(abs(rt_mktprice_l0d_htl_basicroom_circle_final - marketprice_basic_competc)), 4) as rt_mktprice_l0d_htl_basicroom_circle_final_mae



from yun_fea  a 
inner join idc_fea b
on a.hotel_id=b.hotelno
and a.remain_hr=b.remain_hr
where occ_cur_htl>0
and occ_4w_htl_dow_ldh_avg>0
GROUP BY  bizday,request_time,request_time_fea,is_holiday,weekday
order by bizday,request_time,request_time_fea,is_holiday,weekday;