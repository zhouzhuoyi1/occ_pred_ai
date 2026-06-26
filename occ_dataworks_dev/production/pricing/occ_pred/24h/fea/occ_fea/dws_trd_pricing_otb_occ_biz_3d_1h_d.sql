--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2025-12-25 16:41:38
--********************************************************************--

-- 全表扫描
-- set odps.sql.allow.fullscan=true;
--hive兼容
set odps.sql.hive.compatible=true;
-- 笛卡尔积
set odps.sql.allow.cartesian=true;
--group by 1,2,3,4 写法
-- set odps.sql.groupby.position.alias=true;

SET hive.exec.dynamic.partition.mode = nonstrict;

with bizday_otb as (
SELECT
  hotel_id
, bizday
, remain_hr

, roomcount_cur_htl
, otb_cur_htl
, otb_cur_htl_ota
, otb_cur_htl_b2b
, otb_cur_htl_rcp
, otb_cur_htl_app
, otb_cur_htl_fewrm_ord
, otb_cur_htl_multirm_ord
, occ_cur_htl
, occ_cur_htl_ota
, occ_cur_htl_b2b
, occ_cur_htl_rcp
, occ_cur_htl_app
, occ_cur_htl_fewrm_ord
, occ_cur_htl_multirm_ord
, pt as his_observe_date
, dayofweek(to_date(bizday)) AS weekday -- 计算星期几 (0=周日, 1=周一,...,6=周六)

FROM
algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d
WHERE 1=1
AND pt >= date_format(date_add(date('${_bizday}'), (-4)), 'yyyy-MM-dd')  -- 提前4天观测
AND pt <= date_format(date_add(date('${_bizday}'), (0)), 'yyyy-MM-dd')
AND bizday='${_bizday}'
and remain_hr between 0 and 96
)

,valid_hotel as (
select
hotel_id from
(
    SELECT
        hotel_id,count(1) as cnt
    FROM bizday_otb
    group by hotel_id
) a where cnt=97
)


,all_hours AS (
SELECT
    explode(array(
      0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,
      21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,
      41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,
      61,62,63,64,65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80,
      81,82,83,84,85,86,87,88,89,90,91,92,93,94,95,96
    )) AS remain_hr
)

-- 交叉连接确保每个酒店都有完整的小时数据
,price_bizday_otb as (
  SELECT
    a.hotel_id,

    COALESCE(b.roomcount_cur_htl,-1999999) as roomcount_cur_htl,

    COALESCE(b.otb_cur_htl,-1999999) as otb_cur_htl,
    COALESCE(b.otb_cur_htl_ota,-1999999) as otb_cur_htl_ota,
    COALESCE(b.otb_cur_htl_b2b,-1999999) as otb_cur_htl_b2b,
    COALESCE(b.otb_cur_htl_rcp,-1999999) as otb_cur_htl_rcp,
    COALESCE(b.otb_cur_htl_app,-1999999) as otb_cur_htl_app,

    COALESCE(b.otb_cur_htl_fewrm_ord,-1999999) as otb_cur_htl_fewrm_ord,
    COALESCE(b.otb_cur_htl_multirm_ord,-1999999) as otb_cur_htl_multirm_ord,

    COALESCE(b.occ_cur_htl,-1999999) as occ_cur_htl,
    COALESCE(b.occ_cur_htl_ota,-1999999) as occ_cur_htl_ota,
    COALESCE(b.occ_cur_htl_b2b,-1999999) as occ_cur_htl_b2b,
    COALESCE(b.occ_cur_htl_rcp,-1999999) as occ_cur_htl_rcp,
    COALESCE(b.occ_cur_htl_app,-1999999) as occ_cur_htl_app,

    COALESCE(b.occ_cur_htl_fewrm_ord,-1999999) as occ_cur_htl_fewrm_ord,
    COALESCE(b.occ_cur_htl_multirm_ord,-1999999) as occ_cur_htl_multirm_ord,

    dayofweek(to_date(COALESCE(b.bizday,'${_bizday}'))) AS weekday,
    hr.remain_hr,

    COALESCE(b.bizday,'${_bizday}') as bizday
  FROM 
    valid_hotel a
  CROSS JOIN 
    all_hours hr
  LEFT JOIN 
    bizday_otb b
    ON a.hotel_id = b.hotel_id 
    AND hr.remain_hr = b.remain_hr
)


