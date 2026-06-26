-- 上海酒店过去3天与历史同期对比分析
-- 查询上海酒店过去3天的OTB、OCC数据，并与历史同期进行对比

-- 定义日期参数，方便后续调整
-- ${bizdate}为基准日期，查询过去3天的数据
-- ${bizdate}格式为：yyyy-mm-dd

WITH 
-- 1. 获取上海酒店列表
shanghai_hotels AS (
    SELECT 
        hotelno,
        hotelname,
        city,
        brand,
        operatemode,
        roomnum
    FROM algo_temp_dev.dim_hotel
    WHERE city = '上海'
      AND permanentclosurestate = '未歇业'
),

-- 2. 获取过去3天的数据（当前数据）
recent_3days_data AS (
    SELECT 
        h.hotelno,
        h.hotelname,
        h.brand,
        h.roomnum,
        d.pt,
        d.bizday,
        d.remain_hr,
        d.roomcount_cur_htl,
        d.otb_cur_htl,
        d.otb_cur_htl_ota,
        d.otb_cur_htl_b2b,
        d.otb_cur_htl_rcp,
        d.otb_cur_htl_app,
        d.occ_cur_htl,
        d.occ_cur_htl_ota,
        d.occ_cur_htl_b2b,
        d.occ_cur_htl_rcp,
        d.occ_cur_htl_app
    FROM shanghai_hotels h
    LEFT JOIN algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d d
        ON h.hotelno = d.hotel_id
    WHERE d.pt >= DATEADD('${bizdate}', -3, 'dd')
      AND d.pt <= '${bizdate}'
),

-- 3. 获取去年同期数据（去年的同一天及前后2天）
last_year_data AS (
    SELECT 
        h.hotelno,
        h.hotelname,
        h.brand,
        h.roomnum,
        d.pt,
        d.bizday,
        d.remain_hr,
        d.roomcount_cur_htl,
        d.otb_cur_htl,
        d.otb_cur_htl_ota,
        d.otb_cur_htl_b2b,
        d.otb_cur_htl_rcp,
        d.otb_cur_htl_app,
        d.occ_cur_htl,
        d.occ_cur_htl_ota,
        d.occ_cur_htl_b2b,
        d.occ_cur_htl_rcp,
        d.occ_cur_htl_app
    FROM shanghai_hotels h
    LEFT JOIN algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d d
        ON h.hotelno = d.hotel_id
    WHERE d.pt >= DATEADD(DATEADD('${bizdate}', -1, 'yyyy'), -3, 'dd')
      AND d.pt <= DATEADD('${bizdate}', -1, 'yyyy')
),

-- 4. 获取前年同期数据（前年的同一天及前后2天）
two_years_ago_data AS (
    SELECT 
        h.hotelno,
        h.hotelname,
        h.brand,
        h.roomnum,
        d.pt,
        d.bizday,
        d.remain_hr,
        d.roomcount_cur_htl,
        d.otb_cur_htl,
        d.otb_cur_htl_ota,
        d.otb_cur_htl_b2b,
        d.otb_cur_htl_rcp,
        d.otb_cur_htl_app,
        d.occ_cur_htl,
        d.occ_cur_htl_ota,
        d.occ_cur_htl_b2b,
        d.occ_cur_htl_rcp,
        d.occ_cur_htl_app
    FROM shanghai_hotels h
    LEFT JOIN algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d d
        ON h.hotelno = d.hotel_id
    WHERE d.pt >= DATEADD(DATEADD('${bizdate}', -2, 'yyyy'), -3, 'dd')
      AND d.pt <= DATEADD('${bizdate}', -2, 'yyyy')
),

