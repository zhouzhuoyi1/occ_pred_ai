--MaxCompute SQL
--********************************************************************--
--新实验效果对比报告
--author: 智能助手
--create time: 2026-06-18
--description: 对比2026-06-11~2026-06-17期间新实验与老实验相对于基准期(2026-06-04~2026-06-10)的表现差异
--********************************************************************--

SET odps.sql.allow.cartesian = true;

-- 新实验数据 (2026-06-11~2026-06-17 vs 2026-06-04~2026-06-10)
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

-- 新实验期数据 (2026-06-11~2026-06-17)
human_new_curr AS (
    SELECT a.hotel_id AS hotelno, a.bizday, hf.regionareaname,
           DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd') AS gap,
           COUNT(*) AS cnt
    FROM hz_dw_dwd.dwd__rms_admin_r_rms_authdb_approve_apply_detail_di a
    JOIN hz_dw_dwd.dwd__rms_admin_r_rms_authdb_approve_apply_info_di b ON a.approve_id = b.approve_id
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.createym >= '2026-06' AND b.createym >= '2026-06'
      AND a.new_price > a.old_price AND a.bizday BETWEEN '2026-06-11' AND '2026-06-17'
      AND b.state = 2 AND SUBSTR(CAST(a.update_time AS STRING), 1, 10) >= '2026-05-09'
      AND DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd') BETWEEN 1 AND 2
    GROUP BY a.hotel_id, a.bizday, hf.regionareaname, DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd')
),

-- 新实验基准期数据 (2026-06-04~2026-06-10)
human_new_base AS (
    SELECT a.hotel_id AS hotelno, a.bizday, hf.regionareaname,
           DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd') AS gap,
           COUNT(*) AS cnt
    FROM hz_dw_dwd.dwd__rms_admin_r_rms_authdb_approve_apply_detail_di a
    JOIN hz_dw_dwd.dwd__rms_admin_r_rms_authdb_approve_apply_info_di b ON a.approve_id = b.approve_id
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.createym >= '2026-06' AND b.createym >= '2026-06'
      AND a.new_price > a.old_price AND a.bizday BETWEEN '2026-06-04' AND '2026-06-10'
      AND b.state = 2 AND SUBSTR(CAST(a.update_time AS STRING), 1, 10) >= '2026-05-09'
      AND DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd') BETWEEN 1 AND 2
    GROUP BY a.hotel_id, a.bizday, hf.regionareaname, DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.update_time AS STRING), 1, 10) AS DATE), 'dd')
),

