-- 检查酒店表中的城市信息，找到上海的正确表示方式

-- 1. 查看所有包含"上海"或"shanghai"的城市
SELECT 
    city,
    COUNT(*) AS hotel_count
FROM algo_temp_dev.dim_hotel
WHERE (city LIKE '%上海%' OR city LIKE '%shanghai%' OR city LIKE '%Shanghai%')
  AND permanentclosurestate = '未歇业'
GROUP BY city
ORDER BY hotel_count DESC;

-- 2. 查看所有城市（按酒店数量排序，取前20个）
SELECT 
    city,
    COUNT(*) AS hotel_count
FROM algo_temp_dev.dim_hotel
WHERE permanentclosurestate = '未歇业'
GROUP BY city
ORDER BY hotel_count DESC
LIMIT 20;