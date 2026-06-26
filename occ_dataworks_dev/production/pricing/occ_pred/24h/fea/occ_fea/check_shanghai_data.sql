-- 检查上海酒店数据和可用日期范围

-- 1. 检查上海酒店数量
SELECT 
    '上海酒店总数' AS check_type,
    COUNT(*) AS count
FROM algo_temp_dev.dim_hotel
WHERE city = '上海'
  AND permanentclosurestate = '未歇业';

-- 2. 检查OTB表中的最新数据日期
SELECT 
    'OTB表最新数据日期' AS check_type,
    MAX(pt) AS max_date
FROM algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d;

-- 3. 检查OTB表中上海酒店的数据日期范围
SELECT 
    '上海酒店OTB数据日期范围' AS check_type,
    MIN(pt) AS min_date,
    MAX(pt) AS max_date,
    COUNT(*) AS total_records
FROM algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d d
WHERE EXISTS (
    SELECT 1 FROM algo_temp_dev.dim_hotel h 
    WHERE h.hotelno = d.hotel_id 
      AND h.city = '上海'
      AND h.permanentclosurestate = '未歇业'
);

-- 4. 检查指定日期附近的数据
SELECT 
    '指定日期数据检查' AS check_type,
    pt,
    COUNT(*) AS hotel_count,
    COUNT(DISTINCT hotel_id) AS unique_hotels
FROM algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d
WHERE pt >= DATEADD(TO_DATE('2025-01-16'), -3, 'dd')
  AND pt <= DATEADD(TO_DATE('2025-01-16'), 3, 'dd')
GROUP BY pt
ORDER BY pt;