-- AI新实验期数据
ai_new_curr AS (
    SELECT hotel_id AS hotelno, bizday, hf.regionareaname,
           DATEDIFF(CAST(bizday AS DATE), CAST(SUBSTR(CAST(auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd') AS gap,
           COUNT(*) AS cnt
    FROM hz_dw_ads.ads_hb_smart_pricing_hotel_income_statistics_1d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-11' AND '2026-06-17' AND a.dt BETWEEN '2026-06-11' AND '2026-06-17' 
      AND SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) >= '2026-05-09'
      AND DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd') BETWEEN 1 AND 2
    GROUP BY a.hotel_id, bizday, hf.regionareaname, DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd')
),

-- AI新实验基准期数据
ai_new_base AS (
    SELECT hotel_id AS hotelno, bizday, hf.regionareaname,
           DATEDIFF(CAST(bizday AS DATE), CAST(SUBSTR(CAST(auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd') AS gap,
           COUNT(*) AS cnt
    FROM hz_dw_ads.ads_hb_smart_pricing_hotel_income_statistics_1d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-04' AND '2026-06-10' AND a.dt BETWEEN '2026-06-04' AND '2026-06-10' 
      AND SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) >= '2026-05-09'
      AND DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd') BETWEEN 1 AND 2
    GROUP BY a.hotel_id, bizday, hf.regionareaname, DATEDIFF(CAST(a.bizday AS DATE), CAST(SUBSTR(CAST(a.auto_rise_price_time AS STRING), 1, 10) AS DATE), 'dd')
),

-- OTB数据
otb_new_curr AS (
    SELECT a.hotel_id as hotelno, a.occ_cur_htl as otb, hf.regionareaname
    FROM algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-11' AND '2026-06-17' AND a.remain_hr = 0 AND a.pt BETWEEN '2026-06-11' AND '2026-06-17'
),

otb_new_base AS (
    SELECT a.hotel_id as hotelno, a.occ_cur_htl as otb, hf.regionareaname
    FROM algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-04' AND '2026-06-10' AND a.remain_hr = 0 AND a.pt BETWEEN '2026-06-04' AND '2026-06-10'
),

-- 入住率数据
occ_new_curr AS (
    SELECT a.hotel_id as hotelno, a.overnight_room_night_1d * 1.00 / a.room_cnt_1d AS occ, hf.regionareaname
    FROM hz_dw_dws.dws_hb_trd_hotel_sale_1d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-11' AND '2026-06-17' AND a.pt >= '2026-06'
),

occ_new_base AS (
    SELECT a.hotel_id as hotelno, a.overnight_room_night_1d * 1.00 / a.room_cnt_1d AS occ, hf.regionareaname
    FROM hz_dw_dws.dws_hb_trd_hotel_sale_1d a
    INNER JOIN hotel_filter hf ON a.hotel_id = hf.hotelno
    WHERE a.bizday BETWEEN '2026-06-04' AND '2026-06-10' AND a.pt >= '2026-06'
),

-- 计算新实验的Precision和Recall
new_experiment_results AS (
    SELECT 
        '新实验期' AS period,
        'human' AS pricing_type,
        a.regionareaname,
        a.gap,
        SUM(a.cnt) AS total_raise_cnt,
        SUM(CASE WHEN (b.otb >= 0.95 OR c.occ >= 0.95) THEN a.cnt ELSE 0 END) AS hit_cnt,
        ROUND(SUM(CASE WHEN (b.otb >= 0.95 OR c.occ >= 0.95) THEN a.cnt ELSE 0 END) * 100.0 / NULLIF(SUM(a.cnt), 0), 2) AS precision
    FROM human_new_curr a
    LEFT JOIN otb_new_curr b ON a.hotelno = b.hotelno AND a.regionareaname = b.regionareaname
    LEFT JOIN occ_new_curr c ON a.hotelno = c.hotelno AND a.regionareaname = c.regionareaname
    GROUP BY a.regionareaname, a.gap
    
    UNION ALL
    
    SELECT 
        '新实验基准期',
        'human',
        a.regionareaname,
        a.gap,
        SUM(a.cnt) AS total_raise_cnt,
        SUM(CASE WHEN (b.otb >= 0.95 OR c.occ >= 0.95) THEN a.cnt ELSE 0 END) AS hit_cnt,
        ROUND(SUM(CASE WHEN (b.otb >= 0.95 OR c.occ >= 0.95) THEN a.cnt ELSE 0 END) * 100.0 / NULLIF(SUM(a.cnt), 0), 2) AS precision
    FROM human_new_base a
    LEFT JOIN otb_new_base b ON a.hotelno = b.hotelno AND a.regionareaname = b.regionareaname
    LEFT JOIN occ_new_base c ON a.hotelno = c.hotelno AND a.regionareaname = c.regionareaname
    GROUP BY a.regionareaname, a.gap
    
    UNION ALL
    
    SELECT 
        '新实验期',
        'ai',
        a.regionareaname,
        a.gap,
        SUM(a.cnt) AS total_raise_cnt,
        SUM(CASE WHEN (b.otb >= 0.95 OR c.occ >= 0.95) THEN a.cnt ELSE 0 END) AS hit_cnt,
        ROUND(SUM(CASE WHEN (b.otb >= 0.95 OR c.occ >= 0.95) THEN a.cnt ELSE 0 END) * 100.0 / NULLIF(SUM(a.cnt), 0), 2) AS precision
    FROM ai_new_curr a
    LEFT JOIN otb_new_curr b ON a.hotelno = b.hotelno AND a.regionareaname = b.regionareaname
    LEFT JOIN occ_new_curr c ON a.hotelno = c.hotelno AND a.regionareaname = c.regionareaname
    GROUP BY a.regionareaname, a.gap
    
    UNION ALL
    
    SELECT 
        '新实验基准期',
        'ai',
        a.regionareaname,
        a.gap,
        SUM(a.cnt) AS total_raise_cnt,
        SUM(CASE WHEN (b.otb >= 0.95 OR c.occ >= 0.95) THEN a.cnt ELSE 0 END) AS hit_cnt,
        ROUND(SUM(CASE WHEN (b.otb >= 0.95 OR c.occ >= 0.95) THEN a.cnt ELSE 0 END) * 100.0 / NULLIF(SUM(a.cnt), 0), 2) AS precision
    FROM ai_new_base a
    LEFT JOIN otb_new_base b ON a.hotelno = b.hotelno AND a.regionareaname = b.regionareaname
    LEFT JOIN occ_new_base c ON a.hotelno = c.hotelno AND a.regionareaname = c.regionareaname
    GROUP BY a.regionareaname, a.gap
),

-- 计算环比变化和效果评估
experiment_comparison AS (
    SELECT 
        a.pricing_type,
        a.regionareaname,
        a.gap,
        a.precision AS new_period_precision,
        b.precision AS base_period_precision,
        ROUND((a.precision - b.precision) * 100.0 / NULLIF(b.precision, 0), 2) AS mom_change_rate,
        CASE 
            WHEN (a.precision - b.precision) > 0 THEN '✓提升'
            WHEN (a.precision - b.precision) < 0 THEN '✗下降'
            ELSE '持平'
        END AS performance_trend
    FROM new_experiment_results a
    LEFT JOIN new_experiment_results b ON a.pricing_type = b.pricing_type 
        AND a.regionareaname = b.regionareaname 
        AND a.gap = b.gap 
        AND a.period = '新实验期' 
        AND b.period = '新实验基准期'
    WHERE a.period = '新实验期'
)

-- 输出实验对比报告
SELECT 
    '新实验效果评估报告' AS report_title,
    '2026-06-11至2026-06-17 vs 2026-06-04至2026-06-10' AS comparison_period,
    pricing_type AS 定价类型,
    regionareaname AS 区域,
    gap AS 提前天数,
    new_period_precision AS 实验期准确率,
    base_period_precision AS 基准期准确率,
    mom_change_rate AS 环比变化率,
    performance_trend AS 效果趋势
FROM experiment_comparison
ORDER BY 
    CASE WHEN regionareaname = '浦东省区' THEN 1 ELSE 2 END,
    pricing_type,
    gap;