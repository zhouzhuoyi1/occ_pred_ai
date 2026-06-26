-- drop TABLE ads_pricing_hotel_comprehensive_features_d_fg_v003;

-- SHOW CREATE TABLE algo_workspace_dev.ads_pricing_hotel_comprehensive_features_d_fg_v003;



-- drop table ads_pricing_hotel_comprehensive_features_d_fg_oss_v003_pred0;


-- CREATE EXTERNAL TABLE IF NOT EXISTS algo_workspace_dev.ads_pricing_hotel_comprehensive_features_d_fg_oss_v003_pred0
-- (12h_ago_ts INT, 24h_ago_ts INT, 3d_ago_start_ts INT, 3d_ago_start_ts_tmp FLOAT, 4h_ago_ts INT, 8h_ago_ts INT, areano STRING, bizday STRING, cityno STRING, clk_uv_cur_htl FLOAT, clk_uv_cur_htl_l12h FLOAT, clk_uv_cur_htl_l24h FLOAT, clk_uv_cur_htl_l4h FLOAT, clk_uv_cur_htl_l8h FLOAT, clk_uv_cur_vs_dow_htl_diff FLOAT, clk_uv_cur_vs_dow_htl_ratio FLOAT, clk_uv_dow_area FLOAT, clk_uv_dow_area_brandlevel FLOAT, clk_uv_dow_city FLOAT, clk_uv_dow_city_brandlevel FLOAT, clk_uv_dow_htl FLOAT, clk_uv_dow_htl_vs_area_brandlevel_ratio FLOAT, clk_uv_dow_htl_vs_area_ratio FLOAT, clk_uv_dow_htl_vs_city_brandlevel_ratio FLOAT, clk_uv_dow_htl_vs_city_ratio FLOAT, clk_uv_l3dtr_htl_hr_sum FLOAT, clk_uv_ord_prob_dow_htl FLOAT, clk_uv_pickup_htl_l12h FLOAT, clk_uv_pickup_htl_l24h FLOAT, clk_uv_pickup_htl_l4h FLOAT, clk_uv_pickup_htl_l8h FLOAT, cur_remain_hour INT, day_time INT, exp_uv_cur_htl FLOAT, exp_uv_cur_htl_l12h FLOAT, exp_uv_cur_htl_l24h FLOAT, exp_uv_cur_htl_l4h FLOAT, exp_uv_cur_htl_l8h FLOAT, exp_uv_cur_vs_dow_htl_diff FLOAT, exp_uv_cur_vs_dow_htl_ratio FLOAT, exp_uv_dow_area FLOAT, exp_uv_dow_area_brandlevel FLOAT, exp_uv_dow_city FLOAT, exp_uv_dow_city_brandlevel FLOAT, exp_uv_dow_htl FLOAT, exp_uv_dow_htl_vs_area_brandlevel_ratio FLOAT, exp_uv_dow_htl_vs_area_ratio FLOAT, exp_uv_dow_htl_vs_city_brandlevel_ratio FLOAT, exp_uv_dow_htl_vs_city_ratio FLOAT, exp_uv_l3dtr_htl_hr_sum FLOAT, exp_uv_ord_prob_dow_htl FLOAT, exp_uv_pickup_htl_l12h FLOAT, exp_uv_pickup_htl_l24h FLOAT, exp_uv_pickup_htl_l4h FLOAT, exp_uv_pickup_htl_l8h FLOAT, hotel_id STRING, hotel_inner_grade_id STRING, hour_time INT, mktprice_change_htl_l12h FLOAT, mktprice_change_htl_l24h FLOAT, mktprice_change_htl_l4h FLOAT, mktprice_change_htl_l8h FLOAT, occ_cur_htl FLOAT, occ_cur_htl_l12h FLOAT, occ_cur_htl_l24h FLOAT, occ_cur_htl_l4h FLOAT, occ_cur_htl_l8h FLOAT, occ_cur_vs_dow_htl_diff FLOAT, occ_cur_vs_dow_htl_ratio FLOAT, occ_dow_area FLOAT, occ_dow_area_brandlevel FLOAT, occ_dow_city FLOAT, occ_dow_city_brandlevel FLOAT, occ_dow_cur_htl FLOAT, occ_dow_htl FLOAT, occ_dow_htl_l12h FLOAT, occ_dow_htl_l24h FLOAT, occ_dow_htl_l4h FLOAT, occ_dow_htl_l8h FLOAT, occ_dow_htl_vs_area_brandlevel_ratio FLOAT, occ_dow_htl_vs_area_ratio FLOAT, occ_dow_htl_vs_city_brandlevel_ratio FLOAT, occ_dow_htl_vs_city_ratio FLOAT, occ_dow_pickup_cur2pred_htl FLOAT, occ_dow_pickup_htl_l12h FLOAT, occ_dow_pickup_htl_l24h FLOAT, occ_dow_pickup_htl_l4h FLOAT, occ_dow_pickup_htl_l8h FLOAT, occ_dow_pred_htl FLOAT, occ_label_htl FLOAT, occ_pickup_htl_l12h FLOAT, occ_pickup_htl_l24h FLOAT, occ_pickup_htl_l4h FLOAT, occ_pickup_htl_l8h FLOAT, occ_pickup_label_htl FLOAT, otb_cur_htl FLOAT, otb_cur_htl_l12h FLOAT, otb_cur_htl_l24h FLOAT, otb_cur_htl_l4h FLOAT, otb_cur_htl_l8h FLOAT, pred_pickup FLOAT, pred_pickup_01 FLOAT, pred_pickup_09 FLOAT, predict_remain_hour INT, predict_time INT, roomcount_cur_htl FLOAT, rt_mktprice_cur_htl FLOAT, rt_mktprice_cur_htl_l12h FLOAT, rt_mktprice_cur_htl_l24h FLOAT, rt_mktprice_cur_htl_l4h FLOAT, rt_mktprice_cur_htl_l8h FLOAT, rt_mktprice_cur_vs_dow_htl_diff FLOAT, rt_mktprice_cur_vs_dow_htl_ratio FLOAT, rt_mktprice_dow_area FLOAT, rt_mktprice_dow_city FLOAT, rt_mktprice_dow_htl FLOAT, rt_mktprice_dow_htl_vs_area_ratio FLOAT, rt_mktprice_dow_htl_vs_city_ratio FLOAT, tmp_12h_ago_ts INT, tmp_24h_ago_ts INT, tmp_4h_ago_ts INT, tmp_8h_ago_ts INT, window_time INT) 

