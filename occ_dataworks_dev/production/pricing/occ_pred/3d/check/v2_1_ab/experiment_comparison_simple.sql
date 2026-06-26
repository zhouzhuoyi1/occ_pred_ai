--MaxCompute SQL
--********************************************************************--
--实验对比报告：新实验 vs 老实验效果对比（简化版）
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

-- 使用原始参数配置，直接计算对比结果

-- 新实验数据计算（2026-06-11~2026-06-17 vs 2026-06-04~2026-06-10）
WITH hotel_filter AS (
    SELECT DISTINCT a.hotelno, 
           CASE 
             WHEN a.regionareaname = '上海大区浦东省区' THEN '浦东省区'
             ELSE '其他区域'
           END AS regionareaname
    FROM hz_dw_dwd.dim_hb_com_hotel_df a
    INNER JOIN hz_dw_dwd.dim_hb_mkt_rms_ai_pricing_whitelist_df b
      ON a.hotelno = b.hotel_id
      AND b.dt BETWEEN '2026-06-04' AND '2026-06-17'
    WHERE a.cityareaname = '上海大区'
      AND a.hotelstate = '运营期（营业中）'
      AND a.pt = '2026-05-27'
),

-- 人类调价数据 - 新实验期
human_new_curr AS (
    SELECT a.hotel_id AS hotelno
         , hf.regionareaname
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
      AND DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd') BETWEEN 1 AND 2
    GROUP BY a.hotel_id, hf.regionareaname
           , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd')
),

-- 人类调价数据 - 新实验基准期
human_new_base AS (
    SELECT a.hotel_id AS hotelno
         , hf.regionareaname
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
      AND DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd') BETWEEN 1 AND 2
    GROUP BY a.hotel_id, hf.regionareaname
           , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd')
),

-- 人类调价数据 - 老实验同期
human_old_curr AS (
    SELECT a.hotel_id AS hotelno
         , hf.regionareaname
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
      AND DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd') BETWEEN 1 AND 2
    GROUP BY a.hotel_id, hf.regionareaname
           , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd')
),

-- 人类调价数据 - 老实验基准期
human_old_base AS (
    SELECT a.hotel_id AS hotelno
         , hf.regionareaname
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
      AND DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd') BETWEEN 1 AND 2
    GROUP BY a.hotel_id, hf.regionareaname
           , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd')
),

