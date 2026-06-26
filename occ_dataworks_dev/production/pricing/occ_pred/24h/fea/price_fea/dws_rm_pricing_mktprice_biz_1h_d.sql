--@exclude_input=7090245020665236869
--@exclude_input=hz_dw_dwd.dim_hb_com_hotel_df
--@exclude_input=hz_dw_temp.ads_hotel_analysis_hotel_competcircle_incity_f
--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2025-12-23 19:21:12
--********************************************************************--

-- 全表扫描
-- set odps.sql.allow.fullscan=true;
--hive兼容
-- set odps.sql.hive.compatible=true;
-- 笛卡尔积
set odps.sql.allow.cartesian=true;
--group by 1,2,3,4 写法
-- set odps.sql.groupby.position.alias=true;

-- SET hive.exec.dynamic.partition.mode = nonstrict;


-- create table IF NOT EXISTS price_bizday_marketprice (
-- hotel_id STRING,
-- bizday string
-- remain_hr int,
-- rt_mktprice_cur_htl_basicroom double,
-- rt_mktprice_cur_htl_basicroom_circle double,
-- rt_mktprice_l0d_htl_basicroom_final double,
-- rt_mktprice_l0d_htl_basicroom_circle_final double
-- )
-- partitioned by (bizday STRING)
-- TBLPROPERTIES ('columnar.nested.type'='true');


-- 筛选有足够数据的酒店
WITH valid_hotel AS (
    SELECT DISTINCT hotel_id
    FROM (
        SELECT hotel_id, COUNT(DISTINCT remain_hr) AS cnt
        FROM algo_workspace_stand.dws_rm_pricing_mktprice_1h_d
        WHERE pt IN ('${pt_l1}','${pt_l2}','${pt_l3}','${pt_l4}','${pt_l5}')
          AND bizday = '${pt_l1}'
          AND remain_hr BETWEEN 0 AND 96
          AND rt_mktprice_cur_htl_basicroom IS NOT NULL
        GROUP BY hotel_id
    ) t
    -- WHERE cnt >= 96 -- 营业日前几天的数据完整性要求
)

,all_combinations AS (
    SELECT h.hotel_id, rh.remain_hr
    FROM valid_hotel h
    CROSS JOIN (SELECT explode(sequence(0, 96)) AS remain_hr) rh
)


,filled_marketprice AS (
    SELECT
        ac.hotel_id,
        ac.remain_hr,
        -- mp没有remain_hr = 0的数据，在23点就把24点的price填上
        -- 缺失的小时段使用LAST_VALUE填充
        LAST_VALUE(mp.rt_mktprice_cur_htl_basicroom, TRUE) OVER (
            PARTITION BY ac.hotel_id
            ORDER BY ac.remain_hr DESC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS rt_mktprice_cur_htl_basicroom
    FROM all_combinations ac
    LEFT JOIN (
        SELECT
        hotel_id
        ,rt_mktprice_cur_htl_basicroom
        ,bizday
        ,remain_hr
        ,pt
        FROM algo_workspace_stand.dws_rm_pricing_mktprice_1h_d
        WHERE
        pt IN ('${pt_l1}','${pt_l2}','${pt_l3}','${pt_l4}','${pt_l5}')
        AND bizday = '${pt_l1}'
    ) mp
    ON ac.hotel_id = mp.hotel_id AND ac.remain_hr = mp.remain_hr
)


,mp_fea_hotel as (
SELECT hotel_id, remain_hr, rt_mktprice_cur_htl_basicroom
FROM filled_marketprice)

,competc AS (
    SELECT DISTINCT
        f.hotel_id,
        b.hotelno_jingdui
    FROM mp_fea_hotel f
    LEFT JOIN (
        SELECT hotelno_origin, hotelno_jingdui
        FROM hz_dw_temp.ads_hotel_analysis_hotel_competcircle_incity_f
        WHERE isselected = 1
    ) b ON f.hotel_id = b.hotelno_origin
    WHERE b.hotelno_jingdui <> '' AND b.hotelno_jingdui IS NOT NULL
),
competc_mp_raw AS (
    SELECT
        jd.hotel_id,
        jd.hotelno_jingdui,
        f.remain_hr,
        f.rt_mktprice_cur_htl_basicroom
    FROM competc jd
    LEFT JOIN mp_fea_hotel f ON jd.hotelno_jingdui = f.hotel_id
),
competc_mp AS (
    SELECT
        c.hotel_id,
        rh.remain_hr,
        round(AVG(r.rt_mktprice_cur_htl_basicroom),3) AS rt_mktprice_cur_htl_basicroom_avg
    FROM (SELECT DISTINCT hotel_id FROM competc_mp_raw) c
    CROSS JOIN (SELECT explode(sequence(0, 96)) AS remain_hr) rh
    LEFT JOIN competc_mp_raw r ON c.hotel_id = r.hotel_id AND rh.remain_hr = r.remain_hr
    GROUP BY c.hotel_id, rh.remain_hr
)

, mp_join AS (
    select distinct
     h.hotel_id
    ,h.rt_mktprice_cur_htl_basicroom
    ,cp.rt_mktprice_cur_htl_basicroom_avg as rt_mktprice_cur_htl_basicroom_circle
    ,h.remain_hr
    ,'${pt_l1}' as bizday
    from mp_fea_hotel h
    left join competc_mp cp
    on h.hotel_id  = cp.hotel_id and h.remain_hr  = cp.remain_hr
)

-- 新增逻辑，增加24点结束时的价格
,final_result as (
select
  a.hotel_id
, a.bizday
, a.remain_hr

, a.rt_mktprice_cur_htl_basicroom
, a.rt_mktprice_cur_htl_basicroom_circle
,r0.rt_mktprice_cur_htl_basicroom as rt_mktprice_l0d_htl_basicroom_final
,r0.rt_mktprice_cur_htl_basicroom_circle as rt_mktprice_l0d_htl_basicroom_circle_final

, a.bizday as pt
from mp_join a
inner join (select hotel_id,rt_mktprice_cur_htl_basicroom, rt_mktprice_cur_htl_basicroom_circle, bizday from mp_join where remain_hr = 0) r0
on  a.bizday=r0.bizday
and a.hotel_id=r0.hotel_id
)


-- select COUNT(distinct hotel_id) from filled_marketprice; --12431
-- select COUNT(distinct hotel_id) from competc_mp; --12421


insert overwrite dws_rm_pricing_mktprice_biz_1h_d partition(pt)
select 
  hotel_id
, bizday
, remain_hr
, rt_mktprice_cur_htl_basicroom
, rt_mktprice_cur_htl_basicroom_circle
, rt_mktprice_l0d_htl_basicroom_final
, rt_mktprice_l0d_htl_basicroom_circle_final
, pt
 from final_result



