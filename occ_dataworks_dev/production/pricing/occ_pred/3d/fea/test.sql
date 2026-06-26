--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2026-04-07 14:13:31
--********************************************************************--
select count(1) from dws_trd_pricing_otb_occ_seq_3d_1h_d
where pt = '${p1d}'
-- and hotel_id='9033211'
and otb_cur_city_96h_seq<>'0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0;0.0'
-- limit 100;
;



SELECT
    hotelno AS hotel_id,
    cityno,
    trade_area_code,
    innerlevelcode
FROM hz_dw_dwd.dim_hb_com_hotel_df
WHERE pt = '${p1d}'
    AND hotelstateid = 1
    AND isinternational = 0
    and hotelno='2640005';





select count(1) from algo_workspace_stand.dws_trd_pricing_otb_occ_seq_3d_1h_d
where pt = '${p1d}'
and cityno is NOT null
union all 
select count(1) from algo_workspace_stand.dws_trd_pricing_otb_occ_dow_seq_3d_1h_d
where pt = '${p1d}'
and cityno is NOT null
union all 
select count(1) from algo_workspace_stand.dws_traf_pricing_htl_event_seq_3d_1h_d
where pt = '${p1d}'
and cityno is NOT null

union all 
select count(1) from algo_workspace_stand.dws_traf_pricing_htl_event_dow_seq_3d_1h_d
where pt = '${p1d}'
and cityno is NOT null

union all 
select count(1) from algo_workspace_stand.dws_rm_pricing_mktprice_seq_3d_1h_d
where pt = '${p1d}'
and cityno is NOT null

union all 
select count(1) from algo_workspace_stand.dws_rm_pricing_mktprice_dow_seq_3d_1h_d
where pt = '${p1d}'
and cityno is NOT null
;





select * from algo_workspace_stand.dws_trd_pricing_otb_occ_seq_3d_1h_d
where pt = '${p1d}'
and cityno is NOT null
limit 10;


select * from algo_workspace_stand.dws_trd_pricing_otb_occ_dow_seq_3d_1h_d
where pt = '${p1d}'
and cityno is NOT null
limit 10;

select * from algo_workspace_stand.dws_traf_pricing_htl_event_seq_3d_1h_d
where pt = '${p1d}'
and cityno is NOT null
limit 10;

select * from algo_workspace_stand.dws_traf_pricing_htl_event_dow_seq_3d_1h_d
where pt = '${p1d}'
and cityno is NOT null
limit 10;

select * from algo_workspace_stand.dws_rm_pricing_mktprice_seq_3d_1h_d
where pt = '${p1d}'
and cityno is NOT null
limit 10;

select * from algo_workspace_stand.dws_rm_pricing_mktprice_dow_seq_3d_1h_d
where pt = '${p1d}'
and cityno is NOT null
limit 10;
;


select * from ads_pricing_hotel_seq_feat_96h_d
where pt = '${p0d}'
and cityno is NOT null
limit 10;


select * from ads_pricing_hotel_comprehensive_features_d
where pt = '2026-03-23'
limit 1;


select * from ads_pricing_hotel_comprehensive_features_d_fg  where pt='2026-03-23' limit 10; 

select * from dws_rm_pricing_mktprice_dow_seq_3d_1h_d where pt='2026-04-21'
and cityno is not null
limit 10;


select * from ads_pricing_hotel_seq_feat_dow_4w_96h_d where pt='2026-04-21'
and cityno is not null
limit 10;


INSERT OVERWRITE TABLE algo_workspace_stand.ads_pricing_hotel_feat_chronos_pred_result_d PARTITION(pt)
select
hotel_id
,remain_hr
,bizday
,occ_cur_htl
,occ_l0d_htl
,occ_rtd_pickup_htl
,occ_rtd_htl_pickup_pred
,occ_rtd_htl_pickup_pred_pctile_10
,occ_rtd_htl_pickup_pred_pctile_90
,pt
from algo_workspace_dev.ads_pricing_hotel_feat_chronos_pred_result_d
WHERE pt BETWEEN '2025-12-01' and '2026-04-19';

SELECT  * from algo_workspace_stand.ads_pricing_hotel_seq_feat_dow_4w_96h_d
WHERE pt='2026-04-22'
limit 10;


-- drop TABLE  algo_workspace_dev.ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_oss;


CREATE EXTERNAL TABLE IF NOT EXISTS ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_oss
(
     12h_ago_ts INT COMMENT '12小时前时间戳',
         24h_ago_ts INT COMMENT '24小时前时间戳',
         3d_ago_start_ts INT COMMENT '3天前开始时间戳',
         4h_ago_ts INT COMMENT '4小时前时间戳',
         8h_ago_ts INT COMMENT '8小时前时间戳',
         areano STRING COMMENT '商圈编码',
         bizday STRING COMMENT '营业日(yyyy-mm-dd)',
         cityno STRING COMMENT '城市No',
         clk_uv_cur_htl DOUBLE COMMENT '当前_点击独立用户数_酒店',
         clk_uv_cur_htl_l12h DOUBLE COMMENT '过去12小时_点击独立用户数_酒店',
         clk_uv_cur_htl_l24h DOUBLE COMMENT '过去24小时_点击独立用户数_酒店',
         clk_uv_cur_htl_l4h DOUBLE COMMENT '过去4小时_点击独立用户数_酒店',
         clk_uv_cur_htl_l8h DOUBLE COMMENT '过去8小时_点击独立用户数_酒店',
         clk_uv_cur_vs_dow_htl_diff DOUBLE COMMENT '当前vs同星期_点击独立用户数差值_酒店',
         clk_uv_cur_vs_dow_htl_ratio DOUBLE COMMENT '当前vs同星期_点击独立用户数比率_酒店',
         clk_uv_dow_area DOUBLE COMMENT '同星期_点击独立用户数_商圈',
         clk_uv_dow_area_brandlevel DOUBLE COMMENT '同星期_点击独立用户数_品牌等级_商圈',
         clk_uv_dow_city DOUBLE COMMENT '同星期_点击独立用户数_城市',
         clk_uv_dow_city_brandlevel DOUBLE COMMENT '同星期_点击独立用户数_品牌等级_城市',
         clk_uv_dow_htl DOUBLE COMMENT '同星期_点击独立用户数_酒店',
         clk_uv_dow_htl_vs_area_brandlevel_ratio DOUBLE COMMENT '同星期_酒店vs品牌等级商圈_点击独立用户数比率',
         clk_uv_dow_htl_vs_area_ratio DOUBLE COMMENT '同星期_酒店vs商圈_点击独立用户数比率',
         clk_uv_dow_htl_vs_city_brandlevel_ratio DOUBLE COMMENT '同星期_酒店vs品牌等级城市_点击独立用户数比率',
         clk_uv_dow_htl_vs_city_ratio DOUBLE COMMENT '同星期_酒店vs城市_点击独立用户数比率',
         clk_uv_l3dtr_htl_hr_sum DOUBLE COMMENT '提前3天至当前_点击独立用户数小时累计_酒店',
         clk_uv_ord_prob_dow_htl DOUBLE COMMENT '同星期_点击独立用户数的下单概率_酒店',
         clk_uv_pickup_htl_l12h DOUBLE COMMENT '过去12小时_点击独立用户数增量_酒店',
         clk_uv_pickup_htl_l24h DOUBLE COMMENT '过去24小时_点击独立用户数增量_酒店',
         clk_uv_pickup_htl_l4h DOUBLE COMMENT '过去4小时_点击独立用户数增量_酒店',
         clk_uv_pickup_htl_l8h DOUBLE COMMENT '过去8小时_点击独立用户数增量_酒店',
         cur_remain_hour INT COMMENT '当前剩余小时数',
         day_time INT COMMENT '日期时间戳',
         exp_uv_cur_htl DOUBLE COMMENT '当前_曝光独立用户数_酒店',
         exp_uv_cur_htl_l12h DOUBLE COMMENT '过去12小时_曝光独立用户数_酒店',
         exp_uv_cur_htl_l24h DOUBLE COMMENT '过去24小时_曝光独立用户数_酒店',
         exp_uv_cur_htl_l4h DOUBLE COMMENT '过去4小时_曝光独立用户数_酒店',
         exp_uv_cur_htl_l8h DOUBLE COMMENT '过去8小时_曝光独立用户数_酒店',
         exp_uv_cur_vs_dow_htl_diff DOUBLE COMMENT '当前vs同星期_曝光独立用户数差值_酒店',
         exp_uv_cur_vs_dow_htl_ratio DOUBLE COMMENT '当前vs同星期_曝光独立用户数比率_酒店',
         exp_uv_dow_area DOUBLE COMMENT '同星期_曝光独立用户数_商圈',
         exp_uv_dow_area_brandlevel DOUBLE COMMENT '同星期_曝光独立用户数_品牌等级_商圈',
         exp_uv_dow_city DOUBLE COMMENT '同星期_曝光独立用户数_城市',
         exp_uv_dow_city_brandlevel DOUBLE COMMENT '同星期_曝光独立用户数_品牌等级_城市',
         exp_uv_dow_htl DOUBLE COMMENT '同星期_曝光独立用户数_酒店',
         exp_uv_dow_htl_vs_area_brandlevel_ratio DOUBLE COMMENT '同星期_酒店vs品牌等级商圈_曝光独立用户数比率',
         exp_uv_dow_htl_vs_area_ratio DOUBLE COMMENT '同星期_酒店vs商圈_曝光独立用户数比率',
         exp_uv_dow_htl_vs_city_brandlevel_ratio DOUBLE COMMENT '同星期_酒店vs品牌等级城市_曝光独立用户数比率',
         exp_uv_dow_htl_vs_city_ratio DOUBLE COMMENT '同星期_酒店vs城市_曝光独立用户数比率',
         exp_uv_l3dtr_htl_hr_sum DOUBLE COMMENT '提前3天至当前_曝光独立用户数小时累计_酒店',
         exp_uv_ord_prob_dow_htl DOUBLE COMMENT '同星期_曝光独立用户数的下单概率_酒店',
         exp_uv_pickup_htl_l12h DOUBLE COMMENT '过去12小时_曝光独立用户数增量_酒店',
         exp_uv_pickup_htl_l24h DOUBLE COMMENT '过去24小时_曝光独立用户数增量_酒店',
         exp_uv_pickup_htl_l4h DOUBLE COMMENT '过去4小时_曝光独立用户数增量_酒店',
         exp_uv_pickup_htl_l8h DOUBLE COMMENT '过去8小时_曝光独立用户数增量_酒店',
         hotel_id STRING NOT NULL COMMENT '酒店编码',
         hotel_inner_grade_id STRING COMMENT '酒店内部等级id',
         hour_time INT COMMENT '小时时间戳',
         mktprice_change_htl_l12h DOUBLE COMMENT '过去12小时_门市价变化_酒店',
         mktprice_change_htl_l24h DOUBLE COMMENT '过去24小时_门市价变化_酒店',
         mktprice_change_htl_l4h DOUBLE COMMENT '过去4小时_门市价变化_酒店',
         mktprice_change_htl_l8h DOUBLE COMMENT '过去8小时_门市价变化_酒店',
         occ_cur_htl DOUBLE COMMENT '当前_出租率_酒店',
         occ_cur_htl_l12h DOUBLE COMMENT '过去12小时_出租率_酒店',
         occ_cur_htl_l24h DOUBLE COMMENT '过去24小时_出租率_酒店',
         occ_cur_htl_l4h DOUBLE COMMENT '过去4小时_出租率_酒店',
         occ_cur_htl_l8h DOUBLE COMMENT '过去8小时_出租率_酒店',
         occ_cur_htl_real DOUBLE COMMENT '当前_实际出租率_酒店',
         occ_cur_vs_dow_htl_diff DOUBLE COMMENT '当前vs同星期_出租率差值_酒店',
         occ_cur_vs_dow_htl_ratio DOUBLE COMMENT '当前vs同星期_出租率比率_酒店',
         occ_dow_area DOUBLE COMMENT '同星期_出租率_商圈',
         occ_dow_area_brandlevel DOUBLE COMMENT '同星期_出租率_品牌等级_商圈',
         occ_dow_city DOUBLE COMMENT '同星期_出租率_城市',
         occ_dow_city_brandlevel DOUBLE COMMENT '同星期_出租率_品牌等级_城市',
         occ_dow_cur_htl DOUBLE COMMENT '同星期当前_出租率_酒店',
         occ_dow_htl DOUBLE COMMENT '同星期_出租率_酒店',
         occ_dow_htl_l12h DOUBLE COMMENT '同星期过去12小时_出租率_酒店',
         occ_dow_htl_l24h DOUBLE COMMENT '同星期过去24小时_出租率_酒店',
         occ_dow_htl_l4h DOUBLE COMMENT '同星期过去4小时_出租率_酒店',
         occ_dow_htl_l8h DOUBLE COMMENT '同星期过去8小时_出租率_酒店',
         occ_dow_htl_vs_area_brandlevel_ratio DOUBLE COMMENT '同星期_酒店vs品牌等级商圈_出租率比率',
         occ_dow_htl_vs_area_ratio DOUBLE COMMENT '同星期_酒店vs商圈_出租率比率',
         occ_dow_htl_vs_city_brandlevel_ratio DOUBLE COMMENT '同星期_酒店vs品牌等级城市_出租率比率',
         occ_dow_htl_vs_city_ratio DOUBLE COMMENT '同星期_酒店vs城市_出租率比率',
         occ_dow_pickup_cur2pred_htl DOUBLE COMMENT '同星期_从当前到预测的出租率增量_酒店',
         occ_dow_pickup_htl_l12h DOUBLE COMMENT '同星期过去12小时_出租率增量_酒店',
         occ_dow_pickup_htl_l24h DOUBLE COMMENT '同星期过去24小时_出租率增量_酒店',
         occ_dow_pickup_htl_l4h DOUBLE COMMENT '同星期过去4小时_出租率增量_酒店',
         occ_dow_pickup_htl_l8h DOUBLE COMMENT '同星期过去8小时_出租率增量_酒店',
         occ_dow_pred_htl DOUBLE COMMENT '同星期预测_出租率_酒店',
         occ_label_htl DOUBLE COMMENT '标签_出租率_酒店',
         occ_pickup_htl_l12h DOUBLE COMMENT '过去12小时_出租率增量_酒店',
         occ_pickup_htl_l24h DOUBLE COMMENT '过去24小时_出租率增量_酒店',
         occ_pickup_htl_l4h DOUBLE COMMENT '过去4小时_出租率增量_酒店',
         occ_pickup_htl_l8h DOUBLE COMMENT '过去8小时_出租率增量_酒店',
         occ_pickup_label_htl DOUBLE COMMENT '标签_出租率增量_酒店',
         otb_cur_htl DOUBLE COMMENT '当前_已售间夜_酒店',
         otb_cur_htl_l12h DOUBLE COMMENT '过去12小时_已售间夜_酒店',
         otb_cur_htl_l24h DOUBLE COMMENT '过去24小时_已售间夜_酒店',
         otb_cur_htl_l4h DOUBLE COMMENT '过去4小时_已售间夜_酒店',
         otb_cur_htl_l8h DOUBLE COMMENT '过去8小时_已售间夜_酒店',
         otb_cur_htl_real DOUBLE COMMENT '当前_实际已售间夜_酒店',
         pred_pickup DOUBLE COMMENT '预测增量',
         pred_pickup_01 DOUBLE COMMENT '预测增量_01',
         pred_pickup_09 DOUBLE COMMENT '预测增量_09',
         predict_remain_hour INT COMMENT '预测剩余小时数',
         predict_time INT COMMENT '预测时间戳',
         real_time INT COMMENT '实时时间戳',
         request_time INT COMMENT '请求时间戳',
         room_count DOUBLE COMMENT '总房量',
         roomcount_cur_htl DOUBLE COMMENT '当前_总房量_酒店',
         rt_mktprice_cur_htl DOUBLE COMMENT '当前_门市价_酒店',
         rt_mktprice_cur_htl_l12h DOUBLE COMMENT '过去12小时_门市价_酒店',
         rt_mktprice_cur_htl_l24h DOUBLE COMMENT '过去24小时_门市价_酒店',
         rt_mktprice_cur_htl_l4h DOUBLE COMMENT '过去4小时_门市价_酒店',
         rt_mktprice_cur_htl_l8h DOUBLE COMMENT '过去8小时_门市价_酒店',
         rt_mktprice_cur_vs_dow_htl_diff DOUBLE COMMENT '当前vs同星期_门市价差值_酒店',
         rt_mktprice_cur_vs_dow_htl_ratio DOUBLE COMMENT '当前vs同星期_门市价比率_酒店',
         rt_mktprice_dow_area DOUBLE COMMENT '同星期_门市价_商圈',
         rt_mktprice_dow_city DOUBLE COMMENT '同星期_门市价_城市',
         rt_mktprice_dow_htl DOUBLE COMMENT '同星期_门市价_酒店',
         rt_mktprice_dow_htl_vs_area_ratio DOUBLE COMMENT '同星期_酒店vs商圈_门市价比率',
         rt_mktprice_dow_htl_vs_city_ratio DOUBLE COMMENT '同星期_酒店vs城市_门市价比率',
         tmp_12h_ago_ts INT COMMENT '临时_12小时前时间戳',
         tmp_24h_ago_ts INT COMMENT '临时_24小时前时间戳',
         tmp_4h_ago_ts INT COMMENT '临时_4小时前时间戳',
         tmp_8h_ago_ts INT COMMENT '临时_8小时前时间戳',
         today_start_ts INT COMMENT '今日开始时间戳',
         window_time INT COMMENT '窗口时间戳'
) 
PARTITIONED BY (pt STRING COMMENT '日期分区(yyyy-mm-dd)') 
ROW FORMAT SERDE 'org.apache.hadoop.hive.ql.io.parquet.serde.ParquetHiveSerDe'
WITH serdeproperties(
  'odps.properties.rolearn'='acs:ram::1334605893728134:role/AliyunODPSPAIDefaultRole',
  'mcfed.parquet.compression'='zstd'
)
STORED AS parquet
LOCATION 'oss://oss-cn-shanghai-internal.aliyuncs.com/hz-algo-bucket-dev/external_table/ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_oss'
;

select * from 
algo_workspace_stand.ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg
where pt='2025-12-01'
limit 10;

select * from    algo_workspace_stand.ads_pricing_sample_hotel_seq_feat_96h_d
    WHERE   pt = '2025-12-03' limit 10;


    select * from    ads_pricing_sample_hotel_seq_feat_96h_d
    WHERE   pt = '2025-12-03' limit 10;



    -- ALTER TABLE ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg ADD COLUMNS occ_dow_htl_96h_seq STRING ;


    select * from  ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_v2
    where pt='2026-04-20'
    limit 10;



