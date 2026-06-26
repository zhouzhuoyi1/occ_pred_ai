--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2026-04-13 18:30:48
--********************************************************************--
-- show create table ads_pricing_hotel_comprehensive_features_d_fg;

-- drop table ads_pricing_hotel_comprehensive_features_d_fg_oss;

-- CREATE EXTERNAL TABLE IF NOT EXISTS algo_workspace_dev.ads_pricing_hotel_comprehensive_features_d_fg_oss
-- (
-- 3d_ago_start_ts INT, 
-- 3d_ago_start_ts_tmp FLOAT, 
-- 4h_ago_ts INT, 
-- areano STRING, 
-- bizday STRING, 
-- cityno STRING, 
-- clk_uv_cur_htl FLOAT, 
-- clk_uv_cur_htl_l4h FLOAT, 
-- clk_uv_dow_area FLOAT, 
-- clk_uv_dow_area_brandlevel FLOAT, 
-- clk_uv_dow_city FLOAT, 
-- clk_uv_dow_city_brandlevel FLOAT, 
-- clk_uv_dow_htl FLOAT, 
-- clk_uv_ord_prob_dow_htl FLOAT, 
-- clk_uv_pickup_htl_l4h FLOAT, 
-- cur_remain_hour INT, 
-- day_time INT, 
-- exp_uv_cur_htl FLOAT, 
-- exp_uv_cur_htl_l4h FLOAT, 
-- exp_uv_dow_area FLOAT, 
-- exp_uv_dow_area_brandlevel FLOAT, 
-- exp_uv_dow_city FLOAT, 
-- exp_uv_dow_city_brandlevel FLOAT, 
-- exp_uv_dow_htl FLOAT, 
-- exp_uv_ord_prob_dow_htl FLOAT, 
-- exp_uv_pickup_htl_l4h FLOAT, 
-- hotel_id STRING, 
-- hotel_inner_grade_id STRING, 
-- hour_time INT, 
-- mktprice_change_htl_l4h FLOAT, 
-- occ_cur_htl FLOAT, 
-- occ_cur_htl_l4h FLOAT, 
-- occ_dow_area FLOAT, 
-- occ_dow_area_brandlevel FLOAT, 
-- occ_dow_city FLOAT, 
-- occ_dow_city_brandlevel FLOAT, 
-- occ_dow_htl FLOAT, 
-- occ_dow_htl_l4h FLOAT, 
-- occ_dow_pickup_htl_l4h FLOAT, 
-- occ_label_htl FLOAT, 
-- occ_pickup_htl_l4h FLOAT, 
-- occ_pickup_label_htl FLOAT, 
-- otb_cur_htl FLOAT, 
-- otb_cur_htl_l4h FLOAT, 
-- pred_pickup FLOAT, 
-- pred_pickup_01 FLOAT, 
-- pred_pickup_09 FLOAT, 
-- predict_remain_hour INT, 
-- predict_time INT, 
-- roomcount_cur_htl FLOAT, 
-- rt_mktprice_cur_htl FLOAT, 
-- rt_mktprice_cur_htl_l4h FLOAT, 
-- rt_mktprice_dow_area FLOAT, 
-- rt_mktprice_dow_city FLOAT, 
-- rt_mktprice_dow_htl FLOAT, 
-- tmp_4h_ago_ts INT, 
-- window_time INT
-- ) 
-- PARTITIONED BY (pt STRING COMMENT '日期分区(yyyy-mm-dd)') 
-- ROW FORMAT SERDE 'org.apache.hadoop.hive.ql.io.parquet.serde.ParquetHiveSerDe'
-- WITH serdeproperties(
--   'odps.properties.rolearn'='acs:ram::1334605893728134:role/AliyunODPSPAIDefaultRole',
--   'mcfed.parquet.compression'='zstd'
-- )
-- STORED AS parquet
-- LOCATION 'oss://oss-cn-shanghai-internal.aliyuncs.com/hz-algo-bucket-dev/price_occ/3docc/data/ads_pricing_hotel_comprehensive_features_d_fg_oss'
-- ;
INSERT OVERWRITE table  algo_workspace_dev.ads_pricing_hotel_comprehensive_features_d_fg_oss PARTITION(pt)
select * from algo_workspace_dev.ads_pricing_hotel_comprehensive_features_d_fg
where pt='2026-03-20';



-- drop table algo_workspace_dev.ads_pricing_hotel_comprehensive_features_d_fg;

-- select * from algo_workspace_dev.ads_pricing_hotel_comprehensive_features_d_fg where pt='2026-03-23' limit 10;