--@exclude_input=hz_dw_dwd.dwd_future_order_resv_daily_price_hi
--@exclude_input=hz_dw_dwd.dwd_future_room_count_hi
--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2025-12-24 17:24:24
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


-- -- 模型开始发布物理表（发布前审批、发布中、发布成功后）后，表名均无法进行修改。
-- CREATE DWS TABLE dws_trd_pricing_otb_occ_1h_d ALIAS '分区日期下，每个营业日每小时的otb、occ'
-- (
--     hotel_id string COMMENT '',
--     bizday int COMMENT '',
--     remain_hr int comment '',
--     roomcount_cur_htl int comment '当前_酒店_可售间夜',
--     otb_cur_htl int comment '当前_酒店_预定间夜',
--     otb_cur_htl_ota int comment '当前_酒店&OTA中介_预定间夜',
--     otb_cur_htl_b2b int comment '当前_酒店&华住企业直连_预定间夜',
--     otb_cur_htl_rcp int comment '当前_酒店&门店前台_预定间夜',
--     otb_cur_htl_app int comment '当前_酒店&华住APP_预定间夜',
--     otb_cur_htl_fewrm_ord double comment '当前_酒店&少房单_预定间夜',
--     otb_cur_htl_multirm_ord double comment '当前_酒店&多房单_预定间夜',
--     occ_cur_htl double comment '当前_酒店_出租率',
--     occ_cur_htl_ota double comment '当前_酒店&OTA中介_出租率',
--     occ_cur_htl_b2b double comment '当前_酒店&华住企业直连_出租率',
--     occ_cur_htl_rcp double comment '当前_酒店&门店前台_出租率',
--     occ_cur_htl_app double comment '当前_酒店&华住APP_出租率',
--     occ_cur_htl_fewrm_ord string COMMENT '当前_酒店&少房单_出租率',
--     occ_cur_htl_multirm_ord int COMMENT '当前_酒店&多房单_出租',
--    CONSTRAINT PK PRIMARY KEY(hotel_id,bizday,remain_hr,pt),
--    CONSTRAINT TP TIME_PERIOD KEY REFERENCES (1d)
-- )
-- COMMENT '分区日期下，每个营业日每小时的otb、occ'
-- PARTITIONED BY
-- (
--    pt ALIAS '日期分区(yyyy-mm-dd)' STRING NOT NULL COMMENT '日期分区(yyyy-mm-dd)' WITH ('dict'='pt')
-- );

with sold_valid as (
SELECT
    hotel_id,
    excludeqty_bizday bizday,
    room_code,
    checkintype,
    source,
    sl1srccodemap,
    categorycode,
    marketcode,
    dt,
    hour,
    market_price,
    room_amount,
    resv_main_no
FROM hz_dw_dwd.dwd_future_order_resv_daily_price_hi
WHERE dt in ('${pt_l1}','${pt_l0}')
AND excludeqty = 1
AND excludeqty_bizday >= date_add(dt,-1) and excludeqty_bizday<= date_add(dt,7)
AND status NOT IN ( 'X', 'N' )
AND checkintype != 'hour'
UNION ALL
SELECT
    hotel_id,
    bizday,
    room_code,
    checkintype,
    source,
    sl1srccodemap,
    categorycode,
    marketcode,
    dt,
    hour,
    market_price,
    room_amount,
    resv_main_no
FROM hz_dw_dwd.dwd_future_order_resv_daily_price_hi
WHERE dt in ('${pt_l1}','${pt_l0}')
AND excludeqty = 0
and excludeqty_bizday is NULL
AND bizday >= date_add(dt,-1) and bizday<= date_add(dt,7)
and status in ('R','I')
AND checkintype != 'hour'
)

,tab_sold AS (
select
    hotel_id as hotelno,
    bizday,
    DATEDIFF(TO_DATE(bizday), TO_DATE(dt)) AS leadtimed,
    DATEDIFF(TO_DATE(bizday), TO_DATE(dt)) * 24 + (24 - CAST(hour AS INT)) AS remain_hour,
    dt AS observe_date,
    CAST(hour AS INT) AS observe_hour
    -- 不拆大单
    ,count(1) as otb_num
    ,sum(case when _source='ota' then 1 else 0 end) as ota_otb_num
    ,sum(case when _source='b2b' then 1 else 0 end) as b2b_otb_num
    ,sum(case when _source='rcp' then 1 else 0 end) as rcp_otb_num
    ,sum(case when _source='app' then 1 else 0 end) as app_otb_num

    -- 大单逻辑：拆完之后两部分的OTB本质上还是统计各自的房量。idv(individual)是单订单<=3间房的房量和，bb(big bill)是单订单房间数>3的房量
    ,sum(case when resv_main_no_cnt<=3 then 1 else 0  end) as idv_3_cnt
    ,sum(case when resv_main_no_cnt> 3 then 1 else 0  end) as bb_3_cnt
    from
    (
        select hotel_id,bizday,hour,dt
        ,case when lower(sl1srccodemap) in ('src51','') then 'ota'
              when lower(sl1srccodemap) in ('src52','') then 'b2b'
              when lower(sl1srccodemap) in ('src01','') then 'rcp'
              else 'app' end as _source
        ,COUNT(1) OVER(PARTITION BY bizday,hotel_id,hour,resv_main_no) as resv_main_no_cnt
        from sold_valid
        where ((dt = '${pt_l1}' and hour in ('1','2','3','4','5','6','7','8','9','10','11','12','13','14','15','16','17','18','19','20','21','22','23')) or (dt = '${pt_l0}' and hour in ('0')))
        AND bizday BETWEEN '${pt_l2}' AND '${pt_a5}'
        -- AND checkintype != 'hour'
        -- AND status NOT IN ('X', 'O', 'S', 'N')
    ) a
    group by bizday,hotel_id,hour,dt
    order by hotel_id,bizday,remain_hour

)

