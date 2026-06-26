with yun_offline_1 as
(
-- -- pt='2026-02-09',
-- -- 序列是截止到'2026-02-08'
-- -- 由远到近，最后一个为'2026-02-08'
SELECT 
 a.hotel_id
,a.bizday
,b.remain_hr

,occ_4w_htl_dow_ldh_avg_map
,occ_4w_htl_dow_ldh_fewrm_ord_avg_map
,occ_4w_htl_dow_ldh_multirm_ord_avg_map
,occ_remain_4w_htl_dow_ldh_avg_map
,occ_remain_4w_htl_dow_ldh_fewrm_ord_avg_map
,occ_remain_4w_htl_dow_ldh_multirm_ord_avg_map
,occ_1y_htl_lstyr
,occ_10w_htl_dow_ldh_avg_map
,occ_10w_city_dow_ldh_avg_map

,occ_cur_htl_seq
,occ_cur_htl_fewrm_ord_seq
,occ_cur_htl_multirm_ord_seq
,exp_uv_l3dtr_htl_hr_sum_seq
,clk_uv_l3dtr_htl_hr_sum_seq
,exp_uv_ord_prob_l3dtr_htl_hr_sum_seq
,clk_uv_ord_prob_l3dtr_htl_hr_sum_seq
,rt_mktprice_cur_htl_basicroom_seq
,rt_mktprice_cur_htl_basicroom_circle_seq
,occ_4w_htl_dow_ldh_avg_seq
,occ_4w_htl_dow_ldh_fewrm_ord_avg_seq
,occ_4w_htl_dow_ldh_multirm_ord_avg_seq
,occ_remain_4w_htl_dow_ldh_avg_seq
,occ_remain_4w_htl_dow_ldh_fewrm_ord_avg_seq
,occ_remain_4w_htl_dow_ldh_multirm_ord_avg_seq
,occ_1y_htl_lstyr_seq
,is_holiday_seq
,weekday_seq

,occ_remain_cur_htl_seq
,occ_remain_cur_htl_fewrm_ord_seq
,occ_remain_cur_htl_multirm_ord_seq
,exp_uv_rtd_htl_hr_sum_seq
,clk_uv_rtd_htl_hr_sum_seq
,exp_uv_ord_prob_rtd_htl_hr_sum_seq
,clk_uv_ord_prob_rtd_htl_hr_sum_seq
,rt_mktprice_l0d_htl_basicroom_final_seq
,rt_mktprice_l0d_htl_basicroom_circle_final_seq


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

from
(
select 
split(hotel_bizday_id,'@')[0] as hotel_id,
split(hotel_bizday_id,'@')[1] as bizday,
* from algo_workspace_stand.ads_pricing_hotel_day_pred_fea_d
where pt='${p1d}'
) a
left join
(
select 
split(hotel_bizday_hour_id,'@')[0] as hotel_id,
split(hotel_bizday_hour_id,'@')[1] as bizday,
split(hotel_bizday_hour_id,'@')[2] as remain_hr,
* from algo_workspace_stand.ads_pricing_hotel_day_hour_pred_fea_d
where pt='${p1d}'
) b
on a.hotel_id=b.hotel_id
-- and a.bizday=b.bizday
)

, yun_offline_2 as (
SELECT 
 hotel_id
,bizday
,remain_hr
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


-- ,hotel_subway_dist_min
-- ,hotel_trainstation_dist_min
-- ,hotel_coachstation_dist_min
-- ,hotel_airport_dist_min
-- ,hotel_venue_dist_min
-- ,hotel_scenicspot_dist_min
-- ,hotel_hospital_dist_min
-- ,hotel_university_dist_min
-- ,hotel_hotpoi_dist_min
-- ,hotel_nearest_subway_score
-- ,hotel_nearest_trainstation_score
-- ,hotel_nearest_coachstation_score
-- ,hotel_nearest_airport_score
-- ,hotel_nearest_venue_score
-- ,hotel_nearest_scenicspot_score
-- ,hotel_nearest_hospital_score
-- ,hotel_nearest_university_score
-- ,hotel_nearest_hotpoi_score
-- ,brand_id
-- ,provinceno
-- ,cityno
-- ,countyno
-- ,areano
-- ,is_holiday
-- ,weekday
from yun_offline_1
)

