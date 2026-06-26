--MaxCompute SQL
--********************************************************************--
--实验对比报告：新实验 vs 老实验效果对比
--author: 智能助手
--create time: 2026-06-18
--description: 对比2026-06-11~2026-06-17期间新实验与老实验相对于基准期(2026-06-04~2026-06-10)的表现差异
--参数配置：
--  新实验期(新实验生效): 2026-06-11 ~ 2026-06-17
--  基准期(新实验生效前): 2026-06-04 ~ 2026-06-10
--  对比期(老实验同期): 2026-06-11 ~ 2026-06-17
--  对比基准(老实验基准): 2026-06-04 ~ 2026-06-10
--********************************************************************--

SET odps.sql.allow.cartesian = true;

-- 酒店筛选CTE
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
          WHEN '2026-06-11' < '2026-06-04' THEN '2026-06-11'
          ELSE '2026-06-04'
        END AND 
        CASE 
          WHEN '2026-06-17' > '2026-06-10' THEN '2026-06-17'
          ELSE '2026-06-10'
        END
    WHERE a.cityareaname = '上海大区'
      AND a.hotelstate = '运营期（营业中）'
      AND a.pt = '2026-05-27'
),

-- 新实验期数据
human_new_curr AS (
    SELECT a.hotel_id AS hotelno
         , a.bizday
         , hf.regionareaname
         , 'new_current' AS time_period
         , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd') AS gap
         , COUNT(*) AS cnt
    FROM hz_dw_dwd.dwd__rms_admin_r_rms_authdb_approve_apply_detail_di a
    JOIN hz_dw_dwd.dwd__rms_admin_r_rms_authdb_approve_apply_info_di b 
      ON a.approve_id = b.approve_id
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.createym >= '2026-06'
      AND b.createym >= '2026-06'
      AND a.new_price > a.old_price
      AND a.bizday BETWEEN '2026-06-11' AND '2026-06-17'
      AND b.state = 2
      AND SUBSTR(CAST(a.update_time AS STRING), 1, 10) >= '2026-05-09'
      AND DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd') BETWEEN 0 AND 2
    GROUP BY a.hotel_id, a.bizday, hf.regionareaname
           , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd')
),

-- 新实验基准期数据
human_new_base AS (
    SELECT a.hotel_id AS hotelno
         , a.bizday
         , hf.regionareaname
         , 'new_base' AS time_period
         , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd') AS gap
         , COUNT(*) AS cnt
    FROM hz_dw_dwd.dwd__rms_admin_r_rms_authdb_approve_apply_detail_di a
    JOIN hz_dw_dwd.dwd__rms_admin_r_rms_authdb_approve_apply_info_di b 
      ON a.approve_id = b.approve_id
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.createym >= '2026-06'
      AND b.createym >= '2026-06'
      AND a.new_price > a.old_price
      AND a.bizday BETWEEN '2026-06-04' AND '2026-06-10'
      AND b.state = 2
      AND SUBSTR(CAST(a.update_time AS STRING), 1, 10) >= '2026-05-09'
      AND DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd') BETWEEN 0 AND 2
    GROUP BY a.hotel_id, a.bizday, hf.regionareaname
           , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd')
),

-- 老实验同期数据
human_old_curr AS (
    SELECT a.hotel_id AS hotelno
         , a.bizday
         , hf.regionareaname
         , 'old_current' AS time_period
         , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd') AS gap
         , COUNT(*) AS cnt
    FROM hz_dw_dwd.dwd__rms_admin_r_rms_authdb_approve_apply_detail_di a
    JOIN hz_dw_dwd.dwd__rms_admin_r_rms_authdb_approve_apply_info_di b 
      ON a.approve_id = b.approve_id
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.createym >= '2026-06'
      AND b.createym >= '2026-06'
      AND a.new_price > a.old_price
      AND a.bizday BETWEEN '2026-06-11' AND '2026-06-17'
      AND b.state = 2
      AND SUBSTR(CAST(a.update_time AS STRING), 1, 10) >= '2026-05-09'
      AND DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd') BETWEEN 0 AND 2
    GROUP BY a.hotel_id, a.bizday, hf.regionareaname
           , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd')
),