-- PARTITIONED BY (pt STRING COMMENT '日期分区(yyyy-mm-dd)') 
-- ROW FORMAT SERDE 'org.apache.hadoop.hive.ql.io.parquet.serde.ParquetHiveSerDe'
-- WITH serdeproperties(
--   'odps.properties.rolearn'='acs:ram::1334605893728134:role/AliyunODPSPAIDefaultRole',
--   'mcfed.parquet.compression'='zstd'
-- )
-- STORED AS parquet
-- LOCATION 'oss://oss-cn-shanghai-internal.aliyuncs.com/hz-algo-bucket-dev/price_occ/3docc/data/ads_pricing_hotel_comprehensive_features_d_fg_oss_v003_pred0'
-- ;


INSERT OVERWRITE table  algo_workspace_dev.ads_pricing_hotel_comprehensive_features_d_fg_oss_v003_pred0 PARTITION(pt)
select * from algo_workspace_dev.ads_pricing_hotel_comprehensive_features_d_fg_v003
where pt BETWEEN '2026-03-01' and '2026-03-23'
and predict_remain_hour=0
;




-- drop table algo_workspace_dev.ads_pricing_hotel_comprehensive_features_d_fg;

-- select * from algo_workspace_dev.ads_pricing_hotel_comprehensive_features_d_fg where pt='2026-03-23' limit 10;
select * from algo_workspace_dev.ads_pricing_hotel_comprehensive_features_d_fg_v003
where pt='2026-03-23'
and predict_remain_hour=0
and cur_remain_hour=48
limit 10
;



-- 样本分析

with tab_pickup as  (
select 
a.hotel_id
,a.bizday
,a.occ_cur_htl - b.occ_cur_htl as pickup
FROM 
    (select hotel_id,bizday,occ_cur_htl from algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d 
    where pt BETWEEN '2026-03-15' and '2026-03-23'
    and remain_hr=0
    ) a 
LEFT join 
    (select hotel_id,bizday,occ_cur_htl from algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d 
    where pt BETWEEN '2026-03-15' and '2026-03-23'
    and remain_hr=24
    ) b
on a.bizday=b.bizday
and a.hotel_id=b.hotel_id
)

,tab_sample as (
SELECT  
hotel_id
,bizday
,cur_remain_hour
,occ_label_htl
,occ_cur_htl
,occ_pickup_label_htl
,pred_pickup
,occ_dow_pickup_cur2pred_htl
-- ,occ_cur_htl+occ_pickup_label_htl-occ_label_htl
-- ,avg(abs(pred_pickup-occ_pickup_label_htl)) as chronos_mae
-- ,avg(abs(occ_dow_pickup_cur2pred_htl-occ_pickup_label_htl)) as history_mae

from ads_pricing_hotel_comprehensive_features_d_fg_oss_v003_pred0
where pt BETWEEN '2026-03-15' and '2026-03-23'
and predict_remain_hour=0
and cur_remain_hour=24

-- GROUP BY bizday,cur_remain_hour
)



SELECT 
bizday,cur_remain_hour
,avg(abs(pred_pickup-occ_pickup_label_htl)) as chronos_mae
,avg(abs(occ_dow_pickup_cur2pred_htl-occ_pickup_label_htl)) as history_mae


,avg(abs(pred_pickup-pickup)) as chronos_mae2
,avg(abs(occ_dow_pickup_cur2pred_htl-pickup)) as history_mae2

,avg(abs(occ_pickup_label_htl-pickup)) as label_diff

from

(
SELECT 
 a.hotel_id
,a.bizday
,a.cur_remain_hour
,a.occ_label_htl
,a.occ_cur_htl
,a.occ_pickup_label_htl
,a.pred_pickup
,a.occ_dow_pickup_cur2pred_htl
,b.pickup
FROM tab_sample a 
LEFT join tab_pickup b
on a.bizday=b.bizday
and a.hotel_id=b.hotel_id
) a 
GROUP BY bizday,cur_remain_hour;



select
bizday
,count(1) as hotel_count
,avg(abs(pred_occ_htl-occ_pickup_rtd)) as mae
from
algo_workspace_dev.dws_trd_pricing_otb_occ_pred_3d_d
where  pt BETWEEN '2026-03-01' and '2026-04-01'
and remain_hr=48
and occ_htl>0
GROUP BY bizday
ORDER BY bizday;