-- 5. 计算过去3天的平均值（当前）
recent_3days_avg AS (
    SELECT 
        hotelno,
        hotelname,
        brand,
        roomnum,
        COUNT(*) as data_count,
        -- OTB平均值
        AVG(otb_cur_htl) as avg_otb_cur_htl,
        AVG(otb_cur_htl_ota) as avg_otb_cur_htl_ota,
        AVG(otb_cur_htl_b2b) as avg_otb_cur_htl_b2b,
        AVG(otb_cur_htl_rcp) as avg_otb_cur_htl_rcp,
        AVG(otb_cur_htl_app) as avg_otb_cur_htl_app,
        -- OCC平均值
        AVG(occ_cur_htl) as avg_occ_cur_htl,
        AVG(occ_cur_htl_ota) as avg_occ_cur_htl_ota,
        AVG(occ_cur_htl_b2b) as avg_occ_cur_htl_b2b,
        AVG(occ_cur_htl_rcp) as avg_occ_cur_htl_rcp,
        AVG(occ_cur_htl_app) as avg_occ_cur_htl_app
    FROM recent_3days_data
    GROUP BY 
        hotelno, hotelname, brand, roomnum
),

-- 6. 计算去年同期3天的平均值
last_year_3days_avg AS (
    SELECT 
        hotelno,
        COUNT(*) as data_count,
        AVG(otb_cur_htl) as avg_otb_cur_htl,
        AVG(otb_cur_htl_ota) as avg_otb_cur_htl_ota,
        AVG(otb_cur_htl_b2b) as avg_otb_cur_htl_b2b,
        AVG(otb_cur_htl_rcp) as avg_otb_cur_htl_rcp,
        AVG(otb_cur_htl_app) as avg_otb_cur_htl_app,
        AVG(occ_cur_htl) as avg_occ_cur_htl,
        AVG(occ_cur_htl_ota) as avg_occ_cur_htl_ota,
        AVG(occ_cur_htl_b2b) as avg_occ_cur_htl_b2b,
        AVG(occ_cur_htl_rcp) as avg_occ_cur_htl_rcp,
        AVG(occ_cur_htl_app) as avg_occ_cur_htl_app
    FROM last_year_data
    GROUP BY hotelno
),

-- 7. 计算前年同期3天的平均值
two_years_ago_3days_avg AS (
    SELECT 
        hotelno,
        COUNT(*) as data_count,
        AVG(otb_cur_htl) as avg_otb_cur_htl,
        AVG(otb_cur_htl_ota) as avg_otb_cur_htl_ota,
        AVG(otb_cur_htl_b2b) as avg_otb_cur_htl_b2b,
        AVG(otb_cur_htl_rcp) as avg_otb_cur_htl_rcp,
        AVG(otb_cur_htl_app) as avg_otb_cur_htl_app,
        AVG(occ_cur_htl) as avg_occ_cur_htl,
        AVG(occ_cur_htl_ota) as avg_occ_cur_htl_ota,
        AVG(occ_cur_htl_b2b) as avg_occ_cur_htl_b2b,
        AVG(occ_cur_htl_rcp) as avg_occ_cur_htl_rcp,
        AVG(occ_cur_htl_app) as avg_occ_cur_htl_app
    FROM two_years_ago_data
    GROUP BY hotelno
)

-- 8. 最终对比分析
SELECT 
    current_data.hotelno AS hotel_id,
    current_data.hotelname AS hotel_name,
    current_data.brand AS brand,
    current_data.roomnum AS room_count,
    current_data.operatemode AS operate_mode,
    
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
    
    -- 前年同期数据
    two_years_ago_data.data_count AS two_years_ago_data_count,
    ROUND(two_years_ago_data.avg_otb_cur_htl, 2) AS two_years_ago_avg_otb,
    ROUND(two_years_ago_data.avg_occ_cur_htl, 2) AS two_years_ago_avg_occ,
    ROUND(two_years_ago_data.avg_otb_cur_htl_ota, 2) AS two_years_ago_avg_otb_ota,
    ROUND(two_years_ago_data.avg_occ_cur_htl_ota, 2) AS two_years_ago_avg_occ_ota,
    ROUND(two_years_ago_data.avg_otb_cur_htl_b2b, 2) AS two_years_ago_avg_otb_b2b,
    ROUND(two_years_ago_data.avg_occ_cur_htl_b2b, 2) AS two_years_ago_avg_occ_b2b,
    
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
    END AS yoy_occ_ota_growth_rate,
    
    -- 与前年对比（增长率）
    CASE 
        WHEN two_years_ago_data.avg_otb_cur_htl > 0 
        THEN ROUND((current_data.avg_otb_cur_htl - two_years_ago_data.avg_otb_cur_htl) * 100.0 / two_years_ago_data.avg_otb_cur_htl, 2)
        ELSE NULL 
    END AS yoy2_otb_growth_rate,
    
    CASE 
        WHEN two_years_ago_data.avg_occ_cur_htl > 0 
        THEN ROUND((current_data.avg_occ_cur_htl - two_years_ago_data.avg_occ_cur_htl) * 100.0 / two_years_ago_data.avg_occ_cur_htl, 2)
        ELSE NULL 
    END AS yoy2_occ_growth_rate

