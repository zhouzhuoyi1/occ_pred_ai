-- 建表语句：区域城市特征表
-- drop TABLE algo_workspace_dev.ads_pricing_hotel_area_city_feat_d;

-- CREATE EXTERNAL TABLE IF NOT EXISTS algo_workspace_dev.ads_pricing_hotel_area_city_feat_d (
--     hotel_id STRING COMMENT '酒店ID',
--     bizday STRING COMMENT '营业日',
--     remain_hr DOUBLE COMMENT '剩余小时数',
--     roomcount_cur_htl DOUBLE COMMENT '酒店当前房间数',
--     otb_cur_htl DOUBLE COMMENT '酒店当前otb',
--     occ_cur_htl DOUBLE COMMENT '酒店当前OCC',
--     -- roomcount_city DOUBLE COMMENT '城市级别房间数均值',
--     -- otb_city DOUBLE COMMENT '城市级别otb均值',
--     occ_city DOUBLE COMMENT '城市级别OCC均值',
--     -- roomcount_area_city DOUBLE COMMENT '商圈+城市级别房间数均值',
--     -- otb_area_city DOUBLE COMMENT '商圈+城市级别otb均值',
--     occ_area_city DOUBLE COMMENT '商圈+城市级别OCC均值',
--     -- roomcount_city_grade DOUBLE COMMENT '城市+品牌等级房间数均值',
--     -- otb_city_grade DOUBLE COMMENT '城市+品牌等级otb均值',
--     occ_city_grade DOUBLE COMMENT '城市+品牌等级OCC均值',
--     -- roomcount_area_city_grade DOUBLE COMMENT '商圈+城市+品牌等级房间数均值',
--     -- otb_area_city_grade DOUBLE COMMENT '商圈+城市+品牌等级otb均值',
--     occ_area_city_grade DOUBLE COMMENT '商圈+城市+品牌等级OCC均值'
-- ) COMMENT '酒店区域城市特征表'
-- PARTITIONED BY (pt STRING COMMENT '日期分区(yyyy-mm-dd)') 
-- ROW FORMAT SERDE 'org.apache.hadoop.hive.ql.io.parquet.serde.ParquetHiveSerDe'
-- WITH serdeproperties(
--   'odps.properties.rolearn'='acs:ram::1334605893728134:role/AliyunODPSPAIDefaultRole',
--   'mcfed.parquet.compression'='zstd'
-- )
-- STORED AS parquet
-- LOCATION 'oss://oss-cn-shanghai-internal.aliyuncs.com/hz-algo-bucket-dev/external_table/ads_pricing_hotel_area_city_feat_d'
-- ;

-- 插入数据
WITH tab_occ as (
    SELECT 
        hotel_id
        ,roomcount_cur_htl
        ,otb_cur_htl
        ,occ_cur_htl
        ,bizday
        ,remain_hr
        ,pt 
    from algo_workspace_dev.dws_trd_pricing_otb_occ_1h_d_dev
    where pt = '${p1d}'
)

,tab_info as (
    SELECT
        hotelno AS hotel_id,
        cityno,
        trade_area_code as areano,
        innerlevelcode as hotel_inner_grade_id
    FROM hz_dw_dwd.dim_hb_com_hotel_df
    WHERE pt = '${p1d}'
    AND hotelstateid = 1
    AND isinternational = 0
)

-- 关联酒店信息到OCC数据
,tab_joined as (
    SELECT
        o.hotel_id,
        o.roomcount_cur_htl,
        o.otb_cur_htl,
        o.occ_cur_htl,
        o.bizday,
        o.remain_hr,
        o.pt,
        i.cityno,
        i.areano,
        i.hotel_inner_grade_id
    FROM tab_occ o
    LEFT JOIN tab_info i ON o.hotel_id = i.hotel_id
)

