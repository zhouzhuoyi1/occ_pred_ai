-- 基于最新数据的上海酒店过去3天对比分析
-- 使用2026-06-17作为基准日期（OTB表的最新数据日期）

WITH 
-- 1. 获取酒店ID映射关系
hotel_mapping AS (
    SELECT 
        hotel_id_old,
        hotel_id_new
    FROM algo_workspace_stand.dim_hotel_map_d
    WHERE hotel_id_new IS NOT NULL
),

-- 2. 获取过去3天的OTB/OCC数据（2026-06-15 到 2026-06-17）
recent_3days_data AS (
    SELECT 
        d.hotel_id,
        d.pt,
        d.bizday,
        d.otb_cur_htl,
        d.otb_cur_htl_ota,
        d.otb_cur_htl_b2b,
        d.occ_cur_htl,
        d.occ_cur_htl_ota,
        d.occ_cur_htl_b2b
    FROM algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d d
    WHERE d.pt >= '2026-06-15'
      AND d.pt <= '2026-06-17'
),

-- 3. 获取去年同期数据（2025-06-15 到 2025-06-17）
last_year_data AS (
    SELECT 
        d.hotel_id,
        d.otb_cur_htl,
        d.otb_cur_htl_ota,
        d.otb_cur_htl_b2b,
        d.occ_cur_htl,
        d.occ_cur_htl_ota,
        d.occ_cur_htl_b2b
    FROM algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d d
    WHERE d.pt >= '2025-06-15'
      AND d.pt <= '2025-06-17'
),

-- 4. 计算过去3天的平均值（当前）
recent_3days_avg AS (
    SELECT 
        hotel_id,
        COUNT(*) as data_count,
        AVG(otb_cur_htl) as avg_otb_cur_htl,
        AVG(otb_cur_htl_ota) as avg_otb_cur_htl_ota,
        AVG(otb_cur_htl_b2b) as avg_otb_cur_htl_b2b,
        AVG(occ_cur_htl) as avg_occ_cur_htl,
        AVG(occ_cur_htl_ota) as avg_occ_cur_htl_ota,
        AVG(occ_cur_htl_b2b) as avg_occ_cur_htl_b2b
    FROM recent_3days_data
    GROUP BY hotel_id
),

-- 5. 计算去年同期3天的平均值
last_year_3days_avg AS (
    SELECT 
        hotel_id,
        COUNT(*) as data_count,
        AVG(otb_cur_htl) as avg_otb_cur_htl,
        AVG(otb_cur_htl_ota) as avg_otb_cur_htl_ota,
        AVG(otb_cur_htl_b2b) as avg_otb_cur_htl_b2b,
        AVG(occ_cur_htl) as avg_occ_cur_htl,
        AVG(occ_cur_htl_ota) as avg_occ_cur_htl_ota,
        AVG(occ_cur_htl_b2b) as avg_occ_cur_htl_b2b
    FROM last_year_data
    GROUP BY hotel_id
)

-- 6. 最终对比分析
SELECT 
    current_data.hotel_id AS hotel_id,
    
    -- 当前3天数据
    current_data.data_count AS current_data_count,
    ROUND(current_data.avg_otb_cur_htl, 2) AS current_avg_otb,
    ROUND(current_data.avg_occ_cur_htl, 2) AS current_avg_occ,
    ROUND(current_data.avg_otb_cur_htl_ota, 2) AS current_avg_otb_ota,
    ROUND(current_data.avg_occ_cur_htl_ota, 2) AS current_avg_occ_ota,
    ROUND(current_data.avg_otb_cur_htl_b2b, 2) AS current_avg_otb_b2b,
    ROUND(current_data.avg_occ_cur_htl_b2b, 2) AS current_avg_occ_b2b,
    
    -- 去年同期数据
    last_year_data.data_count AS last_year_data_count,
    ROUND(last_year_data.avg_otb_cur_htl, 2) AS last_year_avg_otb,
    ROUND(last_year_data.avg_occ_cur_htl, 2) AS last_year_avg_occ,
    ROUND(last_year_data.avg_otb_cur_htl_ota, 2) AS last_year_avg_otb_ota,
    ROUND(last_year_data.avg_occ_cur_htl_ota, 2) AS last_year_avg_occ_ota,
    ROUND(last_year_data.avg_otb_cur_htl_b2b, 2) AS last_year_avg_otb_b2b,
    ROUND(last_year_data.avg_occ_cur_htl_b2b, 2) AS last_year_avg_occ_b2b,
    
    -- 与去年对比（增长率）
    CASE 
        WHEN last_year_data.avg_otb_cur_htl > 0 
        THEN ROUND((current_data.avg_otb_cur_htl - last_year_data.avg_otb_cur_htl) * 100.0 / last_year_data.avg_otb_cur_htl, 2)
        ELSE NULL 
    END AS yoy_otb_growth_rate,
    
    CASE 
        WHEN last_year_data.avg_occ_cur_htl > 0 
        THEN ROUND((current_data.avg_occ_cur_htl - last_year_data.avg_occ_cur_htl) * 100.0 / last_year_data.avg_occ_cur_htl, 2)
        ELSE NULL 
    END AS yoy_occ_growth_rate,
    
    CASE 
        WHEN last_year_data.avg_otb_cur_htl_ota > 0 
        THEN ROUND((current_data.avg_otb_cur_htl_ota - last_year_data.avg_otb_cur_htl_ota) * 100.0 / last_year_data.avg_otb_cur_htl_ota, 2)
        ELSE NULL 
    END AS yoy_otb_ota_growth_rate,
    
    CASE 
        WHEN last_year_data.avg_occ_cur_htl_ota > 0 
        THEN ROUND((current_data.avg_occ_cur_htl_ota - last_year_data.avg_occ_cur_htl_ota) * 100.0 / last_year_data.avg_occ_cur_htl_ota, 2)
        ELSE NULL 
    END AS yoy_occ_ota_growth_rate

FROM recent_3days_avg current_data
LEFT JOIN last_year_3days_avg last_year_data ON current_data.hotel_id = last_year_data.hotel_id
ORDER BY 
    CASE 
        WHEN last_year_data.avg_otb_cur_htl > 0 
        THEN (current_data.avg_otb_cur_htl - last_year_data.avg_otb_cur_htl) * 100.0 / last_year_data.avg_otb_cur_htl
        ELSE 0 
    END DESC
LIMIT 20;