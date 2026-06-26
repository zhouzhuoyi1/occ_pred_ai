--@exclude_input=hz_dw_dwd.dim_hb_com_hotel_df
--@exclude_input=hz_dw_temp.ads_hotel_analysis_hotel_competcircle_incity_f
--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2025-12-24 10:12:58
--********************************************************************--


-- 2025-06-16 ：过滤掉了与节假日相关的日期，如51、51前后一天，51的调休，51假期～51调休中日期。
-- 4周的seq特征，单独处理，不过滤
-- 2025-07-01：调度改为T+6，也就是当天跑6天后的营业日的dayofweek_price序列特征
-- 
-- 解释：为什么marketprice_basic_seq的最后的值都是null
-- 价格源头表里没有remain_hour=0的数据，所以seq里全为null
-- avg、std等，计算的时候，用前一个小时的补全了。


-- 全表扫描
set odps.sql.allow.fullscan=true;
--hive兼容
set odps.sql.hive.compatible=true;
-- 笛卡尔积
set odps.sql.allow.cartesian=true;
--group by 1,2,3,4 写法
set odps.sql.groupby.position.alias=true;

SET hive.exec.dynamic.partition.mode = nonstrict;

create table IF NOT EXISTS price_dayofweek_marketprice (
    hotelno STRING,
    marketprice_basic_map string,
    marketprice_basic_avg_hotel_map string,
    marketprice_basic_std_hotel_map string,
    marketprice_basic_diff_hotel_map string,
    marketprice_basic_avg_competc_map string,
    marketprice_basic_std_competc_map string,
    marketprice_basic_diff_competc_map string,
    marketprice_basic_avg_city_map string,
    marketprice_basic_std_city_map string,
    marketprice_basic_diff_city_map string,
    marketprice_basic_avg_total_map string,
    marketprice_basic_std_total_map string,
    marketprice_basic_diff_total_map string)
partitioned by (bizday STRING)
TBLPROPERTIES ('columnar.nested.type'='true');


