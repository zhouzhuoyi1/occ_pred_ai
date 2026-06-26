-- CREATE EXTERNAL TABLE IF NOT EXISTS algo_workspace_stand.ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_oss_v2(
-- 	 12h_ago_ts INT,
-- 	 24h_ago_ts INT,
-- 	 3d_ago_start_ts INT,
-- 	 4h_ago_ts INT,
-- 	 8h_ago_ts INT,
-- 	 areano STRING,
-- 	 bizday STRING,
-- 	 cityno STRING,
-- 	 clk_uv_cur_htl DOUBLE,
-- 	 clk_uv_cur_htl_l12h DOUBLE,
-- 	 clk_uv_cur_htl_l24h DOUBLE,
-- 	 clk_uv_cur_htl_l4h DOUBLE,
-- 	 clk_uv_cur_htl_l8h DOUBLE,
-- 	 clk_uv_cur_vs_dow_htl_diff DOUBLE,
-- 	 clk_uv_cur_vs_dow_htl_ratio DOUBLE,
-- 	 clk_uv_dow_area DOUBLE,
-- 	 clk_uv_dow_area_brandlevel DOUBLE,
-- 	 clk_uv_dow_city DOUBLE,
-- 	 clk_uv_dow_city_brandlevel DOUBLE,
-- 	 clk_uv_dow_htl DOUBLE,
-- 	 clk_uv_dow_htl_vs_area_brandlevel_ratio DOUBLE,
-- 	 clk_uv_dow_htl_vs_area_ratio DOUBLE,
-- 	 clk_uv_dow_htl_vs_city_brandlevel_ratio DOUBLE,
-- 	 clk_uv_dow_htl_vs_city_ratio DOUBLE,
-- 	 clk_uv_l3dtr_htl_hr_sum DOUBLE,
-- 	 clk_uv_ord_prob_dow_htl DOUBLE,
-- 	 clk_uv_pickup_htl_l12h DOUBLE,
-- 	 clk_uv_pickup_htl_l24h DOUBLE,
-- 	 clk_uv_pickup_htl_l4h DOUBLE,
-- 	 clk_uv_pickup_htl_l8h DOUBLE,
-- 	 cur_remain_hour INT,
-- 	 day_time INT,
-- 	 exp_uv_cur_htl DOUBLE,
-- 	 exp_uv_cur_htl_l12h DOUBLE,
-- 	 exp_uv_cur_htl_l24h DOUBLE,
-- 	 exp_uv_cur_htl_l4h DOUBLE,
-- 	 exp_uv_cur_htl_l8h DOUBLE,
-- 	 exp_uv_cur_vs_dow_htl_diff DOUBLE,
-- 	 exp_uv_cur_vs_dow_htl_ratio DOUBLE,
-- 	 exp_uv_dow_area DOUBLE,
-- 	 exp_uv_dow_area_brandlevel DOUBLE,
-- 	 exp_uv_dow_city DOUBLE,
-- 	 exp_uv_dow_city_brandlevel DOUBLE,
-- 	 exp_uv_dow_htl DOUBLE,
-- 	 exp_uv_dow_htl_vs_area_brandlevel_ratio DOUBLE,
-- 	 exp_uv_dow_htl_vs_area_ratio DOUBLE,
-- 	 exp_uv_dow_htl_vs_city_brandlevel_ratio DOUBLE,
-- 	 exp_uv_dow_htl_vs_city_ratio DOUBLE,
-- 	 exp_uv_l3dtr_htl_hr_sum DOUBLE,
-- 	 exp_uv_ord_prob_dow_htl DOUBLE,
-- 	 exp_uv_pickup_htl_l12h DOUBLE,
-- 	 exp_uv_pickup_htl_l24h DOUBLE,
-- 	 exp_uv_pickup_htl_l4h DOUBLE,
-- 	 exp_uv_pickup_htl_l8h DOUBLE,
-- 	 hotel_id STRING,
-- 	 hotel_inner_grade_id STRING,
-- 	 hour_time INT,
-- 	 mktprice_change_htl_l12h DOUBLE,
-- 	 mktprice_change_htl_l24h DOUBLE,
-- 	 mktprice_change_htl_l4h DOUBLE,
-- 	 mktprice_change_htl_l8h DOUBLE,
-- 	 occ_cur_area DOUBLE,
-- 	 occ_cur_htl DOUBLE,
-- 	 occ_cur_htl_l12h DOUBLE,
-- 	 occ_cur_htl_l24h DOUBLE,
-- 	 occ_cur_htl_l4h DOUBLE,
-- 	 occ_cur_htl_l8h DOUBLE,
-- 	 occ_cur_htl_real DOUBLE,
-- 	 occ_cur_htl_vs_area_ratio DOUBLE,
-- 	 occ_cur_vs_dow_htl_diff DOUBLE,
-- 	 occ_cur_vs_dow_htl_ratio DOUBLE,
-- 	 occ_dow_area DOUBLE,
-- 	 occ_dow_area_brandlevel DOUBLE,
-- 	 occ_dow_city DOUBLE,
-- 	 occ_dow_city_brandlevel DOUBLE,
-- 	 occ_dow_cur_htl DOUBLE,
-- 	 occ_dow_htl DOUBLE,
-- 	 occ_dow_htl_96h_seq STRING,
-- 	 occ_dow_htl_l12h DOUBLE,
-- 	 occ_dow_htl_l24h DOUBLE,
-- 	 occ_dow_htl_l4h DOUBLE,
-- 	 occ_dow_htl_l8h DOUBLE,
-- 	 occ_dow_htl_vs_area_brandlevel_ratio DOUBLE,
-- 	 occ_dow_htl_vs_area_ratio DOUBLE,
-- 	 occ_dow_htl_vs_city_brandlevel_ratio DOUBLE,
-- 	 occ_dow_htl_vs_city_ratio DOUBLE,
-- 	 occ_dow_pickup_cur2pred_htl DOUBLE,
-- 	 occ_dow_pickup_htl_l12h DOUBLE,
-- 	 occ_dow_pickup_htl_l24h DOUBLE,
-- 	 occ_dow_pickup_htl_l4h DOUBLE,
-- 	 occ_dow_pickup_htl_l8h DOUBLE,
-- 	 occ_dow_pred_htl DOUBLE,
-- 	 occ_label_htl DOUBLE,
-- 	 occ_pickup_htl_l12h DOUBLE,
-- 	 occ_pickup_htl_l24h DOUBLE,
-- 	 occ_pickup_htl_l4h DOUBLE,
-- 	 occ_pickup_htl_l8h DOUBLE,
-- 	 occ_pickup_label_htl DOUBLE,
-- 	 otb_cur_htl DOUBLE,
-- 	 otb_cur_htl_l12h DOUBLE,
-- 	 otb_cur_htl_l24h DOUBLE,
-- 	 otb_cur_htl_l4h DOUBLE,
-- 	 otb_cur_htl_l8h DOUBLE,
-- 	 otb_cur_htl_real DOUBLE,
-- 	 pred_pickup DOUBLE,
-- 	 pred_pickup_01 DOUBLE,
-- 	 pred_pickup_09 DOUBLE,
-- 	 predict_remain_hour INT,
-- 	 predict_time INT,
-- 	 real_time INT,
-- 	 request_time INT,
-- 	 room_count DOUBLE,
-- 	 room_count_area DOUBLE,
-- 	 roomcount_cur_htl DOUBLE,
-- 	 rt_mktprice_cur_htl DOUBLE,
-- 	 rt_mktprice_cur_htl_l12h DOUBLE,
-- 	 rt_mktprice_cur_htl_l24h DOUBLE,
-- 	 rt_mktprice_cur_htl_l4h DOUBLE,
-- 	 rt_mktprice_cur_htl_l8h DOUBLE,
-- 	 rt_mktprice_cur_vs_dow_htl_diff DOUBLE,
-- 	 rt_mktprice_cur_vs_dow_htl_ratio DOUBLE,
-- 	 rt_mktprice_dow_area DOUBLE,
-- 	 rt_mktprice_dow_city DOUBLE,
-- 	 rt_mktprice_dow_htl DOUBLE,
-- 	 rt_mktprice_dow_htl_vs_area_ratio DOUBLE,
-- 	 rt_mktprice_dow_htl_vs_city_ratio DOUBLE,
-- 	 tmp_12h_ago_ts INT,
-- 	 tmp_24h_ago_ts INT,
-- 	 tmp_4h_ago_ts INT,
-- 	 tmp_8h_ago_ts INT,
-- 	 today_start_ts INT,
-- 	 window_time INT
-- ) 
-- PARTITIONED BY (pt STRING COMMENT '日期分区(yyyy-mm-dd)') 
-- ROW FORMAT SERDE 'org.apache.hadoop.hive.ql.io.parquet.serde.ParquetHiveSerDe'
-- WITH serdeproperties(
--   'odps.properties.rolearn'='acs:ram::1334605893728134:role/AliyunODPSPAIDefaultRole',
--   'mcfed.parquet.compression'='zstd'
-- )
-- STORED AS parquet
-- LOCATION 'oss://oss-cn-shanghai-internal.aliyuncs.com/hz-algo-bucket/external_table/ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_oss_v2'
-- ;