FROM recent_3days_avg current_data
LEFT JOIN shanghai_hotels h ON current_data.hotelno = h.hotelno
LEFT JOIN last_year_3days_avg last_year_data ON current_data.hotelno = last_year_data.hotelno
LEFT JOIN two_years_ago_3days_avg two_years_ago_data ON current_data.hotelno = two_years_ago_data.hotelno
ORDER BY 
    CASE 
        WHEN last_year_data.avg_otb_cur_htl > 0 
        THEN (current_data.avg_otb_cur_htl - last_year_data.avg_otb_cur_htl) * 100.0 / last_year_data.avg_otb_cur_htl
        ELSE 0 
    END DESC

-- 9. 汇总统计 - 上海整体情况
SELECT 
    '上海整体汇总' AS summary_type,
    COUNT(DISTINCT current_data.hotelno) AS total_hotels,
    
    -- 当前3天整体平均
    ROUND(AVG(current_data.avg_otb_cur_htl), 2) AS current_avg_otb,
    ROUND(AVG(current_data.avg_occ_cur_htl), 2) AS current_avg_occ,
    ROUND(AVG(current_data.avg_otb_cur_htl_ota), 2) AS current_avg_otb_ota,
    ROUND(AVG(current_data.avg_occ_cur_htl_ota), 2) AS current_avg_occ_ota,
    ROUND(AVG(current_data.avg_otb_cur_htl_b2b), 2) AS current_avg_otb_b2b,
    ROUND(AVG(current_data.avg_occ_cur_htl_b2b), 2) AS current_avg_occ_b2b,
    
    -- 去年同期整体平均
    ROUND(AVG(last_year_data.avg_otb_cur_htl), 2) AS last_year_avg_otb,
    ROUND(AVG(last_year_data.avg_occ_cur_htl), 2) AS last_year_avg_occ,
    ROUND(AVG(last_year_data.avg_otb_cur_htl_ota), 2) AS last_year_avg_otb_ota,
    ROUND(AVG(last_year_data.avg_occ_cur_htl_ota), 2) AS last_year_avg_occ_ota,
    ROUND(AVG(last_year_data.avg_otb_cur_htl_b2b), 2) AS last_year_avg_otb_b2b,
    ROUND(AVG(last_year_data.avg_occ_cur_htl_b2b), 2) AS last_year_avg_occ_b2b,
    
    -- 同比增长率
    ROUND((AVG(current_data.avg_otb_cur_htl) - AVG(last_year_data.avg_otb_cur_htl)) * 100.0 / AVG(last_year_data.avg_otb_cur_htl), 2) AS yoy_otb_growth_rate,
    ROUND((AVG(current_data.avg_occ_cur_htl) - AVG(last_year_data.avg_occ_cur_htl)) * 100.0 / AVG(last_year_data.avg_occ_cur_htl), 2) AS yoy_occ_growth_rate,
    ROUND((AVG(current_data.avg_otb_cur_htl_ota) - AVG(last_year_data.avg_otb_cur_htl_ota)) * 100.0 / AVG(last_year_data.avg_otb_cur_htl_ota), 2) AS yoy_otb_ota_growth_rate,
    ROUND((AVG(current_data.avg_occ_cur_htl_ota) - AVG(last_year_data.avg_occ_cur_htl_ota)) * 100.0 / AVG(last_year_data.avg_occ_cur_htl_ota), 2) AS yoy_occ_ota_growth_rate

FROM recent_3days_avg current_data
LEFT JOIN shanghai_hotels h ON current_data.hotelno = h.hotelno
LEFT JOIN last_year_3days_avg last_year_data ON current_data.hotelno = last_year_data.hotelno