-- # 过去4周的数据 -> 均值；标准差；DIFF
WITH date_range AS (
    SELECT 
        CAST('${today_b_0}' AS DATE) AS bizday, -- 目标营业日
        dayofweek('${today_b_0}') AS weekday_num,
        CAST(DATE_ADD('${today_b_0}', -28) AS STRING) AS window_start, -- 前4周
        CAST(DATE_ADD('${today_b_0}', -7) AS STRING) AS window_end -- 前1周
),
-- 基础日期序列（未过滤）
base_dates AS (
    SELECT 
        CAST(date_seq AS STRING) AS bizday,
        date_seq
    FROM (
        SELECT explode(sequence(
            TO_DATE(window_start), 
            TO_DATE(window_end), 
            INTERVAL 1 DAY
        )) AS date_seq
        FROM date_range
    ) 
    WHERE dayofweek(date_seq) = (SELECT weekday_num FROM date_range)
),
-- 过滤后的日期（用于统计量）
filtered_dates AS (
    SELECT 
        bizday,
        MIN(bizday) OVER () AS actual_start,
        MAX(bizday) OVER () AS actual_end
    FROM base_dates
),
-- 酒店*96小时
hotel_hour_combos AS (
    SELECT 
        h.hotelno,
        rh.remain_hour
    FROM (SELECT DISTINCT hotelno FROM price_marketprice_hotel WHERE observe_date = '${today_b_6}') h  -- 由于是T-6调度，所以today_b(7)为调度前一天（最新），这里选中的是前一天观察到的所有酒店
    CROSS JOIN (SELECT explode(sequence(0, 96)) AS remain_hour) rh
),
-- 统计量计算（过滤后de日期）
filled_marketprice AS (
    SELECT 
        hc.hotelno,
        fd.bizday,
        hc.remain_hour,
        LAST_VALUE(mp.marketprice_basic, TRUE) OVER (
            PARTITION BY hc.hotelno, fd.bizday 
            ORDER BY hc.remain_hour DESC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS marketprice_basic,
        CASE 
            WHEN fd.bizday = fd.actual_start THEN 'START'
            WHEN fd.bizday = fd.actual_end THEN 'END'
        END AS biz_tag
    FROM hotel_hour_combos hc
    CROSS JOIN filtered_dates fd
    LEFT JOIN price_marketprice_hotel mp 
        ON hc.hotelno = mp.hotelno 
        AND fd.bizday = mp.bizday 
        AND hc.remain_hour = mp.remain_hour
),
-- 序列计算（所有日期）
marketprice_seq AS (
select
hotelno,
remain_hour,
marketprice_basic_seq
FROM
    (SELECT 
        hc.hotelno,
        hc.remain_hour,
        bd.date_seq,
        CONCAT_WS(',', 
            COLLECT_LIST(COALESCE(CAST(mp.marketprice_basic AS STRING), 'null')) 
            OVER (PARTITION BY hc.hotelno, hc.remain_hour 
            ORDER BY bd.date_seq
            ROWS BETWEEN CURRENT ROW AND UNBOUNDED FOLLOWING)
        ) AS marketprice_basic_seq
    FROM hotel_hour_combos hc
    CROSS JOIN base_dates bd
    LEFT JOIN price_marketprice_hotel mp 
        ON hc.hotelno = mp.hotelno 
        AND bd.bizday = mp.bizday 
        AND hc.remain_hour = mp.remain_hour
    )
where date_seq = CAST(DATE_ADD('${today_b_0}', -28) AS STRING)
),
-- 统计量聚合
agg_stats AS (
    SELECT
        hotelno,
        remain_hour,
        AVG(marketprice_basic) AS marketprice_basic_avg,
        STDDEV(marketprice_basic) AS marketprice_basic_std,
        COUNT(DISTINCT bizday) AS cnt_biz
    FROM filled_marketprice
    GROUP BY 1,2
),
-- 差值计算
price_diff AS (
    SELECT
        s.hotelno,
        s.remain_hour,
        (e.marketprice_basic - s.marketprice_basic) AS marketprice_basic_diff
    FROM filled_marketprice s
    JOIN filled_marketprice e 
        ON s.hotelno = e.hotelno 
        AND s.remain_hour = e.remain_hour
        AND s.biz_tag = 'START'
        AND e.biz_tag = 'END'
)

,mp_fea_hotel as (
SELECT
    a.hotelno,
    a.remain_hour,
    s.marketprice_basic_seq,
    a.marketprice_basic_avg,
    a.marketprice_basic_std,
    d.marketprice_basic_diff,
    '${today_b_0}' AS bizday
FROM agg_stats a
LEFT JOIN price_diff d
    ON a.hotelno = d.hotelno AND a.remain_hour = d.remain_hour
LEFT JOIN marketprice_seq s
    ON a.hotelno = s.hotelno AND a.remain_hour = s.remain_hour
WHERE a.remain_hour BETWEEN 0 AND 96
  AND size(split(s.marketprice_basic_seq, ',')) = 4 -- seq还是要完整四天!
)

-- # 不同颗粒度聚合处理
-- # 竞争圈
-- 竞争圈 1（hotelno）对多（hotelno_jingdui）
,competc AS (
SELECT 
distinct
f.hotelno
,b.hotelno_jingdui
FROM mp_fea_hotel f
left join
    (select hotelno_origin,hotelno_jingdui
    from hz_dw_temp.ads_hotel_analysis_hotel_competcircle_incity_f -- 待确认表
    where isselected = 1) b
on f.hotelno = b.hotelno_origin
where hotelno_jingdui <> '' and hotelno_jingdui is not null
),
competc_mp_temp AS (
SELECT
jd.hotelno
,jd.hotelno_jingdui
,f.remain_hour
,f.marketprice_basic_avg
,f.marketprice_basic_std
,f.marketprice_basic_diff
from competc jd
left join mp_fea_hotel f
on jd.hotelno_jingdui = f.hotelno
)



,competc_mp as (
SELECT
hotelno
,remain_hour
,AVG(marketprice_basic_avg) as marketprice_basic_avg
,AVG(marketprice_basic_std) as marketprice_basic_std
,AVG(marketprice_basic_diff) as marketprice_basic_diff
from competc_mp_temp
group by 1,2
)


-- # 城市
-- # 后续用cityno关联

,mp_city AS (
select
f.hotelno
,f.remain_hour
,f.marketprice_basic_avg
,f.marketprice_basic_std
,f.marketprice_basic_diff
,i.cityno
from mp_fea_hotel f
left join (select * from hz_dw_dwd.dim_hb_com_hotel_df where
           pt=(select max(pt) from hz_dw_dwd.dim_hb_com_hotel_df where pt <= '${today_b_1}')) i
on f.hotelno = i.hotelno
where cityno <> '' and cityno is not null and cityno <> 'null'
)
,city_mp as (
select
cityno
,remain_hour
,AVG(marketprice_basic_avg) as marketprice_basic_avg
,AVG(marketprice_basic_std) as marketprice_basic_std
,AVG(marketprice_basic_diff) as marketprice_basic_diff
from mp_city
group by 1,2
)

-- # 大盘
,total_mp as (
select
remain_hour
,AVG(marketprice_basic_avg) as marketprice_basic_avg
,AVG(marketprice_basic_std) as marketprice_basic_std
,AVG(marketprice_basic_diff) as marketprice_basic_diff
from mp_fea_hotel
group by 1
)

,mp_join AS (
select distinct
h.hotelno
,h.remain_hour
,h.marketprice_basic_seq
,h.marketprice_basic_avg as marketprice_basic_avg_hotel
,h.marketprice_basic_std as marketprice_basic_std_hotel
,h.marketprice_basic_diff as marketprice_basic_diff_hotel
,cp.marketprice_basic_avg as marketprice_basic_avg_competc
,cp.marketprice_basic_std as marketprice_basic_std_competc
,cp.marketprice_basic_diff as marketprice_basic_diff_competc
,ct.marketprice_basic_avg as marketprice_basic_avg_city
,ct.marketprice_basic_std as marketprice_basic_std_city
,ct.marketprice_basic_diff as marketprice_basic_diff_city
,t.marketprice_basic_avg as marketprice_basic_avg_total
,t.marketprice_basic_std as marketprice_basic_std_total
,t.marketprice_basic_diff as marketprice_basic_diff_total
from mp_fea_hotel h
left join competc_mp cp
on h.hotelno  = cp.hotelno and h.remain_hour  = cp.remain_hour
left join (select * from hz_dw_dwd.dim_hb_com_hotel_df where
            pt=(select max(pt) from hz_dw_dwd.dim_hb_com_hotel_df where pt <= '${today_b_1}')) i
on h.hotelno = i.hotelno
left join city_mp ct
on i.cityno  = ct.cityno and h.remain_hour  = ct.remain_hour
left join total_mp t
on h.remain_hour  = t.remain_hour)


,mp_map_result as (
select

h.hotelno

,concat_ws(chr(29), collect_list( concat( cast(remain_hour as string),  ':'  ,  marketprice_basic_seq ) ) ) as marketprice_basic_map

,concat_ws(chr(29), collect_list( concat( cast(remain_hour as string),  ':'  ,  cast(round(marketprice_basic_avg_hotel,2) as  string) ) ) ) as marketprice_basic_avg_hotel_map
,concat_ws(chr(29), collect_list( concat( cast(remain_hour as string),  ':'  ,  cast(round(marketprice_basic_std_hotel,2) as  string) ) ) ) as marketprice_basic_std_hotel_map
,concat_ws(chr(29), collect_list( concat( cast(remain_hour as string),  ':'  ,  cast(round(marketprice_basic_diff_hotel,2) as  string) ) ) ) as marketprice_basic_diff_hotel_map

,concat_ws(chr(29), collect_list( concat( cast(remain_hour as string),  ':'  ,  cast(round(marketprice_basic_avg_competc,2) as  string) ) ) ) as marketprice_basic_avg_competc_map
,concat_ws(chr(29), collect_list( concat( cast(remain_hour as string),  ':'  ,  cast(round(marketprice_basic_std_competc,2) as  string) ) ) ) as marketprice_basic_std_competc_map
,concat_ws(chr(29), collect_list( concat( cast(remain_hour as string),  ':'  ,  cast(round(marketprice_basic_diff_competc,2) as  string) ) ) ) as marketprice_basic_diff_competc_map

,concat_ws(chr(29), collect_list( concat( cast(remain_hour as string),  ':'  ,  cast(round(marketprice_basic_avg_city,2) as  string) ) ) ) as marketprice_basic_avg_city_map
,concat_ws(chr(29), collect_list( concat( cast(remain_hour as string),  ':'  ,  cast(round(marketprice_basic_std_city,2) as  string) ) ) ) as marketprice_basic_std_city_map
,concat_ws(chr(29), collect_list( concat( cast(remain_hour as string),  ':'  ,  cast(round(marketprice_basic_diff_city,2) as  string) ) ) ) as marketprice_basic_diff_city_map

,concat_ws(chr(29), collect_list( concat( cast(remain_hour as string),  ':'  ,  cast(round(marketprice_basic_avg_total,2) as  string) ) ) ) as marketprice_basic_avg_total_map
,concat_ws(chr(29), collect_list( concat( cast(remain_hour as string),  ':'  ,  cast(round(marketprice_basic_std_total,2) as  string) ) ) ) as marketprice_basic_std_total_map
,concat_ws(chr(29), collect_list( concat( cast(remain_hour as string),  ':'  ,  cast(round(marketprice_basic_diff_total,2) as  string) ) ) ) as marketprice_basic_diff_total_map

,'${today_b_0}' as bizday
from mp_join h
group by 1
)


insert overwrite price_dayofweek_marketprice partition(bizday)
select * from mp_map_result;