-- 新增逻辑，增加此刻到24点结束时的pickup计算
,final_result as (
select
  a.hotel_id
, a.bizday
, a.remain_hr
, a.weekday

, a.roomcount_cur_htl
, a.otb_cur_htl
, a.otb_cur_htl_ota
, a.otb_cur_htl_b2b
, a.otb_cur_htl_rcp
, a.otb_cur_htl_app
, a.otb_cur_htl_fewrm_ord
, a.otb_cur_htl_multirm_ord
, a.occ_cur_htl
, a.occ_cur_htl_ota
, a.occ_cur_htl_b2b
, a.occ_cur_htl_rcp
, a.occ_cur_htl_app
, a.occ_cur_htl_fewrm_ord
, a.occ_cur_htl_multirm_ord

, r0.occ_cur_htl - a.occ_cur_htl as occ_remain_cur_htl
, r0.occ_cur_htl_fewrm_ord - a.occ_cur_htl_fewrm_ord as occ_remain_cur_htl_fewrm_ord
, r0.occ_cur_htl_multirm_ord - a.occ_cur_htl_multirm_ord as occ_remain_cur_htl_multirm_ord
, a.bizday as pt
from price_bizday_otb a
inner join 
    (
    select 
          hotel_id
        , bizday
        , remain_hr    
        , occ_cur_htl
        , occ_cur_htl_fewrm_ord
        , occ_cur_htl_multirm_ord
    from price_bizday_otb where remain_hr = 0
    ) r0
on  a.bizday=r0.bizday
and a.hotel_id=r0.hotel_id
)


insert overwrite table dws_trd_pricing_otb_occ_biz_3d_1h_d partition(pt)
select 
  hotel_id
, bizday
, remain_hr
, weekday
, roomcount_cur_htl
, otb_cur_htl
, otb_cur_htl_ota
, otb_cur_htl_b2b
, otb_cur_htl_rcp
, otb_cur_htl_app
, otb_cur_htl_fewrm_ord
, otb_cur_htl_multirm_ord
, occ_cur_htl
, occ_cur_htl_ota
, occ_cur_htl_b2b
, occ_cur_htl_rcp
, occ_cur_htl_app
, occ_cur_htl_fewrm_ord
, occ_cur_htl_multirm_ord
, occ_remain_cur_htl
, occ_remain_cur_htl_fewrm_ord
, occ_remain_cur_htl_multirm_ord
, pt
from final_result;



-- 
-- 
-- -- 请不要随意手动增删字段，务必保证要发布的字段和模型的字段保持一致
-- -- 仔细检查或者微调以下DDL语句，确保DDL语句符合引擎及具体版本的DDL语法
-- -- 具体语法请参考阿里云文档：https://help.aliyun.com/zh/maxcompute/user-guide/table-creation-and-deletion
-- DROP TABLE IF EXISTS algo_workspace_dev.dws_trd_pricing_otb_occ_biz_3d_1h_d;
-- CREATE TABLE IF NOT EXISTS algo_workspace_dev.dws_trd_pricing_otb_occ_biz_3d_1h_d
-- (
--    hotel_id                       STRING NOT NULL COMMENT '酒店编码',
--    bizday                         STRING NOT NULL COMMENT '营业日(yyyy-mm-dd)',
--    remain_hr                      DOUBLE NOT NULL COMMENT '营业日结束剩余小时数',
--    roomcount_cur_htl              INT COMMENT '当前_酒店_可售间夜',
--    otb_cur_htl                    INT COMMENT '当前_酒店_预定间夜',
--    otb_cur_htl_ota                INT COMMENT '当前_酒店&OTA中介_预定间夜',
--    otb_cur_htl_b2b                INT COMMENT '当前_酒店&华住企业直连_预定间夜',
--    otb_cur_htl_rcp                INT COMMENT '当前_酒店&门店前台_预定间夜',
--    otb_cur_htl_app                INT COMMENT '当前_酒店&华住APP_预定间夜',
--    otb_cur_htl_fewrm_ord          INT COMMENT '当前_酒店&少房单_预定间夜',
--    otb_cur_htl_multirm_ord        INT COMMENT '当前_酒店&多房单_预定间夜',
--    occ_cur_htl                    DOUBLE COMMENT '当前_酒店_出租率',
--    occ_cur_htl_ota                DOUBLE COMMENT '当前_酒店&OTA中介_出租率',
--    occ_cur_htl_b2b                DOUBLE COMMENT '当前_酒店&华住企业直连_出租率',
--    occ_cur_htl_rcp                DOUBLE COMMENT '当前_酒店&门店前台_出租率',
--    occ_cur_htl_app                DOUBLE COMMENT '当前_酒店&华住APP_出租率',
--    occ_cur_htl_fewrm_ord          DOUBLE COMMENT '当前_酒店&少房单_出租率',
--    occ_cur_htl_multirm_ord        DOUBLE COMMENT '当前_酒店&多房单_出租',
--    occ_remain_cur_htl             DOUBLE COMMENT '当前_酒店_剩余occ',
--    occ_remain_cur_htl_fewrm_ord   DOUBLE COMMENT '当前_酒店&少房单_剩余occ',
--    occ_remain_cur_htl_multirm_ord DOUBLE COMMENT '当前_酒店&多房单_剩余oc'
-- -- , PRIMARY KEY (hotel_id, bizday, remain_hr, pt)
-- )
-- COMMENT '每个营业日过去3天每小时的otb、occ'
-- PARTITIONED BY
-- (
--    pt STRING COMMENT '日期分区(yyyy-mm-dd)'
-- )
-- 
-- -- TBLPROPERTIES ( "transactional"="true" )
-- 
