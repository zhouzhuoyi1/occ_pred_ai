--MaxCompute SQL
--********************************************************************--
--author: 陈毅鸿-算法工程
--create time: 2026-05-28 16:24:02
--********************************************************************--
SET odps.sql.allow.cartesian = true;

-- 不需要日期计算，直接使用参数指定的时间段
-- 当前时间段：${startdate} 到 ${enddate}  
-- 对比时间段：${startdate2} 到 ${enddate2}

WITH hotel_filter AS (
    SELECT DISTINCT a.hotelno, 
           CASE 
             WHEN a.regionareaname = '上海大区浦东省区' THEN '浦东省区'
             ELSE '其他区域'
           END AS regionareaname
    FROM hz_dw_dwd.dim_hb_com_hotel_df a
    INNER JOIN hz_dw_dwd.dim_hb_mkt_rms_ai_pricing_whitelist_df b
      ON a.hotelno = b.hotel_id
      AND b.dt BETWEEN 
        CASE 
          WHEN '${startdate}' < '${startdate2}' THEN '${startdate}'
          ELSE '${startdate2}'
        END AND 
        CASE 
          WHEN '${enddate}' > '${enddate2}' THEN '${enddate}'
          ELSE '${enddate2}'
        END
    WHERE a.cityareaname = '上海大区'
      AND a.hotelstate = '运营期（营业中）'
      AND a.pt = '2026-05-27'
)



,human_v3 AS (
    SELECT a.hotel_id AS hotelno
         , a.bizday
         , hf.regionareaname
         , 'current' AS time_period
         , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd') AS gap
         , COUNT(*) AS cnt
    FROM hz_dw_dwd.dwd__rms_admin_r_rms_authdb_approve_apply_detail_di a
    JOIN hz_dw_dwd.dwd__rms_admin_r_rms_authdb_approve_apply_info_di b 
      ON a.approve_id = b.approve_id
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.createym >= '${createym}'
      AND b.createym >= '${createym}'
      AND a.new_price > a.old_price
      -- AND a.bizday BETWEEN '${startdate}' AND '${enddate}'
      AND ((a.bizday BETWEEN '2026-06-11' AND '2026-06-14') or (a.bizday BETWEEN '2026-06-19' AND '2026-06-21'))
      AND b.state = 2
      AND SUBSTR(CAST(a.update_time AS STRING), 1, 10) >= '2026-05-09'
      AND DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd') BETWEEN 0 AND 2
    GROUP BY a.hotel_id, a.bizday, hf.regionareaname
           , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd')
    
    UNION ALL
    
    -- 对比时间段数据
    SELECT a.hotel_id AS hotelno
         , a.bizday
         , hf.regionareaname
         , 'compare' AS time_period
         , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd') AS gap
         , COUNT(*) AS cnt
    FROM hz_dw_dwd.dwd__rms_admin_r_rms_authdb_approve_apply_detail_di a
    JOIN hz_dw_dwd.dwd__rms_admin_r_rms_authdb_approve_apply_info_di b 
      ON a.approve_id = b.approve_id
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.createym >= '${createym}'
      AND b.createym >= '${createym}'
      AND a.new_price > a.old_price
      -- AND a.bizday BETWEEN '${startdate2}' AND '${enddate2}'
      AND ((a.bizday BETWEEN '2026-05-28' AND '2026-05-31') or (a.bizday BETWEEN '2026-06-05' AND '2026-06-07'))
      AND b.state = 2
      AND SUBSTR(CAST(a.update_time AS STRING), 1, 10) >= '2026-05-09'
      AND DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd') BETWEEN 0 AND 2
    GROUP BY a.hotel_id, a.bizday, hf.regionareaname
           , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd')
)



