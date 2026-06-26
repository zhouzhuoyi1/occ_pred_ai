--@exclude_input=algo_workspace.search_user_stats_info_d_v5
--@exclude_input=algo_workspace_stand.price_exposure_detail

--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2025-12-23 15:00:10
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


with base as (
    select
     a.hotelno
    ,a.user_id
    ,b.order_prob
    ,a.bizday
    ,a.logdate
    ,a.loghour
    from
    (
        select
         user_id
        ,hotelno
        ,bizday
        ,logdate
        ,loghour
        from algo_workspace_stand.price_exposure_detail
        where logdate='${pt_l1}'
    ) a
    left join
    (
        select user_id,order_prob_v2 as order_prob from algo_workspace.search_user_stats_info_d_v5
        where pt=(select max(pt) from algo_workspace.search_user_stats_info_d_v5 where pt <= '${pt_l2}' and  pt >= '${pt_l8}')
        and  order_prob_v2>=0
    ) b 
    on a.user_id=b.user_id
),
-- 第一步：计算每个分组内的总 user_id 出现次数 和 不重复的 user_id 数量
group_summary AS (
    SELECT
        bizday,
        logdate,
        loghour,
        hotelno,
        COUNT(user_id) AS exposure_cnt,                     -- 允许重复的 user_id 总数
        COUNT(DISTINCT user_id) AS exposure_cnt_dist          -- 不重复的 user_id 数量
    FROM base
    GROUP BY bizday, logdate, loghour, hotelno
),
-- 第二步：对每个分组内的 user_id 去重，并保留 order_prob
distinct_users AS (
    SELECT
        bizday,
        logdate,
        loghour,
        hotelno,
        user_id,
        order_prob
    FROM (
        SELECT
            *,
            ROW_NUMBER() OVER (PARTITION BY bizday, logdate, loghour, hotelno, user_id, loghour order by order_prob) AS rn
        FROM base
    ) t
    WHERE rn = 1  -- 每个 bizday, logdate, loghour, hotelno, user_id 只保留一行
),
-- 第三步：对去重后的 user_id 计算 order_prob 的 SUM 和 AVG
distinct_user_agg AS (
    SELECT
        bizday,
        logdate,
        loghour,
        hotelno,
        count(1) as exposure_cnt_dist_2,
        SUM(order_prob) AS user_order_prob_sum,        -- 不重复 user_id 的 order_prob 总和
        AVG(order_prob) AS user_order_prob_avg         -- 不重复 user_id 的 order_prob 平均值
    FROM distinct_users
    GROUP BY bizday, logdate, loghour, hotelno
)
-- 第四步：将两部分结果合并
,exposure_stat as (
SELECT
    gs.hotelno,
    gs.exposure_cnt,
    gs.exposure_cnt_dist,
--     dua.exposure_cnt_dist_2,
    dua.user_order_prob_sum,
    dua.user_order_prob_avg,
    gs.bizday,
    gs.logdate,
    gs.loghour
FROM group_summary gs
JOIN distinct_user_agg dua
    ON gs.bizday = dua.bizday
   AND gs.logdate = dua.logdate
   AND gs.loghour = dua.loghour
   AND gs.hotelno = dua.hotelno
)


insert overwrite table dws_traf_pricing_htl_exp_stat_1h_d partition(pt)
select

 hotelno AS  hotel_id
,exposure_cnt AS  exp_pv_1h_htl
,exposure_cnt_dist AS  exp_uv_1h_htl
,user_order_prob_sum AS  exp_uv_ord_prob_1h_htl_sum
-- ,user_order_prob_avg AS
,bizday AS  bizday
,loghour AS hr
,logdate AS pt

FROM exposure_stat;




