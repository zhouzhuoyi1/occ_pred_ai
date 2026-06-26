-- 对比 algo_workspace_stand 和 algo_workspace_dev 两个库中 dws_trd_pricing_otb_occ_lstyr_d 表的数据差异
-- 日期分区：pt=2026-04-02

-- 1. 数据量对比
SELECT 
    'algo_workspace_stand' AS db_name,
    COUNT(*) AS record_count
FROM algo_workspace_stand.dws_trd_pricing_otb_occ_lstyr_d
WHERE pt = '2026-04-02'

UNION ALL

SELECT 
    'algo_workspace_dev' AS db_name,
    COUNT(*) AS record_count
FROM algo_workspace_dev.dws_trd_pricing_otb_occ_lstyr_d
WHERE pt = '2026-04-02';

-- 2. 查找仅在 algo_workspace_stand 存在的记录
SELECT 
    '仅在 algo_workspace_stand 存在' AS diff_type,
    a.*
FROM algo_workspace_stand.dws_trd_pricing_otb_occ_lstyr_d a
LEFT JOIN algo_workspace_dev.dws_trd_pricing_otb_occ_lstyr_d b
    ON a.hotel_id = b.hotel_id 
    AND a.pt = b.pt
WHERE a.pt = '2026-04-02'
AND b.hotel_id IS NULL;

-- 3. 查找仅在 algo_workspace_dev 存在的记录
SELECT 
    '仅在 algo_workspace_dev 存在' AS diff_type,
    b.*
FROM algo_workspace_dev.dws_trd_pricing_otb_occ_lstyr_d b
LEFT JOIN algo_workspace_stand.dws_trd_pricing_otb_occ_lstyr_d a
    ON b.hotel_id = a.hotel_id 
    AND b.pt = a.pt
WHERE b.pt = '2026-04-02'
AND a.hotel_id IS NULL;

-- 4. 详细对比每个字段差异（值不一致的记录）
SELECT 
    '字段值不一致' AS diff_type,
    a.hotel_id,
    a.pt,
    
    -- roomcount_1y_htl_lstyr 差异
    a.roomcount_1y_htl_lstyr AS roomcount_1y_htl_lstyr_stand,
    b.roomcount_1y_htl_lstyr AS roomcount_1y_htl_lstyr_dev,
    CASE WHEN a.roomcount_1y_htl_lstyr <> b.roomcount_1y_htl_lstyr 
         THEN '差异' 
         ELSE '相同' 
    END AS roomcount_diff_status,
    
    -- otb_1y_htl_lstyr 差异
    a.otb_1y_htl_lstyr AS otb_1y_htl_lstyr_stand,
    b.otb_1y_htl_lstyr AS otb_1y_htl_lstyr_dev,
    CASE WHEN a.otb_1y_htl_lstyr <> b.otb_1y_htl_lstyr 
         THEN '差异' 
         ELSE '相同' 
    END AS otb_diff_status,
    
    -- occ_1y_htl_lstyr 差异
    a.occ_1y_htl_lstyr AS occ_1y_htl_lstyr_stand,
    b.occ_1y_htl_lstyr AS occ_1y_htl_lstyr_dev,
    CASE WHEN a.occ_1y_htl_lstyr <> b.occ_1y_htl_lstyr 
         THEN '差异' 
         ELSE '相同' 
    END AS occ_diff_status,
    
    -- bizday_lstyr 差异
    a.bizday_lstyr AS bizday_lstyr_stand,
    b.bizday_lstyr AS bizday_lstyr_dev,
    CASE WHEN a.bizday_lstyr <> b.bizday_lstyr 
         THEN '差异' 
         ELSE '相同' 
    END AS bizday_lstyr_diff_status,
    
    -- bizday 差异
    a.bizday AS bizday_stand,
    b.bizday AS bizday_dev,
    CASE WHEN a.bizday <> b.bizday 
         THEN '差异' 
         ELSE '相同' 
    END AS bizday_diff_status

FROM algo_workspace_stand.dws_trd_pricing_otb_occ_lstyr_d a
INNER JOIN algo_workspace_dev.dws_trd_pricing_otb_occ_lstyr_d b
    ON a.hotel_id = b.hotel_id 
    AND a.pt = b.pt
WHERE a.pt = '2026-04-02'
AND b.pt = '2026-04-02'
AND (
    a.roomcount_1y_htl_lstyr <> b.roomcount_1y_htl_lstyr
    OR a.otb_1y_htl_lstyr <> b.otb_1y_htl_lstyr
    OR a.occ_1y_htl_lstyr <> b.occ_1y_htl_lstyr
    OR a.bizday_lstyr <> b.bizday_lstyr
    OR a.bizday <> b.bizday
);

-- 5. 差异汇总统计
SELECT 
    '数据量对比' AS summary_type,
    (SELECT COUNT(*) FROM algo_workspace_stand.dws_trd_pricing_otb_occ_lstyr_d WHERE pt = '2026-04-02') AS stand_count,
    (SELECT COUNT(*) FROM algo_workspace_dev.dws_trd_pricing_otb_occ_lstyr_d WHERE pt = '2026-04-02') AS dev_count,
    ABS((SELECT COUNT(*) FROM algo_workspace_stand.dws_trd_pricing_otb_occ_lstyr_d WHERE pt = '2026-04-02') 
         - (SELECT COUNT(*) FROM algo_workspace_dev.dws_trd_pricing_otb_occ_lstyr_d WHERE pt = '2026-04-02')) AS count_diff

UNION ALL

SELECT 
    '仅在 stand 存在的记录数' AS summary_type,
    (SELECT COUNT(*) FROM algo_workspace_stand.dws_trd_pricing_otb_occ_lstyr_d a
     LEFT JOIN algo_workspace_dev.dws_trd_pricing_otb_occ_lstyr_d b
         ON a.hotel_id = b.hotel_id AND a.pt = b.pt
     WHERE a.pt = '2026-04-02' AND b.hotel_id IS NULL) AS stand_only,
    0 AS dev_count,
    0 AS count_diff

UNION ALL

SELECT 
    '仅在 dev 存在的记录数' AS summary_type,
    0 AS stand_only,
    (SELECT COUNT(*) FROM algo_workspace_dev.dws_trd_pricing_otb_occ_lstyr_d b
     LEFT JOIN algo_workspace_stand.dws_trd_pricing_otb_occ_lstyr_d a
         ON b.hotel_id = a.hotel_id AND b.pt = a.pt
     WHERE b.pt = '2026-04-02' AND a.hotel_id IS NULL) AS dev_count,
    0 AS count_diff

UNION ALL

SELECT 
    '字段值不一致的记录数' AS summary_type,
    (SELECT COUNT(*) FROM algo_workspace_stand.dws_trd_pricing_otb_occ_lstyr_d a
     INNER JOIN algo_workspace_dev.dws_trd_pricing_otb_occ_lstyr_d b
         ON a.hotel_id = b.hotel_id AND a.pt = b.pt
     WHERE a.pt = '2026-04-02' AND b.pt = '2026-04-02'
     AND (
         a.roomcount_1y_htl_lstyr <> b.roomcount_1y_htl_lstyr
         OR a.otb_1y_htl_lstyr <> b.otb_1y_htl_lstyr
         OR a.occ_1y_htl_lstyr <> b.occ_1y_htl_lstyr
         OR a.bizday_lstyr <> b.bizday_lstyr
         OR a.bizday <> b.bizday
     )) AS diff_count,
    0 AS dev_count,
    0 AS count_diff;


