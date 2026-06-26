-- drop table algo_workspace_stand.ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_oss;
-- CREATE EXTERNAL TABLE IF NOT EXISTS algo_workspace_stand.ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_oss
-- (
--      12h_ago_ts INT COMMENT '12小时前时间戳',
--     24h_ago_ts INT COMMENT '24小时前时间戳',
--     3d_ago_start_ts INT COMMENT '3天前开始时间戳',
--     4h_ago_ts INT COMMENT '4小时前时间戳',
--     8h_ago_ts INT COMMENT '8小时前时间戳',
--     areano STRING COMMENT '商圈编码',
--     bizday STRING COMMENT '营业日(yyyy-mm-dd)',
--     cityno STRING COMMENT '城市No',
--     clk_uv_cur_htl DOUBLE COMMENT '当前_点击独立用户数_酒店',
--     clk_uv_cur_htl_l12h DOUBLE COMMENT '过去12小时_点击独立用户数_酒店',
--     clk_uv_cur_htl_l24h DOUBLE COMMENT '过去24小时_点击独立用户数_酒店',
--     clk_uv_cur_htl_l4h DOUBLE COMMENT '过去4小时_点击独立用户数_酒店',
--     clk_uv_cur_htl_l8h DOUBLE COMMENT '过去8小时_点击独立用户数_酒店',
--     clk_uv_cur_vs_dow_htl_diff DOUBLE COMMENT '当前vs同星期_点击独立用户数差值_酒店',
--     clk_uv_cur_vs_dow_htl_ratio DOUBLE COMMENT '当前vs同星期_点击独立用户数比率_酒店',
--     clk_uv_dow_area DOUBLE COMMENT '同星期_点击独立用户数_商圈',
--     clk_uv_dow_area_brandlevel DOUBLE COMMENT '同星期_点击独立用户数_品牌等级_商圈',
--     clk_uv_dow_city DOUBLE COMMENT '同星期_点击独立用户数_城市',
--     clk_uv_dow_city_brandlevel DOUBLE COMMENT '同星期_点击独立用户数_品牌等级_城市',
--     clk_uv_dow_htl DOUBLE COMMENT '同星期_点击独立用户数_酒店',
--     clk_uv_dow_htl_vs_area_brandlevel_ratio DOUBLE COMMENT '同星期_酒店vs品牌等级商圈_点击独立用户数比率',
--     clk_uv_dow_htl_vs_area_ratio DOUBLE COMMENT '同星期_酒店vs商圈_点击独立用户数比率',
--     clk_uv_dow_htl_vs_city_brandlevel_ratio DOUBLE COMMENT '同星期_酒店vs品牌等级城市_点击独立用户数比率',
--     clk_uv_dow_htl_vs_city_ratio DOUBLE COMMENT '同星期_酒店vs城市_点击独立用户数比率',
--     clk_uv_l3dtr_htl_hr_sum DOUBLE COMMENT '提前3天至当前_点击独立用户数小时累计_酒店',
--     clk_uv_ord_prob_dow_htl DOUBLE COMMENT '同星期_点击独立用户数的下单概率_酒店',
--     clk_uv_pickup_htl_l12h DOUBLE COMMENT '过去12小时_点击独立用户数增量_酒店',
--     clk_uv_pickup_htl_l24h DOUBLE COMMENT '过去24小时_点击独立用户数增量_酒店',
--     clk_uv_pickup_htl_l4h DOUBLE COMMENT '过去4小时_点击独立用户数增量_酒店',
--     clk_uv_pickup_htl_l8h DOUBLE COMMENT '过去8小时_点击独立用户数增量_酒店',
--     cur_remain_hour INT COMMENT '当前剩余小时数',
--     day_time INT COMMENT '日期时间戳',
--     exp_uv_cur_htl DOUBLE COMMENT '当前_曝光独立用户数_酒店',
--     exp_uv_cur_htl_l12h DOUBLE COMMENT '过去12小时_曝光独立用户数_酒店',
--     exp_uv_cur_htl_l24h DOUBLE COMMENT '过去24小时_曝光独立用户数_酒店',
--     exp_uv_cur_htl_l4h DOUBLE COMMENT '过去4小时_曝光独立用户数_酒店',
--     exp_uv_cur_htl_l8h DOUBLE COMMENT '过去8小时_曝光独立用户数_酒店',
--     exp_uv_cur_vs_dow_htl_diff DOUBLE COMMENT '当前vs同星期_曝光独立用户数差值_酒店',
--     exp_uv_cur_vs_dow_htl_ratio DOUBLE COMMENT '当前vs同星期_曝光独立用户数比率_酒店',
--     exp_uv_dow_area DOUBLE COMMENT '同星期_曝光独立用户数_商圈',
--     exp_uv_dow_area_brandlevel DOUBLE COMMENT '同星期_曝光独立用户数_品牌等级_商圈',
--     exp_uv_dow_city DOUBLE COMMENT '同星期_曝光独立用户数_城市',
--     exp_uv_dow_city_brandlevel DOUBLE COMMENT '同星期_曝光独立用户数_品牌等级_城市',
--     exp_uv_dow_htl DOUBLE COMMENT '同星期_曝光独立用户数_酒店',
--     exp_uv_dow_htl_vs_area_brandlevel_ratio DOUBLE COMMENT '同星期_酒店vs品牌等级商圈_曝光独立用户数比率',
--     exp_uv_dow_htl_vs_area_ratio DOUBLE COMMENT '同星期_酒店vs商圈_曝光独立用户数比率',
--     exp_uv_dow_htl_vs_city_brandlevel_ratio DOUBLE COMMENT '同星期_酒店vs品牌等级城市_曝光独立用户数比率',
--     exp_uv_dow_htl_vs_city_ratio DOUBLE COMMENT '同星期_酒店vs城市_曝光独立用户数比率',
--     exp_uv_l3dtr_htl_hr_sum DOUBLE COMMENT '提前3天至当前_曝光独立用户数小时累计_酒店',
--     exp_uv_ord_prob_dow_htl DOUBLE COMMENT '同星期_曝光独立用户数的下单概率_酒店',
--     exp_uv_pickup_htl_l12h DOUBLE COMMENT '过去12小时_曝光独立用户数增量_酒店',
--     exp_uv_pickup_htl_l24h DOUBLE COMMENT '过去24小时_曝光独立用户数增量_酒店',
--     exp_uv_pickup_htl_l4h DOUBLE COMMENT '过去4小时_曝光独立用户数增量_酒店',
--     exp_uv_pickup_htl_l8h DOUBLE COMMENT '过去8小时_曝光独立用户数增量_酒店',
--     hotel_id STRING NOT NULL COMMENT '酒店编码',
--     hotel_inner_grade_id STRING COMMENT '酒店内部等级id',
--     hour_time INT COMMENT '小时时间戳',
--     mktprice_change_htl_l12h DOUBLE COMMENT '过去12小时_门市价变化_酒店',
--     mktprice_change_htl_l24h DOUBLE COMMENT '过去24小时_门市价变化_酒店',
--     mktprice_change_htl_l4h DOUBLE COMMENT '过去4小时_门市价变化_酒店',
--     mktprice_change_htl_l8h DOUBLE COMMENT '过去8小时_门市价变化_酒店',
--     occ_cur_htl DOUBLE COMMENT '当前_出租率_酒店',
--     occ_cur_htl_l12h DOUBLE COMMENT '过去12小时_出租率_酒店',
--     occ_cur_htl_l24h DOUBLE COMMENT '过去24小时_出租率_酒店',
--     occ_cur_htl_l4h DOUBLE COMMENT '过去4小时_出租率_酒店',
--     occ_cur_htl_l8h DOUBLE COMMENT '过去8小时_出租率_酒店',
--     occ_cur_htl_real DOUBLE COMMENT '当前_实际出租率_酒店',
--     occ_cur_vs_dow_htl_diff DOUBLE COMMENT '当前vs同星期_出租率差值_酒店',
--     occ_cur_vs_dow_htl_ratio DOUBLE COMMENT '当前vs同星期_出租率比率_酒店',
--     occ_dow_area DOUBLE COMMENT '同星期_出租率_商圈',
--     occ_dow_area_brandlevel DOUBLE COMMENT '同星期_出租率_品牌等级_商圈',
--     occ_dow_city DOUBLE COMMENT '同星期_出租率_城市',
--     occ_dow_city_brandlevel DOUBLE COMMENT '同星期_出租率_品牌等级_城市',
--     occ_dow_cur_htl DOUBLE COMMENT '同星期当前_出租率_酒店',
--     occ_dow_htl DOUBLE COMMENT '同星期_出租率_酒店',
--     occ_dow_htl_96h_seq STRING COMMENT '同星期_出租率_酒店_过去96小时序列-从近到远',
--     occ_dow_htl_l12h DOUBLE COMMENT '同星期过去12小时_出租率_酒店',
--     occ_dow_htl_l24h DOUBLE COMMENT '同星期过去24小时_出租率_酒店',
--     occ_dow_htl_l4h DOUBLE COMMENT '同星期过去4小时_出租率_酒店',
--     occ_dow_htl_l8h DOUBLE COMMENT '同星期过去8小时_出租率_酒店',
--     occ_dow_htl_vs_area_brandlevel_ratio DOUBLE COMMENT '同星期_酒店vs品牌等级商圈_出租率比率',
--     occ_dow_htl_vs_area_ratio DOUBLE COMMENT '同星期_酒店vs商圈_出租率比率',
--     occ_dow_htl_vs_city_brandlevel_ratio DOUBLE COMMENT '同星期_酒店vs品牌等级城市_出租率比率',
--     occ_dow_htl_vs_city_ratio DOUBLE COMMENT '同星期_酒店vs城市_出租率比率',
--     occ_dow_pickup_cur2pred_htl DOUBLE COMMENT '同星期_从当前到预测的出租率增量_酒店',
--     occ_dow_pickup_htl_l12h DOUBLE COMMENT '同星期过去12小时_出租率增量_酒店',
--     occ_dow_pickup_htl_l24h DOUBLE COMMENT '同星期过去24小时_出租率增量_酒店',
--     occ_dow_pickup_htl_l4h DOUBLE COMMENT '同星期过去4小时_出租率增量_酒店',
--     occ_dow_pickup_htl_l8h DOUBLE COMMENT '同星期过去8小时_出租率增量_酒店',
--     occ_dow_pred_htl DOUBLE COMMENT '同星期预测_出租率_酒店',
--     occ_label_htl DOUBLE COMMENT '标签_出租率_酒店',
--     occ_pickup_htl_l12h DOUBLE COMMENT '过去12小时_出租率增量_酒店',
--     occ_pickup_htl_l24h DOUBLE COMMENT '过去24小时_出租率增量_酒店',
--     occ_pickup_htl_l4h DOUBLE COMMENT '过去4小时_出租率增量_酒店',
--     occ_pickup_htl_l8h DOUBLE COMMENT '过去8小时_出租率增量_酒店',
--     occ_pickup_label_htl DOUBLE COMMENT '标签_出租率增量_酒店',
--     otb_cur_htl DOUBLE COMMENT '当前_已售间夜_酒店',
--     otb_cur_htl_l12h DOUBLE COMMENT '过去12小时_已售间夜_酒店',
--     otb_cur_htl_l24h DOUBLE COMMENT '过去24小时_已售间夜_酒店',
--     otb_cur_htl_l4h DOUBLE COMMENT '过去4小时_已售间夜_酒店',
--     otb_cur_htl_l8h DOUBLE COMMENT '过去8小时_已售间夜_酒店',
--     otb_cur_htl_real DOUBLE COMMENT '当前_实际已售间夜_酒店',
--     pred_pickup DOUBLE COMMENT '预测增量',
--     pred_pickup_01 DOUBLE COMMENT '预测增量_01',
--     pred_pickup_09 DOUBLE COMMENT '预测增量_09',
--     predict_remain_hour INT COMMENT '预测剩余小时数',
--     predict_time INT COMMENT '预测时间戳',
--     real_time INT COMMENT '实时时间戳',
--     request_time INT COMMENT '请求时间戳',
--     room_count DOUBLE COMMENT '总房量',
--     roomcount_cur_htl DOUBLE COMMENT '当前_总房量_酒店',
--     rt_mktprice_cur_htl DOUBLE COMMENT '当前_门市价_酒店',
--     rt_mktprice_cur_htl_l12h DOUBLE COMMENT '过去12小时_门市价_酒店',
--     rt_mktprice_cur_htl_l24h DOUBLE COMMENT '过去24小时_门市价_酒店',
--     rt_mktprice_cur_htl_l4h DOUBLE COMMENT '过去4小时_门市价_酒店',
--     rt_mktprice_cur_htl_l8h DOUBLE COMMENT '过去8小时_门市价_酒店',
--     rt_mktprice_cur_vs_dow_htl_diff DOUBLE COMMENT '当前vs同星期_门市价差值_酒店',
--     rt_mktprice_cur_vs_dow_htl_ratio DOUBLE COMMENT '当前vs同星期_门市价比率_酒店',
--     rt_mktprice_dow_area DOUBLE COMMENT '同星期_门市价_商圈',
--     rt_mktprice_dow_city DOUBLE COMMENT '同星期_门市价_城市',
--     rt_mktprice_dow_htl DOUBLE COMMENT '同星期_门市价_酒店',
--     rt_mktprice_dow_htl_vs_area_ratio DOUBLE COMMENT '同星期_酒店vs商圈_门市价比率',
--     rt_mktprice_dow_htl_vs_city_ratio DOUBLE COMMENT '同星期_酒店vs城市_门市价比率',
--     tmp_12h_ago_ts INT COMMENT '临时_12小时前时间戳',
--     tmp_24h_ago_ts INT COMMENT '临时_24小时前时间戳',
--     tmp_4h_ago_ts INT COMMENT '临时_4小时前时间戳',
--     tmp_8h_ago_ts INT COMMENT '临时_8小时前时间戳',
--     today_start_ts INT COMMENT '今日开始时间戳',
--     window_time INT COMMENT '窗口时间戳'
-- ) 
-- PARTITIONED BY (pt STRING COMMENT '日期分区(yyyy-mm-dd)') 
-- ROW FORMAT SERDE 'org.apache.hadoop.hive.ql.io.parquet.serde.ParquetHiveSerDe'
-- WITH serdeproperties(
--   'odps.properties.rolearn'='acs:ram::1334605893728134:role/AliyunODPSPAIDefaultRole',
--   'mcfed.parquet.compression'='zstd'
-- )
-- STORED AS parquet
-- LOCATION 'oss://oss-cn-shanghai-internal.aliyuncs.com/hz-algo-bucket/external_table/ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_oss'
-- ;


INSERT OVERWRITE table ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_oss PARTITION(pt)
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
,occ_cur_htl
,occ_cur_htl_l12h
,occ_cur_htl_l24h
,occ_cur_htl_l4h
,occ_cur_htl_l8h
,occ_cur_htl_real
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
from algo_workspace_stand.ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg
where pt='${p1d}'
;

