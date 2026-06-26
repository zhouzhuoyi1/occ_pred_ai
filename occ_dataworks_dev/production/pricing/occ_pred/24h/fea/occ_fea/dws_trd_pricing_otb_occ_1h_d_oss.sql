-- -- -- -- -- -- drop table if EXISTS  algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d_oss;
-- CREATE EXTERNAL TABLE IF NOT EXISTS algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d_oss (
--     hotel_id STRING COMMENT '酒店编码',
--     bizday STRING COMMENT '营业日(yyyy-mm-dd)',
--     remain_hr DOUBLE COMMENT '营业日结束剩余小时数',
--     roomcount_cur_htl INT COMMENT '当前_酒店_可售间夜',
--     otb_cur_htl INT COMMENT '当前_酒店_预定间夜',
--     otb_cur_htl_ota INT COMMENT '当前_酒店&OTA中介_预定间夜',
--     otb_cur_htl_b2b INT COMMENT '当前_酒店&华住企业直连_预定间夜',
--     otb_cur_htl_rcp INT COMMENT '当前_酒店&门店前台_预定间夜',
--     otb_cur_htl_app INT COMMENT '当前_酒店&华住APP_预定间夜',
--     otb_cur_htl_fewrm_ord INT COMMENT '当前_酒店&少房单_预定间夜',
--     otb_cur_htl_multirm_ord INT COMMENT '当前_酒店&多房单_预定间夜',
--     occ_cur_htl DOUBLE COMMENT '当前_酒店_出租率',
--     occ_cur_htl_ota DOUBLE COMMENT '当前_酒店&OTA中介_出租率',
--     occ_cur_htl_b2b DOUBLE COMMENT '当前_酒店&华住企业直连_出租率',
--     occ_cur_htl_rcp DOUBLE COMMENT '当前_酒店&门店前台_出租率',
--     occ_cur_htl_app DOUBLE COMMENT '当前_酒店&华住APP_出租率',
--     occ_cur_htl_fewrm_ord DOUBLE COMMENT '当前_酒店&少房单_出租率',
--     occ_cur_htl_multirm_ord DOUBLE COMMENT '当前_酒店&多房单_出租'
-- )
-- PARTITIONED BY (pt STRING COMMENT '日期分区(yyyy-mm-dd)')
-- ROW FORMAT SERDE 'org.apache.hadoop.hive.ql.io.parquet.serde.ParquetHiveSerDe'
-- WITH serdeproperties(
--   'odps.properties.rolearn'='acs:ram::1334605893728134:role/AliyunODPSPAIDefaultRole',
--   'mcfed.parquet.compression'='zstd'
-- )
-- STORED AS parquet
-- LOCATION 'oss://oss-cn-shanghai-internal.aliyuncs.com/hz-algo-bucket/external_table/dws_trd_pricing_otb_occ_1h_d_oss'
-- ;

INSERT OVERWRITE TABLE dws_trd_pricing_otb_occ_1h_d_oss PARTITION (pt)
SELECT 
    hotel_id,
    bizday,
    remain_hr,
    roomcount_cur_htl,
    otb_cur_htl,
    otb_cur_htl_ota,
    otb_cur_htl_b2b,
    otb_cur_htl_rcp,
    otb_cur_htl_app,
    otb_cur_htl_fewrm_ord,
    otb_cur_htl_multirm_ord,
    occ_cur_htl,
    occ_cur_htl_ota,
    occ_cur_htl_b2b,
    occ_cur_htl_rcp,
    occ_cur_htl_app,
    occ_cur_htl_fewrm_ord,
    occ_cur_htl_multirm_ord,
    pt  -- 分区字段放在最后
FROM  algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d
WHERE pt = '${p1d}';  -- 可指定具体分区