drop table algo_workspace_dev.ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_oss;
CREATE EXTERNAL TABLE IF NOT EXISTS algo_workspace_dev.ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_oss
(
     12h_ago_ts INT COMMENT '12小时前时间戳',
         24h_ago_ts INT COMMENT '24小时前时间戳',
         3d_ago_start_ts INT COMMENT '3天前开始时间戳',
         4h_ago_ts INT COMMENT '4小时前时间戳',
         8h_ago_ts INT COMMENT '8小时前时间戳',
         areano STRING COMMENT '商圈编码',
         bizday STRING COMMENT '营业日(yyyy-mm-dd)',
         cityno STRING COMMENT '城市No',
         clk_uv_cur_htl DOUBLE COMMENT '当前_点击独立用户数_酒店',
         clk_uv_cur_htl_l12h DOUBLE COMMENT '过去12小时_点击独立用户数_酒店',
         clk_uv_cur_htl_l24h DOUBLE COMMENT '过去24小时_点击独立用户数_酒店',
         clk_uv_cur_htl_l4h DOUBLE COMMENT '过去4小时_点击独立用户数_酒店',
         clk_uv_cur_htl_l8h DOUBLE COMMENT '过去8小时_点击独立用户数_酒店',
         clk_uv_cur_vs_dow_htl_diff DOUBLE COMMENT '当前vs同星期_点击独立用户数差值_酒店',
         clk_uv_cur_vs_dow_htl_ratio DOUBLE COMMENT '当前vs同星期_点击独立用户数比率_酒店',
         clk_uv_dow_area DOUBLE COMMENT '同星期_点击独立用户数_商圈',
         clk_uv_dow_area_brandlevel DOUBLE COMMENT '同星期_点击独立用户数_品牌等级_商圈',
         clk_uv_dow_city DOUBLE COMMENT '同星期_点击独立用户数_城市',
         clk_uv_dow_city_brandlevel DOUBLE COMMENT '同星期_点击独立用户数_品牌等级_城市',
         clk_uv_dow_htl DOUBLE COMMENT '同星期_点击独立用户数_酒店',
         clk_uv_dow_htl_vs_area_brandlevel_ratio DOUBLE COMMENT '同星期_酒店vs品牌等级商圈_点击独立用户数比率',
         clk_uv_dow_htl_vs_area_ratio DOUBLE COMMENT '同星期_酒店vs商圈_点击独立用户数比率',
         clk_uv_dow_htl_vs_city_brandlevel_ratio DOUBLE COMMENT '同星期_酒店vs品牌等级城市_点击独立用户数比率',
         clk_uv_dow_htl_vs_city_ratio DOUBLE COMMENT '同星期_酒店vs城市_点击独立用户数比率',
         clk_uv_l3dtr_htl_hr_sum DOUBLE COMMENT '提前3天至当前_点击独立用户数小时累计_酒店',
         clk_uv_ord_prob_dow_htl DOUBLE COMMENT '同星期_点击独立用户数的下单概率_酒店',
         clk_uv_pickup_htl_l12h DOUBLE COMMENT '过去12小时_点击独立用户数增量_酒店',
         clk_uv_pickup_htl_l24h DOUBLE COMMENT '过去24小时_点击独立用户数增量_酒店',
         clk_uv_pickup_htl_l4h DOUBLE COMMENT '过去4小时_点击独立用户数增量_酒店',
         clk_uv_pickup_htl_l8h DOUBLE COMMENT '过去8小时_点击独立用户数增量_酒店',
         cur_remain_hour INT COMMENT '当前剩余小时数',
         day_time INT COMMENT '日期时间戳',
         exp_uv_cur_htl DOUBLE COMMENT '当前_曝光独立用户数_酒店',
         exp_uv_cur_htl_l12h DOUBLE COMMENT '过去12小时_曝光独立用户数_酒店',
         exp_uv_cur_htl_l24h DOUBLE COMMENT '过去24小时_曝光独立用户数_酒店',
         exp_uv_cur_htl_l4h DOUBLE COMMENT '过去4小时_曝光独立用户数_酒店',
         exp_uv_cur_htl_l8h DOUBLE COMMENT '过去8小时_曝光独立用户数_酒店',
         exp_uv_cur_vs_dow_htl_diff DOUBLE COMMENT '当前vs同星期_曝光独立用户数差值_酒店',
         exp_uv_cur_vs_dow_htl_ratio DOUBLE COMMENT '当前vs同星期_曝光独立用户数比率_酒店',
         exp_uv_dow_area DOUBLE COMMENT '同星期_曝光独立用户数_商圈',
         exp_uv_dow_area_brandlevel DOUBLE COMMENT '同星期_曝光独立用户数_品牌等级_商圈',
         exp_uv_dow_city DOUBLE COMMENT '同星期_曝光独立用户数_城市',
         exp_uv_dow_city_brandlevel DOUBLE COMMENT '同星期_曝光独立用户数_品牌等级_城市',
         exp_uv_dow_htl DOUBLE COMMENT '同星期_曝光独立用户数_酒店',
         exp_uv_dow_htl_vs_area_brandlevel_ratio DOUBLE COMMENT '同星期_酒店vs品牌等级商圈_曝光独立用户数比率',
         exp_uv_dow_htl_vs_area_ratio DOUBLE COMMENT '同星期_酒店vs商圈_曝光独立用户数比率',
         exp_uv_dow_htl_vs_city_brandlevel_ratio DOUBLE COMMENT '同星期_酒店vs品牌等级城市_曝光独立用户数比率',
         exp_uv_dow_htl_vs_city_ratio DOUBLE COMMENT '同星期_酒店vs城市_曝光独立用户数比率',
         exp_uv_l3dtr_htl_hr_sum DOUBLE COMMENT '提前3天至当前_曝光独立用户数小时累计_酒店',
         exp_uv_ord_prob_dow_htl DOUBLE COMMENT '同星期_曝光独立用户数的下单概率_酒店',
         exp_uv_pickup_htl_l12h DOUBLE COMMENT '过去12小时_曝光独立用户数增量_酒店',
         exp_uv_pickup_htl_l24h DOUBLE COMMENT '过去24小时_曝光独立用户数增量_酒店',
         exp_uv_pickup_htl_l4h DOUBLE COMMENT '过去4小时_曝光独立用户数增量_酒店',
         exp_uv_pickup_htl_l8h DOUBLE COMMENT '过去8小时_曝光独立用户数增量_酒店',
         hotel_id STRING NOT NULL COMMENT '酒店编码',
         hotel_inner_grade_id STRING COMMENT '酒店内部等级id',
         hour_time INT COMMENT '小时时间戳',
         mktprice_change_htl_l12h DOUBLE COMMENT '过去12小时_门市价变化_酒店',
         mktprice_change_htl_l24h DOUBLE COMMENT '过去24小时_门市价变化_酒店',
         mktprice_change_htl_l4h DOUBLE COMMENT '过去4小时_门市价变化_酒店',
         mktprice_change_htl_l8h DOUBLE COMMENT '过去8小时_门市价变化_酒店',
         occ_cur_htl DOUBLE COMMENT '当前_出租率_酒店',
         occ_cur_htl_l12h DOUBLE COMMENT '过去12小时_出租率_酒店',
         occ_cur_htl_l24h DOUBLE COMMENT '过去24小时_出租率_酒店',
         occ_cur_htl_l4h DOUBLE COMMENT '过去4小时_出租率_酒店',
         occ_cur_htl_l8h DOUBLE COMMENT '过去8小时_出租率_酒店',
         occ_cur_htl_real DOUBLE COMMENT '当前_实际出租率_酒店',
         occ_cur_vs_dow_htl_diff DOUBLE COMMENT '当前vs同星期_出租率差值_酒店',
         occ_cur_vs_dow_htl_ratio DOUBLE COMMENT '当前vs同星期_出租率比率_酒店',
         occ_dow_area DOUBLE COMMENT '同星期_出租率_商圈',
         occ_dow_area_brandlevel DOUBLE COMMENT '同星期_出租率_品牌等级_商圈',
         occ_dow_city DOUBLE COMMENT '同星期_出租率_城市',
         occ_dow_city_brandlevel DOUBLE COMMENT '同星期_出租率_品牌等级_城市',
         occ_dow_cur_htl DOUBLE COMMENT '同星期当前_出租率_酒店',
         occ_dow_htl DOUBLE COMMENT '同星期_出租率_酒店',
         occ_dow_htl_96h_seq STRING COMMENT '同星期_出租率_酒店_过去96小时序列-从近到远',
         occ_dow_htl_l12h DOUBLE COMMENT '同星期过去12小时_出租率_酒店',
         occ_dow_htl_l24h DOUBLE COMMENT '同星期过去24小时_出租率_酒店',
         occ_dow_htl_l4h DOUBLE COMMENT '同星期过去4小时_出租率_酒店',
         occ_dow_htl_l8h DOUBLE COMMENT '同星期过去8小时_出租率_酒店',
         occ_dow_htl_vs_area_brandlevel_ratio DOUBLE COMMENT '同星期_酒店vs品牌等级商圈_出租率比率',
         occ_dow_htl_vs_area_ratio DOUBLE COMMENT '同星期_酒店vs商圈_出租率比率',
         occ_dow_htl_vs_city_brandlevel_ratio DOUBLE COMMENT '同星期_酒店vs品牌等级城市_出租率比率',
         occ_dow_htl_vs_city_ratio DOUBLE COMMENT '同星期_酒店vs城市_出租率比率',
         occ_dow_pickup_cur2pred_htl DOUBLE COMMENT '同星期_从当前到预测的出租率增量_酒店',
         occ_dow_pickup_htl_l12h DOUBLE COMMENT '同星期过去12小时_出租率增量_酒店',
         occ_dow_pickup_htl_l24h DOUBLE COMMENT '同星期过去24小时_出租率增量_酒店',
         occ_dow_pickup_htl_l4h DOUBLE COMMENT '同星期过去4小时_出租率增量_酒店',
         occ_dow_pickup_htl_l8h DOUBLE COMMENT '同星期过去8小时_出租率增量_酒店',
         occ_dow_pred_htl DOUBLE COMMENT '同星期预测_出租率_酒店',
         occ_label_htl DOUBLE COMMENT '标签_出租率_酒店',
         occ_pickup_htl_l12h DOUBLE COMMENT '过去12小时_出租率增量_酒店',
         occ_pickup_htl_l24h DOUBLE COMMENT '过去24小时_出租率增量_酒店',
         occ_pickup_htl_l4h DOUBLE COMMENT '过去4小时_出租率增量_酒店',
         occ_pickup_htl_l8h DOUBLE COMMENT '过去8小时_出租率增量_酒店',
         occ_pickup_label_htl DOUBLE COMMENT '标签_出租率增量_酒店',
         otb_cur_htl DOUBLE COMMENT '当前_已售间夜_酒店',
         otb_cur_htl_l12h DOUBLE COMMENT '过去12小时_已售间夜_酒店',
         otb_cur_htl_l24h DOUBLE COMMENT '过去24小时_已售间夜_酒店',
         otb_cur_htl_l4h DOUBLE COMMENT '过去4小时_已售间夜_酒店',
         otb_cur_htl_l8h DOUBLE COMMENT '过去8小时_已售间夜_酒店',
         otb_cur_htl_real DOUBLE COMMENT '当前_实际已售间夜_酒店',
         pred_pickup DOUBLE COMMENT '预测增量',
         pred_pickup_01 DOUBLE COMMENT '预测增量_01',
         pred_pickup_09 DOUBLE COMMENT '预测增量_09',
         predict_remain_hour INT COMMENT '预测剩余小时数',
         predict_time INT COMMENT '预测时间戳',
         real_time INT COMMENT '实时时间戳',
         request_time INT COMMENT '请求时间戳',
         room_count DOUBLE COMMENT '总房量',
         roomcount_cur_htl DOUBLE COMMENT '当前_总房量_酒店',
         rt_mktprice_cur_htl DOUBLE COMMENT '当前_门市价_酒店',
         rt_mktprice_cur_htl_l12h DOUBLE COMMENT '过去12小时_门市价_酒店',
         rt_mktprice_cur_htl_l24h DOUBLE COMMENT '过去24小时_门市价_酒店',
         rt_mktprice_cur_htl_l4h DOUBLE COMMENT '过去4小时_门市价_酒店',
         rt_mktprice_cur_htl_l8h DOUBLE COMMENT '过去8小时_门市价_酒店',
         rt_mktprice_cur_vs_dow_htl_diff DOUBLE COMMENT '当前vs同星期_门市价差值_酒店',
         rt_mktprice_cur_vs_dow_htl_ratio DOUBLE COMMENT '当前vs同星期_门市价比率_酒店',
         rt_mktprice_dow_area DOUBLE COMMENT '同星期_门市价_商圈',
         rt_mktprice_dow_city DOUBLE COMMENT '同星期_门市价_城市',
         rt_mktprice_dow_htl DOUBLE COMMENT '同星期_门市价_酒店',
         rt_mktprice_dow_htl_vs_area_ratio DOUBLE COMMENT '同星期_酒店vs商圈_门市价比率',
         rt_mktprice_dow_htl_vs_city_ratio DOUBLE COMMENT '同星期_酒店vs城市_门市价比率',
         tmp_12h_ago_ts INT COMMENT '临时_12小时前时间戳',
         tmp_24h_ago_ts INT COMMENT '临时_24小时前时间戳',
         tmp_4h_ago_ts INT COMMENT '临时_4小时前时间戳',
         tmp_8h_ago_ts INT COMMENT '临时_8小时前时间戳',
         today_start_ts INT COMMENT '今日开始时间戳',
         window_time INT COMMENT '窗口时间戳'
) 
PARTITIONED BY (pt STRING COMMENT '日期分区(yyyy-mm-dd)') 
ROW FORMAT SERDE 'org.apache.hadoop.hive.ql.io.parquet.serde.ParquetHiveSerDe'
WITH serdeproperties(
  'odps.properties.rolearn'='acs:ram::1334605893728134:role/AliyunODPSPAIDefaultRole',
  'mcfed.parquet.compression'='zstd'
)
STORED AS parquet
LOCATION 'oss://oss-cn-shanghai-internal.aliyuncs.com/hz-algo-bucket-dev/external_table/ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_oss'
;


select * from algo_workspace_stand.ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_oss
where pt='2026-04-21'
limit 10;


select bizday,remain_hr,
round(avg(abs(occ_rtd_pickup_pred_xgb_htl-occ_rtd_pickup_htl)),6) as xgb_mae,
round(avg(abs(occ_rtd_pickup_pred_chronos_htl-occ_rtd_pickup_htl)),6) as chronos_mae,
round(avg(occ_rtd_pickup_htl),6) as real_pickup,
round(avg(occ_rtd_pickup_pred_xgb_htl),6) as xgb_pickup,
round(avg(occ_rtd_pickup_pred_chronos_htl),6) as chronos_pickup
from algo_workspace_stand.ads_pricing_sample_occ_pred_flatten_72h_d
where pt='2026-04-22'
GROUP BY bizday,remain_hr
ORDER BY bizday,remain_hr;



select bizday,remain_hr,
round(avg(abs(occ_rtd_pickup_pred_xgb_htl-occ_rtd_pickup_htl)),6) as xgb_mae,
round(avg(abs(occ_rtd_pickup_pred_chronos_htl-occ_rtd_pickup_htl)),6) as chronos_mae,
round(avg(occ_rtd_pickup_htl),6) as real_pickup,
round(avg(occ_rtd_pickup_pred_xgb_htl),6) as xgb_pickup,
round(avg(occ_rtd_pickup_pred_chronos_htl),6) as chronos_pickup
from algo_workspace_dev.ads_pricing_sample_occ_pred_flatten_72h_d
where pt='2026-04-22'
GROUP BY bizday,remain_hr
ORDER BY bizday,remain_hr;


select * from algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d where pt='2026-04-01'
and hotel_id='0100006'
limit 100;


select * from ads_pricing_hotel_feat_explain_v2_d where pt='2026-04-29'
-- and hotel_id='0100006'
and hotel_bizday_id='0370381@2026-04-29'
limit 100;



INSERT OVERWRITE TABLE algo_workspace_stand.ads_pricing_sample_occ_pred_flatten_72h_d partition(pt)
select * from algo_workspace_dev.ads_pricing_sample_occ_pred_flatten_72h_d
where pt ='2026-04-19';



SELECT  * from algo_workspace_stand.ads_pricing_hotel_seq_feat_dow_4w_96h_d
where pt='2026-04-29'
limit 10;


select * from algo_workspace_stand.ads_pricing_sample_hotel_seq_feat_96h_cross72h_d
where pt='2026-04-29'
limit 10;



select *
FROM algo_workspace_stand.easlog_pricing_callback_log 
WHERE ds='20260505'
AND `model` = 'occ_pred_tft_v2' 
-- AND module = 'predict' 
AND module = 'fg' 
and mm='00'
limit 100;



select *
FROM algo_workspace_stand.easlog_pricing_callback_log 
WHERE ds='20260505'
AND `model` = 'occ_pred_tft_v2' 
-- AND module = 'predict' 
AND module = 'fg' 
and mm='00'
and request_id in ('729ea9a7-b6e8-47f3-97d0-7d831c1de4b7')
limit 100;



select
a.hotel_id,
a.bizday,
a.remain_hr,
featureNames,
featureValues,
array_position(names_array, '"occ_cur_vs_dow_htl_diff"'),
values_array[68],
values_array[-1+array_position(names_array,'"occ_cur_vs_dow_htl_diff"')]  as c1,
REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_vs_dow_htl_diff"')],'[\"]','') as c2
from
(
SELECT
split(itemid,'@')[0] as hotel_id,
split(itemid,'@')[1] as bizday,
cast(split(itemid,'@')[2] as int) as remain_hr,
GET_JSON_OBJECT(before, '$.featureNames') as featureNames,
GET_JSON_OBJECT(before, '$.featureValues') as featureValues,

regexp_extract_all(
REGEXP_REPLACE(GET_JSON_OBJECT(before, '$.featureNames'), '^\\[|\\]$', ''),
'(\\[\\d+(?:,\\d+)*\\]|"[^"]*"|\\d+\\.?\\d*|null)',  -- 增加 null 匹配
0) AS names_array,
regexp_extract_all(
REGEXP_REPLACE(GET_JSON_OBJECT(before, '$.featureValues'), '^\\[|\\]$', ''),
'(\\[\\d+(?:,\\d+)*\\]|"[^"]*"|\\d+\\.?\\d*|null)',  -- 增加 null 匹配
0) AS values_array

FROM algo_workspace_stand.easlog_pricing_callback_log 
WHERE ds='2026050'
AND `model` = 'occ_pred_tft_v2' 
AND module = 'predict' 
and mm='00'
and request_id='729ea9a7-b6e8-47f3-97d0-7d831c1de4b7'
) a
where SIZE(names_array)=132;



select * from algo_workspace_stand.ads_pricing_sample_hotel_seq_feat_96h_cross72h_d
where pt='2026-05-05'
limit 10;



select * from ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg
where pt='2026-04-20'
limit 100;



select * from ads_pricing_hotel_feat_chronos_dayhour_d
where pt='2026-05-08'
and hotel_id='0100006'
limit 1000;



select * from  algo_workspace_stand.easlog_pricing_callback_log 
WHERE ds='20260508'
AND `model` = 'occ_pred_tft_v2' 
AND module = 'predict' 
and hh='19'
and mm='00'
limit 100
;



select occ_cur_htl,* from algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d
where pt>='2026-05-05'
and hotel_id='9020186'
and remain_hr in (0,25);





-- drop TABLE algo_workspace_dev.ads_pricing_hotel_feat_chronos_pred_result_d;



INSERT OVERWRITE TABLE algo_workspace_stand.ads_pricing_hotel_feat_chronos_pred_result_d partition(pt)
SELECT * from algo_workspace_dev.ads_pricing_hotel_feat_chronos_pred_result_d
where pt BETWEEN '2026-01-01' and '2026-04-30';





SELECT * from algo_workspace_stand.ads_pricing_hotel_feat_chronos_dayhour_d
where pt='2026-05-0'
-- and hotel_bizday_hour_id='2004395@2026-05-09@19'
and hotel_id='2004395'
limit 100;


SELECT * from algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d
where pt='2026-05-08'
and  hotel_id='9016713';


SELECT * from algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d 
where pt='2026-05-08'
and  hotel_id='9016713';

SELECT *
FROM algo_workspace_stand.easlog_pricing_callback_log 
WHERE ds='20260508'
AND `model` = 'occ_pred_tft_v2' 
AND module = 'fg' 
and mm='00'
and hh='23'
and itemid like '9016713@2026-05-10%';


select cur_remain_hour,avg(occ_cur_htl_l24h),avg(occ_cur_htl_l12h),avg(occ_cur_htl_l8h),avg(occ_cur_htl_l4h),avg(occ_cur_htl) from algo_workspace_stand.ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_oss 
where pt ='2026-04-22'
-- and hotel_id='9016713'
-- limit 1000;
GROUP BY cur_remain_hour;

select * from 
ads_pricing_sample_occ_pred_flatten_72h_d
where  pt='2026-04-22'
limit 10;




SELECT
*
FROM algo_workspace_stand.easlog_pricing_callback_log 
WHERE ds='20260514'
AND `model` = 'occ_pred_tft_v2' 
AND module = 'predict' 
and request_id like 'test%'
limit 10;



select * from algo_workspace_stand.ads_pricing_hotel_feat_chronos_pred_result_d
where pt='2026-04-20'

limit 10;



CREATE TABLE IF NOT EXISTS ads_pricing_hotel_feat_chronos_pred_result_d_150(
	hotel_id STRING NOT NULL COMMENT '酒店编码',
	 remain_hr DOUBLE COMMENT '营业日结束剩余小时数',
	 bizday STRING COMMENT '营业日(yyyy-mm-dd)',
	 occ_cur_htl STRING COMMENT '当前_酒店_出租率',
	 occ_l0d_htl STRING COMMENT '当天_酒店_出租率',
	 occ_rtd_pickup_htl STRING COMMENT '当前截至24点_增量&酒店_出租率',
	 occ_rtd_htl_pickup_pred STRING COMMENT '当前截至24点_酒店&增量&预测_出租率',
	 occ_rtd_htl_pickup_pred_pctile_10 STRING COMMENT '当前截至24点_酒店&增量&预测&分位数&10_出租率',
	 occ_rtd_htl_pickup_pred_pctile_90 STRING COMMENT '当前截至24点_酒店&增量&预测&分位数&90_出租率'
) 
PARTITIONED BY (pt STRING COMMENT '日期分区(yyyy-mm-dd)') STORED AS aliorc 
TBLPROPERTIES ('columnar.nested.type'='true',
	 'comment'='chronos预测结果表');



INSERT OVERWRITE TABLE algo_workspace_stand.ads_pricing_hotel_feat_chronos_pred_result_d partition(pt)
SELECT * from algo_workspace_dev.ads_pricing_hotel_feat_chronos_pred_result_d_150
where pt BETWEEN '2026-01-01' and '2026-05-05';



-- 评测2周数据，每天与前一天比较 order_prob_v2 变化
SELECT 
    pt,
    user_id,
    order_prob_today,
    order_prob_yesterday,
    order_prob_today - order_prob_yesterday AS order_prob_diff
FROM (
    SELECT 
        pt,
        user_id,
        order_prob_v2 AS order_prob_today,
        LAG(order_prob_v2) OVER (PARTITION BY user_id ORDER BY pt) AS order_prob_yesterday
    FROM algo_workspace.search_user_stats_info_d_v5
    WHERE pt >= '2026-04-29' 
      AND pt <= '2026-05-12'
) t
WHERE order_prob_yesterday IS NOT NULL  -- 排除第一天（无前一天数据）
ORDER BY pt, user_id;





-- 评测2周：每天与前一天比较 order_prob_v2，按日期 group by 汇总
SELECT 
    pt AS compare_date,           -- 对比日期（今天）
    COUNT(user_id) AS user_cnt,     -- 当天用户数
    avg(order_prob_v2) as order_prob_avg,

    AVG(order_prob_diff) AS avg_order_prob_diff,      -- 当天 order_prob 平均变化
    STDDEV(order_prob_diff) AS std_order_prob_diff,   -- 当天 order_prob 变化标准差
    MAX(order_prob_diff) AS max_order_prob_diff,      -- 最大增幅
    MIN(order_prob_diff) AS min_order_prob_diff,       -- 最大降幅
    APPROX_PERCENTILE(order_prob_diff, 0.1) AS p10_order_prob_diff,   -- 10分位
    APPROX_PERCENTILE(order_prob_diff, 0.5) AS p50_order_prob_diff,     -- 50分位
    APPROX_PERCENTILE(order_prob_diff, 0.9) AS p90_order_prob_diff     -- 90分位

FROM (
    SELECT 
        pt,
        user_id,
        order_prob_v2,
        order_prob_v2 - LAG(order_prob_v2) OVER (PARTITION BY user_id ORDER BY pt) AS order_prob_diff
    FROM algo_workspace.search_user_stats_info_d_v5
    WHERE pt >= '2026-04-29' 
      AND pt <= '2026-05-12'
      and order_prob_v2>0
) t
WHERE order_prob_diff IS NOT NULL  -- 排除第一天（无前一天数据）
GROUP BY pt
ORDER BY pt;

select * from algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d_oss
where pt='2026-05-12'
and hotel_id='9032867';
-- limit 10;




select hotel_id,bizday,remain_hr,occ_cur_htl from algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d
WHERE pt BETWEEN '2026-05-09' and '2026-05-13'
and remain_hr=0;





select
        hotel_id
         ,bizday
         ,cast(leadtimeh as int) as remain_hr
         ,base_price
    from hz_dw_dwd.dwd_bizday_baseroom_baseprice
    WHERE dt=SUBSTR('${p7d}',1,7)
      and bizday='${p7d}'
      and oberseveday='${p7d}'
      and hotel_id='9001084';



      SELECT  * from algo_workspace_dev.ads_pricing_hotel_area_city_feat_d
      where pt='2026-04-01'
      and hotel_id='9001084';




select hotel_inner_grade_id,count(1) from
algo_workspace_dev.dws_trd_pricing_hotel_info
limit 10;


SELECT
    innerlevelcode,
    innerlevelname,
    count(1)