-- 老实验基准期数据
human_old_base AS (
    SELECT a.hotel_id AS hotelno
         , a.bizday
         , hf.regionareaname
         , 'old_base' AS time_period
         , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd') AS gap
         , COUNT(*) AS cnt
    FROM hz_dw_dwd.dwd__rms_admin_r_rms_authdb_approve_apply_detail_di a
    JOIN hz_dw_dwd.dwd__rms_admin_r_rms_authdb_approve_apply_info_di b 
      ON a.approve_id = b.approve_id
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.createym >= '2026-06'
      AND b.createym >= '2026-06'
      AND a.new_price > a.old_price
      AND a.bizday BETWEEN '2026-06-04' AND '2026-06-10'
      AND b.state = 2
      AND SUBSTR(CAST(a.update_time AS STRING), 1, 10) >= '2026-05-09'
      AND DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd') BETWEEN 0 AND 2
    GROUP BY a.hotel_id, a.bizday, hf.regionareaname
           , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd')
),

-- 新实验AI数据
ai_new_curr AS (
    SELECT hotel_id AS hotelno
         , bizday
         , hf.regionareaname
         , 'new_current' AS time_period
         , DATEDIFF(CAST(bizday AS DATE), CAST(SUBSTR(CAST(auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd') AS gap
         , COUNT(*) AS cnt
         , avg(rise_price_time_occ) as rise_price_time_occ
    FROM hz_dw_ads.ads_hb_smart_pricing_hotel_income_statistics_1d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-11' AND '2026-06-17'
        and a.dt BETWEEN '2026-06-11' AND '2026-06-17' 
      AND SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) >= '2026-05-09'
      AND DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd') BETWEEN 0 AND 2
    GROUP BY a.hotel_id, a.bizday, hf.regionareaname
           , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd')
),

ai_new_base AS (
    SELECT hotel_id AS hotelno
         , bizday
         , hf.regionareaname
         , 'new_base' AS time_period
         , DATEDIFF(CAST(bizday AS DATE), CAST(SUBSTR(CAST(auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd') AS gap
         , COUNT(*) AS cnt
         , avg(rise_price_time_occ) as rise_price_time_occ
    FROM hz_dw_ads.ads_hb_smart_pricing_hotel_income_statistics_1d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-04' AND '2026-06-10'
        and a.dt BETWEEN '2026-06-04' AND '2026-06-10' 
      AND SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) >= '2026-05-09'
      AND DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd') BETWEEN 0 AND 2
    GROUP BY a.hotel_id, a.bizday, hf.regionareaname
           , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd')
),

-- 老实验AI数据
ai_old_curr AS (
    SELECT hotel_id AS hotelno
         , bizday
         , hf.regionareaname
         , 'old_current' AS time_period
         , DATEDIFF(CAST(bizday AS DATE), CAST(SUBSTR(CAST(auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd') AS gap
         , COUNT(*) AS cnt
         , avg(rise_price_time_occ) as rise_price_time_occ
    FROM hz_dw_ads.ads_hb_smart_pricing_hotel_income_statistics_1d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-11' AND '2026-06-17'
        and a.dt BETWEEN '2026-06-11' AND '2026-06-17' 
      AND SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) >= '2026-05-09'
      AND DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd') BETWEEN 0 AND 2
    GROUP BY a.hotel_id, a.bizday, hf.regionareaname
           , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd')
),

ai_old_base AS (
    SELECT hotel_id AS hotelno
         , bizday
         , hf.regionareaname
         , 'old_base' AS time_period
         , DATEDIFF(CAST(bizday AS DATE), CAST(SUBSTR(CAST(auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd') AS gap
         , COUNT(*) AS cnt
         , avg(rise_price_time_occ) as rise_price_time_occ
    FROM hz_dw_ads.ads_hb_smart_pricing_hotel_income_statistics_1d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-04' AND '2026-06-10'
        and a.dt BETWEEN '2026-06-04' AND '2026-06-10' 
      AND SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) >= '2026-05-09'
      AND DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd') BETWEEN 0 AND 2
    GROUP BY a.hotel_id, a.bizday, hf.regionareaname
           , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd')
),

-- 合并human和AI数据
pricelog_new_curr AS (
    SELECT hotelno, bizday, gap, cnt, 1 AS rise_price_time_occ, 'human' AS flag, regionareaname, time_period FROM human_new_curr
    UNION ALL
    SELECT hotelno, bizday, gap, cnt, rise_price_time_occ, 'ai' AS flag, regionareaname, time_period FROM ai_new_curr
),

pricelog_new_base AS (
    SELECT hotelno, bizday, gap, cnt, 1 AS rise_price_time_occ, 'human' AS flag, regionareaname, time_period FROM human_new_base
    UNION ALL
    SELECT hotelno, bizday, gap, cnt, rise_price_time_occ, 'ai' AS flag, regionareaname, time_period FROM ai_new_base
),

pricelog_old_curr AS (
    SELECT hotelno, bizday, gap, cnt, 1 AS rise_price_time_occ, 'human' AS flag, regionareaname, time_period FROM human_old_curr
    UNION ALL
    SELECT hotelno, bizday, gap, cnt, rise_price_time_occ, 'ai' AS flag, regionareaname, time_period FROM ai_old_curr
),

pricelog_old_base AS (
    SELECT hotelno, bizday, gap, cnt, 1 AS rise_price_time_occ, 'human' AS flag, regionareaname, time_period FROM human_old_base
    UNION ALL
    SELECT hotelno, bizday, gap, cnt, rise_price_time_occ, 'ai' AS flag, regionareaname, time_period FROM ai_old_base
),

-- OTB数据
realotb_new_curr AS (
    SELECT a.hotel_id as hotelno, a.bizday, a.occ_cur_htl as otb, hf.regionareaname, 'new_current' AS time_period
    FROM algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-11' AND '2026-06-17'
      AND a.remain_hr = 0
      and a.pt BETWEEN '2026-06-11' AND '2026-06-17'
),

realotb_new_base AS (
    SELECT a.hotel_id as hotelno, a.bizday, a.occ_cur_htl as otb, hf.regionareaname, 'new_base' AS time_period
    FROM algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-04' AND '2026-06-10'
      AND a.remain_hr = 0
      and a.pt BETWEEN '2026-06-04' AND '2026-06-10'
),

realotb_old_curr AS (
    SELECT a.hotel_id as hotelno, a.bizday, a.occ_cur_htl as otb, hf.regionareaname, 'old_current' AS time_period
    FROM algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-11' AND '2026-06-17'
      AND a.remain_hr = 0
      and a.pt BETWEEN '2026-06-11' AND '2026-06-17'
),

realotb_old_base AS (
    SELECT a.hotel_id as hotelno, a.bizday, a.occ_cur_htl as otb, hf.regionareaname, 'old_base' AS time_period
    FROM algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-04' AND '2026-06-10'
      AND a.remain_hr = 0
      and a.pt BETWEEN '2026-06-04' AND '2026-06-10'
),

-- 实际入住率数据
yeshengocc_new_curr AS (
    SELECT a.bizday, a.hotel_id as hotelno, a.overnight_room_night_1d * 1.00 / a.room_cnt_1d AS occ, hf.regionareaname, 'new_current' AS time_period
    FROM hz_dw_dws.dws_hb_trd_hotel_sale_1d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-11' AND '2026-06-17'
        and a.pt >= '2026-06'
),

yeshengocc_new_base AS (
    SELECT a.bizday, a.hotel_id as hotelno, a.overnight_room_night_1d * 1.00 / a.room_cnt_1d AS occ, hf.regionareaname, 'new_base' AS time_period
    FROM hz_dw_dws.dws_hb_trd_hotel_sale_1d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-04' AND '2026-06-10'
        and a.pt >= '2026-06'
),

yeshengocc_old_curr AS (
    SELECT a.bizday, a.hotel_id as hotelno, a.overnight_room_night_1d * 1.00 / a.room_cnt_1d AS occ, hf.regionareaname, 'old_current' AS time_period
    FROM hz_dw_dws.dws_hb_trd_hotel_sale_1d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-11' AND '2026-06-17'
        and a.pt >= '2026-06'
),

yeshengocc_old_base AS (
    SELECT a.bizday, a.hotel_id as hotelno, a.overnight_room_night_1d * 1.00 / a.room_cnt_1d AS occ, hf.regionareaname, 'old_base' AS time_period
    FROM hz_dw_dws.dws_hb_trd_hotel_sale_1d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-04' AND '2026-06-10'
        and a.pt >= '2026-06'
),

-- 合并pricelog、realotb、yeshengocc
finally_new_curr AS (
    SELECT 
    a.hotelno, a.bizday, a.gap, a.rise_price_time_occ, a.cnt, a.flag, a.regionareaname, a.time_period, b.otb, c.occ 
    FROM pricelog_new_curr a
    LEFT JOIN realotb_new_curr b ON a.hotelno = b.hotelno AND a.bizday = b.bizday AND a.regionareaname = b.regionareaname AND a.time_period = b.time_period
    LEFT JOIN yeshengocc_new_curr c ON a.hotelno = c.hotelno AND a.bizday = c.bizday AND a.regionareaname = c.regionareaname AND a.time_period = c.time_period
),

finally_new_base AS (
    SELECT 
    a.hotelno, a.bizday, a.gap, a.rise_price_time_occ, a.cnt, a.flag, a.regionareaname, a.time_period, b.otb, c.occ 
    FROM pricelog_new_base a
    LEFT JOIN realotb_new_base b ON a.hotelno = b.hotelno AND a.bizday = b.bizday AND a.regionareaname = b.regionareaname AND a.time_period = b.time_period
    LEFT JOIN yeshengocc_new_base c ON a.hotelno = c.hotelno AND a.bizday = c.bizday AND a.regionareaname = c.regionareaname AND a.time_period = c.time_period
),

finally_old_curr AS (
    SELECT 
    a.hotelno, a.bizday, a.gap, a.rise_price_time_occ, a.cnt, a.flag, a.regionareaname, a.time_period, b.otb, c.occ 
    FROM pricelog_old_curr a
    LEFT JOIN realotb_old_curr b ON a.hotelno = b.hotelno AND a.bizday = b.bizday AND a.regionareaname = b.regionareaname AND a.time_period = b.time_period
    LEFT JOIN yeshengocc_old_curr c ON a.hotelno = c.hotelno AND a.bizday = c.bizday AND a.regionareaname = c.regionareaname AND a.time_period = c.time_period
),

finally_old_base AS (
    SELECT 
    a.hotelno, a.bizday, a.gap, a.rise_price_time_occ, a.cnt, a.flag, a.regionareaname, a.time_period, b.otb, c.occ 
    FROM pricelog_old_base a
    LEFT JOIN realotb_old_base b ON a.hotelno = b.hotelno AND a.bizday = b.bizday AND a.regionareaname = b.regionareaname AND a.time_period = b.time_period
    LEFT JOIN yeshengocc_old_base c ON a.hotelno = c.hotelno AND a.bizday = c.bizday AND a.regionareaname = c.regionareaname AND a.time_period = c.time_period
),

-- 计算precision和recall
precision_recall AS (
    SELECT 
        regionareaname, time_period, flag, gap,
        SUM(cnt) AS total_raise_cnt,
        SUM(CASE WHEN (otb >= 0.95 OR occ >= 0.95) THEN cnt ELSE 0 END) AS hit_cnt,
        ROUND(SUM(CASE WHEN (otb >= 0.95 OR occ >= 0.95) THEN cnt ELSE 0 END) * 100.0 / SUM(cnt), 2) AS precision
    FROM (
        SELECT * FROM finally_new_curr
        UNION ALL
        SELECT * FROM finally_new_base
        UNION ALL
        SELECT * FROM finally_old_curr
        UNION ALL
        SELECT * FROM finally_old_base
    ) combined
    GROUP BY regionareaname, time_period, flag, gap
),

all_hotels AS (
    SELECT c.hotelno, c.bizday AS bizday, b.otb, c.occ, c.regionareaname, c.time_period
    FROM (
        SELECT hotelno, bizday, occ, regionareaname, time_period FROM yeshengocc_new_curr
        UNION ALL
        SELECT hotelno, bizday, occ, regionareaname, time_period FROM yeshengocc_new_base
        UNION ALL
        SELECT hotelno, bizday, occ, regionareaname, time_period FROM yeshengocc_old_curr
        UNION ALL
        SELECT hotelno, bizday, occ, regionareaname, time_period FROM yeshengocc_old_base
    ) c
    LEFT JOIN (
        SELECT hotelno, bizday, otb, regionareaname, time_period FROM realotb_new_curr
        UNION ALL
        SELECT hotelno, bizday, otb, regionareaname, time_period FROM realotb_new_base
        UNION ALL
        SELECT hotelno, bizday, otb, regionareaname, time_period FROM realotb_old_curr
        UNION ALL
        SELECT hotelno, bizday, otb, regionareaname, time_period FROM realotb_old_base
    ) b ON c.hotelno = b.hotelno AND c.bizday = b.bizday AND c.regionareaname = b.regionareaname AND c.time_period = b.time_period
),

should_raise_total AS (
    SELECT regionareaname, time_period, COUNT(*) AS total 
    FROM all_hotels 
    WHERE otb >= 0.95 OR occ >= 0.95
    GROUP BY regionareaname, time_period
),

recall AS (
    SELECT
        CONCAT(a.flag, '_', a.time_period) AS metric_key,
        a.regionareaname,
        a.time_period,
        a.flag,
        b.gap,
        st.total AS should_raise_total,
        SUM(CASE WHEN (a.otb >= 0.95 OR a.occ >= 0.95) THEN 1 ELSE 0 END) AS actual_hit_cnt,
        ROUND(SUM(CASE WHEN (a.otb >= 0.95 OR a.occ >= 0.95) THEN 1 ELSE 0 END) * 100.0 / st.total, 2) AS recall
    FROM all_hotels a
    INNER JOIN (
        SELECT hotelno, bizday, gap, flag, regionareaname, time_period FROM human_new_curr
        UNION ALL
        SELECT hotelno, bizday, gap, 'ai' AS flag, regionareaname, time_period FROM ai_new_curr
        UNION ALL
        SELECT hotelno, bizday, gap, flag, regionareaname, time_period FROM human_old_curr
        UNION ALL
        SELECT hotelno, bizday, gap, 'ai' AS flag, regionareaname, time_period FROM ai_old_curr
    ) b ON a.hotelno = b.hotelno AND a.bizday = b.bizday AND a.regionareaname = b.regionareaname AND a.time_period = b.time_period
    INNER JOIN should_raise_total st ON a.regionareaname = st.regionareaname AND a.time_period = st.time_period
    GROUP BY a.regionareaname, a.time_period, a.flag, b.gap, st.total
),

-- 环比差比计算
precision_comparison AS (
    SELECT
        a.regionareaname,
        a.flag,
        a.gap,
        a.precision AS new_exp_precision,
        b.precision AS new_base_precision,
        c.precision AS old_exp_precision,
        d.precision AS old_base_precision,
        ROUND((a.precision - b.precision) * 100.0 / NULLIF(b.precision, 0), 2) AS new_exp_mom_change,
        ROUND((c.precision - d.precision) * 100.0 / NULLIF(d.precision, 0), 2) AS old_exp_mom_change,
        ROUND(((a.precision - b.precision) - (c.precision - d.precision)) * 100.0 / NULLIF(b.precision, 0), 2) AS diff_of_mom_change
    FROM precision_recall a
    LEFT JOIN precision_recall b ON a.regionareaname = b.regionareaname AND a.flag = b.flag AND a.gap = b.gap AND b.time_period = 'new_base'
    LEFT JOIN precision_recall c ON a.regionareaname = c.regionareaname AND a.flag = c.flag AND a.gap = c.gap AND c.time_period = 'old_current'
    LEFT JOIN precision_recall d ON a.regionareaname = d.regionareaname AND a.flag = d.flag AND a.gap = d.gap AND d.time_period = 'old_base'
    WHERE a.time_period = 'new_current'
),

recall_comparison AS (
    SELECT
        a.regionareaname,
        a.flag,
        a.gap,
        a.recall AS new_exp_recall,
        b.recall AS new_base_recall,
        c.recall AS old_exp_recall,
        d.recall AS old_base_recall,
        ROUND((a.recall - b.recall) * 100.0 / NULLIF(b.recall, 0), 2) AS new_exp_mom_change,
        ROUND((c.recall - d.recall) * 100.0 / NULLIF(d.recall, 0), 2) AS old_exp_mom_change,
        ROUND(((a.recall - b.recall) - (c.recall - d.recall)) * 100.0 / NULLIF(b.recall, 0), 2) AS diff_of_mom_change
    FROM recall a
    LEFT JOIN recall b ON a.regionareaname = b.regionareaname AND a.flag = b.flag AND a.gap = b.gap AND b.time_period = 'new_base'
    LEFT JOIN recall c ON a.regionareaname = c.regionareaname AND a.flag = c.flag AND a.gap = c.gap AND c.time_period = 'old_current'
    LEFT JOIN recall d ON a.regionareaname = d.regionareaname AND a.flag = d.flag AND a.gap = d.gap AND d.time_period = 'old_base'
    WHERE a.time_period = 'new_current'
)

-- 最终实验对比报告
SELECT 
    'Precision对比' AS metric_type,
    regionareaname,
    flag,
    gap,
    new_exp_precision,
    new_base_precision,
    new_exp_mom_change AS new_exp_mom_change_pct,
    old_exp_precision,
    old_base_precision,
    old_exp_mom_change AS old_exp_mom_change_pct,
    diff_of_mom_change AS diff_of_mom_change_pct,
    CASE 
        WHEN diff_of_mom_change > 0 THEN '✓提升'
        WHEN diff_of_mom_change < 0 THEN '✗下降'
        ELSE '持平'
    END AS effect_result
FROM precision_comparison
WHERE gap IN (1, 2)

UNION ALL

SELECT 
    'Recall对比' AS metric_type,
    regionareaname,
    flag,
    gap,
    new_exp_recall AS new_exp_precision,
    new_base_recall AS new_base_precision,
    new_exp_mom_change AS new_exp_mom_change_pct,
    old_exp_recall AS old_exp_precision,
    old_base_recall AS old_base_precision,
    old_exp_mom_change AS old_exp_mom_change_pct,
    diff_of_mom_change AS diff_of_mom_change_pct,
    CASE 
        WHEN diff_of_mom_change > 0 THEN '✓提升'
        WHEN diff_of_mom_change < 0 THEN '✗下降'
        ELSE '持平'
    END AS effect_result
FROM recall_comparison
WHERE gap IN (1, 2)
ORDER BY 
    CASE WHEN metric_type = 'Precision对比' THEN 1 ELSE 2 END,
    regionareaname,
    flag,
    gap;