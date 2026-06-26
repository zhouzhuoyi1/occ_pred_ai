--@exclude_input=dws_rm_pricing_mktprice_1h_d
--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2026-03-19
--description: 对比生产库和测试库 dws_rm_pricing_mktprice_1h_d 表的数据差异
--********************************************************************--

-- 全表扫描
-- set odps.sql.allow.fullscan=true;
-- hive兼容
set odps.sql.hive.compatible=true;

-- 定义分区日期
-- SET hivevar:pt='2026-03-18';

-- 1. 统计生产库和测试库的记录数
SELECT
    '生产库' as env,
    COUNT(*) as record_count
FROM algo_workspace_stand.dws_rm_pricing_mktprice_1h_d
WHERE pt='${pt}'

UNION ALL

SELECT
    '测试库' as env,
    COUNT(*) as record_count
FROM algo_workspace_dev.dws_rm_pricing_mktprice_1h_d
WHERE pt='${pt}';

-- 2. 统计生产库和测试库的酒店数
SELECT
    '生产库' as env,
    COUNT(DISTINCT hotel_id) as hotel_count
FROM algo_workspace_stand.dws_rm_pricing_mktprice_1h_d
WHERE pt='${pt}'

UNION ALL

SELECT
    '测试库' as env,
    COUNT(DISTINCT hotel_id) as hotel_count
FROM algo_workspace_dev.dws_rm_pricing_mktprice_1h_d
WHERE pt='${pt}';

-- 3. 对比字段值的差异 - 使用FULL JOIN找出差异
SELECT
    CASE
        WHEN a.hotel_id IS NULL AND b.hotel_id IS NOT NULL THEN '仅测试库存在'
        WHEN a.hotel_id IS NOT NULL AND b.hotel_id IS NULL THEN '仅生产库存在'
        ELSE '两地都存在'
    END as data_status,
    COALESCE(a.hotel_id, b.hotel_id) as hotel_id,
    a.bizday as prod_bizday,
    b.bizday as test_bizday,
    a.remain_hr as prod_remain_hr,
    b.remain_hr as test_remain_hr,
    a.rt_mktprice_cur_htl_basicroom as prod_basicroom_price,
    b.rt_mktprice_cur_htl_basicroom as test_basicroom_price,
    ABS(COALESCE(a.rt_mktprice_cur_htl_basicroom,0) - COALESCE(b.rt_mktprice_cur_htl_basicroom,0)) as basicroom_diff,
    a.rt_mktprice_cur_htl_room_avg as prod_roomavg_price,
    b.rt_mktprice_cur_htl_room_avg as test_roomavg_price,
    ABS(COALESCE(a.rt_mktprice_cur_htl_room_avg,0) - COALESCE(b.rt_mktprice_cur_htl_room_avg,0)) as roomavg_diff
FROM algo_workspace_stand.dws_rm_pricing_mktprice_1h_d a
FULL OUTER JOIN algo_workspace_dev.dws_rm_pricing_mktprice_1h_d b
ON a.hotel_id = b.hotel_id
    AND a.bizday = b.bizday
    AND a.remain_hr = b.remain_hr
WHERE a.pt='${pt}' and  b.pt='${pt}'
ORDER BY data_status, a.hotel_id, a.bizday, a.remain_hr;

-- 4. 汇总差异统计 - 统计有字段差异的记录
SELECT
    '字段差异统计' as statistic_type,
    COUNT(*) as total_diff_records,
    COUNT(DISTINCT a.hotel_id) as diff_hotel_count,
    -- AVG(ABS(COALESCE(a.rt_mktprice_cur_htl_basicroom,0) - COALESCE(b.rt_mktprice_cur_htl_basicroom,0))) as avg_basicroom_diff,
    -- MAX(ABS(COALESCE(a.rt_mktprice_cur_htl_basicroom,0) - COALESCE(b.rt_mktprice_cur_htl_basicroom,0))) as max_basicroom_diff,
    AVG(ABS(COALESCE(a.rt_mktprice_cur_htl_room_avg,0) - COALESCE(b.rt_mktprice_cur_htl_room_avg,0))) as avg_roomavg_diff,
    MAX(ABS(COALESCE(a.rt_mktprice_cur_htl_room_avg,0) - COALESCE(b.rt_mktprice_cur_htl_room_avg,0))) as max_roomavg_diff
FROM algo_workspace_stand.dws_rm_pricing_mktprice_1h_d a
INNER JOIN algo_workspace_dev.dws_rm_pricing_mktprice_1h_d b
ON a.hotel_id = b.hotel_id
    AND a.bizday = b.bizday
    AND a.remain_hr = b.remain_hr
WHERE a.pt='${pt}' AND b.pt='${pt}'
    -- AND (a.rt_mktprice_cur_htl_basicroom != b.rt_mktprice_cur_htl_basicroom
        and a.rt_mktprice_cur_htl_room_avg != b.rt_mktprice_cur_htl_room_avg;



-- 4. 汇总差异统计 - 统计有字段差异的记录
SELECT
    a.*,b.*
FROM algo_workspace_stand.dws_rm_pricing_mktprice_1h_d a
INNER JOIN algo_workspace_dev.dws_rm_pricing_mktprice_1h_d b
ON a.hotel_id = b.hotel_id
    AND a.bizday = b.bizday
    AND a.remain_hr = b.remain_hr
WHERE a.pt='${pt}' AND b.pt='${pt}'
    -- AND (a.rt_mktprice_cur_htl_basicroom != b.rt_mktprice_cur_htl_basicroom
        and a.rt_mktprice_cur_htl_room_avg != b.rt_mktprice_cur_htl_room_avg;


SELECT
a.hotel_id,
avg(abs(a.rt_mktprice_cur_htl_basicroom-b.rt_mktprice_cur_htl_basicroom)) as rt_mktprice_cur_htl_basicroom_diff
,avg(abs(a.rt_mktprice_cur_htl_room_avg-b.rt_mktprice_cur_htl_room_avg)) as rt_mktprice_cur_htl_room_avg_diff
FROM algo_workspace_stand.dws_rm_pricing_mktprice_1h_d a
INNER JOIN algo_workspace_dev.dws_rm_pricing_mktprice_1h_d b
ON a.hotel_id = b.hotel_id
    AND a.bizday = b.bizday
    AND a.remain_hr = b.remain_hr
WHERE a.pt='${pt}' AND b.pt='${pt}'
GROUP BY a.hotel_id;


select  count(hotel_id)
,count(1)
,count(rt_mktprice_cur_htl_basicroom)
,count(rt_mktprice_cur_htl_room_avg)
,avg(rt_mktprice_cur_htl_basicroom)
,avg(rt_mktprice_cur_htl_room_avg)

from algo_workspace_stand.dws_rm_pricing_mktprice_1h_d
where pt='${pt}';

select  count(hotel_id)
,count(1)
,count(rt_mktprice_cur_htl_basicroom)
,count(rt_mktprice_cur_htl_room_avg)
,avg(rt_mktprice_cur_htl_basicroom)
,avg(rt_mktprice_cur_htl_room_avg)
from algo_workspace_dev.dws_rm_pricing_mktprice_1h_d
where pt='${pt}';


select  *
from algo_workspace_stand.dws_rm_pricing_mktprice_1h_d
where pt='${pt}'
and hotel_id='0300311';


select  *
from algo_workspace_dev.dws_rm_pricing_mktprice_1h_d
where pt='${pt}'
and hotel_id='0300311';