FROM hz_dw_dwd.dim_hb_com_hotel_df
WHERE pt = '${p1d}'
AND hotelstateid = 1
AND isinternational = 0
GROUP BY innerlevelcode,
    innerlevelname;


    select * from ads_pricing_hotel_feat_explain_v2_d
    where pt='2026-05-24'
    and SPLIT(hotel_bizday_hour_id,'@')[0]='9001084';

    select 
    count(1) as `count(1)`,
    avg(occ_1w_htl_dow) as `avg(occ_1w_htl_dow)`,
    avg(occ_1y_htl_lstyr) as `avg(occ_1y_htl_lstyr)`,
    avg(occ_1w_htl_dow_ldh) as `avg(occ_1w_htl_dow_ldh)`,
    avg(occ_1y_htl_lstyr_ldh) as `avg(occ_1y_htl_lstyr_ldh)`,
    avg(occ_4h_htl_dow_ldh_pickup) as `avg(occ_4h_htl_dow_ldh_pickup)`,
    avg(occ_4h_htl_lstyr_ldh_pickup) as `avg(occ_4h_htl_lstyr_ldh_pickup)`,
    avg(occ_1d_htl_dow_ldh_pickup) as `avg(occ_1d_htl_dow_ldh_pickup)`,
    avg(occ_1d_htl_lstyr_ldh_pickup) as `avg(occ_1d_htl_lstyr_ldh_pickup)`,
    avg(mktprice_1w_htl_dow_ldh) as `avg(mktprice_1w_htl_dow_ldh)`,
    avg(mktprice_1y_htl_lstyr_ldh) as `avg(mktprice_1y_htl_lstyr_ldh)` 
    from algo_workspace_stand.ads_pricing_hotel_feat_explain_v2_d
    where pt='2026-05-24'
    and cast(SPLIT(hotel_bizday_hour_id,'@')[2] as int)>24
    ;

    select 
    count(1) as `count(1)`,
    avg(occ_1w_htl_dow) as `avg(occ_1w_htl_dow)`,
    avg(occ_1y_htl_lstyr) as `avg(occ_1y_htl_lstyr)`,
    avg(occ_1w_htl_dow_ldh) as `avg(occ_1w_htl_dow_ldh)`,
    avg(occ_1y_htl_lstyr_ldh) as `avg(occ_1y_htl_lstyr_ldh)`,
    avg(occ_4h_htl_dow_ldh_pickup) as `avg(occ_4h_htl_dow_ldh_pickup)`,
    avg(occ_4h_htl_lstyr_ldh_pickup) as `avg(occ_4h_htl_lstyr_ldh_pickup)`,
    avg(occ_1d_htl_dow_ldh_pickup) as `avg(occ_1d_htl_dow_ldh_pickup)`,
    avg(occ_1d_htl_lstyr_ldh_pickup) as `avg(occ_1d_htl_lstyr_ldh_pickup)`,
    avg(mktprice_1w_htl_dow_ldh) as `avg(mktprice_1w_htl_dow_ldh)`,
    avg(mktprice_1y_htl_lstyr_ldh) as `avg(mktprice_1y_htl_lstyr_ldh)` 
    from ads_pricing_hotel_feat_explain_v2_d
    where pt='2026-05-24'
    and cast(SPLIT(hotel_bizday_hour_id,'@')[2] as int)>24
    ;


SELECT a.hotel_bizday_hour_id from
(
SELECT hotel_bizday_hour_id from algo_workspace_stand.ads_pricing_hotel_feat_explain_v2_d
    where pt='2026-05-24'
    and cast(SPLIT(hotel_bizday_hour_id,'@')[2] as int)>24
    ) a
left join
    (
SELECT hotel_bizday_hour_id from algo_workspace_dev.ads_pricing_hotel_feat_explain_v2_d
    where pt='2026-05-24'
    and cast(SPLIT(hotel_bizday_hour_id,'@')[2] as int)>24
    ) b
    on a.hotel_bizday_hour_id=b.hotel_bizday_hour_id
    where b.hotel_bizday_hour_id is null;

select * from 
(
SELECT hotel_bizday_hour_id,count(1) as cnt from algo_workspace_dev.ads_pricing_hotel_feat_explain_v2_d
    where pt='2026-05-24'
    and cast(SPLIT(hotel_bizday_hour_id,'@')[2] as int)>24
    GROUP BY hotel_bizday_hour_id
    ) a where cnt>1;

    select * from 
    algo_workspace_dev.ads_pricing_hotel_feat_explain_v2_d
    where  pt='2026-05-24' and hotel_bizday_hour_id='9001315@2026-05-24@31'
;

SELECT  * from 
(
select hotel_id
,bizday
,hour
,dt
,count(1) as cnt
from hz_dw_dwd.dwd_future_room_count_hi
WHERE dt BETWEEN '2026-05-14' and '2026-05-18'
and bizday='2026-05-17'
and base_room=1
GROUP BY 
hotel_id
,bizday
,hour
,dt
) a where cnt>1;




SELECT  * from hz_dw_dwd.dwd_future_room_count_hi
where dt='2026-05-16'
and bizday='2026-05-17'
-- and hour='16'
and hotel_id='9001315'
and base_room=1;


-- and hotel_id='9001315';




    select * from algo_workspace_stand.ads_pricing_hotel_feat_explain_v3_d
    where pt='2026-05-24'
    -- and SPLIT(hotel_bizday_hour_id,'@')[0]='9001315'
    limit 1000;

    select * from ads_pricing_hotel_feat_explain_v3_d
    where pt='2026-05-18'
    and SPLIT(hotel_bizday_hour_id,'@')[0]='9001084';



    SELECT  * from hz_dw_dwd.dwd_future_order_resv_daily_price_hi
    where dt='2026-05-18'
    and bizday='2026-05-18'
    and hotel_id in (
        '9025394',
        '9028246',
        '2000632',
        '9033248',
        '9029230',
        '9015024',
        '9014970',
        '9027251');

     SELECT  * from   algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d
     where pt='2026-05-18'
    and hotel_id in (
        '9025394',
        '9028246',
        '2000632',
        '9033248',
        '9029230',
        '9015024',
        '9014970',
        '9027251');




SELECT  * from ads_pricing_hotel_area_city_feat_d 
where pt='2026-04-20'
and hotel_id='0100006'
limit 10;


CREATE TABLE IF NOT EXISTS ads_pricing_hotel_feat_chronos_pred_result_d_holiday(
	hotel_id STRING NOT NULL COMMENT '酒店编码',
	 remain_hr DOUBLE COMMENT '营业日结束剩余小时数',
	 bizday STRING COMMENT '营业日(yyyy-mm-dd)',
	 occ_cur_htl DOUBLE COMMENT '当前_酒店_出租率',
	 occ_l0d_htl DOUBLE COMMENT '当天_酒店_出租率',
	 occ_rtd_pickup_htl DOUBLE COMMENT '当前截至24点_增量&酒店_出租率',
	 occ_rtd_htl_pickup_pred DOUBLE COMMENT '当前截至24点_酒店&增量&预测_出租率',
	 occ_rtd_htl_pickup_pred_pctile_10 DOUBLE COMMENT '当前截至24点_酒店&增量&预测&分位数&10_出租率',
	 occ_rtd_htl_pickup_pred_pctile_90 DOUBLE COMMENT '当前截至24点_酒店&增量&预测&分位数&90_出租率'
) 
PARTITIONED BY (pt STRING COMMENT '日期分区(yyyy-mm-dd)') STORED AS aliorc 
TBLPROPERTIES ('columnar.nested.type'='true',
	 'comment'='chronos预测结果表');



SELECT bizday,remain_hr

,avg(clk_uv_l3dtr_htl_hr_sum) as clk_uv_l3dtr_htl_hr_sum
,avg(clk_uv_ord_prob_l3dtr_htl_hr_sum) as clk_uv_ord_prob_l3dtr_htl_hr_sum
,avg(exp_uv_l3dtr_htl_hr_sum) as exp_uv_l3dtr_htl_hr_sum
,avg(exp_uv_ord_prob_l3dtr_htl_hr_sum) as exp_uv_ord_prob_l3dtr_htl_hr_sum
,avg(hotel_airport_dist_min) as hotel_airport_dist_min
,avg(hotel_coachstation_dist_min) as hotel_coachstation_dist_min
,avg(hotel_hospital_dist_min) as hotel_hospital_dist_min
,avg(hotel_hotpoi_dist_min) as hotel_hotpoi_dist_min
,avg(hotel_nearest_airport_score) as hotel_nearest_airport_score
,avg(hotel_nearest_coachstation_score) as hotel_nearest_coachstation_score
,avg(hotel_nearest_hospital_score) as hotel_nearest_hospital_score
,avg(hotel_nearest_hotpoi_score) as hotel_nearest_hotpoi_score
,avg(hotel_nearest_scenicspot_score) as hotel_nearest_scenicspot_score
,avg(hotel_nearest_subway_score) as hotel_nearest_subway_score
,avg(hotel_nearest_trainstation_score) as hotel_nearest_trainstation_score
,avg(hotel_nearest_university_score) as hotel_nearest_university_score
,avg(hotel_nearest_venue_score) as hotel_nearest_venue_score
,avg(hotel_scenicspot_dist_min) as hotel_scenicspot_dist_min
,avg(hotel_subway_dist_min) as hotel_subway_dist_min
,avg(hotel_trainstation_dist_min) as hotel_trainstation_dist_min
,avg(hotel_university_dist_min) as hotel_university_dist_min
,avg(hotel_venue_dist_min) as hotel_venue_dist_min
,avg(is_holiday) as is_holiday
,avg(occ_1y_htl_lstyr) as occ_1y_htl_lstyr
,avg(occ_4w_htl_dow_ldh_avg) as occ_4w_htl_dow_ldh_avg
,avg(occ_4w_htl_dow_ldh_fewrm_ord_avg) as occ_4w_htl_dow_ldh_fewrm_ord_avg
,avg(occ_4w_htl_dow_ldh_multirm_ord_avg) as occ_4w_htl_dow_ldh_multirm_ord_avg
,avg(occ_cur_htl) as occ_cur_htl
,avg(occ_cur_htl_fewrm_ord) as occ_cur_htl_fewrm_ord
,avg(occ_cur_htl_multirm_ord) as occ_cur_htl_multirm_ord
,avg(occ_remain_4w_htl_dow_ldh_avg) as occ_remain_4w_htl_dow_ldh_avg
,avg(occ_remain_4w_htl_dow_ldh_fewrm_ord_avg) as occ_remain_4w_htl_dow_ldh_fewrm_ord_avg
,avg(occ_remain_4w_htl_dow_ldh_multirm_ord_avg) as occ_remain_4w_htl_dow_ldh_multirm_ord_avg
,avg(rt_mktprice_cur_htl_basicroom) as rt_mktprice_cur_htl_basicroom
,avg(rt_mktprice_cur_htl_basicroom_circle) as rt_mktprice_cur_htl_basicroom_circle

 FROM 
(
SELECT 
hotel_id,bizday,remain_hr
,cast(clk_uv_l3dtr_htl_hr_sum as double) as clk_uv_l3dtr_htl_hr_sum
,cast(clk_uv_ord_prob_l3dtr_htl_hr_sum as double) as clk_uv_ord_prob_l3dtr_htl_hr_sum
,cast(exp_uv_l3dtr_htl_hr_sum as double) as exp_uv_l3dtr_htl_hr_sum
,cast(exp_uv_ord_prob_l3dtr_htl_hr_sum as double) as exp_uv_ord_prob_l3dtr_htl_hr_sum
,hotel_airport_dist_min
,hotel_coachstation_dist_min
,hotel_hospital_dist_min
,hotel_hotpoi_dist_min
,hotel_nearest_airport_score
,hotel_nearest_coachstation_score
,hotel_nearest_hospital_score
,hotel_nearest_hotpoi_score
,hotel_nearest_scenicspot_score
,hotel_nearest_subway_score
,hotel_nearest_trainstation_score
,hotel_nearest_university_score
,hotel_nearest_venue_score
,hotel_scenicspot_dist_min
,hotel_subway_dist_min
,hotel_trainstation_dist_min
,hotel_university_dist_min
,hotel_venue_dist_min
,is_holiday
,cast(occ_1y_htl_lstyr as double) as occ_1y_htl_lstyr
,cast(occ_4w_htl_dow_ldh_avg as double) as occ_4w_htl_dow_ldh_avg
,cast(occ_4w_htl_dow_ldh_fewrm_ord_avg as double) as occ_4w_htl_dow_ldh_fewrm_ord_avg
,cast(occ_4w_htl_dow_ldh_multirm_ord_avg as double) as occ_4w_htl_dow_ldh_multirm_ord_avg
,cast(occ_cur_htl as double) as occ_cur_htl
,cast(occ_cur_htl_fewrm_ord as double) as occ_cur_htl_fewrm_ord
,cast(occ_cur_htl_multirm_ord as double) as occ_cur_htl_multirm_ord
,cast(occ_remain_4w_htl_dow_ldh_avg as double) as occ_remain_4w_htl_dow_ldh_avg
,cast(occ_remain_4w_htl_dow_ldh_fewrm_ord_avg as double) as occ_remain_4w_htl_dow_ldh_fewrm_ord_avg
,cast(occ_remain_4w_htl_dow_ldh_multirm_ord_avg as double) as occ_remain_4w_htl_dow_ldh_multirm_ord_avg
,cast(rt_mktprice_cur_htl_basicroom as double) as rt_mktprice_cur_htl_basicroom
,cast(rt_mktprice_cur_htl_basicroom_circle as double) as rt_mktprice_cur_htl_basicroom_circle
 from algo_workspace_dev.dws_sample_pricing_callback_log_occ_pred_tft_v1_fg_d  
 where pt between '2026-05-11' and '2026-05-20'
 and mm='00'
 ) a 
 group by bizday,remain_hr;



 SELECT * from  dws_sample_pricing_callback_log_occ_pred_tft_v1_fg_d WHERE pt='2026-05-11'
 limit 10;


WITH tab_a AS (
    SELECT '2026-05-08' AS bizday, '2016137' AS hotel_id UNION ALL
    SELECT '2026-05-08', '9015817' UNION ALL
    SELECT '2026-05-09', '9029727' UNION ALL
    SELECT '2026-05-09', '2000654' UNION ALL
    SELECT '2026-05-09', '9030679' UNION ALL
    SELECT '2026-05-09', '8916100' UNION ALL
    SELECT '2026-05-10', '9009241' UNION ALL
    SELECT '2026-05-10', '2000604' UNION ALL
    SELECT '2026-05-11', '2002324' UNION ALL
    SELECT '2026-05-11', '9029187' UNION ALL
    SELECT '2026-05-11', '8916077' UNION ALL
    SELECT '2026-05-11', '2016137' UNION ALL
    SELECT '2026-05-11', '2012031' UNION ALL
    SELECT '2026-05-12', '9027453' UNION ALL
    SELECT '2026-05-12', '8000533' UNION ALL
    SELECT '2026-05-12', '8000234' UNION ALL
    SELECT '2026-05-12', '9021842' UNION ALL
    SELECT '2026-05-13', '9022717' UNION ALL
    SELECT '2026-05-13', '2002414' UNION ALL
    SELECT '2026-05-13', '9012270' UNION ALL
    SELECT '2026-05-14', '9026092' UNION ALL
    SELECT '2026-05-14', '2000314' UNION ALL
    SELECT '2026-05-14', '9016067' UNION ALL
    SELECT '2026-05-14', '9003335' UNION ALL
    SELECT '2026-05-14', '8916100' UNION ALL
    SELECT '2026-05-14', '9001048' UNION ALL
    SELECT '2026-05-14', '9015817' UNION ALL
    SELECT '2026-05-14', '9008933' UNION ALL
    SELECT '2026-05-15', '9000716' UNION ALL
    SELECT '2026-05-15', '9022569' UNION ALL
    SELECT '2026-05-15', '8000595' UNION ALL
    SELECT '2026-05-15', '9000930' UNION ALL
    SELECT '2026-05-16', '2000654' UNION ALL
    SELECT '2026-05-16', '2011054' UNION ALL
    SELECT '2026-05-16', '9000767' UNION ALL
    SELECT '2026-05-16', '9025785' UNION ALL
    SELECT '2026-05-16', '9000035' UNION ALL
    SELECT '2026-05-16', '2011056' UNION ALL
    SELECT '2026-05-16', '9002357' UNION ALL
    SELECT '2026-05-16', '9029833' UNION ALL
    SELECT '2026-05-17', '2002341' UNION ALL
    SELECT '2026-05-17', '2000604' UNION ALL
    SELECT '2026-05-17', '9033108' UNION ALL
    SELECT '2026-05-17', '9030332' UNION ALL
    SELECT '2026-05-17', '9031211' UNION ALL
    SELECT '2026-05-17', '9002357' UNION ALL
    SELECT '2026-05-18', '9003525' UNION ALL
    SELECT '2026-05-18', '9029230' UNION ALL
    SELECT '2026-05-18', '9025394' UNION ALL
    SELECT '2026-05-18', '9033722' UNION ALL
    SELECT '2026-05-18', '9028246' UNION ALL
    SELECT '2026-05-18', '2000216' UNION ALL
    SELECT '2026-05-18', '2000632' UNION ALL
    SELECT '2026-05-18', '9015024' UNION ALL
    SELECT '2026-05-18', '2011087' UNION ALL
    SELECT '2026-05-18', '2011051' UNION ALL
    SELECT '2026-05-18', '9025027' UNION ALL
    SELECT '2026-05-18', '9014970' UNION ALL
    SELECT '2026-05-18', '9033248' UNION ALL
    SELECT '2026-05-18', '9027251' UNION ALL
    SELECT '2026-05-18', '2011055' UNION ALL
    SELECT '2026-05-18', '8916679' UNION ALL
    SELECT '2026-05-19', '8916416' UNION ALL
    SELECT '2026-05-19', '2000701' UNION ALL
    SELECT '2026-05-19', '9026639' UNION ALL
    SELECT '2026-05-19', '9009775' UNION ALL
    SELECT '2026-05-19', '2001353' UNION ALL
    SELECT '2026-05-19', '2011042' UNION ALL
    SELECT '2026-05-19', '9025785' UNION ALL
    SELECT '2026-05-19', '9030379' UNION ALL
    SELECT '2026-05-19', '9003525' UNION ALL
    SELECT '2026-05-19', '9033108' UNION ALL
    SELECT '2026-05-19', '9003676' UNION ALL
    SELECT '2026-05-20', '9008762' UNION ALL
    SELECT '2026-05-20', '9004066' UNION ALL
    SELECT '2026-05-20', '8000597' UNION ALL
    SELECT '2026-05-20', '2016152' UNION ALL
    SELECT '2026-05-20', '9028493' UNION ALL
    SELECT '2026-05-20', '2017999' UNION ALL
    SELECT '2026-05-20', '9029230' UNION ALL
    SELECT '2026-05-20', '9003525' UNION ALL
    SELECT '2026-05-20', '9012019' UNION ALL
    SELECT '2026-05-20', '8916679' UNION ALL
    SELECT '2026-05-20', '9034677' UNION ALL
    SELECT '2026-05-20', '9006259' UNION ALL
    SELECT '2026-05-20', '8000518'
)


SELECT 

  a.hotel_id
 ,a.bizday
 ,a.remain_hr
 ,a.occ_4w_htl_dow_ldh_avg
 ,a.occ_4w_htl_dow_ldh_fewrm_ord_avg
 ,a.occ_4w_htl_dow_ldh_multirm_ord_avg
 ,b.occ_cur_htl
 ,b1.occ_cur_htl as final_occ
 ,c.bizday as badcase_bizday
 ,c.occ_cur_htl as badcase_final_occ
from
(
 SELECT 
 hotel_id,bizday,remain_hr
 ,occ_4w_htl_dow_ldh_avg
 ,occ_4w_htl_dow_ldh_fewrm_ord_avg
 ,occ_4w_htl_dow_ldh_multirm_ord_avg
 FROM algo_workspace_stand.dws_trd_pricing_otb_occ_dow_4w_1h_d
 where pt between '2026-04-01' and '2026-05-20'
) a
INNER  join
(
 SELECT 
 hotel_id,bizday,remain_hr ,occ_cur_htl
 FROM algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d
 where pt between '2026-04-01' and '2026-05-20'
) b
on a.hotel_id=b.hotel_id
and a.bizday=b.bizday
and a.remain_hr=b.remain_hr
INNER  join
(
 SELECT 
 hotel_id,bizday,remain_hr ,occ_cur_htl
 FROM algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d
 where pt between '2026-04-01' and '2026-05-20'
 and remain_hr=0
) b1
on a.hotel_id=b1.hotel_id
and a.bizday=b1.bizday
-- inner join (
-- select hotel_id,province from algo_workspace_dev.tmp_hotel_info
-- ) c
-- on a.hotel_id=c.hotel_id
inner join (
select a.hotel_id,a.bizday,occ_cur_htl from tab_a a 
inner join ( SELECT 
 hotel_id,bizday,remain_hr ,occ_cur_htl
 FROM algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d
 where pt between '2026-04-01' and '2026-05-20'
 and remain_hr=0) b 
 on a.hotel_id=b.hotel_id
 and a.bizday=b.bizday
) c
on a.hotel_id=c.hotel_id
where a.remain_hr BETWEEN 0 and 24
;



CREATE TABLE IF NOT EXISTS tmp_hotel_info(
	hotel_id STRING,
	 province STRING 
) 
STORED AS aliorc 
TBLPROPERTIES ('columnar.nested.type'='true');

INSERT OVERWRITE TABLE tmp_hotel_info
SELECT
hotelno as hotel_id,province
from hz_dw_dwd.dim_hb_com_hotel_df where
pt='2026-05-20'
and hotelstateid = 1 AND isinternational = 0
and province in ('上海市','浙江省');

WITH tab_a AS (
    SELECT '2026-05-18' AS bizday, '9003525' AS hotel_id UNION ALL
    SELECT '2026-05-18', '9029230' UNION ALL
    SELECT '2026-05-18', '9025394' UNION ALL
    SELECT '2026-05-18', '9033722' UNION ALL
    SELECT '2026-05-18', '9028246' UNION ALL
    SELECT '2026-05-18', '2000216' UNION ALL
    SELECT '2026-05-18', '2000632' UNION ALL
    SELECT '2026-05-18', '9015024' UNION ALL
    SELECT '2026-05-18', '2011087' UNION ALL
    SELECT '2026-05-18', '2011051' UNION ALL
    SELECT '2026-05-18', '9025027' UNION ALL
    SELECT '2026-05-18', '9014970' UNION ALL
    SELECT '2026-05-18', '9033248' UNION ALL
    SELECT '2026-05-18', '9027251' UNION ALL
    SELECT '2026-05-18', '2011055' UNION ALL
    SELECT '2026-05-18', '8916679'
    
)
, tab_b as (
SELECT 
  a.hotel_id
 ,a.bizday
 ,a.remain_hr
 ,a.occ_4w_htl_dow_ldh_avg
 ,a.occ_4w_htl_dow_ldh_fewrm_ord_avg
 ,a.occ_4w_htl_dow_ldh_multirm_ord_avg
 ,b.occ_cur_htl
 ,b1.occ_cur_htl as final_occ
--  ,c.bizday as badcase_bizday
--  ,c.occ_cur_htl as badcase_final_occ
from
(
 SELECT 
 hotel_id,bizday,remain_hr
 ,occ_4w_htl_dow_ldh_avg
 ,occ_4w_htl_dow_ldh_fewrm_ord_avg
 ,occ_4w_htl_dow_ldh_multirm_ord_avg
 FROM algo_workspace_stand.dws_trd_pricing_otb_occ_dow_4w_1h_d
 where pt between '2026-04-01' and '2026-05-20'
) a
INNER  join
(
 SELECT 
 hotel_id,bizday,remain_hr ,occ_cur_htl
 FROM algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d
 where pt between '2026-04-01' and '2026-05-20'
) b
on a.hotel_id=b.hotel_id
and a.bizday=b.bizday
and a.remain_hr=b.remain_hr
INNER  join
(
 SELECT 
 hotel_id,bizday,remain_hr ,occ_cur_htl
 FROM algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d
 where pt between '2026-04-01' and '2026-05-20'
 and remain_hr=0
) b1
on a.hotel_id=b1.hotel_id
and a.bizday=b1.bizday
inner join (
select hotel_id,province from algo_workspace_dev.tmp_hotel_info
) c
on a.hotel_id=c.hotel_id
inner join (
select hotel_id from tab_a
) c1
on a.hotel_id=c1.hotel_id
where a.remain_hr BETWEEN 0 and 24
)


