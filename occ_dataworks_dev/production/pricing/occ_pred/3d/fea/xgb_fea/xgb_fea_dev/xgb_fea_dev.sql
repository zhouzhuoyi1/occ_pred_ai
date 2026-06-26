CREATE external TABLE IF NOT EXISTS ads_pricing_hotel_feat_chronos_pred_result_d_holiday_150(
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
PARTITIONED BY (pt STRING COMMENT '日期分区(yyyy-mm-dd)') 
ROW FORMAT SERDE 'org.apache.hadoop.hive.ql.io.parquet.serde.ParquetHiveSerDe'
WITH serdeproperties(
  'odps.properties.rolearn'='acs:ram::1334605893728134:role/AliyunODPSPAIDefaultRole',
  'mcfed.parquet.compression'='zstd'
)
STORED AS parquet
LOCATION 'oss://oss-cn-shanghai-internal.aliyuncs.com/hz-algo-bucket-dev/external_table/ads_pricing_hotel_feat_chronos_pred_result_d_holiday_150'
;


INSERT OVERWRITE TABLE ads_pricing_hotel_feat_chronos_pred_result_d_holiday_150 PARTITION(pt)
SELECT  * from ads_pricing_hotel_feat_chronos_pred_result_d_holiday
where pt BETWEEN '2026-01-01' and '2026-05-10' 
;