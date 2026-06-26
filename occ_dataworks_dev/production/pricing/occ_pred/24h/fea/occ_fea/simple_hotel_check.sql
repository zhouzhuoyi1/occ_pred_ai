-- 简单查询查看酒店表的基本情况

-- 查看酒店表的总记录数
SELECT COUNT(*) as total_hotels FROM algo_temp_dev.dim_hotel;

-- 查看酒店状态分布
SELECT permanentclosurestate, COUNT(*) as count 
FROM algo_temp_dev.dim_hotel 
GROUP BY permanentclosurestate;

-- 查看前10条酒店记录，包含城市信息
SELECT hotelno, hotelname, city, brand, permanentclosurestate
FROM algo_temp_dev.dim_hotel
LIMIT 10;