SELECT 
bizday,
remain_hr,
avg(final_occ) as final_occ
,avg(occ_4w_htl_dow_ldh_avg) as occ_4w_htl_dow_ldh_avg
,avg(occ_cur_htl) as occ_cur_htl
from tab_b
group by bizday,
remain_hr;



  SELECT
  request_id,
     SPLIT(itemid,'@')[0] as hotel_id,
     SPLIT(itemid,'@')[1] as bizday,
     cast(SPLIT(itemid,'@')[2] as int) as remain_hr,
     itemid,request_time,`model`,module,ds,hh,mm
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl"')],'[\"]','') as occ_cur_htl
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_real"')],'[\"]','') as occ_cur_htl_real
from (
SELECT
    request_id,
    itemid,

    split(REGEXP_REPLACE(GET_JSON_OBJECT(before, '$.featureNames'), '^\\[|\\]$', ''),',') AS names_array,
    split(REGEXP_REPLACE(GET_JSON_OBJECT(before, '$.featureValues'), '^\\[|\\]$', ''),',') AS values_array,

    -- GET_JSON_OBJECT(`before`, '$.featureNames') AS resultNames_str,
    -- GET_JSON_OBJECT(`before`, '$.featureValues') AS resultValues_str,

    -- GET_JSON_OBJECT(`after`, '$.resultNames') AS resultNames_str,
    -- GET_JSON_OBJECT(`after`, '$.resultValues') AS resultValues_str,
    FROM_UNIXTIME(request_time) as request_time,model,module,ds,hh,mm
    FROM algo_workspace_stand.easlog_pricing_callback_log
    WHERE ds = '20260524' 
      AND model='occ_pred_tft_v1'
      AND module='predict' 
      and request_id not like '%prepub%'
      and split(itemid,'@')[0]='9037715'
    --   AND hh='09'
    --   and mm='45'
)
limit 10;


with tab_rise as (
select
bizday
,hotel_id
,rise_price_time_occ
,bizday_end_occ
,HOUR(auto_rise_price_time) AS hour_value
,auto_rise_price_time
from hz_dw_ads.ads_hb_smart_pricing_hotel_income_statistics_1d
where dt BETWEEN  '2026-05-17' and '2026-05-24'
and bizday between '2026-05-17' and '2026-05-24'
and hotel_id in (
    SELECT
    hotelno as hotel_id
    from hz_dw_dwd.dim_hb_com_hotel_df 
    where pt='2026-05-24'
    and hotelstateid = 1 AND isinternational = 0
    and province in ('上海市','浙江省')
)
and bizday_audit_occ<0.92
and bizday_end_occ<0.92
)

,tab_pred as (
SELECT
  request_id,
     SPLIT(itemid,'@')[0] as hotel_id,
     SPLIT(itemid,'@')[1] as bizday,
     cast(SPLIT(itemid,'@')[2] as int) as remain_hr,
     cast(hh as int) as hour_value,
     itemid,request_time,`model`,module,ds,hh,mm
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl"')],'[\"]','') as occ_cur_htl
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_real"')],'[\"]','') as occ_cur_htl_real
from (
SELECT
    request_id,
    itemid,

    split(REGEXP_REPLACE(GET_JSON_OBJECT(before, '$.featureNames'), '^\\[|\\]$', ''),',') AS names_array,
    split(REGEXP_REPLACE(GET_JSON_OBJECT(before, '$.featureValues'), '^\\[|\\]$', ''),',') AS values_array,

    -- GET_JSON_OBJECT(`before`, '$.featureNames') AS resultNames_str,
    -- GET_JSON_OBJECT(`before`, '$.featureValues') AS resultValues_str,

    -- GET_JSON_OBJECT(`after`, '$.resultNames') AS resultNames_str,
    -- GET_JSON_OBJECT(`after`, '$.resultValues') AS resultValues_str,
    FROM_UNIXTIME(request_time) as request_time,model,module,ds,hh,mm
    FROM algo_workspace_stand.easlog_pricing_callback_log
    WHERE ds BETWEEN '20260517' and '20260524'
      AND model='occ_pred_tft_v1'
      AND module='predict' 
      and request_id not like '%prepub%'


    )
)


,tab_joined as (
SELECT
    r.bizday
    ,r.hotel_id
    ,r.rise_price_time_occ
    ,r.bizday_end_occ
    ,r.hour_value
    ,r.auto_rise_price_time
    ,p.request_time
    ,p.occ_cur_htl
    ,p.occ_cur_htl_real
    ,ABS(UNIX_TIMESTAMP(r.auto_rise_price_time) - UNIX_TIMESTAMP(p.request_time)) as time_diff_sec
FROM tab_rise r
JOIN tab_pred p
ON r.hotel_id = p.hotel_id
    AND r.bizday = p.bizday
    AND r.hour_value = p.hour_value
)

SELECT
    bizday
    ,hotel_id
    ,rise_price_time_occ
    ,bizday_end_occ
    ,hour_value
    ,auto_rise_price_time
    ,request_time
    ,occ_cur_htl
    ,occ_cur_htl_real
FROM (
    SELECT
        *
        ,ROW_NUMBER() OVER (PARTITION BY hotel_id, bizday, hour_value ORDER BY time_diff_sec ASC) as rn
    FROM tab_joined
) t
WHERE rn = 1;









with tab_h as (
    SELECT
    hotelno as hotel_id,
    cityareaname as province
    -- '全国' as province
    from hz_dw_dwd.dim_hb_com_hotel_df 
    where pt='2026-05-24'
    and hotelstateid = 1 AND isinternational = 0
    -- and province in ('浙江省')
    -- and province in ('上海市')
    and cityareaname in ('浙江大区')
)


,tab_a as (
SELECT 
a.hotel_id,
a.bizday,
a.resv_main_no,
a.resv_sub_no 
from
(
SELECT
   hotel_id,bizday,resv_main_no,resv_sub_no
FROM hz_dw_dwd.dwd_future_order_resv_daily_price_hi
WHERE dt BETWEEN '2026-05-10' and '2026-05-24'
and hour='23'
and dt=bizday
and status='X'
) a
inner JOIN 
(
SELECT
   hotel_id,bizday,resv_main_no,resv_sub_no
FROM hz_dw_dwd.dwd_future_order_resv_daily_price_hi
WHERE dt BETWEEN '2026-05-10' and '2026-05-24'
and hour='10'
and dt=bizday
and status='R'
) b
on a.hotel_id=b.hotel_id
AND a.bizday=b.bizday  
and a.resv_main_no=b.resv_main_no
and a.resv_sub_no=b.resv_sub_no
)


select 
province,
bizday,
count(distinct resv_sub_no) / COUNT(distinct a.hotel_id) as x_hotel_cnt
from
tab_a a 
inner join 
tab_h b on a.hotel_id=b.hotel_id
GROUP BY province,
bizday
;


with tab_h as (
    SELECT
    hotelno as hotel_id,
    cityareaname as province
    -- '全国' as province
    from hz_dw_dwd.dim_hb_com_hotel_df 
    where pt='2026-05-24'
    and hotelstateid = 1 AND isinternational = 0
    -- and province in ('浙江省')
    -- and province in ('上海市')
    and cityareaname in ('浙江大区')
)

,tab_a as 
(
SELECT 
b.hotel_id
,b.bizday
,b.occ_cur_htl-a.occ_cur_htl as pickup
from
(
SELECT hotel_id,bizday,occ_cur_htl
from algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d
where pt BETWEEN '2026-05-10' and '2026-05-24'
and remain_hr=24-7
) a

INNER  JOIN 
(
SELECT hotel_id,bizday,occ_cur_htl
from algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d
where pt BETWEEN '2026-05-10' and '2026-05-24'
and remain_hr=24-24
) b 
on a.hotel_id=b.hotel_id
and a.bizday=b.bizday
)

SELECT 
a.bizday,avg(pickup) as pickup
 from tab_a a inner join tab_h b on a.hotel_id=b.hotel_id
 GROUP BY a.bizday
 ;


SELECT  * from hz_dw_temp.com_city_d limit 10;


SELECT  province,bizday,avg(occ_cur_htl) as occ_cur_htl from 
algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d a
inner join 
(
    SELECT
    hotelno as hotel_id,
    cityareaname as province
    -- '全国' as province
    from hz_dw_dwd.dim_hb_com_hotel_df 
    where pt='2026-05-24'
    and hotelstateid = 1 AND isinternational = 0
    -- and province in ('浙江省')
    -- and province in ('上海市')
    and cityareaname in ('浙江大区','上海大区')
) b on a.hotel_id=b.hotel_id


where pt>='2026-03-01'
and remain_hr=0

GROUP BY bizday,province;




SELECT
*
FROM algo_workspace_stand.easlog_pricing_callback_log
WHERE ds BETWEEN '20260527' and '20260527'
AND model='occ_pred_tft_v2'
-- AND module='predict' 
AND module='fg' 
and request_id not like '%prepub%'
and hh='10'
and mm='45'
limit 1;



SELECT
    hotelno as hotel_id
    -- '全国' as province
    from hz_dw_dwd.dim_hb_com_hotel_df 
    where pt='2026-05-24'
    and hotelstateid = 1 AND isinternational = 0
    limit 10;



    SELECT * from ads_pricing_sample_hotel_seq_feat_96h_d_v2 WHERE pt='2026-05-26'
    and hotel_id='9004002'
    limit 10;

select sizearea,sizearea1,sizearea2,count(1) from 
(
    SELECT 
    size(split(snap_1152_seq__room_count_area,';')) as sizearea1,
    size(split(snap_1152_seq__room_day_area,';')) as sizearea ,
    size(split(remain_hr_96h_seq,';')) as sizearea2

    from ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_v2 WHERE pt='2026-05-02'
    -- and hotel_id='9004002'
    -- and size(split(snap_1152_seq__room_count_area,';'))<>97
) a group by sizearea,sizearea1,sizearea2;

    
SELECT  * from ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_v2 WHERE pt='2026-05-01'  limit 10;


    select * from algo_workspace_stand.easlog_pricing_callback_log
    WHERE ds='20260527'
    and hh='08'
    and mm='00'
    -- and model='pricing_metrics_v1'
    and model='occ_pred_tft_v2'
    and module='fg'
    and request_id='1779840030033'
    and request_time='1779840043'
    limit 10000;


    SELECT count(distinct hotel_id) from algo_workspace_dev.ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_v2 WHERE pt='2026-05-01'
    -- and hotel_id='9032941'
    -- and snap_1152_seq__room_count_area is null
    limit 100;



SELECT * from  ads_pricing_sample_hotel_seq_feat_96h_d_v2
WHERE pt='2026-05-01'
limit 100;


    SELECT * from algo_workspace_dev.ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_v2 WHERE pt='2026-05-01'
    -- and hotel_id='9032941'
    -- and snap_1152_seq__room_count_area is null
    limit 100;


    SELECT count(distinct hotel_id) from algo_workspace_stand.ads_pricing_sample_hotel_seq_feat_96h_cross72h_d WHERE pt='2026-05-01'
    -- and hotel_id='9032941'
    -- and snap_1152_seq__room_count_area is null
    limit 100;


    select * from algo_workspace_stand.dws_trd_pricing_otb_occ_seq_3d_1h_d
    where pt='2026-05-01'
    -- and hotel_id='9004002'
    limit 10;


    SELECT * from ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_v2
    where pt='2026-05-01'
    limit 10;





SELECT *
FROM ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_v2
where pt='2026-05-02'
and NOT (
size(SPLIT(remain_hr_96h_seq, ';')) = 97 AND
size(SPLIT(remain_hr_ts_96h_seq, ';')) = 97 AND
size(SPLIT(roomcount_dow_htl_96h_seq, ';')) = 97 AND
size(SPLIT(otb_dow_htl_96h_seq, ';')) = 97 AND
size(SPLIT(occ_dow_htl_96h_seq, ';')) = 97 AND
size(SPLIT(roomcount_dow_city_96h_seq, ';')) = 97 AND
size(SPLIT(otb_dow_city_96h_seq, ';')) = 97 AND
size(SPLIT(occ_dow_city_96h_seq, ';')) = 97 AND
size(SPLIT(roomcount_dow_area_96h_seq, ';')) = 97 AND
size(SPLIT(otb_dow_area_96h_seq, ';')) = 97 AND
size(SPLIT(occ_dow_area_96h_seq, ';')) = 97 AND
size(SPLIT(roomcount_dow_city_brandlevel_96h_seq, ';')) = 97 AND
size(SPLIT(otb_dow_city_brandlevel_96h_seq, ';')) = 97 AND
size(SPLIT(occ_dow_city_brandlevel_96h_seq, ';')) = 97 AND
size(SPLIT(roomcount_dow_area_brandlevel_96h_seq, ';')) = 97 AND
size(SPLIT(otb_dow_area_brandlevel_96h_seq, ';')) = 97 AND
size(SPLIT(occ_dow_area_brandlevel_96h_seq, ';')) = 97 AND
size(SPLIT(rt_mktprice_dow_htl_basicroom_96h_seq, ';')) = 97 AND
size(SPLIT(rt_mktprice_dow_city_96h_seq, ';')) = 97 AND
size(SPLIT(rt_mktprice_dow_area_96h_seq, ';')) = 97 AND
size(SPLIT(rt_mktprice_dow_city_brandlevel_96h_seq, ';')) = 97 AND
size(SPLIT(rt_mktprice_dow_area_brandlevel_96h_seq, ';')) = 97 AND
size(SPLIT(exp_uv_l3dtr_dow_htl_hr_sum_96h_seq, ';')) = 97 AND
size(SPLIT(clk_uv_l3dtr_dow_htl_hr_sum_96h_seq, ';')) = 97 AND
size(SPLIT(exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq, ';')) = 97 AND
size(SPLIT(clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq, ';')) = 97 AND
size(SPLIT(exp_uv_l3dtr_dow_htl_hr_sum_city_96h_seq, ';')) = 97 AND
size(SPLIT(clk_uv_l3dtr_dow_htl_hr_sum_city_96h_seq, ';')) = 97 AND
size(SPLIT(exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq, ';')) = 97 AND
size(SPLIT(clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq, ';')) = 97 AND
size(SPLIT(exp_uv_l3dtr_dow_htl_hr_sum_area_96h_seq, ';')) = 97 AND
size(SPLIT(clk_uv_l3dtr_dow_htl_hr_sum_area_96h_seq, ';')) = 97 AND
size(SPLIT(exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq, ';')) = 97 AND
size(SPLIT(clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq, ';')) = 97 AND
size(SPLIT(exp_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq, ';')) = 97 AND
size(SPLIT(clk_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq, ';')) = 97 AND
size(SPLIT(exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq, ';')) = 97 AND
size(SPLIT(clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq, ';')) = 97 AND
size(SPLIT(exp_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq, ';')) = 97 AND
size(SPLIT(clk_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq, ';')) = 97 AND
size(SPLIT(exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq, ';')) = 97 AND
size(SPLIT(clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq, ';')) = 97 AND
size(SPLIT(snap_1152_seq__event_unix_time, ';')) = 97 AND
size(SPLIT(real_1152_seq__event_unix_time, ';')) = 97 AND
size(SPLIT(snap_1152_seq__room_count, ';')) = 97 AND
size(SPLIT(real_1152_seq__room_day_rt, ';')) = 97 AND
size(SPLIT(snap_1152_seq__base_price, ';')) = 97 AND
size(SPLIT(snap_1152_seq__base_price_avg_area_grade, ';')) = 97 AND
size(SPLIT(snap_1152_seq__exposure_uv, ';')) = 97 AND
size(SPLIT(snap_1152_seq__click_uv, ';')) = 97 AND
size(SPLIT(snap_1152_seq__exposure_order_prob, ';')) = 97 AND
size(SPLIT(snap_1152_seq__click_order_prob, ';')) = 97 AND
size(SPLIT(snap_1152_seq__room_count_area, ';')) = 97 AND
size(SPLIT(snap_1152_seq__room_day_area, ';')) = 97
and remain_hour is not null
)

LIMIT 100;


SELECT count(1) from 
(
SELECT hotel_id,bizday,cur_remain_hour as remain_hour
FROM algo_workspace_stand.ads_pricing_sample_hotel_seq_feat_96h_cross72h_d
where pt='2026-05-02'
) a
left join
(
SELECT hotel_id,bizday,remain_hour as remain_hour
FROM ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_v2
where pt='2026-05-02'
) b
on a.hotel_id=b.hotel_id
and a.bizday=b.bizday
and a.remain_hour=b.remain_hour
where b.hotel_id  is null;



SELECT a.* from 
(
SELECT *
FROM ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_v2
where pt='2026-05-02'
) a
left join
(
SELECT hotel_id,bizday,cur_remain_hour as remain_hour
FROM algo_workspace_stand.ads_pricing_sample_hotel_seq_feat_96h_cross72h_d
where pt='2026-05-02'
) b
on a.hotel_id=b.hotel_id
and a.bizday=b.bizday
and a.remain_hour=b.remain_hour
where b.hotel_id is null;

INSERT OVERWRITE TABLE ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_v3 PARTITION(pt)
SELECT a.*
FROM ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_v2 a
JOIN (
    SELECT
        hotel_id,
        bizday,
        remain_hour,
        ROW_NUMBER() OVER (
            PARTITION BY hotel_id
            ORDER BY bizday, remain_hour
        ) AS rn,
        COUNT(*) OVER (PARTITION BY hotel_id) AS total_cnt
    FROM ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_v2
    WHERE pt = '2026-05-02'
) b
ON a.hotel_id = b.hotel_id
AND a.bizday = b.bizday
AND a.remain_hour = b.remain_hour
AND a.pt = '2026-05-02'
WHERE b.rn <= CAST(b.total_cnt / 2 AS BIGINT)
ORDER BY a.hotel_id, a.bizday, a.remain_hour;


INSERT OVERWRITE TABLE ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_v3 PARTITION(pt)
SELECT a.*
FROM ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_v2 a
JOIN (
    SELECT
        hotel_id,
        bizday,
        remain_hour,
        ROW_NUMBER() OVER (
            PARTITION BY hotel_id
            ORDER BY bizday, remain_hour
        ) AS rn,
        COUNT(*) OVER (PARTITION BY hotel_id) AS total_cnt
    FROM ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_v2
    WHERE pt = '2026-05-02'
) b
ON a.hotel_id = b.hotel_id
AND a.bizday = b.bizday
AND a.remain_hour = b.remain_hour
AND a.pt = '2026-05-02'
WHERE b.rn <= 2

-- WHERE b.rn > CAST(b.total_cnt / 4 AS BIGINT)
-- and b.rn <= CAST(b.total_cnt / 2 AS BIGINT)
ORDER BY a.hotel_id, a.bizday, a.remain_hour;

INSERT OVERWRITE TABLE ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_v6 PARTITION(pt)
SELECT a.*
FROM ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_v5 a
WHERE pt = '2026-05-02'
limit 2;

INSERT OVERWRITE TABLE ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_v4 PARTITION(pt)
select * from ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_v5
WHERE pt = '2026-05-02'
and remain_hour=2;

INSERT OVERWRITE TABLE ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_v3 PARTITION(pt)
select * from ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_v5
WHERE pt = '2026-05-02'
and remain_hour=3;

-- V5两条样本
-- v3 v4 各一条

-- drop table ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_v5;

select * from ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_v6
where pt='2026-05-02'
limit 10;


-- drop table ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_v2;
-- drop table ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_v4;
-- drop table ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_v5;
-- drop table ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_v6;
-- drop table ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_v6_2;
SELECT  * from ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_v2 where pt='2026-05-02'
limit 10;






    select * from algo_workspace_stand.easlog_pricing_callback_log
    WHERE ds='20260529'
    -- and model='pricing_metrics_v1'
    and model='occ_pred_tft_v2_1'
    and hh=11
    and request_id like '%test_v0527%'
    -- and itemid='9030165@2026-05-30@37'
    --1780052400
    and module='predictr'
    limit 10;





SELECT 
*
-- SPLIT_PART(itemid, '@', 1) AS hotel_id,
-- SPLIT_PART(itemid, '@', 2) AS bizday,
-- CAST(SPLIT_PART(itemid, '@', 3) AS BIGINT) AS remain_hr,
-- request_time,
-- GET_JSON_OBJECT(after, '$.resultValues[84]') AS t3_occ_pred_rm0,
-- ds as pt
FROM (
SELECT 
-- request_time,itemid,after,ds
*
FROM algo_workspace_stand.easlog_pricing_callback_log
-- WHERE ds BETWEEN '${ds}' AND '${ds_today}'
WHERE ds BETWEEN '20260525' AND '20260525'
AND model = 'occ_pred_tft_v2'
AND module = 'predict'
and SPLIT_PART(itemid, '@', 1)='2000305'
AND after IS NOT NULL
) t1;




CREATE TABLE IF NOT EXISTS ads_pricing_hotel_feat_chronos_pred_result_d_holiday_test(
	hotel_id STRING NOT NULL COMMENT '酒店编码',
	 remain_hr DOUBLE COMMENT '营业日结束剩余小时数',
	 bizday STRING COMMENT '营业日(yyyy-mm-dd)',
	 occ_cur_htl DOUBLE COMMENT '当前_酒店_出租率',
	 occ_l0d_htl DOUBLE COMMENT '当天_酒店_出租率',
	 occ_rtd_pickup_htl DOUBLE COMMENT '当前截至24点_增量&酒店_出租率',
	 occ_rtd_htl_pickup_pred DOUBLE COMMENT '当前截至24点_酒店&增量&预测_出租率',
	 occ_rtd_htl_pickup_pred_pctile_10 DOUBLE COMMENT '当前截至24点_酒店&增量&预测&分位数&10_出租率',
	 occ_rtd_htl_pickup_pred_pctile_90 DOUBLE COMMENT '当前截至24点_酒店&增量&预测&分位数&90_出租率'
) 
PARTITIONED BY (pt STRING COMMENT '日期分区(yyyy-mm-dd)') STORED AS aliorc 
TBLPROPERTIES ('columnar.nested.type'='true',
	 'comment'='chronos预测结果表');




INSERT OVERWRITE TABLE algo_workspace_stand.ads_pricing_hotel_feat_chronos_pred_result_d_holiday PARTITION(pt)
select
hotel_id
,remain_hr
,bizday
,occ_cur_htl
,occ_l0d_htl
,occ_rtd_pickup_htl
,occ_rtd_htl_pickup_pred
,occ_rtd_htl_pickup_pred_pctile_10
,occ_rtd_htl_pickup_pred_pctile_90
,pt
from algo_workspace_dev.ads_pricing_hotel_feat_chronos_pred_result_d_holiday
WHERE pt BETWEEN '2026-01-01' and '2026-05-24';


select * from
hz_dw_ads.ads_hb_smart_pricing_hotel_feature_snapshot_1d
where pt='2026-05-20'
limit 10;