,tab_room AS (
-- 有效酒店每小时的总房量
select a.hotelno,a.bizday,a.leadtimed,a.remain_hour,a.observe_date,a.observe_hour,a.roomcount from
    (
    SELECT
        hotel_id AS hotelno,
        bizday,
        DATEDIFF(TO_DATE(bizday), TO_DATE(dt)) AS leadtimed,
        DATEDIFF(TO_DATE(bizday), TO_DATE(dt)) * 24 + (24 - CAST(hour AS INT)) AS remain_hour,
        dt AS observe_date,
        CAST(hour AS INT) AS observe_hour,
        SUM(pr_count) AS roomcount
    FROM hz_dw_dwd.dwd_future_room_count_hi
--     WHERE dt = '${pt_l1}'
    where ((dt = '${pt_l1}' and hour in ('1','2','3','4','5','6','7','8','9','10','11','12','13','14','15','16','17','18','19','20','21','22','23')) or (dt = '${pt_l0}' and hour in ('0')))
    AND bizday BETWEEN '${pt_l2}' AND '${pt_a5}'
    GROUP BY hotel_id, bizday, dt, hour
    ) a where roomcount>0
)


, price_otb_detail  as (
SELECT
     a.hotelno
    ,a.roomcount

    ,nvl(       b.otb_num,0) as otb_cnt
    ,nvl(   b.ota_otb_num,0) as ota_otb_cnt
    ,nvl(   b.b2b_otb_num,0) as b2b_otb_cnt
    ,nvl(   b.rcp_otb_num,0) as rcp_otb_cnt
    ,nvl(   b.app_otb_num,0) as app_otb_cnt

    ,nvl(     b.idv_3_cnt,0) as idv_3_cnt
    ,nvl(      b.bb_3_cnt,0) as bb_3_cnt


    ,nvl(       b.otb_num,0) / a.roomcount as otb
    ,nvl(   b.ota_otb_num,0) / a.roomcount as ota_otb
    ,nvl(   b.b2b_otb_num,0) / a.roomcount as b2b_otb
    ,nvl(   b.rcp_otb_num,0) / a.roomcount as rcp_otb
    ,nvl(   b.app_otb_num,0) / a.roomcount as app_otb

    ,nvl(     b.idv_3_cnt,0) / a.roomcount as idv_3_otb
    ,nvl(      b.bb_3_cnt,0) / a.roomcount as bb_3_otb

    ,a.bizday
    ,a.remain_hour
    ,a.observe_date
    ,a.observe_hour
FROM tab_room a
LEFT JOIN tab_sold b
ON a.hotelno = b.hotelno
    AND a.bizday = b.bizday
    AND a.observe_date = b.observe_date
    AND a.observe_hour = b.observe_hour
ORDER BY a.hotelno, a.bizday, a.observe_date, a.observe_hour
)

insert overwrite table dws_trd_pricing_otb_occ_1h_d partition(pt)
select
  hotelno as hotel_id
, bizday as bizday
, remain_hour as remain_hr
, roomcount as roomcount_cur_htl
, otb_cnt as otb_cur_htl
, ota_otb_cnt as otb_cur_htl_ota
, b2b_otb_cnt as otb_cur_htl_b2b
, rcp_otb_cnt as otb_cur_htl_rcp
, app_otb_cnt as otb_cur_htl_app
, idv_3_cnt as otb_cur_htl_fewrm_ord
, bb_3_cnt as otb_cur_htl_multirm_ord
, otb as occ_cur_htl
, ota_otb as occ_cur_htl_ota
, b2b_otb as occ_cur_htl_b2b
, rcp_otb as occ_cur_htl_rcp
, app_otb as occ_cur_htl_app
, idv_3_otb as occ_cur_htl_fewrm_ord
, bb_3_otb as occ_cur_htl_multirm_ord
, '${pt_l1}' as pt

from price_otb_detail ;