-- select * from yun_offline_2;



, yun_fea as (
SELECT 
 hotel_id
,request_time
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


-- ,hotel_subway_dist_min
-- ,hotel_trainstation_dist_min
-- ,hotel_coachstation_dist_min
-- ,hotel_airport_dist_min
-- ,hotel_venue_dist_min
-- ,hotel_scenicspot_dist_min
-- ,hotel_hospital_dist_min
-- ,hotel_university_dist_min
-- ,hotel_hotpoi_dist_min
-- ,hotel_nearest_subway_score
-- ,hotel_nearest_trainstation_score
-- ,hotel_nearest_coachstation_score
-- ,hotel_nearest_airport_score
-- ,hotel_nearest_venue_score
-- ,hotel_nearest_scenicspot_score
-- ,hotel_nearest_hospital_score
-- ,hotel_nearest_university_score
-- ,hotel_nearest_hotpoi_score
-- ,brand_id
-- ,provinceno
-- ,cityno
-- ,countyno
-- ,areano
-- ,is_holiday
-- ,weekday
from dws_sample_pricing_callback_log_occ_pred_tft_v1_fg_d
where pt='${p1d}'
)






select 
a.bizday,a.request_time,a.is_holiday,a.weekday
,count(1) as cnt

,round(avg(abs(a.occ_cur_htl - b.occ_cur_htl)), 4) as occ_cur_htl_mae
,round(avg(abs(a.occ_cur_htl_fewrm_ord - b.occ_cur_htl_fewrm_ord)), 4) as occ_cur_htl_fewrm_ord_mae
,round(avg(abs(a.occ_cur_htl_multirm_ord - b.occ_cur_htl_multirm_ord)), 4) as occ_cur_htl_multirm_ord_mae
,round(avg(abs(a.exp_uv_l3dtr_htl_hr_sum - b.exp_uv_l3dtr_htl_hr_sum)), 4) as exp_uv_l3dtr_htl_hr_sum_mae
,round(avg(abs(a.clk_uv_l3dtr_htl_hr_sum - b.clk_uv_l3dtr_htl_hr_sum)), 4) as clk_uv_l3dtr_htl_hr_sum_mae
,round(avg(abs(a.exp_uv_ord_prob_l3dtr_htl_hr_sum - b.exp_uv_ord_prob_l3dtr_htl_hr_sum)), 4) as exp_uv_ord_prob_l3dtr_htl_hr_sum_mae
,round(avg(abs(a.clk_uv_ord_prob_l3dtr_htl_hr_sum - b.clk_uv_ord_prob_l3dtr_htl_hr_sum)), 4) as clk_uv_ord_prob_l3dtr_htl_hr_sum_mae
,round(avg(abs(a.rt_mktprice_cur_htl_basicroom - b.rt_mktprice_cur_htl_basicroom)), 4) as rt_mktprice_cur_htl_basicroom_mae
,round(avg(abs(a.rt_mktprice_cur_htl_basicroom_circle - b.rt_mktprice_cur_htl_basicroom_circle)), 4) as rt_mktprice_cur_htl_basicroom_circle_mae
,round(avg(abs(a.occ_4w_htl_dow_ldh_avg - b.occ_4w_htl_dow_ldh_avg)), 4) as occ_4w_htl_dow_ldh_avg_mae
,round(avg(abs(a.occ_4w_htl_dow_ldh_fewrm_ord_avg - b.occ_4w_htl_dow_ldh_fewrm_ord_avg)), 4) as occ_4w_htl_dow_ldh_fewrm_ord_avg_mae
,round(avg(abs(a.occ_4w_htl_dow_ldh_multirm_ord_avg - b.occ_4w_htl_dow_ldh_multirm_ord_avg)), 4) as occ_4w_htl_dow_ldh_multirm_ord_avg_mae
,round(avg(abs(a.occ_remain_4w_htl_dow_ldh_avg - b.occ_remain_4w_htl_dow_ldh_avg)), 4) as occ_remain_4w_htl_dow_ldh_avg_mae
,round(avg(abs(a.occ_remain_4w_htl_dow_ldh_fewrm_ord_avg - b.occ_remain_4w_htl_dow_ldh_fewrm_ord_avg)), 4) as occ_remain_4w_htl_dow_ldh_fewrm_ord_avg_mae
,round(avg(abs(a.occ_remain_4w_htl_dow_ldh_multirm_ord_avg - b.occ_remain_4w_htl_dow_ldh_multirm_ord_avg)), 4) as occ_remain_4w_htl_dow_ldh_multirm_ord_avg_mae
,round(avg(abs(a.occ_1y_htl_lstyr - b.occ_1y_htl_lstyr)), 4) as occ_1y_htl_lstyr_mae
,round(avg(abs(a.occ_remain_cur_htl_fewrm_ord - b.occ_remain_cur_htl_fewrm_ord)), 4) as occ_remain_cur_htl_fewrm_ord_mae
,round(avg(abs(a.occ_remain_cur_htl_multirm_ord - b.occ_remain_cur_htl_multirm_ord)), 4) as occ_remain_cur_htl_multirm_ord_mae
,round(avg(abs(a.exp_uv_rtd_htl_hr_sum - b.exp_uv_rtd_htl_hr_sum)), 4) as exp_uv_rtd_htl_hr_sum_mae
,round(avg(abs(a.clk_uv_rtd_htl_hr_sum - b.clk_uv_rtd_htl_hr_sum)), 4) as clk_uv_rtd_htl_hr_sum_mae
,round(avg(abs(a.exp_uv_ord_prob_rtd_htl_hr_sum - b.exp_uv_ord_prob_rtd_htl_hr_sum)), 4) as exp_uv_ord_prob_rtd_htl_hr_sum_mae
,round(avg(abs(a.clk_uv_ord_prob_rtd_htl_hr_sum - b.clk_uv_ord_prob_rtd_htl_hr_sum)), 4) as clk_uv_ord_prob_rtd_htl_hr_sum_mae
,round(avg(abs(a.rt_mktprice_l0d_htl_basicroom_final - b.rt_mktprice_l0d_htl_basicroom_final)), 4) as rt_mktprice_l0d_htl_basicroom_final_mae
,round(avg(abs(a.rt_mktprice_l0d_htl_basicroom_circle_final - b.rt_mktprice_l0d_htl_basicroom_circle_final)), 4) as rt_mktprice_l0d_htl_basicroom_circle_final_mae



from yun_fea  a 
inner join yun_offline_2 b
on a.hotel_id=b.hotel_id
and a.remain_hr=b.remain_hr
where a.occ_cur_htl>0
GROUP BY  a.bizday,a.request_time,a.is_holiday,a.weekday
order by a.bizday,a.request_time,a.is_holiday,a.weekday;




-- select 
-- a.bizday,a.request_time,a.is_holiday,a.weekday
-- ,a.hotel_id
-- ,a.occ_1y_htl_lstyr
-- ,b.occ_1y_htl_lstyr

-- from yun_fea  a 
-- inner join yun_offline_2 b
-- on a.hotel_id=b.hotel_id
-- and a.remain_hr=b.remain_hr
-- where a.occ_cur_htl>0
-- and a.occ_1y_htl_lstyr<>b.occ_1y_htl_lstyr;



-- select * from 

-- dws_sample_pricing_callback_log_occ_pred_tft_v1_fg_d
-- where pt='2026-03-11'
-- and hotel_id='2000001'
-- limit 10;


-- select * from 
-- algo_workspace_stand.ads_pricing_hotel_day_pred_fea_d
-- where pt='2026-03-11'
-- and split(hotel_bizday_id,'@')[0]='2000001'
-- limit 10;
