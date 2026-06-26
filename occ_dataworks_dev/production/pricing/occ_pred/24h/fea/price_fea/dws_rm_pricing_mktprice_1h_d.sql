--@exclude_input=hz_dw_dwd.dwd_rms_admin_r_rms_authdb_base_price_info_hi
--@exclude_input=hz_dw_dws.dws_future_order_hotel_reservetrack_h
--@exclude_input=hz_dw_dwd.dwd_future_room_count_hi
--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2025-12-22 18:19:50
--********************************************************************--

 -- 全表扫描
-- set odps.sql.allow.fullscan=true;
 --hive兼容
set odps.sql.hive.compatible=true;
-- 笛卡尔积
-- set odps.sql.allow.cartesian=true;
--group by 1,2,3,4 写法
-- set odps.sql.groupby.position.alias=true;

SET hive.exec.dynamic.partition.mode = nonstrict;


-- CREATE TABLE IF NOT EXISTS algo_workspace_dev.dws_rm_pricing_mktprice_1h_d
-- (
--    hotel_id                      STRING NOT NULL COMMENT '酒店编码',
--    rt_mktprice_cur_htl_basicroom double COMMENT '当前_酒店&基础房型_门市价',
--    rt_mktprice_cur_htl_room_avg  double COMMENT '当前_酒店&客房&平均_门市价',
--    bizday                        STRING NOT NULL COMMENT '营业日(yyyy-mm-dd)',
--    remain_hr                     DOUBLE NOT NULL COMMENT '营业日结束剩余小时数'
-- -- , PRIMARY KEY (hotel_id, bizday, remain_hr, pt)
-- )
-- COMMENT '酒店门市价特征'
-- PARTITIONED BY
-- (
--    pt STRING COMMENT '日期分区(yyyy-mm-dd)'
-- )


with price_trainsample_inventory_roomtype_base as (
-- 各房型售卖情况
SELECT
      b.hotelno
    , b.bizday
    , b.observe_date
    , b.leadtimed
    , b.observe_hour
    , b.remain_hour
    , b.roomtypecode
    , b.roomcount_roomtype
    , COALESCE(a.roomday_roomtype,0) AS roomday_roomtype -- 各房型已售房量
    , b.roomcount_roomtype - COALESCE(a.roomday_roomtype,0) AS remain_roomcount_roomtype -- 各房型剩余房量
FROM (
    -- 已售间夜
    SELECT
          hotelid AS hotelno
        , bizday --营业日
        , dt AS observe_date
        , CAST(SUBSTRING(leadtimed,3,1) AS INT) AS leadtimed -- 提前天数
        , CAST(hour AS INT) AS observe_hour -- 观察时间
        , CAST(SUBSTRING(leadtimed,3,1) AS INT)*24+(24-CAST(hour AS INT)) AS remain_hour -- 剩余小时数
        , roomtypecode
        , SUM(roomday) AS roomday_roomtype -- 各房型已售间夜
    FROM hz_dw_dws.dws_future_order_hotel_reservetrack_h
    WHERE dt = '${pt_l1}' -- createymd,本质是observe_date,当天
    -- and hour in (${hour_str})
        AND leadtimed IN ('D-0','D-1','D-2','D-3','D-4','D-5','D-6','D-7')
        AND bizday >= '${pt_l2}' -- 1days -   （为啥需要往前这么久？）
        AND bizday <= '{${pt_a6}}' -- 7days +
        AND dt <= bizday
        AND checkintype !='hour'   -- 非时租房
    GROUP BY
      hotelno
    , bizday
    , observe_date
    , leadtimed
    , observe_hour
    , remain_hour
    , roomtypecode
) a
RIGHT JOIN (
    -- 物理房量
    SELECT
          hotel_id AS hotelno
        , bizday --营业日
        , dt AS observe_date
        , datediff(bizday, dt) leadtimed  -- 提前天数
        , CAST(hour AS INT) AS observe_hour -- 观察时间
        , datediff(bizday, dt)*24+(24-CAST(hour AS INT)) AS remain_hour -- 剩余小时数
        , room_code roomtypecode
        , SUM(pr_count) AS roomcount_roomtype -- 各房型物理房量
    FROM hz_dw_dwd.dwd_future_room_count_hi
    WHERE dt = '${pt_l1}' -- createymd,本质是observe_date,当天
    -- and hour in (${hour_str})
        AND bizday >= '${pt_l2}' -- 1days -
        AND bizday <= '${pt_a6}' -- 7days +
        AND dt <= bizday
        -- and hotel_id='0300311'
    GROUP BY
          hotelno
        , bizday
        , observe_date
        , leadtimed
        , observe_hour
        , remain_hour
        , roomtypecode
) b
ON a.hotelno=b.hotelno AND a.bizday=b.bizday
    AND a.leadtimed=b.leadtimed AND a.observe_hour=b.observe_hour AND a.remain_hour=b.remain_hour
    AND a.roomtypecode=b.roomtypecode
)