,ai_v3 AS (
    SELECT hotel_id AS hotelno
         , bizday
         , hf.regionareaname
         , 'current' AS time_period
         , DATEDIFF(CAST(bizday AS DATE), CAST(SUBSTR(CAST(auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd') AS gap
         , COUNT(*) AS cnt
         , avg(rise_price_time_occ) as rise_price_time_occ
    FROM hz_dw_ads.ads_hb_smart_pricing_hotel_income_statistics_1d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE 
    ((a.bizday BETWEEN '2026-06-11' AND '2026-06-14') or (a.bizday BETWEEN '2026-06-19' AND '2026-06-21'))
    -- a.bizday BETWEEN '${startdate}' AND '${enddate}'
        and a.dt BETWEEN '${startdate}' AND '${enddate}' 
      AND SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) >= '2026-05-09'
      AND DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd') BETWEEN 0 AND 2
    GROUP BY a.hotel_id, a.bizday, hf.regionareaname
           , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd')
    
    UNION ALL
    
    -- 对比时间段数据
    SELECT hotel_id AS hotelno
         , bizday
         , hf.regionareaname
         , 'compare' AS time_period
         , DATEDIFF(CAST(bizday AS DATE), CAST(SUBSTR(CAST(auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd') AS gap
         , COUNT(*) AS cnt
         , avg(rise_price_time_occ) as rise_price_time_occ
    FROM hz_dw_ads.ads_hb_smart_pricing_hotel_income_statistics_1d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE
    ((a.bizday BETWEEN '2026-05-28' AND '2026-05-31') or (a.bizday BETWEEN '2026-06-05' AND '2026-06-07'))
    --  a.bizday BETWEEN '${startdate2}' AND '${enddate2}'
        and a.dt BETWEEN '${startdate2}' AND '${enddate2}' 
      AND SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) >= '2026-05-09'
      AND DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd') BETWEEN 0 AND 2
    GROUP BY a.hotel_id, a.bizday, hf.regionareaname
           , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd')
),


pricelog AS (
    SELECT hotelno, bizday, gap, cnt, 1 AS rise_price_time_occ, 'human' AS flag, regionareaname, time_period FROM human_v3
    UNION ALL
    SELECT hotelno, bizday, gap, cnt, rise_price_time_occ, 'ai' AS flag, regionareaname, time_period FROM ai_v3
),

realotb AS (
    SELECT a.hotel_id as hotelno, a.bizday, a.occ_cur_htl as otb, hf.regionareaname, 'current' AS time_period
    FROM algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE
    ((a.bizday BETWEEN '2026-06-11' AND '2026-06-14') or (a.bizday BETWEEN '2026-06-19' AND '2026-06-21'))
    --  a.bizday BETWEEN '${startdate}' AND '${enddate}'
      AND a.remain_hr = 0
      and a.pt BETWEEN '${startdate}' AND '${enddate}'
    
    UNION ALL
    
    -- 对比时间段数据
    SELECT a.hotel_id as hotelno, a.bizday, a.occ_cur_htl as otb, hf.regionareaname, 'compare' AS time_period
    FROM algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE 
    -- a.bizday BETWEEN '${startdate2}' AND '${enddate2}'
    ((a.bizday BETWEEN '2026-05-28' AND '2026-05-31') or (a.bizday BETWEEN '2026-06-05' AND '2026-06-07'))
      AND a.remain_hr = 0
      and a.pt BETWEEN '${startdate2}' AND '${enddate2}'
),

yeshengocc AS (
    SELECT a.bizday, a.hotel_id as hotelno, a.overnight_room_night_1d * 1.00 / a.room_cnt_1d AS occ, hf.regionareaname, 'current' AS time_period
    FROM hz_dw_dws.dws_hb_trd_hotel_sale_1d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE
    ((a.bizday BETWEEN '2026-06-11' AND '2026-06-14') or (a.bizday BETWEEN '2026-06-19' AND '2026-06-21'))
    --  a.bizday BETWEEN '${startdate}' AND '${enddate}'
        and a.pt >= '${createym}'
    
    UNION ALL
    
    -- 对比时间段数据
    SELECT a.bizday, a.hotel_id as hotelno, a.overnight_room_night_1d * 1.00 / a.room_cnt_1d AS occ, hf.regionareaname, 'compare' AS time_period
    FROM hz_dw_dws.dws_hb_trd_hotel_sale_1d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE
    ((a.bizday BETWEEN '2026-05-28' AND '2026-05-31') or (a.bizday BETWEEN '2026-06-05' AND '2026-06-07')) 
    -- a.bizday BETWEEN '${startdate2}' AND '${enddate2}'
        and a.pt >= '${createym}'
),

-- 只 JOIN 一次：pricelog + realotb + yeshengocc
finally AS (
    SELECT 
    a.hotelno
    , a.bizday
    , a.gap
    , a.rise_price_time_occ
    , a.cnt
    , a.flag
    , a.regionareaname
    , a.time_period
    , b.otb
    , c.occ 
    FROM pricelog a
    LEFT JOIN realotb b ON a.hotelno = b.hotelno AND a.bizday = b.bizday AND a.regionareaname = b.regionareaname AND a.time_period = b.time_period
    LEFT JOIN yeshengocc c ON a.hotelno = c.hotelno AND a.bizday = c.bizday AND a.regionareaname = c.regionareaname AND a.time_period = c.time_period
),

all_hotels AS (
    SELECT c.hotelno, c.bizday AS bizday, b.otb, c.occ, c.regionareaname, c.time_period
    FROM yeshengocc c
    LEFT JOIN realotb b ON c.hotelno = b.hotelno AND c.bizday = b.bizday AND c.regionareaname = b.regionareaname AND c.time_period = b.time_period
),

should_raise_total AS (
    SELECT regionareaname, time_period, COUNT(*) AS total 
    FROM all_hotels 
    WHERE otb >= 0.95 OR occ >= 0.95
    GROUP BY regionareaname, time_period
)

-- 统计1: 准确率（按 regionareaname + time_period + flag + gap，考虑次数）
SELECT 'precision' AS metric, regionareaname, time_period, flag, gap,
       SUM(cnt) AS total_raise_cnt,
       SUM(CASE WHEN (otb >= 0.95 OR occ >= 0.95) THEN cnt ELSE 0 END) AS hit_cnt,
       ROUND(SUM(CASE WHEN (otb >= 0.95 OR occ >= 0.95) THEN cnt ELSE 0 END) * 100.0 / SUM(cnt), 2) AS pct,
       AVG(rise_price_time_occ) AS rise_price_time_occ
FROM finally
GROUP BY regionareaname, time_period, flag, gap



UNION ALL

-- 统计2: 总酒店*天数（按 regionareaname + time_period）
SELECT '总酒店*天数' AS metric,
       regionareaname,
       time_period,
       CAST(NULL AS STRING) AS flag,
       CAST(NULL AS BIGINT) AS gap,
       COUNT(*) AS total_raise_cnt,
       SUM(CASE WHEN (otb >= 0.95 OR occ >= 0.95) THEN 1 ELSE 0 END) AS hit_cnt,
       ROUND(SUM(CASE WHEN (otb >= 0.95 OR occ >= 0.95) THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS pct,
       1 AS rise_price_time_occ
FROM all_hotels
GROUP BY regionareaname, time_period

UNION ALL

-- 统计3: 召回率（按 regionareaname + time_period + flag + gap，不考虑次数）
SELECT CONCAT(flag, '_recall') AS metric,
       a.regionareaname,
       a.time_period,
       CAST(NULL AS STRING) AS flag,
       b.gap,
       st.total AS total_raise_cnt,
       SUM(CASE WHEN (a.otb >= 0.95 OR a.occ >= 0.95) THEN 1 ELSE 0 END) AS hit_cnt,
       ROUND(SUM(CASE WHEN (a.otb >= 0.95 OR a.occ >= 0.95) THEN 1 ELSE 0 END) * 100.0 / st.total, 2) AS pct,
       1 AS rise_price_time_occ
FROM all_hotels a
INNER JOIN (
    SELECT hotelno, bizday, gap, 'human' AS flag, regionareaname, time_period FROM human_v3
    UNION ALL
    SELECT hotelno, bizday, gap, 'ai' AS flag, regionareaname, time_period FROM ai_v3
) b ON a.hotelno = b.hotelno AND a.bizday = b.bizday AND a.regionareaname = b.regionareaname AND a.time_period = b.time_period
INNER JOIN should_raise_total st ON a.regionareaname = st.regionareaname AND a.time_period = st.time_period
GROUP BY a.regionareaname, a.time_period, b.flag, b.gap, st.total
;







