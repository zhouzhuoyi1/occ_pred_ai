
-- 将两个表中的occ合并到一个表，并存入到外部表
CREATE EXTERNAL TABLE IF NOT EXISTS algo_workspace_dev.dws_trd_pricing_otb_occ_1h_d_dev(
	hotel_id STRING NOT NULL COMMENT '酒店编码',

    roomcount_cur_htl INT COMMENT '当前_酒店_可售间夜',
    otb_cur_htl INT COMMENT '当前_酒店_预定间夜',
    occ_cur_htl DOUBLE COMMENT '当前_酒店_出租率',

    bizday STRING NOT NULL COMMENT '营业日(yyyy-mm-dd)',
    remain_hr DOUBLE NOT NULL COMMENT '营业日结束剩余小时数'

) 
PARTITIONED BY (pt STRING COMMENT '日期分区(yyyy-mm-dd)') 
ROW FORMAT SERDE 'org.apache.hadoop.hive.ql.io.parquet.serde.ParquetHiveSerDe'
WITH serdeproperties(
  'odps.properties.rolearn'='acs:ram::1334605893728134:role/AliyunODPSPAIDefaultRole',
  'mcfed.parquet.compression'='zstd'
)
STORED AS parquet
LOCATION 'oss://oss-cn-shanghai-internal.aliyuncs.com/hz-algo-bucket-dev/external_table/dws_trd_pricing_otb_occ_1h_d_dev'
;

INSERT OVERWRITE TABLE algo_workspace_dev.dws_trd_pricing_otb_occ_1h_d_dev partition(pt)
select * from 
(
select
    hotelno as hotel_id
    ,roomcount as roomcount_cur_htl
    ,roomday_sold as otb_cur_htl
    ,otb as occ_cur_htl
    ,bizday
    ,remain_hour as remain_hr
    ,observe_date as pt
from algo_workspace.price_predict_otb_org
where observe_date BETWEEN '2024-11-07' and '2025-03-31' 
and remain_hour BETWEEN 0 and 96
and remain_hour  not in (0,24,48,72,96)

union all

select
    hotelno as hotel_id
    ,roomcount as roomcount_cur_htl
    ,roomday_sold as otb_cur_htl
    ,otb as occ_cur_htl
    ,bizday
    ,remain_hour as remain_hr
    ,TO_CHAR(DATEADD(TO_DATE(observe_date, 'yyyy-mm-dd'), -1, 'dd'), 'yyyy-mm-dd') as pt
from algo_workspace.price_predict_otb_org
where observe_date BETWEEN '2024-11-08' and '2025-04-01' 
and remain_hour in (0,24,48,72,96)

union all

select
    hotel_id
    ,roomcount_cur_htl
    ,otb_cur_htl
    ,occ_cur_htl
    ,bizday
    ,remain_hr
    ,pt
from algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d
where pt BETWEEN '2025-04-01' and '2026-05-13' 
and remain_hr BETWEEN 0 and 96
) a;

-------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------
-- 酒店基础特征存入到外部表
CREATE EXTERNAL TABLE IF NOT EXISTS algo_workspace_dev.dws_trd_pricing_hotel_info(
	hotel_id STRING NOT NULL COMMENT '酒店编码',
    cityno STRING COMMENT '城市编码' ,
    areano STRING COMMENT '商圈编码' ,
    hotel_inner_grade_id STRING COMMENT '酒店等级编码' ,
    brandid STRING COMMENT '品牌编码' 

) 
ROW FORMAT SERDE 'org.apache.hadoop.hive.ql.io.parquet.serde.ParquetHiveSerDe'
WITH serdeproperties(
  'odps.properties.rolearn'='acs:ram::1334605893728134:role/AliyunODPSPAIDefaultRole',
  'mcfed.parquet.compression'='zstd'
)
STORED AS parquet
LOCATION 'oss://oss-cn-shanghai-internal.aliyuncs.com/hz-algo-bucket-dev/external_table/dws_trd_pricing_hotel_info'
;
INSERT OVERWRITE TABLE algo_workspace_dev.dws_trd_pricing_hotel_info
SELECT
    hotelno AS hotel_id,
    cityno,
    trade_area_code as areano,
    innerlevelcode as hotel_inner_grade_id,
    brandid as brandid