-- AI调价数据 - 新实验期
ai_new_curr AS (
    SELECT hotel_id AS hotelno
         , hf.regionareaname
         , DATEDIFF(CAST(bizday AS DATE), CAST(SUBSTR(CAST(auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd') AS gap
         , COUNT(*) AS cnt
    FROM hz_dw_ads.ads_hb_smart_pricing_hotel_income_statistics_1d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-11' AND '2026-06-17'
        and a.dt BETWEEN '2026-06-11' AND '2026-06-17' 
      AND SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) >= '2026-05-09'
      AND DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd') BETWEEN 1 AND 2
    GROUP BY a.hotel_id, hf.regionareaname
           , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd')
),

-- AI调价数据 - 新实验基准期
ai_new_base AS (
    SELECT hotel_id AS hotelno
         , hf.regionareaname
         , DATEDIFF(CAST(bizday AS DATE), CAST(SUBSTR(CAST(auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd') AS gap
         , COUNT(*) AS cnt
    FROM hz_dw_ads.ads_hb_smart_pricing_hotel_income_statistics_1d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-04' AND '2026-06-10'
        and a.dt BETWEEN '2026-06-04' AND '2026-06-10' 
      AND SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) >= '2026-05-09'
      AND DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd') BETWEEN 1 AND 2
    GROUP BY a.hotel_id, hf.regionareaname
           , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd')
),

-- AI调价数据 - 老实验同期
ai_old_curr AS (
    SELECT hotel_id AS hotelno
         , hf.regionareaname
         , DATEDIFF(CAST(bizday AS DATE), CAST(SUBSTR(CAST(auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd') AS gap
         , COUNT(*) AS cnt
    FROM hz_dw_ads.ads_hb_smart_pricing_hotel_income_statistics_1d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-11' AND '2026-06-17'
        and a.dt BETWEEN '2026-06-11' AND '2026-06-17' 
      AND SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) >= '2026-05-09'
      AND DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd') BETWEEN 1 AND 2
    GROUP BY a.hotel_id, hf.regionareaname
           , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd')
),

-- AI调价数据 - 老实验基准期
ai_old_base AS (
    SELECT hotel_id AS hotelno
         , hf.regionareaname
         , DATEDIFF(CAST(bizday AS DATE), CAST(SUBSTR(CAST(auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd') AS gap
         , COUNT(*) AS cnt
    FROM hz_dw_ads.ads_hb_smart_pricing_hotel_income_statistics_1d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-04' AND '2026-06-10'
        and a.dt BETWEEN '2026-06-04' AND '2026-06-10' 
      AND SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) >= '2026-05-09'
      AND DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd') BETWEEN 1 AND 2
    GROUP BY a.hotel_id, hf.regionareaname
           , DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd')
),

-- OTB数据 - 新实验期
otb_new_curr AS (
    SELECT a.hotel_id as hotelno, a.occ_cur_htl as otb, hf.regionareaname
    FROM algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-11' AND '2026-06-17'
      AND a.remain_hr = 0
      and a.pt BETWEEN '2026-06-11' AND '2026-06-17'
),

-- OTB数据 - 新实验基准期
otb_new_base AS (
    SELECT a.hotel_id as hotelno, a.occ_cur_htl as otb, hf.regionareaname
    FROM algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-04' AND '2026-06-10'
      AND a.remain_hr = 0
      and a.pt BETWEEN '2026-06-04' AND '2026-06-10'
),

-- OTB数据 - 老实验同期
otb_old_curr AS (
    SELECT a.hotel_id as hotelno, a.occ_cur_htl as otb, hf.regionareaname
    FROM algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-11' AND '2026-06-17'
      AND a.remain_hr = 0
      and a.pt BETWEEN '2026-06-11' AND '2026-06-17'
),

-- OTB数据 - 老实验基准期
otb_old_base AS (
    SELECT a.hotel_id as hotelno, a.occ_cur_htl as otb, hf.regionareaname
    FROM algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-04' AND '2026-06-10'
      AND a.remain_hr = 0
      and a.pt BETWEEN '2026-06-04' AND '2026-06-10'
),

-- 实际入住率数据 - 新实验期
occ_new_curr AS (
    SELECT a.hotel_id as hotelno, a.overnight_room_night_1d * 1.00 / a.room_cnt_1d AS occ, hf.regionareaname
    FROM hz_dw_dws.dws_hb_trd_hotel_sale_1d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-11' AND '2026-06-17'
        and a.pt >= '2026-06'
),

-- 实际入住率数据 - 新实验基准期
occ_new_base AS (
    SELECT a.hotel_id as hotelno, a.overnight_room_night_1d * 1.00 / a.room_cnt_1d AS occ, hf.regionareaname
    FROM hz_dw_dws.dws_hb_trd_hotel_sale_1d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-04' AND '2026-06-10'
        and a.pt >= '2026-06'
),

-- 实际入住率数据 - 老实验同期
occ_old_curr AS (
    SELECT a.hotel_id as hotelno, a.overnight_room_night_1d * 1.00 / a.room_cnt_1d AS occ, hf.regionareaname
    FROM hz_dw_dws.dws_hb_trd_hotel_sale_1d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-11' AND '2026-06-17'
        and a.pt >= '2026-06'
),

-- 实际入住率数据 - 老实验基准期
occ_old_base AS (
    SELECT a.hotel_id as hotelno, a.overnight_room_night_1d * 1.00 / a.room_cnt_1d AS occ, hf.regionareaname
    FROM hz_dw_dws.dws_hb_trd_hotel_sale_1d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-04' AND '2026-06-10'
        and a.pt >= '2026-06'
)

-- 计算Precision和Recall并输出实验对比报告
SELECT 
    '新实验' AS experiment_type,
    'human' AS pricing_type,
    a.regionareaname,
    a.gap,
    SUM(a.cnt) AS total_raise_cnt,
    SUM(CASE WHEN (b.otb >= 0.95 OR c.occ >= 0.95) THEN a.cnt ELSE 0 END) AS hit_cnt,
    ROUND(SUM(CASE WHEN (b.otb >= 0.95 OR c.occ >= 0.95) THEN a.cnt ELSE 0 END) * 100.0 / SUM(a.cnt), 2) AS precision
FROM human_new_curr a
LEFT JOIN otb_new_curr b ON a.hotelno = b.hotelno AND a.regionareaname = b.regionareaname
LEFT JOIN occ_new_curr c ON a.hotelno = c.hotelno AND a.regionareaname = c.regionareaname
GROUP BY a.regionareaname, a.gap

UNION ALL

SELECT 
    '新实验基准',
    'human',
    a.regionareaname,
    a.gap,
    SUM(a.cnt) AS total_raise_cnt,
    SUM(CASE WHEN (b.otb >= 0.95 OR c.occ >= 0.95) THEN a.cnt ELSE 0 END) AS hit_cnt,
    ROUND(SUM(CASE WHEN (b.otb >= 0.95 OR c.occ >= 0.95) THEN a.cnt ELSE 0 END) * 100.0 / SUM(a.cnt), 2) AS precision
FROM human_new_base a
LEFT JOIN otb_new_base b ON a.hotelno = b.hotelno AND a.regionareaname = b.regionareaname
LEFT JOIN occ_new_base c ON a.hotelno = c.hotelno AND a.regionareaname = c.regionareaname
GROUP BY a.regionareaname, a.gap

UNION ALL

SELECT 
    '老实验同期',
    'human',
    a.regionareaname,
    a.gap,
    SUM(a.cnt) AS total_raise_cnt,
    SUM(CASE WHEN (b.otb >= 0.95 OR c.occ >= 0.95) THEN a.cnt ELSE 0 END) AS hit_cnt,
    ROUND(SUM(CASE WHEN (b.otb >= 0.95 OR c.occ >= 0.95) THEN a.cnt ELSE 0 END) * 100.0 / SUM(a.cnt), 2) AS precision
FROM human_old_curr a
LEFT JOIN otb_old_curr b ON a.hotelno = b.hotelno AND a.regionareaname = b.regionareaname
LEFT JOIN occ_old_curr c ON a.hotelno = c.hotelno AND a.regionareaname = c.regionareaname
GROUP BY a.regionareaname, a.gap

UNION ALL

SELECT 
    '老实验基准',
    'human',
    a.regionareaname,
    a.gap,
    SUM(a.cnt) AS total_raise_cnt,
    SUM(CASE WHEN (b.otb >= 0.95 OR c.occ >= 0.95) THEN a.cnt ELSE 0 END) AS hit_cnt,
    ROUND(SUM(CASE WHEN (b.otb >= 0.95 OR c.occ >= 0.95) THEN a.cnt ELSE 0 END) * 100.0 / SUM(a.cnt), 2) AS precision
FROM human_old_base a
LEFT JOIN otb_old_base b ON a.hotelno = b.hotelno AND a.regionareaname = b.regionareaname
LEFT JOIN occ_old_base c ON a.hotelno = c.hotelno AND a.regionareaname = c.regionareaname
GROUP BY a.regionareaname, a.gap

UNION ALL

SELECT 
    '新实验',
    'ai',
    a.regionareaname,
    a.gap,
    SUM(a.cnt) AS total_raise_cnt,
    SUM(CASE WHEN (b.otb >= 0.95 OR c.occ >= 0.95) THEN a.cnt ELSE 0 END) AS hit_cnt,
    ROUND(SUM(CASE WHEN (b.otb >= 0.95 OR c.occ >= 0.95) THEN a.cnt ELSE 0 END) * 100.0 / SUM(a.cnt), 2) AS precision
FROM ai_new_curr a
LEFT JOIN otb_new_curr b ON a.hotelno = b.hotelno AND a.regionareaname = b.regionareaname
LEFT JOIN occ_new_curr c ON a.hotelno = c.hotelno AND a.regionareaname = c.regionareaname
GROUP BY a.regionareaname, a.gap

UNION ALL

SELECT 
    '新实验基准',
    'ai',
    a.regionareaname,
    a.gap,
    SUM(a.cnt) AS total_raise_cnt,
    SUM(CASE WHEN (b.otb >= 0.95 OR c.occ >= 0.95) THEN a.cnt ELSE 0 END) AS hit_cnt,
    ROUND(SUM(CASE WHEN (b.otb >= 0.95 OR c.occ >= 0.95) THEN a.cnt ELSE 0 END) * 100.0 / SUM(a.cnt), 2) AS precision
FROM ai_new_base a
LEFT JOIN otb_new_base b ON a.hotelno = b.hotelno AND a.regionareaname = b.regionareaname
LEFT JOIN occ_new_base c ON a.hotelno = c.hotelno AND a.regionareaname = c.regionareaname
GROUP BY a.regionareaname, a.gap

UNION ALL

SELECT 
    '老实验同期',
    'ai',
    a.regionareaname,
    a.gap,
    SUM(a.cnt) AS total_raise_cnt,
    SUM(CASE WHEN (b.otb >= 0.95 OR c.occ >= 0.95) THEN a.cnt ELSE 0 END) AS hit_cnt,
    ROUND(SUM(CASE WHEN (b.otb >= 0.95 OR c.occ >= 0.95) THEN a.cnt ELSE 0 END) * 100.0 / SUM(a.cnt), 2) AS precision
FROM ai_old_curr a
LEFT JOIN otb_old_curr b ON a.hotelno = b.hotelno AND a.regionareaname = b.regionareaname
LEFT JOIN occ_old_curr c ON a.hotelno = c.hotelno AND a.regionareaname = c.regionareaname
GROUP BY a.regionareaname, a.gap

UNION ALL

SELECT 
    '老实验基准',
    'ai',
    a.regionareaname,
    a.gap,
    SUM(a.cnt) AS total_raise_cnt,
    SUM(CASE WHEN (b.otb >= 0.95 OR c.occ >= 0.95) THEN a.cnt ELSE 0 END) AS hit_cnt,
    ROUND(SUM(CASE WHEN (b.otb >= 0.95 OR c.occ >= 0.95) THEN a.cnt ELSE 0 END) * 100.0 / SUM(a.cnt), 2) AS precision
FROM ai_old_base a
LEFT JOIN otb_old_base b ON a.hotelno = b.hotelno AND a.regionareaname = b.regionareaname
LEFT JOIN occ_old_base c ON a.hotelno = c.hotelno AND a.regionareaname = c.regionareaname
GROUP BY a.regionareaname, a.gap
ORDER BY experiment_type, pricing_type, regionareaname, gap;