-- -- check
-- SELECT 
--  a.bizday
-- ,a.remain_hr
-- ,count(1)
-- ,round(avg(abs(a.roomcount_cur_htl-b.roomcount_cur_htl)),2) as roomcount_cur_htl
-- ,round(avg(abs(a.otb_cur_htl-b.otb_cur_htl)),2) as otb_cur_htl
-- ,round(avg(abs(a.occ_cur_htl-b.occ_cur_htl)),6) as occ_cur_htl
-- from
-- (
-- SELECT 
-- hotel_id,bizday,remain_hr,roomcount_cur_htl,otb_cur_htl,occ_cur_htl
-- from algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d
-- WHERE pt='${pt_l1}'
-- ) a 
-- inner join 
-- (
-- SELECT 
-- hotel_id,bizday,remain_hr,roomcount_cur_htl,otb_cur_htl,occ_cur_htl
-- from algo_workspace_dev.dws_trd_pricing_otb_occ_1h_d
-- WHERE pt='${pt_l1}'
-- ) b

-- on a.hotel_id=b.hotel_id
-- and a.bizday=b.bizday
-- and a.remain_hr=b.remain_hr
-- GROUP BY a.bizday,a.remain_hr;

-- 总结：对比全局数据，营业日当天otb diff月为0.4间夜，occ diff为0.004
-- remain_hr为负数是diff比较大，但是这部分数据从未使用。

-- bizday	remain_hr	_c2	roomcount_cur_htl	otb_cur_htl	occ_cur_htl
-- 2026-04-05	-23.0	13851	0.0	46.1	0.47167
-- 2026-04-05	-22.0	13851	0.0	46.1	0.47167
-- 2026-04-05	-21.0	13851	0.0	46.1	0.47167
-- 2026-04-05	-20.0	13851	0.0	46.1	0.47167
-- 2026-04-05	-19.0	13851	0.0	46.1	0.47167
-- 2026-04-05	-18.0	13851	0.0	46.1	0.471658
-- 2026-04-05	-17.0	13851	0.0	46.1	0.47163
-- 2026-04-05	-16.0	13851	0.0	46.08	0.471407
-- 2026-04-05	-15.0	13850	0.0	45.95	0.470187
-- 2026-04-05	-14.0	13850	0.0	45.5	0.465511
-- 2026-04-05	-13.0	13850	0.0	41.85	0.42793
-- 2026-04-05	-12.0	13850	0.0	38.41	0.392711
-- 2026-04-05	-11.0	13849	0.0	28.05	0.287866
-- 2026-04-05	-10.0	13849	0.0	19.46	0.201447
-- 2026-04-05	-9.0	13847	0.0	11.41	0.118789
-- 2026-04-05	-8.0	13847	0.0	5.37	0.055396
-- 2026-04-05	-7.0	13847	0.0	1.98	0.019836
-- 2026-04-05	-6.0	13847	0.0	0.71	0.007123
-- 2026-04-05	-5.0	13847	0.0	0.4 	0.004186
-- 2026-04-05	-4.0	13847	0.0	0.24	0.00256
-- 2026-04-05	-3.0	13847	0.0	0.16	0.001739
-- 2026-04-05	-2.0	13847	0.0	0.13	0.001397
-- 2026-04-05	-1.0	13847	0.0	0.11	0.001147

-- 2026-04-06	 0.0	13848	0.0	0.1 	0.001053
-- 2026-04-06	 1.0	13848	0.0	0.42	0.004436
-- 2026-04-06	 2.0	13848	0.0	0.42	0.004407
-- 2026-04-06	 3.0	13848	0.0	0.42	0.004366
-- 2026-04-06	 4.0	13848	0.0	0.41	0.004326
-- 2026-04-06	 5.0	13848	0.0	0.41	0.00428
-- 2026-04-06	 6.0	13848	0.0	0.4 	0.004214
-- 2026-04-06	 7.0	13848	0.0	0.39	0.004116
-- 2026-04-06	 8.0	13848	0.0	0.38	0.004014
-- 2026-04-06	 9.0	13847	0.0	0.37	0.003891
-- 2026-04-06	10.0	13847	0.0	0.35	0.003717
-- 2026-04-06	11.0	13847	0.0	0.34	0.003531
-- 2026-04-06	12.0	13847	0.0	0.33	0.003458
-- 2026-04-06	13.0	13846	0.0	0.33	0.003435
-- 2026-04-06	14.0	13846	0.0	0.32	0.003419
-- 2026-04-06	15.0	13844	0.0	0.32	0.003411
-- 2026-04-06	16.0	13844	0.0	0.32	0.003407
-- 2026-04-06	17.0	13844	0.0	0.32	0.003399
-- 2026-04-06	18.0	13844	0.0	0.32	0.003337
-- 2026-04-06	19.0	13844	0.0	0.26	0.002742
-- 2026-04-06	20.0	13844	0.0	0.15	0.001581
-- 2026-04-06	21.0	13844	0.0	0.07	0.000796
-- 2026-04-06	22.0	13844	0.0	0.04	0.000427
-- 2026-04-06	23.0	13844	0.0	0.01	0.000168
-- 2026-04-07	24.0	13847	0.0	0.0 	0.000013

-- 2026-04-07	25.0	13847	0.0	0.0 	0.0000020
-- 2026-04-07	26.0	13847	0.0	0.0 	0.0
-- 2026-04-07	27.0	13847	0.0	0.0 	0.0
-- 往后diff全为0