SELECT
      hotel_id,
      bizday,
      WM_CONCAT(';', CAST(room_count AS STRING))           AS snap_1152_seq__room_count,
      WM_CONCAT(';', CAST(room_day AS STRING))              AS snap_1152_seq__room_day,
      WM_CONCAT(';', CAST(room_day_large_order AS STRING))  AS snap_1152_seq__room_day_large_order,
      WM_CONCAT(';', CAST(room_day_small_order AS STRING))  AS snap_1152_seq__room_day_small_order,
      WM_CONCAT(';', CAST(room_day_not_ota AS STRING))      AS snap_1152_seq__room_day_not_ota,
      WM_CONCAT(';', CAST(room_day_remain_count AS STRING)) AS snap_1152_seq__room_day_remain_count,
      WM_CONCAT(';', CAST(room_day_remain_avg AS STRING))   AS snap_1152_seq__room_day_remain_avg,
      WM_CONCAT(';', CAST(room_day_low_remain AS STRING))   AS snap_1152_seq__room_day_low_remain,
      WM_CONCAT(';', CAST(room_day_base_remain AS STRING))  AS snap_1152_seq__room_day_base_remain,
      WM_CONCAT(';', CAST(room_amount AS STRING))           AS snap_1152_seq__room_amount,
      WM_CONCAT(';', CAST(room_amount_not_ota AS STRING))   AS snap_1152_seq__room_amount_not_ota,
      WM_CONCAT(';', CAST(base_price AS STRING))            AS snap_1152_seq__base_price,
      WM_CONCAT(';', CAST(room_count_area AS STRING))       AS snap_1152_seq__room_count_area,
      WM_CONCAT(';', CAST(room_day_area AS STRING))         AS snap_1152_seq__room_day_area,
      WM_CONCAT(';', CAST(room_day_not_ota_area AS STRING)) AS snap_1152_seq__room_day_not_ota_area,
      WM_CONCAT(';', CAST(room_amount_area AS STRING))      AS snap_1152_seq__room_amount_area,
      WM_CONCAT(';', CAST(room_amount_not_ota_area AS STRING)) AS snap_1152_seq__room_amount_not_ota_area,
      WM_CONCAT(';', CAST(base_price_avg_compet AS STRING)) AS snap_1152_seq__base_price_avg_compet,
      WM_CONCAT(';', CAST(exposure_uv AS STRING))           AS snap_1152_seq__exposure_uv,
      WM_CONCAT(';', CAST(click_uv AS STRING))              AS snap_1152_seq__click_uv,
      WM_CONCAT(';', CAST(exposure_order_prob AS STRING))   AS snap_1152_seq__exposure_order_prob,
      WM_CONCAT(';', CAST(click_order_prob AS STRING))      AS snap_1152_seq__click_order_prob,
      WM_CONCAT(';', snapshot_timestamp)                     AS snap_1152_seq__snapshot_timestamp
  FROM (
      SELECT
          hotel_id,
          bizday,
          room_count,
          room_day,
          room_day_large_order,
          room_day_small_order,
          room_day_not_ota,
          room_day_remain_count,
          room_day_remain_avg,
          room_day_low_remain,
          room_day_base_remain,
          room_amount,
          room_amount_not_ota,
          base_price,
          room_count_area,
          room_day_area,
          room_day_not_ota_area,
          room_amount_area,
          room_amount_not_ota_area,
          base_price_avg_compet,
          exposure_uv,
          click_uv,
          exposure_order_prob,
          click_order_prob,
          snapshot_timestamp
      FROM hz_dw_ads.ads_hb_smart_pricing_hotel_feature_snapshot_1d
      WHERE pt = '${p1d}'
      DISTRIBUTE BY hotel_id, bizday
      SORT BY snapshot_timestamp DESC
  ) t
  where  hotel_id='8320001'
  GROUP BY hotel_id, bizday
  ;


SELECT                                                                                                                                                                        
      hotel_id,                                                                                                                                                                 
      bizday,                                                                                                                                                                   
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(snapshot_timestamp, '|', COALESCE(CAST(room_count AS STRING), ''))), false)), '\\d{10}\\|', '') AS           
  snap_1152_seq__room_count,                                                                                                                                                    
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(snapshot_timestamp, '|', COALESCE(CAST(room_day AS STRING), ''))), false)), '\\d{10}\\|', '') AS
  snap_1152_seq__room_day,                                                                                                                                                      
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(snapshot_timestamp, '|', COALESCE(CAST(room_day_large_order AS STRING), ''))), false)), '\\d{10}\\|', '') AS
  snap_1152_seq__room_day_large_order,                                                                                                                                          
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(snapshot_timestamp, '|', COALESCE(CAST(room_day_small_order AS STRING), ''))), false)), '\\d{10}\\|', '') AS
  snap_1152_seq__room_day_small_order,                                                                                                                                          
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(snapshot_timestamp, '|', COALESCE(CAST(room_day_not_ota AS STRING), ''))), false)), '\\d{10}\\|', '') AS   
  snap_1152_seq__room_day_not_ota,                                                                                                                                              
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(snapshot_timestamp, '|', COALESCE(CAST(room_day_remain_count AS STRING), ''))), false)), '\\d{10}\\|', '') AS
   snap_1152_seq__room_day_remain_count,                                                                                                                                        
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(snapshot_timestamp, '|', COALESCE(CAST(room_day_remain_avg AS STRING), ''))), false)), '\\d{10}\\|', '') AS
  snap_1152_seq__room_day_remain_avg,                                                                                                                                           
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(snapshot_timestamp, '|', COALESCE(CAST(room_day_low_remain AS STRING), ''))), false)), '\\d{10}\\|', '') AS
  snap_1152_seq__room_day_low_remain,                                                                                                                                           
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(snapshot_timestamp, '|', COALESCE(CAST(room_day_base_remain AS STRING), ''))), false)), '\\d{10}\\|', '') AS
  snap_1152_seq__room_day_base_remain,                                                                                                                                          
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(snapshot_timestamp, '|', COALESCE(CAST(room_amount AS STRING), ''))), false)), '\\d{10}\\|', '') AS        
  snap_1152_seq__room_amount,                                                                                                                                                   
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(snapshot_timestamp, '|', COALESCE(CAST(room_amount_not_ota AS STRING), ''))), false)), '\\d{10}\\|', '') AS
  snap_1152_seq__room_amount_not_ota,                                                                                                                                           
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(snapshot_timestamp, '|', COALESCE(CAST(base_price AS STRING), ''))), false)), '\\d{10}\\|', '') AS         
  snap_1152_seq__base_price,                                                                                                                                                    
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(snapshot_timestamp, '|', COALESCE(CAST(room_count_area AS STRING), ''))), false)), '\\d{10}\\|', '') AS    
  snap_1152_seq__room_count_area,                                                                                                                                               
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(snapshot_timestamp, '|', COALESCE(CAST(room_day_area AS STRING), ''))), false)), '\\d{10}\\|', '') AS      
  snap_1152_seq__room_day_area,                                                                                                                                                 
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(snapshot_timestamp, '|', COALESCE(CAST(room_day_not_ota_area AS STRING), ''))), false)), '\\d{10}\\|', '') AS
   snap_1152_seq__room_day_not_ota_area,                                                                                                                                        
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(snapshot_timestamp, '|', COALESCE(CAST(room_amount_area AS STRING), ''))), false)), '\\d{10}\\|', '') AS   
  snap_1152_seq__room_amount_area,                                                                                                                                              
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(snapshot_timestamp, '|', COALESCE(CAST(room_amount_not_ota_area AS STRING), ''))), false)), '\\d{10}\\|', '')
   AS snap_1152_seq__room_amount_not_ota_area,                                                                                                                                  
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(snapshot_timestamp, '|', COALESCE(CAST(base_price_avg_compet AS STRING), ''))), false)), '\\d{10}\\|', '') AS
   snap_1152_seq__base_price_avg_compet,                                                                                                                                        
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(snapshot_timestamp, '|', COALESCE(CAST(exposure_uv AS STRING), ''))), false)), '\\d{10}\\|', '') AS        
  snap_1152_seq__exposure_uv,                                                                                                                                                   
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(snapshot_timestamp, '|', COALESCE(CAST(click_uv AS STRING), ''))), false)), '\\d{10}\\|', '') AS           
  snap_1152_seq__click_uv,                                                                                                                                                      
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(snapshot_timestamp, '|', COALESCE(CAST(exposure_order_prob AS STRING), ''))), false)), '\\d{10}\\|', '') AS
  snap_1152_seq__exposure_order_prob,                                                                                                                                           
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(snapshot_timestamp, '|', COALESCE(CAST(click_order_prob AS STRING), ''))), false)), '\\d{10}\\|', '') AS   
  snap_1152_seq__click_order_prob,                                                                                                                                              
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(snapshot_timestamp, '|', COALESCE(snapshot_timestamp, ''))), false)), '\\d{10}\\|', '') AS                 
  snap_1152_seq__snapshot_timestamp                                                                                                                                             
  FROM hz_dw_ads.ads_hb_smart_pricing_hotel_feature_snapshot_1d                                                                                                               
  WHERE pt BETWEEN  '${p4d}'  and '${p1d}'    
  and hotel_id='9011601'       
  and bizday=  '${p1d}'                                                                                                                                                    
  GROUP BY hotel_id, bizday                                                                                                                                                   
  ;


SELECT  *
  FROM hz_dw_ads.ads_hb_smart_pricing_hotel_feature_snapshot_1d                                                                                                               
  WHERE pt = '${pt}'    
  and hotel_id='9011601';     


WITH ranked AS (                                                                                                                                                              
      SELECT                                                                                                                                                                    
          hotel_id,                                                                                                                                                             
          bizday,                                                                                                                                                               
          room_count,                                                                                                                                                         
          room_day,                                                                                                                                                             
          room_day_large_order,                                                                                                                                               
          room_day_small_order,                                                                                                                                                 
          room_day_not_ota,                                                                                                                                                   
          room_day_remain_count,                                                                                                                                                
          room_day_remain_avg,                                                                                                                                                  
          room_day_low_remain,                                                                                                                                                  
          room_day_base_remain,                                                                                                                                                 
          room_amount,                                                                                                                                                          
          room_amount_not_ota,                                                                                                                                                  
          base_price,                                                                                                                                                           
          room_count_area,                                                                                                                                                      
          room_day_area,                                                                                                                                                        
          room_day_not_ota_area,                                                                                                                                                
          room_amount_area,                                                                                                                                                     
          room_amount_not_ota_area,                                                                                                                                             
          base_price_avg_compet,                                                                                                                                                
          exposure_uv,                                                                                                                                                        
          click_uv,                                                                                                                                                             
          exposure_order_prob,                                                                                                                                                
          click_order_prob,                                                                                                                                                     
          snapshot_timestamp,                                                                                                                                                 
          ROW_NUMBER() OVER (PARTITION BY hotel_id, bizday ORDER BY snapshot_timestamp DESC) AS rn                                                                              
      FROM hz_dw_ads.ads_hb_smart_pricing_hotel_feature_snapshot_1d                                                                                                             
      WHERE pt = '${pt}'                                                                                                                                                        
  ),                                                                                                                                                                            
  filtered AS (                                                                                                                                                                 
      SELECT * FROM ranked WHERE rn <= 1152                                                                                                                                   
  )                                                                                                                                                                             
  SELECT                                                                                                                                                                      
      hotel_id,                                                                                                                                                                 
      bizday,                                                                                                                                                                 
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(LPAD(rn, 4, '0'), '|', COALESCE(CAST(room_count AS STRING), ''))))), '\\d{4}\\|', '')              AS        
  snap_1152_seq__room_count,                                                                                                                                                    
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(LPAD(rn, 4, '0'), '|', COALESCE(CAST(room_day AS STRING), ''))))), '\\d{4}\\|', '')                 AS       
  snap_1152_seq__room_day,                                                                                                                                                      
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(LPAD(rn, 4, '0'), '|', COALESCE(CAST(room_day_large_order AS STRING), ''))))), '\\d{4}\\|', '')     AS     
  snap_1152_seq__room_day_large_order,                                                                                                                                          
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(LPAD(rn, 4, '0'), '|', COALESCE(CAST(room_day_small_order AS STRING), ''))))), '\\d{4}\\|', '')     AS     
  snap_1152_seq__room_day_small_order,                                                                                                                                          
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(LPAD(rn, 4, '0'), '|', COALESCE(CAST(room_day_not_ota AS STRING), ''))))), '\\d{4}\\|', '')         AS     
  snap_1152_seq__room_day_not_ota,                                                                                                                                              
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(LPAD(rn, 4, '0'), '|', COALESCE(CAST(room_day_remain_count AS STRING), ''))))), '\\d{4}\\|', '')    AS     
  snap_1152_seq__room_day_remain_count,                                                                                                                                         
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(LPAD(rn, 4, '0'), '|', COALESCE(CAST(room_day_remain_avg AS STRING), ''))))), '\\d{4}\\|', '')      AS     
  snap_1152_seq__room_day_remain_avg,                                                                                                                                           
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(LPAD(rn, 4, '0'), '|', COALESCE(CAST(room_day_low_remain AS STRING), ''))))), '\\d{4}\\|', '')      AS     
  snap_1152_seq__room_day_low_remain,                                                                                                                                           
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(LPAD(rn, 4, '0'), '|', COALESCE(CAST(room_day_base_remain AS STRING), ''))))), '\\d{4}\\|', '')     AS     
  snap_1152_seq__room_day_base_remain,                                                                                                                                          
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(LPAD(rn, 4, '0'), '|', COALESCE(CAST(room_amount AS STRING), ''))))), '\\d{4}\\|', '')              AS     
  snap_1152_seq__room_amount,                                                                                                                                                   
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(LPAD(rn, 4, '0'), '|', COALESCE(CAST(room_amount_not_ota AS STRING), ''))))), '\\d{4}\\|', '')      AS     
  snap_1152_seq__room_amount_not_ota,                                                                                                                                           
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(LPAD(rn, 4, '0'), '|', COALESCE(CAST(base_price AS STRING), ''))))), '\\d{4}\\|', '')               AS     
  snap_1152_seq__base_price,                                                                                                                                                    
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(LPAD(rn, 4, '0'), '|', COALESCE(CAST(room_count_area AS STRING), ''))))), '\\d{4}\\|', '')          AS     
  snap_1152_seq__room_count_area,                                                                                                                                               
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(LPAD(rn, 4, '0'), '|', COALESCE(CAST(room_day_area AS STRING), ''))))), '\\d{4}\\|', '')            AS     
  snap_1152_seq__room_day_area,                                                                                                                                                 
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(LPAD(rn, 4, '0'), '|', COALESCE(CAST(room_day_not_ota_area AS STRING), ''))))), '\\d{4}\\|', '')    AS     
  snap_1152_seq__room_day_not_ota_area,                                                                                                                                         
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(LPAD(rn, 4, '0'), '|', COALESCE(CAST(room_amount_area AS STRING), ''))))), '\\d{4}\\|', '')         AS     
  snap_1152_seq__room_amount_area,                                                                                                                                              
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(LPAD(rn, 4, '0'), '|', COALESCE(CAST(room_amount_not_ota_area AS STRING), ''))))), '\\d{4}\\|', '') AS     
  snap_1152_seq__room_amount_not_ota_area,                                                                                                                                      
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(LPAD(rn, 4, '0'), '|', COALESCE(CAST(base_price_avg_compet AS STRING), ''))))), '\\d{4}\\|', '')    AS     
  snap_1152_seq__base_price_avg_compet,                                                                                                                                         
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(LPAD(rn, 4, '0'), '|', COALESCE(CAST(exposure_uv AS STRING), ''))))), '\\d{4}\\|', '')              AS     
  snap_1152_seq__exposure_uv,                                                                                                                                                   
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(LPAD(rn, 4, '0'), '|', COALESCE(CAST(click_uv AS STRING), ''))))), '\\d{4}\\|', '')                 AS     
  snap_1152_seq__click_uv,                                                                                                                                                      
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(LPAD(rn, 4, '0'), '|', COALESCE(CAST(exposure_order_prob AS STRING), ''))))), '\\d{4}\\|', '')      AS     
  snap_1152_seq__exposure_order_prob,                                                                                                                                           
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(LPAD(rn, 4, '0'), '|', COALESCE(CAST(click_order_prob AS STRING), ''))))), '\\d{4}\\|', '')         AS     
  snap_1152_seq__click_order_prob,                                                                                                                                              
      REGEXP_REPLACE(CONCAT_WS(';', SORT_ARRAY(COLLECT_LIST(CONCAT(LPAD(rn, 4, '0'), '|', COALESCE(snapshot_timestamp, ''))))), '\\d{4}\\|', '')                        AS    
  snap_1152_seq__snapshot_timestamp                                                                                                                                             
  FROM filtered                                                                                                                                                               
  GROUP BY hotel_id, bizday                                                                                                                                                     
  ;


drop TABLE ads_hb_smart_pricing_hotel_feature_snapshot_1152_seq;
CREATE TABLE IF NOT EXISTS ads_hb_smart_pricing_hotel_feature_snapshot_1152_seq(
      hotel_id STRING COMMENT '酒店ID',
      bizday STRING COMMENT '营业日',
      snapshot_timestamp STRING COMMENT '当前快照时间戳',
      snap_1152_seq__room_count STRING COMMENT '物理房量序列(分号分割,按snapshot_timestamp降序)',
      snap_1152_seq__room_day STRING COMMENT '在手预定序列',
      snap_1152_seq__room_day_large_order STRING COMMENT '在手预定-大单序列',
      snap_1152_seq__room_day_small_order STRING COMMENT '在手预定-小单序列',
      snap_1152_seq__room_day_not_ota STRING COMMENT '在手预定(不含OTA)序列',
      snap_1152_seq__room_day_remain_count STRING COMMENT '剩余在手预定序列',
      snap_1152_seq__room_day_remain_avg STRING COMMENT '剩余平均在手预定序列',
      snap_1152_seq__room_day_low_remain STRING COMMENT '最低房型-剩余在手预定序列',
      snap_1152_seq__room_day_base_remain STRING COMMENT '基础房型-剩余在手预定序列',
      snap_1152_seq__room_amount STRING COMMENT '成交价序列',
      snap_1152_seq__room_amount_not_ota STRING COMMENT '成交价(不含OTA)序列',
      snap_1152_seq__base_price STRING COMMENT '基础价序列',
      snap_1152_seq__room_count_area STRING COMMENT '物理房量-商圈序列',
      snap_1152_seq__room_day_area STRING COMMENT '在手预定-商圈序列',
      snap_1152_seq__room_day_not_ota_area STRING COMMENT '在手预定(不含OTA)-商圈序列',
      snap_1152_seq__room_amount_area STRING COMMENT '成交价-商圈序列',
      snap_1152_seq__room_amount_not_ota_area STRING COMMENT '成交价(不含OTA)-商圈序列',
      snap_1152_seq__base_price_avg_compet STRING COMMENT '基础价-竞争圈序列',
      snap_1152_seq__exposure_uv STRING COMMENT '曝光UV序列',
      snap_1152_seq__click_uv STRING COMMENT '点击UV序列',
      snap_1152_seq__exposure_order_prob STRING COMMENT '曝光-下单概率序列',
      snap_1152_seq__click_order_prob STRING COMMENT '点击-下单概率序列',
      snap_1152_seq__event_unix_time STRING COMMENT '快照时间戳序列',
      snap_1152_seq__room_day_low_remain_v2 STRING COMMENT '最低房型-剩余在手预定序列_v2',
      snap_1152_seq__base_price_avg_area_grade STRING COMMENT '同商圈同档次基础均价序列',
      snap_1152_seq__hotel_id STRING COMMENT '酒店id序列'
  )
  PARTITIONED BY (pt STRING COMMENT '业务日期, yyyy-mm-dd') STORED AS aliorc
  TBLPROPERTIES ('columnar.nested.type'='true',
       'comment'='智能定价-1152快照序列')
  ;


INSERT OVERWRITE TABLE ads_hb_smart_pricing_hotel_feature_snapshot_1152_seq partition(pt)
  SELECT                                                                                                                                                                        
      hotel_id,                                                                                                                                                                 
      bizday,                                                                                                                                                                   
      snapshot_timestamp,                                                                                                                                                       
      CONCAT_WS(';', COLLECT_LIST(COALESCE(CAST(room_count AS STRING), ''))           OVER w) AS snap_1152_seq__room_count,                                                     
      CONCAT_WS(';', COLLECT_LIST(COALESCE(CAST(room_day AS STRING), ''))              OVER w) AS snap_1152_seq__room_day,                                                      
      CONCAT_WS(';', COLLECT_LIST(COALESCE(CAST(room_day_large_order AS STRING), ''))  OVER w) AS snap_1152_seq__room_day_large_order,                                          
      CONCAT_WS(';', COLLECT_LIST(COALESCE(CAST(room_day_small_order AS STRING), ''))  OVER w) AS snap_1152_seq__room_day_small_order,                                          
      CONCAT_WS(';', COLLECT_LIST(COALESCE(CAST(room_day_not_ota AS STRING), ''))      OVER w) AS snap_1152_seq__room_day_not_ota,                                              
      CONCAT_WS(';', COLLECT_LIST(COALESCE(CAST(room_day_remain_count AS STRING), '')) OVER w) AS snap_1152_seq__room_day_remain_count,                                         
      CONCAT_WS(';', COLLECT_LIST(COALESCE(CAST(room_day_remain_avg AS STRING), ''))   OVER w) AS snap_1152_seq__room_day_remain_avg,                                           
      CONCAT_WS(';', COLLECT_LIST(COALESCE(CAST(room_day_low_remain AS STRING), ''))   OVER w) AS snap_1152_seq__room_day_low_remain,                                           
      CONCAT_WS(';', COLLECT_LIST(COALESCE(CAST(room_day_base_remain AS STRING), ''))  OVER w) AS snap_1152_seq__room_day_base_remain,                                          
      CONCAT_WS(';', COLLECT_LIST(COALESCE(CAST(room_amount AS STRING), ''))           OVER w) AS snap_1152_seq__room_amount,                                                   
      CONCAT_WS(';', COLLECT_LIST(COALESCE(CAST(room_amount_not_ota AS STRING), ''))   OVER w) AS snap_1152_seq__room_amount_not_ota,                                           
      CONCAT_WS(';', COLLECT_LIST(COALESCE(CAST(base_price AS STRING), ''))            OVER w) AS snap_1152_seq__base_price,                                                    
      CONCAT_WS(';', COLLECT_LIST(COALESCE(CAST(room_count_area AS STRING), ''))       OVER w) AS snap_1152_seq__room_count_area,                                               
      CONCAT_WS(';', COLLECT_LIST(COALESCE(CAST(room_day_area AS STRING), ''))         OVER w) AS snap_1152_seq__room_day_area,                                                 
      CONCAT_WS(';', COLLECT_LIST(COALESCE(CAST(room_day_not_ota_area AS STRING), '')) OVER w) AS snap_1152_seq__room_day_not_ota_area,                                         
      CONCAT_WS(';', COLLECT_LIST(COALESCE(CAST(room_amount_area AS STRING), ''))      OVER w) AS snap_1152_seq__room_amount_area,                                              
      CONCAT_WS(';', COLLECT_LIST(COALESCE(CAST(room_amount_not_ota_area AS STRING), '')) OVER w) AS snap_1152_seq__room_amount_not_ota_area,                                   
      CONCAT_WS(';', COLLECT_LIST(COALESCE(CAST(base_price_avg_compet AS STRING), '')) OVER w) AS snap_1152_seq__base_price_avg_compet,                                         
      CONCAT_WS(';', COLLECT_LIST(COALESCE(CAST(exposure_uv AS STRING), ''))           OVER w) AS snap_1152_seq__exposure_uv,                                                   
      CONCAT_WS(';', COLLECT_LIST(COALESCE(CAST(click_uv AS STRING), ''))              OVER w) AS snap_1152_seq__click_uv,                                                      
      CONCAT_WS(';', COLLECT_LIST(COALESCE(CAST(exposure_order_prob AS STRING), ''))   OVER w) AS snap_1152_seq__exposure_order_prob,                                           
      CONCAT_WS(';', COLLECT_LIST(COALESCE(CAST(click_order_prob AS STRING), ''))      OVER w) AS snap_1152_seq__click_order_prob,                                              
      CONCAT_WS(';', COLLECT_LIST(COALESCE(snapshot_timestamp, ''))                     OVER w) AS snap_1152_seq__event_unix_time,
      CONCAT_WS(';', COLLECT_LIST(COALESCE(room_day_low_remain_v2, ''))                     OVER w) AS snap_1152_seq__room_day_low_remain_v2,
      CONCAT_WS(';', COLLECT_LIST(COALESCE(base_price_avg_area_grade, ''))                     OVER w) AS snap_1152_seq__base_price_avg_area_grade,
      CONCAT_WS(';', COLLECT_LIST(COALESCE(hotel_id, ''))                     OVER w) AS snap_1152_seq__hotel_id,
      bizday as pt                                            
  FROM hz_dw_ads.ads_hb_smart_pricing_hotel_feature_snapshot_1d                                                                                                                 
  WHERE pt BETWEEN  '${p4d}'  and '${p1d}'
  and hotel_id='9011601'
  and bizday='${p1d}'
  WINDOW w AS (PARTITION BY hotel_id, bizday ORDER BY snapshot_timestamp DESC ROWS BETWEEN CURRENT ROW AND 1151 FOLLOWING);




