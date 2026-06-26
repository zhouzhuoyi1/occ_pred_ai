--@exclude_input=hz_dw_dwd.dim_hb_com_hotel_df
--@exclude_input=hz_dw_dwd.dwd_future_room_count_hi
--@exclude_input=hz_dw_dwd.dim_rms_admin_r_rms_authdb_base_price_level_hf
--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2025-12-19 14:30:44
--********************************************************************--
 -- 全表扫描
-- set odps.sql.allow.fullscan=true;
 --hive兼容
-- set odps.sql.hive.compatible=true;
-- 笛卡尔积
-- set odps.sql.allow.cartesian=true;
--group by 1,2,3,4 写法
-- set odps.sql.groupby.position.alias=true;

-- SET hive.exec.dynamic.partition.mode = nonstrict;


-- CREATE TABLE IF NOT EXISTS dim_hotel_roomtype_base_d (
--    hotelno string COMMENT '酒店编号',
--    roomtype string COMMENT '房型分类',
--    roomtype_code string COMMENT '房型编号'
--    )
-- COMMENT '房型基础表 v1'
-- partitioned by (observe_date string comment '按天分区')
-- TBLPROPERTIES ('columnar.nested.type'='true');


with marketprice_roomcount_base as (
SELECT
      hotelno
    , SUBSTRING(bizday,1,10) AS bizday
    , roomtype_code
    , marketprice
    , roomcount
FROM (
    SELECT
          hotel_id AS hotelno
        , bizday
        , room_code as roomtype_code
        , amount_after_tax as marketprice
        , pr_count as roomcount
        --, ROW_NUMBER() OVER(PARTITION BY hotelid,bizday,roomtype_code ORDER BY CAST(createh AS INT) DESC) AS rk
    FROM hz_dw_dwd.dwd_future_room_count_hi
    WHERE dt >= '${pt_l60}'
        AND dt <= '${pt_l1}'
        AND dt = bizday
        AND amount_after_tax>0
        and hour='8'
    )
)
,marketprice_roomcount_base2 as (
SELECT
      hotelno
    , roomtype_code
    , AVG(roomcount) AS roomcount
    , AVG(marketprice) AS marketprice
FROM marketprice_roomcount_base
GROUP BY  hotelno, roomtype_code
)

, main_room as (
SELECT
      hotelno
    , 'main_room' AS roomtype -- 主力房型
    , roomtype_code
    , '${pt_l1}' AS update_date
FROM (
    SELECT hotelno,roomtype_code,roomcount,marketprice,ROW_NUMBER() OVER(PARTITION BY hotelno ORDER BY roomcount DESC) AS rk
    FROM marketprice_roomcount_base2
    )
WHERE rk = 1
)

, expensive_room as (
SELECT
      hotelno
    , 'expensive_room' AS roomtype -- 价格最高房型
    , roomtype_code
    , '${pt_l1}' AS update_date
FROM (
    SELECT hotelno,roomtype_code,roomcount,marketprice,ROW_NUMBER() OVER(PARTITION BY hotelno ORDER BY marketprice DESC) AS rk
    FROM marketprice_roomcount_base2
    )
WHERE rk = 1
)


, cheapest_room as (
SELECT
      hotelno
    , 'cheapest_room' AS roomtype -- 价格最低房型
    , roomtype_code
    , '${pt_l1}' AS update_date
FROM (
    SELECT hotelno,roomtype_code,roomcount,marketprice,ROW_NUMBER() OVER(PARTITION BY hotelno ORDER BY marketprice ASC) AS rk
    FROM marketprice_roomcount_base2
    )
WHERE rk = 1
)

, basic_room as (
SELECT
      a.hotel_id AS hotelno
    , 'basic_room' AS roomtype -- 基础房型
    , a.room_code AS roomtype_code
    , '${pt_l1}' AS update_date
FROM hz_dw_dwd.dim_rms_admin_r_rms_authdb_base_price_level_hf a
LEFT JOIN (select hotelno,hotelstateid,isinternational from hz_dw_dwd.dim_hb_com_hotel_df where
           pt=(select max(pt) from hz_dw_dwd.dim_hb_com_hotel_df where pt <= '${pt_l1}' and pt >= '${pt_l7}')) b
ON a.hotel_id=b.hotelno
WHERE dt='${pt_l1}'
and hour='8'
and a.base_room = '1'
AND b.hotelstateid = 1 AND b.isinternational = 0
)

, roomtype_base as (
SELECT hotelno,roomtype,roomtype_code,update_date
FROM main_room
UNION ALL
SELECT hotelno,roomtype,roomtype_code,update_date
FROM expensive_room
UNION ALL
SELECT hotelno,roomtype,roomtype_code,update_date
FROM cheapest_room
UNION ALL
SELECT hotelno,roomtype,roomtype_code,update_date
FROM basic_room
)


insert overwrite table dim_hotel_roomtype_base_d partition(pt)
select
hotelno
,roomtype
,roomtype_code
,update_date as pt
from roomtype_base