,marketprice_realtime_alltype as (
-- 各房型价格
SELECT
      hotel_id AS hotelno
    , bizday
    , dt AS observe_date
    , datediff(bizday, dt) AS leadtimed
    , CAST(hour AS INT) AS observe_hour
    , datediff(bizday, dt)*24+(24-CAST(hour AS INT)) AS remain_hour -- 剩余小时数
    , room_code as roomtypecode
    , amount_after_tax as marketprice
FROM hz_dw_dwd.dwd_future_room_count_hi
WHERE dt = '${pt_l1}' -- createymd,本质是observe_date,当天
-- and hour in (${hour_str})
    AND bizday >= '${pt_l2}' -- 1days -
    AND bizday <= '${pt_a6}' -- 7days +
    AND dt <= bizday
    AND amount_after_tax > 0
    -- and hotel_id='0300311'
)



,marketprice_realtime_base as (
-- 基础房型价格
select 
hotel_id
,bizday
, datediff(bizday, dt)*24+(24-CAST(hour AS INT)) AS remain_hour -- 剩余小时数
,price as rt_mktprice_cur_htl_basicroom
 from hz_dw_dwd.dwd_rms_admin_r_rms_authdb_base_price_info_hi
where dt='${pt_l1}'
AND bizday >= '${pt_l2}' -- 1days -
AND bizday <= '${pt_a6}' -- 7days +
AND dt <= bizday
AND price > 0
-- and oberseveday='${pt_l1}'
-- and hotel_id='0300311'
)


,marketprice_realtime_pt1 as (
SELECT
      a.hotelno
    , a.bizday
    , a.observe_date
    , a.leadtimed
    , a.observe_hour
    , a.remain_hour
    , max(b.rt_mktprice_cur_htl_basicroom) marketprice_basic -- 3.26 实时基础房型门市价
    , AVG(CASE WHEN c.remain_roomcount_roomtype>0 THEN a.marketprice ELSE NULL END) AS marketprice_avg -- 3.27 实时各房型门市价_均值
FROM marketprice_realtime_alltype a

LEFT JOIN marketprice_realtime_base b
on a.hotelno=b.hotel_id
    AND a.bizday=b.bizday
    AND a.remain_hour=b.remain_hour

LEFT JOIN price_trainsample_inventory_roomtype_base c
ON a.hotelno=c.hotelno
    AND a.bizday=c.bizday
    AND a.remain_hour=c.remain_hour
    AND a.roomtypecode=c.roomtypecode

GROUP BY
  a.hotelno
, a.bizday
, a.observe_date
, a.leadtimed
, a.observe_hour
, a.remain_hour
)

,marketprice_hotel_realtime as (
SELECT
      hotelno
    , marketprice_basic -- 实时基础房型门市价
    , marketprice_avg -- 实时各可售房型门市价_均值

    , bizday
    , remain_hour
    , observe_date
    , observe_hour
FROM marketprice_realtime_pt1
)


insert overwrite table dws_rm_pricing_mktprice_1h_d partition(pt)
 select 
     
  hotelno as hotel_id
, marketprice_basic as rt_mktprice_cur_htl_basicroom
, marketprice_avg as rt_mktprice_cur_htl_room_avg
, bizday as bizday
, remain_hour as remain_hr
, observe_date as pt
     from marketprice_realtime_pt1
 where observe_date='${pt_l1}'
;