--   SELECT * from ads_hb_smart_pricing_hotel_feature_snapshot_1152_seq
--   where pt='${p1d}' limit 10;



drop table ads_hb_smart_pricing_hotel_feat_snapshot_explain_1152;
  CREATE TABLE IF NOT EXISTS ads_hb_smart_pricing_hotel_feat_snapshot_explain_1152(                                                                        
      hotel_id STRING COMMENT '酒店ID',                                                                                                                    
      bizday STRING COMMENT '营业日',                                                                                                                      
      snapshot_timestamp STRING COMMENT '当前快照时间戳',                                                                                                  
      remain_hour BIGINT COMMENT '剩余小时(bizday 24点-snapshot_timestamp)',   
      real_1152_seq__event_unix_time STRING COMMENT '实时时间戳序列',
      real_1152_seq__room_day_rt STRING COMMENT '实时在手预定序列', 
      real_1152_seq__hotel_id STRING COMMENT '酒店id序列',  
      snap_1152_seq__room_count STRING COMMENT '物理房量序列',                                                                                             
      snap_1152_seq__room_day STRING COMMENT '在手预定序列',                                                                                               
      snap_1152_seq__room_day_large_order STRING COMMENT '在手预定-大单序列',                                                                              
      snap_1152_seq__room_day_small_order STRING COMMENT '在手预定-小单序列',                                                                              
      snap_1152_seq__room_day_not_ota STRING COMMENT '在手预定(不含OTA)序列',                                                                              
      snap_1152_seq__room_day_remain_count STRING COMMENT '剩余在手预定序列',                                                                              
      snap_1152_seq__room_day_remain_avg STRING COMMENT '剩余平均在手预定序列',                                                                            
      snap_1152_seq__room_day_low_remain STRING COMMENT '最低房型-剩余在手预定序列',                                                                       
      snap_1152_seq__room_day_base_remain STRING COMMENT '基础房型-剩余在手预定序列',                                                                      
      snap_1152_seq__room_amount STRING COMMENT '成交价序列',                                                                                              
      snap_1152_seq__room_amount_not_ota STRING COMMENT '成交价(不含OTA)序列',                                                                             
      snap_1152_seq__base_price STRING COMMENT '基础价序列',                                                                                               
      snap_1152_seq__room_count_area STRING COMMENT '物理房量-商圈序列',                                                                                   
      snap_1152_seq__room_day_area STRING COMMENT '在手预定-商圈序列',                                                                                     
      snap_1152_seq__room_day_not_ota_area STRING COMMENT '在手预定(不含OTA)-商圈序列',                                                                    
      snap_1152_seq__room_amount_area STRING COMMENT '成交价-商圈序列',                                                                                    
      snap_1152_seq__room_amount_not_ota_area STRING COMMENT '成交价(不含OTA)-商圈序列',                                                                   
      snap_1152_seq__base_price_avg_compet STRING COMMENT '基础价-竞争圈序列',                                                                             
      snap_1152_seq__exposure_uv STRING COMMENT '曝光UV序列',                                                                                              
      snap_1152_seq__click_uv STRING COMMENT '点击UV序列',                                                                                                 
      snap_1152_seq__exposure_order_prob STRING COMMENT '曝光-下单概率序列',                                                                               
      snap_1152_seq__click_order_prob STRING COMMENT '点击-下单概率序列',                                                                                  
      snap_1152_seq__event_unix_time STRING COMMENT '快照时间戳序列', 
      snap_1152_seq__room_day_low_remain_v2 STRING COMMENT '最低房型-剩余在手预定序列_v2',
      snap_1152_seq__base_price_avg_area_grade STRING COMMENT '同商圈同档次基础均价序列',
      snap_1152_seq__hotel_id STRING COMMENT '酒店id序列',
      hotel_bizday_hour_id STRING COMMENT '酒店_营业日_剩余小时id',                                                                                        
      occ_1w_htl_dow DOUBLE COMMENT '近7天_酒店&同星期_出租率',                                                                                            
      occ_1y_htl_lstyr DOUBLE COMMENT '近1年_酒店&去年同期_出租率',                                                                                        
      occ_1w_htl_dow_ldh DOUBLE COMMENT '近7天_酒店&同星期&同提前期_出租率',                                                                               
      occ_1y_htl_lstyr_ldh DOUBLE COMMENT '近1年_酒店&去年同期&同提前期_出租率',                                                                           
      occ_4h_htl_dow_ldh_pickup DOUBLE COMMENT '近4小时_酒店&同星期&同提前期&增量_出租率',                                                                 
      occ_4h_htl_lstyr_ldh_pickup DOUBLE COMMENT '近4小时_酒店&去年同期&同提前期&增量_出租率',                                                             
      occ_1d_htl_dow_ldh_pickup DOUBLE COMMENT '近1天_酒店&同星期&同提前期&增量_出租率',                                                                   
      occ_1d_htl_lstyr_ldh_pickup DOUBLE COMMENT '近1天_酒店&去年同期&同提前期&增量_出租率',                                                               
      mktprice_1w_htl_dow_ldh DOUBLE COMMENT '近7天_酒店&同星期&同提前期_售卖门市价',                                                                      
      mktprice_4w_htl_dow_ldh DOUBLE COMMENT '近4周_酒店&同星期&同提前期_售卖门市价',                                                                      
      mktprice_1y_htl_lstyr_ldh DOUBLE COMMENT '近1年_酒店&去年同期&同提前期_售卖门市价',                                                                  
      hotel_bizday_id STRING COMMENT '酒店及营业日id',
      window_time STRING COMMENT 'window_time,当前窗口时间戳',
      day_time STRING COMMENT 'day_time,观察日0点时间戳'
      )                                                                                                                                                        
  PARTITIONED BY (pt STRING COMMENT '业务日期, yyyy-mm-dd') STORED AS aliorc                                                                               
  TBLPROPERTIES ('columnar.nested.type'='true',                                                                                                            
       'comment'='智能定价-1152快照序列+解释性指标')                                                                                                       
  LIFECYCLE 365                                                                                                                                            
  ;

INSERT OVERWRITE TABLE ads_hb_smart_pricing_hotel_feat_snapshot_explain_1152 PARTITION (pt)                                                              
  WITH snap AS (                                                                                                                                           
      SELECT                                                                                                                                               
          *,                                                                                                                                               
          DATEDIFF(bizday, SUBSTR(FROM_UNIXTIME(CAST(snapshot_timestamp AS BIGINT)), 1, 10)) * 24                                                          
          + (24 - HOUR(FROM_UNIXTIME(CAST(snapshot_timestamp AS BIGINT)))) AS remain_hour                                                                  
      FROM ads_hb_smart_pricing_hotel_feature_snapshot_1152_seq                                                                                            
      WHERE pt = '${p1d}'                                                                                                                                   
  )                                                                                                                                                        
  SELECT                                                                                                                                                   
      a.hotel_id,                                                                                                                                          
      a.bizday,                                                                                                                                            
      a.snapshot_timestamp,                                                                                                                                
      a.remain_hour,   
      a.snap_1152_seq__event_unix_time as real_1152_seq__event_unix_time,
      a.snap_1152_seq__room_day as real_1152_seq__room_day_rt,
      a.snap_1152_seq__hotel_id as real_1152_seq__hotel_id,
      a.snap_1152_seq__room_count,                                                                                                                         
      a.snap_1152_seq__room_day,                                                                                                                           
      a.snap_1152_seq__room_day_large_order,                                                                                                               
      a.snap_1152_seq__room_day_small_order,                                                                                                               
      a.snap_1152_seq__room_day_not_ota,                                                                                                                   
      a.snap_1152_seq__room_day_remain_count,                                                                                                              
      a.snap_1152_seq__room_day_remain_avg,                                                                                                                
      a.snap_1152_seq__room_day_low_remain,                                                                                                                
      a.snap_1152_seq__room_day_base_remain,                                                                                                               
      a.snap_1152_seq__room_amount,                                                                                                                        
      a.snap_1152_seq__room_amount_not_ota,                                                                                                                
      a.snap_1152_seq__base_price,                                                                                                                         
      a.snap_1152_seq__room_count_area,                                                                                                                    
      a.snap_1152_seq__room_day_area,                                                                                                                      
      a.snap_1152_seq__room_day_not_ota_area,                                                                                                              
      a.snap_1152_seq__room_amount_area,                                                                                                                   
      a.snap_1152_seq__room_amount_not_ota_area,                                                                                                           
      a.snap_1152_seq__base_price_avg_compet,                                                                                                              
      a.snap_1152_seq__exposure_uv,                                                                                                                        
      a.snap_1152_seq__click_uv,                                                                                                                           
      a.snap_1152_seq__exposure_order_prob,                                                                                                                
      a.snap_1152_seq__click_order_prob,                                                                                                                   
      a.snap_1152_seq__event_unix_time,   
      a.snap_1152_seq__room_day_low_remain_v2,
      a.snap_1152_seq__base_price_avg_area_grade,
      a.snap_1152_seq__hotel_id,
      b.hotel_bizday_hour_id,                                                                                                                              
      b.occ_1w_htl_dow,                                                                                                                                    
      b.occ_1y_htl_lstyr,                                                                                                                                  
      b.occ_1w_htl_dow_ldh,                                                                                                                                
      b.occ_1y_htl_lstyr_ldh,                                                                                                                              
      b.occ_4h_htl_dow_ldh_pickup,                                                                                                                         
      b.occ_4h_htl_lstyr_ldh_pickup,                                                                                                                       
      b.occ_1d_htl_dow_ldh_pickup,                                                                                                                         
      b.occ_1d_htl_lstyr_ldh_pickup,                                                                                                                       
      b.mktprice_1w_htl_dow_ldh,                                                                                                                           
      b.mktprice_4w_htl_dow_ldh,                                                                                                                           
      b.mktprice_1y_htl_lstyr_ldh,                                                                                                                         
      b.hotel_bizday_id,  
      a.snapshot_timestamp as window_time,
      UNIX_TIMESTAMP(TO_DATE(FROM_UNIXTIME(CAST(a.snapshot_timestamp AS BIGINT)))) AS day_time,
      a.pt                                                                                                                                                 
  FROM snap a                                                                                                                                              
  JOIN algo_workspace_stand.ads_pricing_hotel_feat_explain_v3_d b                                                                                          
  ON a.hotel_id = SPLIT_PART(b.hotel_bizday_hour_id, '@', 1)                                                                                               
  AND a.bizday = SPLIT_PART(b.hotel_bizday_hour_id, '@', 2)                                                                                                
  AND a.remain_hour = CAST(SPLIT_PART(b.hotel_bizday_hour_id, '@', 3) AS BIGINT)                                                                           
  AND a.pt = b.pt                                                                                                                                          
  WHERE b.pt = '${p1d}'                                                                                                                                     
  ;




-- drop TABLE  algo_workspace_dev.ads_hb_smart_pricing_hotel_feat_snapshot_explain_1152_fg;

  select * from algo_workspace_dev.ads_hb_smart_pricing_hotel_feat_snapshot_explain_1152_fg
   WHERE pt='${p1d}'
   and hotel_id='9011601'
  limit 1000;


  CREATE TABLE IF NOT EXISTS ads_pricing_sample_occ_pred_flatten_72h_d_v3(
	hotel_id STRING NOT NULL COMMENT '酒店编码',
	 bizday STRING COMMENT '营业日(yyyy-mm-dd)',
	 remain_hr DOUBLE COMMENT '营业日结束剩余小时数',
	 roomcount INT COMMENT '可售间夜',
	 otb_cur_htl INT COMMENT '当前_酒店_预定间夜',
	 occ_cur_htl DOUBLE COMMENT '当前_酒店_出租率',
	 occ_rtd_pickup_htl DOUBLE COMMENT '当前截至24点_增量&酒店_出租率',
	 occ_rtd_pickup_pred_chronos_htl DOUBLE COMMENT '当前截至24点_增量&预测&chronos&酒店_出租率',
	 occ_rtd_pickup_pred_xgb_htl DOUBLE COMMENT '当前截至24点_增量&预测&xgb&酒店_出租率',
	 occ_l0d_pred_xgb_l72h_htl DOUBLE COMMENT '当天_预测&xgb&提前72小时&酒店_出租率',
	 occ_l0d_pred_xgb_l71h_htl DOUBLE COMMENT '当天_预测&xgb&提前71小时&酒店_出租率',
	 occ_l0d_pred_xgb_l70h_htl DOUBLE COMMENT '当天_预测&xgb&提前70小时&酒店_出租率',
	 occ_l0d_pred_xgb_l69h_htl DOUBLE COMMENT '当天_预测&xgb&提前69小时&酒店_出租率',
	 occ_l0d_pred_xgb_l68h_htl DOUBLE COMMENT '当天_预测&xgb&提前68小时&酒店_出租率',
	 occ_l0d_pred_xgb_l67h_htl DOUBLE COMMENT '当天_预测&xgb&提前67小时&酒店_出租率',
	 occ_l0d_pred_xgb_l66h_htl DOUBLE COMMENT '当天_预测&xgb&提前66小时&酒店_出租率',
	 occ_l0d_pred_xgb_l65h_htl DOUBLE COMMENT '当天_预测&xgb&提前65小时&酒店_出租率',
	 occ_l0d_pred_xgb_l64h_htl DOUBLE COMMENT '当天_预测&xgb&提前64小时&酒店_出租率',
	 occ_l0d_pred_xgb_l63h_htl DOUBLE COMMENT '当天_预测&xgb&提前63小时&酒店_出租率',
	 occ_l0d_pred_xgb_l62h_htl DOUBLE COMMENT '当天_预测&xgb&提前62小时&酒店_出租率',
	 occ_l0d_pred_xgb_l61h_htl DOUBLE COMMENT '当天_预测&xgb&提前61小时&酒店_出租率',
	 occ_l0d_pred_xgb_l60h_htl DOUBLE COMMENT '当天_预测&xgb&提前60小时&酒店_出租率',
	 occ_l0d_pred_xgb_l59h_htl DOUBLE COMMENT '当天_预测&xgb&提前59小时&酒店_出租率',
	 occ_l0d_pred_xgb_l58h_htl DOUBLE COMMENT '当天_预测&xgb&提前58小时&酒店_出租率',
	 occ_l0d_pred_xgb_l57h_htl DOUBLE COMMENT '当天_预测&xgb&提前57小时&酒店_出租率',
	 occ_l0d_pred_xgb_l56h_htl DOUBLE COMMENT '当天_预测&xgb&提前56小时&酒店_出租率',
	 occ_l0d_pred_xgb_l55h_htl DOUBLE COMMENT '当天_预测&xgb&提前55小时&酒店_出租率',
	 occ_l0d_pred_xgb_l54h_htl DOUBLE COMMENT '当天_预测&xgb&提前54小时&酒店_出租率',
	 occ_l0d_pred_xgb_l53h_htl DOUBLE COMMENT '当天_预测&xgb&提前53小时&酒店_出租率',
	 occ_l0d_pred_xgb_l52h_htl DOUBLE COMMENT '当天_预测&xgb&提前52小时&酒店_出租率',
	 occ_l0d_pred_xgb_l51h_htl DOUBLE COMMENT '当天_预测&xgb&提前51小时&酒店_出租率',
	 occ_l0d_pred_xgb_l50h_htl DOUBLE COMMENT '当天_预测&xgb&提前50小时&酒店_出租率',
	 occ_l0d_pred_xgb_l49h_htl DOUBLE COMMENT '当天_预测&xgb&提前49小时&酒店_出租率',
	 occ_l0d_pred_xgb_l48h_htl DOUBLE COMMENT '当天_预测&xgb&提前48小时&酒店_出租率',
	 occ_l0d_pred_xgb_l47h_htl DOUBLE COMMENT '当天_预测&xgb&提前47小时&酒店_出租率',
	 occ_l0d_pred_xgb_l46h_htl DOUBLE COMMENT '当天_预测&xgb&提前46小时&酒店_出租率',
	 occ_l0d_pred_xgb_l45h_htl DOUBLE COMMENT '当天_预测&xgb&提前45小时&酒店_出租率',
	 occ_l0d_pred_xgb_l44h_htl DOUBLE COMMENT '当天_预测&xgb&提前44小时&酒店_出租率',
	 occ_l0d_pred_xgb_l43h_htl DOUBLE COMMENT '当天_预测&xgb&提前43小时&酒店_出租率',
	 occ_l0d_pred_xgb_l42h_htl DOUBLE COMMENT '当天_预测&xgb&提前42小时&酒店_出租率',
	 occ_l0d_pred_xgb_l41h_htl DOUBLE COMMENT '当天_预测&xgb&提前41小时&酒店_出租率',
	 occ_l0d_pred_xgb_l40h_htl DOUBLE COMMENT '当天_预测&xgb&提前40小时&酒店_出租率',
	 occ_l0d_pred_xgb_l39h_htl DOUBLE COMMENT '当天_预测&xgb&提前39小时&酒店_出租率',
	 occ_l0d_pred_xgb_l38h_htl DOUBLE COMMENT '当天_预测&xgb&提前38小时&酒店_出租率',
	 occ_l0d_pred_xgb_l37h_htl DOUBLE COMMENT '当天_预测&xgb&提前37小时&酒店_出租率',
	 occ_l0d_pred_xgb_l36h_htl DOUBLE COMMENT '当天_预测&xgb&提前36小时&酒店_出租率',
	 occ_l0d_pred_xgb_l35h_htl DOUBLE COMMENT '当天_预测&xgb&提前35小时&酒店_出租率',
	 occ_l0d_pred_xgb_l34h_htl DOUBLE COMMENT '当天_预测&xgb&提前34小时&酒店_出租率',
	 occ_l0d_pred_xgb_l33h_htl DOUBLE COMMENT '当天_预测&xgb&提前33小时&酒店_出租率',
	 occ_l0d_pred_xgb_l32h_htl DOUBLE COMMENT '当天_预测&xgb&提前32小时&酒店_出租率',
	 occ_l0d_pred_xgb_l31h_htl DOUBLE COMMENT '当天_预测&xgb&提前31小时&酒店_出租率',
	 occ_l0d_pred_xgb_l30h_htl DOUBLE COMMENT '当天_预测&xgb&提前30小时&酒店_出租率',
	 occ_l0d_pred_xgb_l29h_htl DOUBLE COMMENT '当天_预测&xgb&提前29小时&酒店_出租率',
	 occ_l0d_pred_xgb_l28h_htl DOUBLE COMMENT '当天_预测&xgb&提前28小时&酒店_出租率',
	 occ_l0d_pred_xgb_l27h_htl DOUBLE COMMENT '当天_预测&xgb&提前27小时&酒店_出租率',
	 occ_l0d_pred_xgb_l26h_htl DOUBLE COMMENT '当天_预测&xgb&提前26小时&酒店_出租率',
	 occ_l0d_pred_xgb_l25h_htl DOUBLE COMMENT '当天_预测&xgb&提前25小时&酒店_出租率',
	 occ_l0d_pred_xgb_l24h_htl DOUBLE COMMENT '当天_预测&xgb&提前24小时&酒店_出租率',
	 occ_l0d_pred_xgb_l23h_htl DOUBLE COMMENT '当天_预测&xgb&提前23小时&酒店_出租率',
	 occ_l0d_pred_xgb_l22h_htl DOUBLE COMMENT '当天_预测&xgb&提前22小时&酒店_出租率',
	 occ_l0d_pred_xgb_l21h_htl DOUBLE COMMENT '当天_预测&xgb&提前21小时&酒店_出租率',
	 occ_l0d_pred_xgb_l20h_htl DOUBLE COMMENT '当天_预测&xgb&提前20小时&酒店_出租率',
	 occ_l0d_pred_xgb_l19h_htl DOUBLE COMMENT '当天_预测&xgb&提前19小时&酒店_出租率',
	 occ_l0d_pred_xgb_l18h_htl DOUBLE COMMENT '当天_预测&xgb&提前18小时&酒店_出租率',
	 occ_l0d_pred_xgb_l17h_htl DOUBLE COMMENT '当天_预测&xgb&提前17小时&酒店_出租率',
	 occ_l0d_pred_xgb_l16h_htl DOUBLE COMMENT '当天_预测&xgb&提前16小时&酒店_出租率',
	 occ_l0d_pred_xgb_l15h_htl DOUBLE COMMENT '当天_预测&xgb&提前15小时&酒店_出租率',
	 occ_l0d_pred_xgb_l14h_htl DOUBLE COMMENT '当天_预测&xgb&提前14小时&酒店_出租率',
	 occ_l0d_pred_xgb_l13h_htl DOUBLE COMMENT '当天_预测&xgb&提前13小时&酒店_出租率',
	 occ_l0d_pred_xgb_l12h_htl DOUBLE COMMENT '当天_预测&xgb&提前12小时&酒店_出租率',
	 occ_l0d_pred_xgb_l11h_htl DOUBLE COMMENT '当天_预测&xgb&提前11小时&酒店_出租率',
	 occ_l0d_pred_xgb_l10h_htl DOUBLE COMMENT '当天_预测&xgb&提前10小时&酒店_出租率',
	 occ_l0d_pred_xgb_l9h_htl DOUBLE COMMENT '当天_预测&xgb&提前9小时&酒店_出租率',
	 occ_l0d_pred_xgb_l8h_htl DOUBLE COMMENT '当天_预测&xgb&提前8小时&酒店_出租率',
	 occ_l0d_pred_xgb_l7h_htl DOUBLE COMMENT '当天_预测&xgb&提前7小时&酒店_出租率',
	 occ_l0d_pred_xgb_l6h_htl DOUBLE COMMENT '当天_预测&xgb&提前6小时&酒店_出租率',
	 occ_l0d_pred_xgb_l5h_htl DOUBLE COMMENT '当天_预测&xgb&提前5小时&酒店_出租率',
	 occ_l0d_pred_xgb_l4h_htl DOUBLE COMMENT '当天_预测&xgb&提前4小时&酒店_出租率',
	 occ_l0d_pred_xgb_l3h_htl DOUBLE COMMENT '当天_预测&xgb&提前3小时&酒店_出租率',
	 occ_l0d_pred_xgb_l2h_htl DOUBLE COMMENT '当天_预测&xgb&提前2小时&酒店_出租率',
	 occ_l0d_pred_xgb_l1h_htl DOUBLE COMMENT '当天_预测&xgb&提前1小时&酒店_出租率',
	 occ_l0d_pred_xgb_l0h_htl DOUBLE COMMENT '当天_预测&xgb&提前0小时&酒店_出租率'
) 
PARTITIONED BY (pt STRING COMMENT '日期分区(yyyy-mm-dd)') STORED AS aliorc 
TBLPROPERTIES ('columnar.nested.type'='true',
	 'comment'='OCC预测72h每个小时的预测值结果表');





