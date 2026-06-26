--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2026-03-05 11:18:45
--********************************************************************--

INSERT OVERWRITE TABLE ads_pricing_hotel_feat_day_model_fea_d PARTITION(pt)
select
 hotel_bizday_id
,occ_1y_htl_lstyr_seq
,is_holiday_seq
,weekday_seq
,occ_1y_htl_lstyr
,occ_4w_htl_dow_ldh_avg_map
,occ_4w_htl_dow_ldh_fewrm_ord_avg_map
,occ_4w_htl_dow_ldh_multirm_ord_avg_map
,occ_remain_4w_htl_dow_ldh_avg_map
,occ_remain_4w_htl_dow_ldh_fewrm_ord_avg_map
,occ_remain_4w_htl_dow_ldh_multirm_ord_avg_map
,hotel_subway_dist_min
,hotel_trainstation_dist_min
,hotel_coachstation_dist_min
,hotel_airport_dist_min
,hotel_venue_dist_min
,hotel_scenicspot_dist_min
,hotel_hospital_dist_min
,hotel_university_dist_min
,hotel_hotpoi_dist_min
,hotel_nearest_subway_score
,hotel_nearest_trainstation_score
,hotel_nearest_coachstation_score
,hotel_nearest_airport_score
,hotel_nearest_venue_score
,hotel_nearest_scenicspot_score
,hotel_nearest_hospital_score
,hotel_nearest_university_score
,hotel_nearest_hotpoi_score
,brand_id
,provinceno
,cityno
,countyno
,areano
,is_holiday
,weekday
,pt
from algo_workspace_stand.ads_pricing_hotel_day_pred_fea_d
where pt='${p0d}'
and hotel_bizday_id is not null
and weekday_seq is not null
and occ_4w_htl_dow_ldh_avg_map is not null