INSERT OVERWRITE table ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_oss_v2 PARTITION(pt)
select 
 
 12h_ago_ts
,24h_ago_ts
,3d_ago_start_ts
,4h_ago_ts
,8h_ago_ts
,areano
,bizday
,cityno
,clk_uv_cur_htl
,clk_uv_cur_htl_l12h
,clk_uv_cur_htl_l24h
,clk_uv_cur_htl_l4h
,clk_uv_cur_htl_l8h
,clk_uv_cur_vs_dow_htl_diff
,clk_uv_cur_vs_dow_htl_ratio
,clk_uv_dow_area
,clk_uv_dow_area_brandlevel
,clk_uv_dow_city
,clk_uv_dow_city_brandlevel
,clk_uv_dow_htl
,clk_uv_dow_htl_vs_area_brandlevel_ratio
,clk_uv_dow_htl_vs_area_ratio
,clk_uv_dow_htl_vs_city_brandlevel_ratio
,clk_uv_dow_htl_vs_city_ratio
,clk_uv_l3dtr_htl_hr_sum
,clk_uv_ord_prob_dow_htl
,clk_uv_pickup_htl_l12h
,clk_uv_pickup_htl_l24h
,clk_uv_pickup_htl_l4h
,clk_uv_pickup_htl_l8h
,cur_remain_hour
,day_time
,exp_uv_cur_htl
,exp_uv_cur_htl_l12h
,exp_uv_cur_htl_l24h
,exp_uv_cur_htl_l4h
,exp_uv_cur_htl_l8h
,exp_uv_cur_vs_dow_htl_diff
,exp_uv_cur_vs_dow_htl_ratio
,exp_uv_dow_area
,exp_uv_dow_area_brandlevel
,exp_uv_dow_city
,exp_uv_dow_city_brandlevel
,exp_uv_dow_htl
,exp_uv_dow_htl_vs_area_brandlevel_ratio
,exp_uv_dow_htl_vs_area_ratio
,exp_uv_dow_htl_vs_city_brandlevel_ratio
,exp_uv_dow_htl_vs_city_ratio
,exp_uv_l3dtr_htl_hr_sum
,exp_uv_ord_prob_dow_htl
,exp_uv_pickup_htl_l12h
,exp_uv_pickup_htl_l24h
,exp_uv_pickup_htl_l4h
,exp_uv_pickup_htl_l8h
,hotel_id
,hotel_inner_grade_id
,hour_time
,mktprice_change_htl_l12h
,mktprice_change_htl_l24h
,mktprice_change_htl_l4h
,mktprice_change_htl_l8h
,occ_cur_area
,occ_cur_htl
,occ_cur_htl_l12h
,occ_cur_htl_l24h
,occ_cur_htl_l4h
,occ_cur_htl_l8h
,occ_cur_htl_real
,occ_cur_htl_vs_area_ratio
,occ_cur_vs_dow_htl_diff
,occ_cur_vs_dow_htl_ratio
,occ_dow_area
,occ_dow_area_brandlevel
,occ_dow_city
,occ_dow_city_brandlevel
,occ_dow_cur_htl
,occ_dow_htl
,occ_dow_htl_96h_seq
,occ_dow_htl_l12h
,occ_dow_htl_l24h
,occ_dow_htl_l4h
,occ_dow_htl_l8h
,occ_dow_htl_vs_area_brandlevel_ratio
,occ_dow_htl_vs_area_ratio
,occ_dow_htl_vs_city_brandlevel_ratio
,occ_dow_htl_vs_city_ratio
,occ_dow_pickup_cur2pred_htl
,occ_dow_pickup_htl_l12h
,occ_dow_pickup_htl_l24h
,occ_dow_pickup_htl_l4h
,occ_dow_pickup_htl_l8h
,occ_dow_pred_htl
,occ_label_htl
,occ_pickup_htl_l12h
,occ_pickup_htl_l24h
,occ_pickup_htl_l4h
,occ_pickup_htl_l8h
,occ_pickup_label_htl
,otb_cur_htl
,otb_cur_htl_l12h
,otb_cur_htl_l24h
,otb_cur_htl_l4h
,otb_cur_htl_l8h
,otb_cur_htl_real
,pred_pickup
,pred_pickup_01
,pred_pickup_09
,predict_remain_hour
,predict_time
,real_time
,request_time
,room_count
,room_count_area
,roomcount_cur_htl
,rt_mktprice_cur_htl
,rt_mktprice_cur_htl_l12h
,rt_mktprice_cur_htl_l24h
,rt_mktprice_cur_htl_l4h
,rt_mktprice_cur_htl_l8h
,rt_mktprice_cur_vs_dow_htl_diff
,rt_mktprice_cur_vs_dow_htl_ratio
,rt_mktprice_dow_area
,rt_mktprice_dow_city
,rt_mktprice_dow_htl
,rt_mktprice_dow_htl_vs_area_ratio
,rt_mktprice_dow_htl_vs_city_ratio
,tmp_12h_ago_ts
,tmp_24h_ago_ts
,tmp_4h_ago_ts
,tmp_8h_ago_ts
,today_start_ts
,window_time

,pt
from algo_workspace_stand.ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_v2
where pt='${p1d}'
;