select * from ads_pricing_sample_occ_pred_flatten_72h_d_v3 
where pt='2026-05-23'
limit 10;



select 
    hotel_id
    ,remain_hr
    ,bizday
    ,(occ_cur_htl+occ_rtd_htl_pickup_pred) as prec_final_occ
    , occ_cur_htl
    from algo_workspace_stand.ads_pricing_hotel_feat_chronos_pred_result_d
    WHERE pt BETWEEN '2026-06-01' and '2026-06-03'
    -- and remain_hr BETWEEN ${remain_hr_start} and ${remain_hr_end}
    and hotel_id='3111122';


SELECT  COUNT(distinct hotel_id) from
(
SELECT
    request_id,
    split(itemid,'@')[0] as hotel_id,
    split(itemid,'@')[1] as bizday,
    cast(split(itemid,'@')[2] as int) as remain_hr,
    GET_JSON_OBJECT(after, '$.resultValues[0]') as room_count,
    GET_JSON_OBJECT(after, '$.resultValues[1]') as otb_cur_htl_real,
    GET_JSON_OBJECT(after, '$.resultValues[2]') as occ_cur,
    GET_JSON_OBJECT(after, '$.resultValues[3]') as occ_cur_htl_real,
    GET_JSON_OBJECT(after, '$.resultValues[4]') as occ_final_pred,
    GET_JSON_OBJECT(after, '$.resultValues[5]') as occ_lower,
    GET_JSON_OBJECT(after, '$.resultValues[6]') as occ_upper,
    GET_JSON_OBJECT(after, '$.resultValues[7]') as pred_pickup,
    GET_JSON_OBJECT(after, '$.resultValues[8]') as pred_pickup10,
    GET_JSON_OBJECT(after, '$.resultValues[9]') as pred_pickup90,
    GET_JSON_OBJECT(after, '$.resultValues[10]') as occ_final_pred_xgb,
    GET_JSON_OBJECT(after, '$.resultValues[11]') as occ_lower_xgb,
    GET_JSON_OBJECT(after, '$.resultValues[12]') as occ_upper_xgb,
    GET_JSON_OBJECT(after, '$.resultValues[13]') as pred_pickup_xgb,
    GET_JSON_OBJECT(after, '$.resultValues[86]') as occ_pred_rm0
FROM algo_workspace_stand.easlog_pricing_callback_log 
WHERE ds BETWEEN '20260529' and '20260529' 
and split(itemid,'@')[1]='2026-05-30'
and cast(split(itemid,'@')[2] as int) BETWEEN 26 and 40
AND `model` = 'occ_pred_tft_v2' 
-- and request_id like 'prod%'
-- and request_id RLIKE '^[0-9]+$'
and request_id RLIKE '^(prod_[0-9]{8}_)?[0-9]+$'
AND module = 'predict' 
-- and hh='09'
and GET_JSON_OBJECT(after, '$.resultValues[86]')>=0.95
and mm='00'
and MINUTE(FROM_UNIXTIME(request_time)) <= 5
) a ;



select count(distinct hotel_id) FROM algo_workspace_dev.tmp_occ_pre_t3 where pt >= "20260528"
and remain_hr BETWEEN 26 and 40
and bizday='2026-05-30'
and t3_occ_pred_rm0>=0.95
;



SELECT  count(distinct hotel_id) from (
SELECT 
SPLIT_PART(itemid, '@', 1) AS hotel_id,
SPLIT_PART(itemid, '@', 2) AS bizday,
CAST(SPLIT_PART(itemid, '@', 3) AS BIGINT) AS remain_hr,
request_time,
GET_JSON_OBJECT(after, '$.resultValues[84]') AS t3_occ_pred_rm0,
ds as pt
FROM (
SELECT request_time,itemid,after,ds
FROM algo_workspace_stand.easlog_pricing_callback_log
-- WHERE ds BETWEEN '${ds}' AND '${ds_today}'
WHERE ds BETWEEN '20260529' AND '20260529'
AND model = 'occ_pred_tft_v2'
AND module = 'predict'
limit 10
-- AND after IS NOT NULL
) t1
WHERE GET_JSON_OBJECT(after, '$.resultValues[84]')>=0.95
) a
;


select *
FROM algo_workspace_stand.easlog_pricing_callback_log 
WHERE ds BETWEEN '20260608' and '20260608'
-- group by model;
-- WHERE ds BETWEEN '20260529' and '20260529' 
AND `model` = 'pricing_xgb_v2' 
and request_id like '%test%'
AND module = 'predict' 
group by hh
limit 100;

-- and request_id like 'ff_v0527%'

-- AND `model` = 'occ_pred_tft_v2' 
-- and request_id RLIKE '^(prod_[0-9]{8}_)?[0-9]+$'
-- and mm='00'

select * from 
algo_workspace_stand.ads_pricing_sample_occ_pred_flatten_72h_d
where pt='2026-05-10'
and hotel_id='9034040'
limit 100;


SELECT * from algo_workspace_stand.ads_pricing_hotel_seq_feat_dow_4w_96h_d
where pt='2026-06-06'
and hotel_id='2000309'
limit 10;










select *
FROM algo_workspace_stand.easlog_pricing_callback_log 
WHERE ds = '20260605'
AND (`model` = 'occ_pred_tft_v2'  or `model` = 'occ_pred_tft_v2_1')
-- and request_id like '%test%'
AND module = 'predict'
and split(itemid,'@')[0]='2000309'
and hh='13'
and mm='00' 
limit 100;


select ds,hh,mm,count(1)
FROM algo_workspace_stand.easlog_pricing_callback_log 
WHERE ds BETWEEN '20260604' and '20260608'
AND `model` = 'pricing_xgb_v2' 
and request_id like '%test%'
AND module = 'predict'
group by ds,hh,mm;



SELECT * from algo_workspace_stand.ads_pricing_hotel_feat_chronos_pred_result_d_v2
WHERE pt='2026-06-06'
limit 10;

select * from hz_dw_dwd.dim_hb_mkt_rms_ai_pricing_whitelist_df
where dt='20260606' limit 10;


select * from hz_dw_dwd.dim_hb_mkt_ai_pricing_whitelist_detail_df
where pt='2026-06-06' limit 10;



SELECT
    request_id,hh,mm,itemid,request_time
FROM algo_workspace_stand.easlog_pricing_callback_log
WHERE ds='20260603'
AND module = 'predict'
AND `model` = 'occ_pred_tft_v2'
AND request_id RLIKE '^(prod_[0-9]{8}_)?[0-9]+$'
-- AND MINUTE(FROM_UNIXTIME(request_time)) <= 8
-- AND mm='00'
and SPLIT(itemid,'@')[0]='9032295'
limit 1000;


select * from hz_dw_dwd.dwd__rms_admin_r_rms_authdb_approve_apply_info_di
where createym >= '202606'
limit 10;


SELECT a.hotel_id AS hotelno
         , a.bizday
         , hf.regionareaname
         , 'current' AS time_period
         , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd') AS gap
         , COUNT(*) AS cnt
    FROM hz_dw_dwd.dwd__rms_admin_r_rms_authdb_approve_apply_detail_di a
    JOIN hz_dw_dwd.dwd__rms_admin_r_rms_authdb_approve_apply_info_di b 
      ON a.approve_id = b.approve_id
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.createym >= '${createym}'
      AND b.createym >= '${createym}'
      AND a.new_price > a.old_price
      AND a.bizday BETWEEN '${startdate}' AND '${enddate}'
      AND b.state = 2
      AND SUBSTR(CAST(a.update_time AS STRING), 1, 10) >= '2026-05-09'
      AND DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd') BETWEEN 0 AND 2
    GROUP BY a.hotel_id, a.bizday, hf.regionareaname
           , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd');




           SELECT  bizday,avg(occ_cur_htl) as occ_cur_htl 
           from algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d a 
           inner join 

           (
            SELECT
            province,
            hotelno AS hotel_id,
            cityno,
            trade_area_code as areano,
            innerlevelcode as hotel_inner_grade_id,
            brandid as brandid
            FROM hz_dw_dwd.dim_hb_com_hotel_df
            WHERE pt = '2026-05-31'
            AND hotelstateid = 1
            AND isinternational = 0
            AND province in ('上海市')

           ) b
           on a.hotel_id=b.hotel_id
           where pt>='2024-12-01'
           and remain_hr=0
           group by bizday;



           




select * from 
algo_workspace_stand.ads_pricing_sample_occ_pred_flatten_72h_d
where pt='2026-06-16'
and hotel_id='9034040'
limit 100;

select * from algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d
where pt='2026-06-20'
and hotel_id='9034040'
limit 1000;




CREATE TABLE IF NOT EXISTS ads_pricing_hotel_feat_chronos_pred_result_d_20260511_56(
	hotel_id STRING NOT NULL COMMENT '酒店编码',
	 remain_hr DOUBLE COMMENT '营业日结束剩余小时数',
	 bizday STRING COMMENT '营业日(yyyy-mm-dd)',
	 occ_cur_htl STRING COMMENT '当前_酒店_出租率',
	 occ_l0d_htl STRING COMMENT '当天_酒店_出租率',
	 occ_rtd_pickup_htl STRING COMMENT '当前截至24点_增量&酒店_出租率',
	 occ_rtd_htl_pickup_pred STRING COMMENT '当前截至24点_酒店&增量&预测_出租率',
	 occ_rtd_htl_pickup_pred_pctile_10 STRING COMMENT '当前截至24点_酒店&增量&预测&分位数&10_出租率',
	 occ_rtd_htl_pickup_pred_pctile_90 STRING COMMENT '当前截至24点_酒店&增量&预测&分位数&90_出租率'
) 
PARTITIONED BY (pt STRING COMMENT '日期分区(yyyy-mm-dd)') STORED AS aliorc 
TBLPROPERTIES ('columnar.nested.type'='true',
	 'comment'='chronos预测结果表');


CREATE TABLE IF NOT EXISTS ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_20260511(
	hotel_id STRING NOT NULL COMMENT '酒店编码',
	 bizday STRING COMMENT '营业日(yyyy-mm-dd)',
	 cityno STRING COMMENT '城市No',
	 areano STRING COMMENT '商圈编码',
	 hotel_inner_grade_id STRING COMMENT '酒店内部等级id',
	 remain_hr_96h_seq STRING COMMENT '营业日结束剩余小时数_过去96小时序列-从近到远-从近到远',
	 remain_hr_ts_96h_seq STRING COMMENT '营业日时间戳_过去96小时序列-从近到远-从近到远',
	 roomcount_dow_htl_96h_seq STRING COMMENT '同星期_总房量_酒店_过去96小时序列-从近到远',
	 otb_dow_htl_96h_seq STRING COMMENT '同星期_已售间夜_酒店_过去96小时序列-从近到远',
	 occ_dow_htl_96h_seq STRING COMMENT '同星期_出租率_酒店_过去96小时序列-从近到远',
	 roomcount_dow_city_96h_seq STRING COMMENT '同星期_总房量_城市_过去96小时序列-从近到远',
	 otb_dow_city_96h_seq STRING COMMENT '同星期_已售间夜_城市_过去96小时序列-从近到远',
	 occ_dow_city_96h_seq STRING COMMENT '同星期_出租率_城市_过去96小时序列-从近到远',
	 roomcount_dow_area_96h_seq STRING COMMENT '同星期_总房量_商圈_过去96小时序列-从近到远',
	 otb_dow_area_96h_seq STRING COMMENT '同星期_已售间夜_商圈_过去96小时序列-从近到远',
	 occ_dow_area_96h_seq STRING COMMENT '同星期_出租率_商圈_过去96小时序列-从近到远',
	 roomcount_dow_city_brandlevel_96h_seq STRING COMMENT '同星期_总房量_品牌等级_城市_过去96小时序列-从近到远',
	 otb_dow_city_brandlevel_96h_seq STRING COMMENT '同星期_已售间夜_品牌等级_城市_过去96小时序列-从近到远',
	 occ_dow_city_brandlevel_96h_seq STRING COMMENT '同星期_出租率_品牌等级_城市_过去96小时序列-从近到远',
	 roomcount_dow_area_brandlevel_96h_seq STRING COMMENT '同星期_总房量_品牌等级_商圈_过去96小时序列-从近到远',
	 otb_dow_area_brandlevel_96h_seq STRING COMMENT '同星期_已售间夜_品牌等级_商圈_过去96小时序列-从近到远',
	 occ_dow_area_brandlevel_96h_seq STRING COMMENT '同星期_出租率_品牌等级_商圈_过去96小时序列-从近到远',
	 rt_mktprice_dow_htl_basicroom_96h_seq STRING COMMENT '同星期_门市价_酒店_基础房型_过去96小时序列-从近到远',
	 rt_mktprice_dow_city_96h_seq STRING COMMENT '同星期_门市价_城市_过去96小时序列-从近到远',
	 rt_mktprice_dow_area_96h_seq STRING COMMENT '同星期_门市价_商圈_过去96小时序列-从近到远',
	 rt_mktprice_dow_city_brandlevel_96h_seq STRING COMMENT '同星期_门市价_品牌等级_城市_过去96小时序列-从近到远',
	 rt_mktprice_dow_area_brandlevel_96h_seq STRING COMMENT '同星期_门市价_品牌等级_商圈_过去96小时序列-从近到远',
	 exp_uv_l3dtr_dow_htl_hr_sum_96h_seq STRING COMMENT '同星期_提前3天至当前_曝光独立用户数_酒店_过去96小时序列-从近到远',
	 clk_uv_l3dtr_dow_htl_hr_sum_96h_seq STRING COMMENT '同星期_提前3天至当前_点击独立用户数_酒店_过去96小时序列-从近到远',
	 exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq STRING COMMENT '同星期_提前3天至当前_曝光独立用户数的下单概率_酒店_过去96小时序列-从近到远',
	 clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq STRING COMMENT '同星期_提前3天至当前_点击独立用户数的下单概率_酒店_过去96小时序列-从近到远',
	 exp_uv_l3dtr_dow_htl_hr_sum_city_96h_seq STRING COMMENT '同星期_提前3天至当前_曝光独立用户数_酒店_城市_过去96小时序列-从近到远',
	 clk_uv_l3dtr_dow_htl_hr_sum_city_96h_seq STRING COMMENT '同星期_提前3天至当前_点击独立用户数_酒店_城市_过去96小时序列-从近到远',
	 exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq STRING COMMENT '同星期_提前3天至当前_曝光独立用户数的下单概率_酒店_城市_过去96小时序列-从近到远',
	 clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq STRING COMMENT '同星期_提前3天至当前_点击独立用户数的下单概率_酒店_城市_过去96小时序列-从近到远',
	 exp_uv_l3dtr_dow_htl_hr_sum_area_96h_seq STRING COMMENT '同星期_提前3天至当前_曝光独立用户数_酒店_商圈_过去96小时序列-从近到远',
	 clk_uv_l3dtr_dow_htl_hr_sum_area_96h_seq STRING COMMENT '同星期_提前3天至当前_点击独立用户数_酒店_商圈_过去96小时序列-从近到远',
	 exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq STRING COMMENT '同星期_提前3天至当前_曝光独立用户数的下单概率_酒店_商圈_过去96小时序列-从近到远',
	 clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq STRING COMMENT '同星期_提前3天至当前_点击独立用户数的下单概率_酒店_商圈_过去96小时序列-从近到远',
	 exp_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq STRING COMMENT '同星期_提前3天至当前_曝光独立用户数_品牌等级_酒店_城市_过去96小时序列-从近到远',
	 clk_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq STRING COMMENT '同星期_提前3天至当前_点击独立用户数_品牌等级_酒店_城市_过去96小时序列-从近到远',
	 exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq STRING COMMENT '同星期_提前3天至当前_曝光独立用户数的下单概率_品牌等级_酒店_城市_过去96小时序列-从近到远',
	 clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq STRING COMMENT '同星期_提前3天至当前_点击独立用户数的下单概率_品牌等级_酒店_城市_过去96小时序列-从近到远',
	 exp_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq STRING COMMENT '同星期_提前3天至当前_曝光独立用户数_品牌等级_酒店_商圈_过去96小时序列-从近到远',
	 clk_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq STRING COMMENT '同星期_提前3天至当前_点击独立用户数_品牌等级_酒店_商圈_过去96小时序列-从近到远',
	 exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq STRING COMMENT '同星期_提前3天至当前_曝光独立用户数的下单概率_品牌等级_酒店_商圈_过去96小时序列-从近到远',
	 clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq STRING COMMENT '同星期_提前3天至当前_点击独立用户数的下单概率_品牌等级_酒店_商圈_过去96小时序列-从近到远',
	 snap_1152_seq__event_unix_time STRING COMMENT '营业日时间戳_过去96小时序列-从近到远-从近到远',
	 real_1152_seq__event_unix_time STRING COMMENT '营业日时间戳_过去96小时序列-从近到远-从近到远',
	 snap_1152_seq__room_count STRING COMMENT '当前_总房量_酒店_过去96小时序列-从近到远',
	 real_1152_seq__room_day_rt STRING COMMENT '当前_已售间夜_酒店_过去96小时序列-从近到远',
	 snap_1152_seq__base_price STRING COMMENT '当前_门市价_酒店_基础房型_过去96小时序列-从近到远',
	 snap_1152_seq__base_price_avg_area_grade STRING COMMENT '当前_门市价_品牌等级_商圈_过去96小时序列-从近到远',
	 snap_1152_seq__exposure_uv STRING COMMENT '提前3天至当前_曝光独立用户数_酒店_过去96小时序列-从近到远',
	 snap_1152_seq__click_uv STRING COMMENT '提前3天至当前_点击独立用户数_酒店_过去96小时序列-从近到远',
	 snap_1152_seq__exposure_order_prob STRING COMMENT '提前3天至当前_曝光独立用户数的下单概率_酒店_过去96小时序列-从近到远',
	 snap_1152_seq__click_order_prob STRING COMMENT '提前3天至当前_点击独立用户数的下单概率_酒店_过去96小时序列-从近到远',
	 cur_remain_hour BIGINT COMMENT '当前剩余小时数',
	 predict_remain_hour BIGINT COMMENT '预测剩余小时数',
	 request_time BIGINT COMMENT '请求时间戳',
	 day_time BIGINT COMMENT '日期时间戳',
	 window_time BIGINT COMMENT '窗口时间戳',
	 hour_time BIGINT COMMENT '小时时间戳',
	 predict_time BIGINT COMMENT '预测时间戳',
	 pred_pickup_01 DOUBLE COMMENT '预测增量_01',
	 pred_pickup_09 DOUBLE COMMENT '预测增量_09',
	 pred_pickup DOUBLE COMMENT '预测增量'
) 
PARTITIONED BY (pt STRING COMMENT 'pt') STORED AS aliorc 
TBLPROPERTIES ('columnar.nested.type'='true',
	 'comment'='酒店综合特征序列汇总表（训练采样表）') 
LIFECYCLE 365;