-- 按cityno聚合
,agg_city as (
    SELECT
        cityno,
        bizday,
        remain_hr,
        pt,
        AVG(roomcount_cur_htl) as roomcount_city,
        AVG(otb_cur_htl) as otb_city,
        AVG(occ_cur_htl) as occ_city
    FROM tab_joined
    where cityno is not null
    and cityno <> ''
    GROUP BY cityno, bizday, remain_hr, pt
)

-- 按areano+cityno聚合
,agg_area_city as (
    SELECT
        areano,
        cityno,
        bizday,
        remain_hr,
        pt,
        AVG(roomcount_cur_htl) as roomcount_area_city,
        AVG(otb_cur_htl) as otb_area_city,
        AVG(occ_cur_htl) as occ_area_city
    FROM tab_joined
    where areano is not null
    and areano <> ''
    and cityno is not null
    and cityno <> ''
    GROUP BY areano, cityno, bizday, remain_hr, pt
)

-- 按cityno+hotel_inner_grade_id聚合
,agg_city_grade as (
    SELECT
        cityno,
        hotel_inner_grade_id,
        bizday,
        remain_hr,
        pt,
        AVG(roomcount_cur_htl) as roomcount_city_grade,
        AVG(otb_cur_htl) as otb_city_grade,
        AVG(occ_cur_htl) as occ_city_grade
    FROM tab_joined
    where cityno is not null
    and cityno <> ''
    and hotel_inner_grade_id is not null
    and hotel_inner_grade_id <> ''
    GROUP BY cityno, hotel_inner_grade_id, bizday, remain_hr, pt
)

-- 按areano+cityno+hotel_inner_grade_id聚合
,agg_area_city_grade as (
    SELECT
        areano,
        cityno,
        hotel_inner_grade_id,
        bizday,
        remain_hr,
        pt,
        AVG(roomcount_cur_htl) as roomcount_area_city_grade,
        AVG(otb_cur_htl) as otb_area_city_grade,
        AVG(occ_cur_htl) as occ_area_city_grade
    FROM tab_joined
    where areano is not null
    and areano <> ''
    and cityno is not null
    and cityno <> ''
    and hotel_inner_grade_id is not null
    and hotel_inner_grade_id <> ''
    GROUP BY areano, cityno, hotel_inner_grade_id, bizday, remain_hr, pt
)

-- 关联回hotel_id
INSERT OVERWRITE TABLE algo_workspace_dev.ads_pricing_hotel_area_city_feat_d PARTITION (pt)
SELECT
    j.hotel_id,
    j.bizday,
    j.remain_hr,
    j.roomcount_cur_htl,
    j.otb_cur_htl,
    j.occ_cur_htl,
    -- c.roomcount_city,
    -- c.otb_city,
    c.occ_city,
    -- ac.roomcount_area_city,
    -- ac.otb_area_city,
    ac.occ_area_city,
    -- cg.roomcount_city_grade,
    -- cg.otb_city_grade,
    cg.occ_city_grade,
    -- acg.roomcount_area_city_grade,
    -- acg.otb_area_city_grade,
    acg.occ_area_city_grade,
    j.pt
FROM tab_joined j
LEFT JOIN agg_city c ON j.cityno = c.cityno AND j.bizday = c.bizday AND j.remain_hr = c.remain_hr AND j.pt = c.pt
LEFT JOIN agg_area_city ac ON j.areano = ac.areano AND j.cityno = ac.cityno AND j.bizday = ac.bizday AND j.remain_hr = ac.remain_hr AND j.pt = ac.pt
LEFT JOIN agg_city_grade cg ON j.cityno = cg.cityno AND j.hotel_inner_grade_id = cg.hotel_inner_grade_id AND j.bizday = cg.bizday AND j.remain_hr = cg.remain_hr AND j.pt = cg.pt
LEFT JOIN agg_area_city_grade acg ON j.areano = acg.areano AND j.cityno = acg.cityno AND j.hotel_inner_grade_id = acg.hotel_inner_grade_id AND j.bizday = acg.bizday AND j.remain_hr = acg.remain_hr AND j.pt = acg.pt
;