FROM hz_dw_dwd.dim_hb_com_hotel_df
WHERE pt = '${p1d}'
AND hotelstateid = 1
AND isinternational = 0;

-------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------
-- 去年同期最终occ
CREATE EXTERNAL TABLE IF NOT EXISTS dws_trd_pricing_otb_occ_lstyr_d_ext(
	 hotel_id STRING COMMENT '酒店编码',
	 roomcount_1y_htl_lstyr INT COMMENT '近1年_酒店&去年同期_可售间夜',
	 otb_1y_htl_lstyr INT COMMENT '近1年_酒店&去年同期_预定间夜',
	 occ_1y_htl_lstyr DOUBLE COMMENT '近1年_酒店&去年同期_出租率',
	 bizday_lstyr STRING COMMENT '去年同期_营业日',
	 bizday STRING COMMENT '营业日(yyyy-mm-dd)'
) 
PARTITIONED BY (pt STRING COMMENT '日期分区(yyyy-mm-dd)') 
ROW FORMAT SERDE 'org.apache.hadoop.hive.ql.io.parquet.serde.ParquetHiveSerDe'
WITH serdeproperties(
  'odps.properties.rolearn'='acs:ram::1334605893728134:role/AliyunODPSPAIDefaultRole',
  'mcfed.parquet.compression'='zstd'
)
STORED AS parquet
LOCATION 'oss://oss-cn-shanghai-internal.aliyuncs.com/hz-algo-bucket-dev/external_table/dws_trd_pricing_otb_occ_lstyr_d_ext'
;


INSERT OVERWRITE TABLE dws_trd_pricing_otb_occ_lstyr_d_ext PARTITION(pt)
SELECT  * from algo_workspace_stand.dws_trd_pricing_otb_occ_lstyr_d
where pt BETWEEN '2025-07-31' and '2026-05-10' 
;




CREATE EXTERNAL TABLE IF NOT EXISTS temp_com_city_d(
	 cityid INT COMMENT '自增id',
	--  cityno STRING COMMENT '城市编号',
	--  cityname STRING COMMENT '城市名称',
	--  cityshortname STRING COMMENT '城市简称',
	--  cityfirstlevel STRING COMMENT '城市级别',
	--  citychildlevel STRING COMMENT '城市子级别',
	--  hatflag INT COMMENT '是否属于港澳台地区(1=是，0=否）',
	--  provinceno STRING COMMENT '省份编号',
	--  provincename STRING COMMENT '省份名称',
	--  geoareaid INT COMMENT '大区ID',
	--  geoareaname STRING COMMENT '大区名称',
	--  modifydate STRING COMMENT '修改时间',
	 etl_ins_tm STRING COMMENT '数据同步时间') 
-- PARTITIONED BY (pt STRING COMMENT '日期分区(yyyy-mm-dd)') 
ROW FORMAT SERDE 'org.apache.hadoop.hive.ql.io.parquet.serde.ParquetHiveSerDe'
WITH serdeproperties(
  'odps.properties.rolearn'='acs:ram::1334605893728134:role/AliyunODPSPAIDefaultRole',
  'mcfed.parquet.compression'='zstd'
)
STORED AS parquet
LOCATION 'oss://oss-cn-shanghai-internal.aliyuncs.com/hz-algo-bucket-dev/external_table/temp_com_city_d'
;


INSERT OVERWRITE TABLE temp_com_city_d PARTITION(pt)
SELECT  xxxx from xxxxx
-- where pt BETWEEN '2025-07-31' and '2026-05-10' 
;

SELECT * from temp_com_city_d;