CREATE EXTERNAL TABLE IF NOT EXISTS ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_oss_20260511
(
     12h_ago_ts INT COMMENT '12小时前时间戳',
    24h_ago_ts INT COMMENT '24小时前时间戳',
    3d_ago_start_ts INT COMMENT '3天前开始时间戳',
    4h_ago_ts INT COMMENT '4小时前时间戳',
    8h_ago_ts INT COMMENT '8小时前时间戳',
    areano STRING COMMENT '商圈编码',
    bizday STRING COMMENT '营业日(yyyy-mm-dd)',
    cityno STRING COMMENT '城市No',
    clk_uv_cur_htl DOUBLE COMMENT '当前_点击独立用户数_酒店',
    clk_uv_cur_htl_l12h DOUBLE COMMENT '过去12小时_点击独立用户数_酒店',
    clk_uv_cur_htl_l24h DOUBLE COMMENT '过去24小时_点击独立用户数_酒店',
    clk_uv_cur_htl_l4h DOUBLE COMMENT '过去4小时_点击独立用户数_酒店',
    clk_uv_cur_htl_l8h DOUBLE COMMENT '过去8小时_点击独立用户数_酒店',
    clk_uv_cur_vs_dow_htl_diff DOUBLE COMMENT '当前vs同星期_点击独立用户数差值_酒店',
    clk_uv_cur_vs_dow_htl_ratio DOUBLE COMMENT '当前vs同星期_点击独立用户数比率_酒店',
    clk_uv_dow_area DOUBLE COMMENT '同星期_点击独立用户数_商圈',
    clk_uv_dow_area_brandlevel DOUBLE COMMENT '同星期_点击独立用户数_品牌等级_商圈',
    clk_uv_dow_city DOUBLE COMMENT '同星期_点击独立用户数_城市',
    clk_uv_dow_city_brandlevel DOUBLE COMMENT '同星期_点击独立用户数_品牌等级_城市',
    clk_uv_dow_htl DOUBLE COMMENT '同星期_点击独立用户数_酒店',
    clk_uv_dow_htl_vs_area_brandlevel_ratio DOUBLE COMMENT '同星期_酒店vs品牌等级商圈_点击独立用户数比率',
    clk_uv_dow_htl_vs_area_ratio DOUBLE COMMENT '同星期_酒店vs商圈_点击独立用户数比率',
    clk_uv_dow_htl_vs_city_brandlevel_ratio DOUBLE COMMENT '同星期_酒店vs品牌等级城市_点击独立用户数比率',
    clk_uv_dow_htl_vs_city_ratio DOUBLE COMMENT '同星期_酒店vs城市_点击独立用户数比率',
    clk_uv_l3dtr_htl_hr_sum DOUBLE COMMENT '提前3天至当前_点击独立用户数小时累计_酒店',
    clk_uv_ord_prob_dow_htl DOUBLE COMMENT '同星期_点击独立用户数的下单概率_酒店',
    clk_uv_pickup_htl_l12h DOUBLE COMMENT '过去12小时_点击独立用户数增量_酒店',
    clk_uv_pickup_htl_l24h DOUBLE COMMENT '过去24小时_点击独立用户数增量_酒店',
    clk_uv_pickup_htl_l4h DOUBLE COMMENT '过去4小时_点击独立用户数增量_酒店',
    clk_uv_pickup_htl_l8h DOUBLE COMMENT '过去8小时_点击独立用户数增量_酒店',
    cur_remain_hour INT COMMENT '当前剩余小时数',
    day_time INT COMMENT '日期时间戳',
    exp_uv_cur_htl DOUBLE COMMENT '当前_曝光独立用户数_酒店',
    exp_uv_cur_htl_l12h DOUBLE COMMENT '过去12小时_曝光独立用户数_酒店',
    exp_uv_cur_htl_l24h DOUBLE COMMENT '过去24小时_曝光独立用户数_酒店',
    exp_uv_cur_htl_l4h DOUBLE COMMENT '过去4小时_曝光独立用户数_酒店',
    exp_uv_cur_htl_l8h DOUBLE COMMENT '过去8小时_曝光独立用户数_酒店',
    exp_uv_cur_vs_dow_htl_diff DOUBLE COMMENT '当前vs同星期_曝光独立用户数差值_酒店',
    exp_uv_cur_vs_dow_htl_ratio DOUBLE COMMENT '当前vs同星期_曝光独立用户数比率_酒店',
    exp_uv_dow_area DOUBLE COMMENT '同星期_曝光独立用户数_商圈',
    exp_uv_dow_area_brandlevel DOUBLE COMMENT '同星期_曝光独立用户数_品牌等级_商圈',
    exp_uv_dow_city DOUBLE COMMENT '同星期_曝光独立用户数_城市',
    exp_uv_dow_city_brandlevel DOUBLE COMMENT '同星期_曝光独立用户数_品牌等级_城市',
    exp_uv_dow_htl DOUBLE COMMENT '同星期_曝光独立用户数_酒店',
    exp_uv_dow_htl_vs_area_brandlevel_ratio DOUBLE COMMENT '同星期_酒店vs品牌等级商圈_曝光独立用户数比率',
    exp_uv_dow_htl_vs_area_ratio DOUBLE COMMENT '同星期_酒店vs商圈_曝光独立用户数比率',
    exp_uv_dow_htl_vs_city_brandlevel_ratio DOUBLE COMMENT '同星期_酒店vs品牌等级城市_曝光独立用户数比率',
    exp_uv_dow_htl_vs_city_ratio DOUBLE COMMENT '同星期_酒店vs城市_曝光独立用户数比率',
    exp_uv_l3dtr_htl_hr_sum DOUBLE COMMENT '提前3天至当前_曝光独立用户数小时累计_酒店',
    exp_uv_ord_prob_dow_htl DOUBLE COMMENT '同星期_曝光独立用户数的下单概率_酒店',
    exp_uv_pickup_htl_l12h DOUBLE COMMENT '过去12小时_曝光独立用户数增量_酒店',
    exp_uv_pickup_htl_l24h DOUBLE COMMENT '过去24小时_曝光独立用户数增量_酒店',
    exp_uv_pickup_htl_l4h DOUBLE COMMENT '过去4小时_曝光独立用户数增量_酒店',
    exp_uv_pickup_htl_l8h DOUBLE COMMENT '过去8小时_曝光独立用户数增量_酒店',
    hotel_id STRING NOT NULL COMMENT '酒店编码',
    hotel_inner_grade_id STRING COMMENT '酒店内部等级id',
    hour_time INT COMMENT '小时时间戳',
    mktprice_change_htl_l12h DOUBLE COMMENT '过去12小时_门市价变化_酒店',
    mktprice_change_htl_l24h DOUBLE COMMENT '过去24小时_门市价变化_酒店',
    mktprice_change_htl_l4h DOUBLE COMMENT '过去4小时_门市价变化_酒店',
    mktprice_change_htl_l8h DOUBLE COMMENT '过去8小时_门市价变化_酒店',
    occ_cur_htl DOUBLE COMMENT '当前_出租率_酒店',
    occ_cur_htl_l12h DOUBLE COMMENT '过去12小时_出租率_酒店',
    occ_cur_htl_l24h DOUBLE COMMENT '过去24小时_出租率_酒店',
    occ_cur_htl_l4h DOUBLE COMMENT '过去4小时_出租率_酒店',
    occ_cur_htl_l8h DOUBLE COMMENT '过去8小时_出租率_酒店',
    occ_cur_htl_real DOUBLE COMMENT '当前_实际出租率_酒店',
    occ_cur_vs_dow_htl_diff DOUBLE COMMENT '当前vs同星期_出租率差值_酒店',
    occ_cur_vs_dow_htl_ratio DOUBLE COMMENT '当前vs同星期_出租率比率_酒店',
    occ_dow_area DOUBLE COMMENT '同星期_出租率_商圈',
    occ_dow_area_brandlevel DOUBLE COMMENT '同星期_出租率_品牌等级_商圈',
    occ_dow_city DOUBLE COMMENT '同星期_出租率_城市',
    occ_dow_city_brandlevel DOUBLE COMMENT '同星期_出租率_品牌等级_城市',
    occ_dow_cur_htl DOUBLE COMMENT '同星期当前_出租率_酒店',
    occ_dow_htl DOUBLE COMMENT '同星期_出租率_酒店',
    occ_dow_htl_96h_seq STRING COMMENT '同星期_出租率_酒店_过去96小时序列-从近到远',
    occ_dow_htl_l12h DOUBLE COMMENT '同星期过去12小时_出租率_酒店',
    occ_dow_htl_l24h DOUBLE COMMENT '同星期过去24小时_出租率_酒店',
    occ_dow_htl_l4h DOUBLE COMMENT '同星期过去4小时_出租率_酒店',
    occ_dow_htl_l8h DOUBLE COMMENT '同星期过去8小时_出租率_酒店',
    occ_dow_htl_vs_area_brandlevel_ratio DOUBLE COMMENT '同星期_酒店vs品牌等级商圈_出租率比率',
    occ_dow_htl_vs_area_ratio DOUBLE COMMENT '同星期_酒店vs商圈_出租率比率',
    occ_dow_htl_vs_city_brandlevel_ratio DOUBLE COMMENT '同星期_酒店vs品牌等级城市_出租率比率',
    occ_dow_htl_vs_city_ratio DOUBLE COMMENT '同星期_酒店vs城市_出租率比率',
    occ_dow_pickup_cur2pred_htl DOUBLE COMMENT '同星期_从当前到预测的出租率增量_酒店',
    occ_dow_pickup_htl_l12h DOUBLE COMMENT '同星期过去12小时_出租率增量_酒店',
    occ_dow_pickup_htl_l24h DOUBLE COMMENT '同星期过去24小时_出租率增量_酒店',
    occ_dow_pickup_htl_l4h DOUBLE COMMENT '同星期过去4小时_出租率增量_酒店',
    occ_dow_pickup_htl_l8h DOUBLE COMMENT '同星期过去8小时_出租率增量_酒店',
    occ_dow_pred_htl DOUBLE COMMENT '同星期预测_出租率_酒店',
    occ_label_htl DOUBLE COMMENT '标签_出租率_酒店',
    occ_pickup_htl_l12h DOUBLE COMMENT '过去12小时_出租率增量_酒店',
    occ_pickup_htl_l24h DOUBLE COMMENT '过去24小时_出租率增量_酒店',
    occ_pickup_htl_l4h DOUBLE COMMENT '过去4小时_出租率增量_酒店',
    occ_pickup_htl_l8h DOUBLE COMMENT '过去8小时_出租率增量_酒店',
    occ_pickup_label_htl DOUBLE COMMENT '标签_出租率增量_酒店',
    otb_cur_htl DOUBLE COMMENT '当前_已售间夜_酒店',
    otb_cur_htl_l12h DOUBLE COMMENT '过去12小时_已售间夜_酒店',
    otb_cur_htl_l24h DOUBLE COMMENT '过去24小时_已售间夜_酒店',
    otb_cur_htl_l4h DOUBLE COMMENT '过去4小时_已售间夜_酒店',
    otb_cur_htl_l8h DOUBLE COMMENT '过去8小时_已售间夜_酒店',
    otb_cur_htl_real DOUBLE COMMENT '当前_实际已售间夜_酒店',
    pred_pickup DOUBLE COMMENT '预测增量',
    pred_pickup_01 DOUBLE COMMENT '预测增量_01',
    pred_pickup_09 DOUBLE COMMENT '预测增量_09',
    predict_remain_hour INT COMMENT '预测剩余小时数',
    predict_time INT COMMENT '预测时间戳',
    real_time INT COMMENT '实时时间戳',
    request_time INT COMMENT '请求时间戳',
    room_count DOUBLE COMMENT '总房量',
    roomcount_cur_htl DOUBLE COMMENT '当前_总房量_酒店',
    rt_mktprice_cur_htl DOUBLE COMMENT '当前_门市价_酒店',
    rt_mktprice_cur_htl_l12h DOUBLE COMMENT '过去12小时_门市价_酒店',
    rt_mktprice_cur_htl_l24h DOUBLE COMMENT '过去24小时_门市价_酒店',
    rt_mktprice_cur_htl_l4h DOUBLE COMMENT '过去4小时_门市价_酒店',
    rt_mktprice_cur_htl_l8h DOUBLE COMMENT '过去8小时_门市价_酒店',
    rt_mktprice_cur_vs_dow_htl_diff DOUBLE COMMENT '当前vs同星期_门市价差值_酒店',
    rt_mktprice_cur_vs_dow_htl_ratio DOUBLE COMMENT '当前vs同星期_门市价比率_酒店',
    rt_mktprice_dow_area DOUBLE COMMENT '同星期_门市价_商圈',
    rt_mktprice_dow_city DOUBLE COMMENT '同星期_门市价_城市',
    rt_mktprice_dow_htl DOUBLE COMMENT '同星期_门市价_酒店',
    rt_mktprice_dow_htl_vs_area_ratio DOUBLE COMMENT '同星期_酒店vs商圈_门市价比率',
    rt_mktprice_dow_htl_vs_city_ratio DOUBLE COMMENT '同星期_酒店vs城市_门市价比率',
    tmp_12h_ago_ts INT COMMENT '临时_12小时前时间戳',
    tmp_24h_ago_ts INT COMMENT '临时_24小时前时间戳',
    tmp_4h_ago_ts INT COMMENT '临时_4小时前时间戳',
    tmp_8h_ago_ts INT COMMENT '临时_8小时前时间戳',
    today_start_ts INT COMMENT '今日开始时间戳',
    window_time INT COMMENT '窗口时间戳'
) 
PARTITIONED BY (pt STRING COMMENT '日期分区(yyyy-mm-dd)') 
ROW FORMAT SERDE 'org.apache.hadoop.hive.ql.io.parquet.serde.ParquetHiveSerDe'
WITH serdeproperties(
  'odps.properties.rolearn'='acs:ram::1334605893728134:role/AliyunODPSPAIDefaultRole',
  'mcfed.parquet.compression'='zstd'
)
STORED AS parquet
LOCATION 'oss://oss-cn-shanghai-internal.aliyuncs.com/hz-algo-bucket-dev/external_table/ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_oss_20260511'
;



CREATE TABLE IF NOT EXISTS ads_pricing_sample_occ_pred_flatten_72h_d_20260511(
	hotel_id STRING NOT NULL COMMENT '酒店编码',
	 bizday STRING COMMENT '营业日(yyyy-mm-dd)',
	 remain_hr DOUBLE COMMENT '营业日结束剩余小时数',
	 roomcount INT COMMENT '可售间夜',
	 otb_cur_htl INT COMMENT '当前_酒店_预定间夜',
	 occ_cur_htl DOUBLE COMMENT '当前_酒店_出租率',
	 occ_rtd_pickup_htl DOUBLE COMMENT '当前截至24点_增量&酒店_出租率',
	 occ_rtd_pickup_pred_chronos_htl DOUBLE COMMENT '当前截至24点_增量&预测&chronos&酒店_出租率',
	 occ_rtd_pickup_pred_xgb_htl DOUBLE COMMENT '当前截至24点_增量&预测&xgb&酒店_出租率',
	 occ_l0d_pred_xgb_l72h_htl DOUBLE COMMENT '当天_预测&xgb&提前72小时&酒店_出租率',
	 occ_l0d_pred_xgb_l71h_htl DOUBLE COMMENT '当天_预测&xgb&提前71小时&酒店_出租率',
	 occ_l0d_pred_xgb_l70h_htl DOUBLE COMMENT '当天_预测&xgb&提前70小时&酒店_出租率',
	 occ_l0d_pred_xgb_l69h_htl DOUBLE COMMENT '当天_预测&xgb&提前69小时&酒店_出租率',
	 occ_l0d_pred_xgb_l68h_htl DOUBLE COMMENT '当天_预测&xgb&提前68小时&酒店_出租率',
	 occ_l0d_pred_xgb_l67h_htl DOUBLE COMMENT '当天_预测&xgb&提前67小时&酒店_出租率',
	 occ_l0d_pred_xgb_l66h_htl DOUBLE COMMENT '当天_预测&xgb&提前66小时&酒店_出租率',
	 occ_l0d_pred_xgb_l65h_htl DOUBLE COMMENT '当天_预测&xgb&提前65小时&酒店_出租率',
	 occ_l0d_pred_xgb_l64h_htl DOUBLE COMMENT '当天_预测&xgb&提前64小时&酒店_出租率',
	 occ_l0d_pred_xgb_l63h_htl DOUBLE COMMENT '当天_预测&xgb&提前63小时&酒店_出租率',
	 occ_l0d_pred_xgb_l62h_htl DOUBLE COMMENT '当天_预测&xgb&提前62小时&酒店_出租率',
	 occ_l0d_pred_xgb_l61h_htl DOUBLE COMMENT '当天_预测&xgb&提前61小时&酒店_出租率',
	 occ_l0d_pred_xgb_l60h_htl DOUBLE COMMENT '当天_预测&xgb&提前60小时&酒店_出租率',
	 occ_l0d_pred_xgb_l59h_htl DOUBLE COMMENT '当天_预测&xgb&提前59小时&酒店_出租率',
	 occ_l0d_pred_xgb_l58h_htl DOUBLE COMMENT '当天_预测&xgb&提前58小时&酒店_出租率',
	 occ_l0d_pred_xgb_l57h_htl DOUBLE COMMENT '当天_预测&xgb&提前57小时&酒店_出租率',
	 occ_l0d_pred_xgb_l56h_htl DOUBLE COMMENT '当天_预测&xgb&提前56小时&酒店_出租率',
	 occ_l0d_pred_xgb_l55h_htl DOUBLE COMMENT '当天_预测&xgb&提前55小时&酒店_出租率',
	 occ_l0d_pred_xgb_l54h_htl DOUBLE COMMENT '当天_预测&xgb&提前54小时&酒店_出租率',
	 occ_l0d_pred_xgb_l53h_htl DOUBLE COMMENT '当天_预测&xgb&提前53小时&酒店_出租率',
	 occ_l0d_pred_xgb_l52h_htl DOUBLE COMMENT '当天_预测&xgb&提前52小时&酒店_出租率',
	 occ_l0d_pred_xgb_l51h_htl DOUBLE COMMENT '当天_预测&xgb&提前51小时&酒店_出租率',
	 occ_l0d_pred_xgb_l50h_htl DOUBLE COMMENT '当天_预测&xgb&提前50小时&酒店_出租率',
	 occ_l0d_pred_xgb_l49h_htl DOUBLE COMMENT '当天_预测&xgb&提前49小时&酒店_出租率',
	 occ_l0d_pred_xgb_l48h_htl DOUBLE COMMENT '当天_预测&xgb&提前48小时&酒店_出租率',
	 occ_l0d_pred_xgb_l47h_htl DOUBLE COMMENT '当天_预测&xgb&提前47小时&酒店_出租率',
	 occ_l0d_pred_xgb_l46h_htl DOUBLE COMMENT '当天_预测&xgb&提前46小时&酒店_出租率',
	 occ_l0d_pred_xgb_l45h_htl DOUBLE COMMENT '当天_预测&xgb&提前45小时&酒店_出租率',
	 occ_l0d_pred_xgb_l44h_htl DOUBLE COMMENT '当天_预测&xgb&提前44小时&酒店_出租率',
	 occ_l0d_pred_xgb_l43h_htl DOUBLE COMMENT '当天_预测&xgb&提前43小时&酒店_出租率',
	 occ_l0d_pred_xgb_l42h_htl DOUBLE COMMENT '当天_预测&xgb&提前42小时&酒店_出租率',
	 occ_l0d_pred_xgb_l41h_htl DOUBLE COMMENT '当天_预测&xgb&提前41小时&酒店_出租率',
	 occ_l0d_pred_xgb_l40h_htl DOUBLE COMMENT '当天_预测&xgb&提前40小时&酒店_出租率',
	 occ_l0d_pred_xgb_l39h_htl DOUBLE COMMENT '当天_预测&xgb&提前39小时&酒店_出租率',
	 occ_l0d_pred_xgb_l38h_htl DOUBLE COMMENT '当天_预测&xgb&提前38小时&酒店_出租率',
	 occ_l0d_pred_xgb_l37h_htl DOUBLE COMMENT '当天_预测&xgb&提前37小时&酒店_出租率',
	 occ_l0d_pred_xgb_l36h_htl DOUBLE COMMENT '当天_预测&xgb&提前36小时&酒店_出租率',
	 occ_l0d_pred_xgb_l35h_htl DOUBLE COMMENT '当天_预测&xgb&提前35小时&酒店_出租率',
	 occ_l0d_pred_xgb_l34h_htl DOUBLE COMMENT '当天_预测&xgb&提前34小时&酒店_出租率',
	 occ_l0d_pred_xgb_l33h_htl DOUBLE COMMENT '当天_预测&xgb&提前33小时&酒店_出租率',
	 occ_l0d_pred_xgb_l32h_htl DOUBLE COMMENT '当天_预测&xgb&提前32小时&酒店_出租率',
	 occ_l0d_pred_xgb_l31h_htl DOUBLE COMMENT '当天_预测&xgb&提前31小时&酒店_出租率',
	 occ_l0d_pred_xgb_l30h_htl DOUBLE COMMENT '当天_预测&xgb&提前30小时&酒店_出租率',
	 occ_l0d_pred_xgb_l29h_htl DOUBLE COMMENT '当天_预测&xgb&提前29小时&酒店_出租率',
	 occ_l0d_pred_xgb_l28h_htl DOUBLE COMMENT '当天_预测&xgb&提前28小时&酒店_出租率',
	 occ_l0d_pred_xgb_l27h_htl DOUBLE COMMENT '当天_预测&xgb&提前27小时&酒店_出租率',
	 occ_l0d_pred_xgb_l26h_htl DOUBLE COMMENT '当天_预测&xgb&提前26小时&酒店_出租率',
	 occ_l0d_pred_xgb_l25h_htl DOUBLE COMMENT '当天_预测&xgb&提前25小时&酒店_出租率',
	 occ_l0d_pred_xgb_l24h_htl DOUBLE COMMENT '当天_预测&xgb&提前24小时&酒店_出租率',
	 occ_l0d_pred_xgb_l23h_htl DOUBLE COMMENT '当天_预测&xgb&提前23小时&酒店_出租率',
	 occ_l0d_pred_xgb_l22h_htl DOUBLE COMMENT '当天_预测&xgb&提前22小时&酒店_出租率',
	 occ_l0d_pred_xgb_l21h_htl DOUBLE COMMENT '当天_预测&xgb&提前21小时&酒店_出租率',
	 occ_l0d_pred_xgb_l20h_htl DOUBLE COMMENT '当天_预测&xgb&提前20小时&酒店_出租率',
	 occ_l0d_pred_xgb_l19h_htl DOUBLE COMMENT '当天_预测&xgb&提前19小时&酒店_出租率',
	 occ_l0d_pred_xgb_l18h_htl DOUBLE COMMENT '当天_预测&xgb&提前18小时&酒店_出租率',
	 occ_l0d_pred_xgb_l17h_htl DOUBLE COMMENT '当天_预测&xgb&提前17小时&酒店_出租率',
	 occ_l0d_pred_xgb_l16h_htl DOUBLE COMMENT '当天_预测&xgb&提前16小时&酒店_出租率',
	 occ_l0d_pred_xgb_l15h_htl DOUBLE COMMENT '当天_预测&xgb&提前15小时&酒店_出租率',
	 occ_l0d_pred_xgb_l14h_htl DOUBLE COMMENT '当天_预测&xgb&提前14小时&酒店_出租率',
	 occ_l0d_pred_xgb_l13h_htl DOUBLE COMMENT '当天_预测&xgb&提前13小时&酒店_出租率',
	 occ_l0d_pred_xgb_l12h_htl DOUBLE COMMENT '当天_预测&xgb&提前12小时&酒店_出租率',
	 occ_l0d_pred_xgb_l11h_htl DOUBLE COMMENT '当天_预测&xgb&提前11小时&酒店_出租率',
	 occ_l0d_pred_xgb_l10h_htl DOUBLE COMMENT '当天_预测&xgb&提前10小时&酒店_出租率',
	 occ_l0d_pred_xgb_l9h_htl DOUBLE COMMENT '当天_预测&xgb&提前9小时&酒店_出租率',
	 occ_l0d_pred_xgb_l8h_htl DOUBLE COMMENT '当天_预测&xgb&提前8小时&酒店_出租率',
	 occ_l0d_pred_xgb_l7h_htl DOUBLE COMMENT '当天_预测&xgb&提前7小时&酒店_出租率',
	 occ_l0d_pred_xgb_l6h_htl DOUBLE COMMENT '当天_预测&xgb&提前6小时&酒店_出租率',
	 occ_l0d_pred_xgb_l5h_htl DOUBLE COMMENT '当天_预测&xgb&提前5小时&酒店_出租率',
	 occ_l0d_pred_xgb_l4h_htl DOUBLE COMMENT '当天_预测&xgb&提前4小时&酒店_出租率',
	 occ_l0d_pred_xgb_l3h_htl DOUBLE COMMENT '当天_预测&xgb&提前3小时&酒店_出租率',
	 occ_l0d_pred_xgb_l2h_htl DOUBLE COMMENT '当天_预测&xgb&提前2小时&酒店_出租率',
	 occ_l0d_pred_xgb_l1h_htl DOUBLE COMMENT '当天_预测&xgb&提前1小时&酒店_出租率',
	 occ_l0d_pred_xgb_l0h_htl DOUBLE COMMENT '当天_预测&xgb&提前0小时&酒店_出租率'
) 
PARTITIONED BY (pt STRING COMMENT '日期分区(yyyy-mm-dd)') STORED AS aliorc 
TBLPROPERTIES ('columnar.nested.type'='true',
	 'comment'='OCC预测72h每个小时的预测值结果表');



insert overwrite table algo_workspace_stand.ads_pricing_hotel_feat_chronos_pred_result_version_d partition(pt,version_str)
select
 *
 ,'v20260511_56' as version_str
 from algo_workspace_dev.ads_pricing_hotel_feat_chronos_pred_result_d_20260511_56
where pt between '2026-06-01' and '2026-06-22'
;


select * from ads_pricing_hotel_feat_chronos_day_d
where pt='2026-06-25'
limit 10;