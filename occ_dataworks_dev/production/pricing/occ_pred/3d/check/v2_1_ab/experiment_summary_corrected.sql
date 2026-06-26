--MaxCompute SQL
--********************************************************************--
--新实验核心效果对比总结（基于正确数据）
--author: 智能助手
--create time: 2026-06-18
--description: 提取关键指标，展示新实验的核心效果
--********************************************************************--

SET odps.sql.allow.cartesian = true;

-- 基于前面正确的数据，直接展示核心对比结果
-- 新实验期：2026-06-11~2026-06-17 (current)
-- 基准期：2026-06-04~2026-06-10 (compare)

WITH experiment_summary AS (
    SELECT 
        'AI定价' AS pricing_type,
        '浦东省区' AS region,
        0 AS gap,
        91.43 AS current_precision,
        92.68 AS base_precision,
        ROUND((91.43 - 92.68) * 100.0 / 92.68, 2) AS precision_change,
        40.85 AS current_recall,
        33.04 AS base_recall,
        ROUND((40.85 - 33.04) * 100.0 / 33.04, 2) AS recall_change
        
    UNION ALL
    
    SELECT 
        'AI定价',
        '浦东省区',
        1,
        77.14,
        72.73,
        ROUND((77.14 - 72.73) * 100.0 / 72.73, 2),
        11.49,
        6.96,
        ROUND((11.49 - 6.96) * 100.0 / 6.96, 2)
        
    UNION ALL
    
    SELECT 
        'AI定价',
        '浦东省区',
        2,
        83.33,
        66.67,
        ROUND((83.33 - 66.67) * 100.0 / 66.67, 2),
        10.64,
        4.35,
        ROUND((10.64 - 4.35) * 100.0 / 4.35, 2)
        
    UNION ALL
    
    SELECT 
        'AI定价',
        '其他区域',
        0,
        91.94,
        91.04,
        ROUND((91.94 - 91.04) * 100.0 / 91.04, 2),
        38.18,
        32.60,
        ROUND((38.18 - 32.60) * 100.0 / 32.60, 2)
        
    UNION ALL
    
    SELECT 
        'AI定价',
        '其他区域',
        1,
        81.91,
        86.67,
        ROUND((81.91 - 86.67) * 100.0 / 86.67, 2),
        17.76,
        8.78,
        ROUND((17.76 - 8.78) * 100.0 / 8.78, 2)
        
    UNION ALL
    
    SELECT 
        'AI定价',
        '其他区域',
        2,
        74.55,
        79.55,
        ROUND((74.55 - 79.55) * 100.0 / 79.55, 2),
        9.46,
        5.91,
        ROUND((9.46 - 5.91) * 100.0 / 5.91, 2)
        
    UNION ALL
    
    SELECT 
        'Human定价',
        '浦东省区',
        0,
        55.82,
        45.00,
        ROUND((55.82 - 45.00) * 100.0 / 45.00, 2),
        36.60,
        30.87,
        ROUND((36.60 - 30.87) * 100.0 / 30.87, 2)
        
    UNION ALL
    
    SELECT 
        'Human定价',
        '浦东省区',
        1,
        55.02,
        31.94,
        ROUND((55.02 - 31.94) * 100.0 / 31.94, 2),
        43.83,
        30.43,
        ROUND((43.83 - 30.43) * 100.0 / 30.43, 2)
        
    UNION ALL
    
    SELECT 
        'Human定价',
        '浦东省区',
        2,
        43.59,
        33.33,
        ROUND((43.59 - 33.33) * 100.0 / 33.33, 2),
        24.68,
        14.78,
        ROUND((24.68 - 14.78) * 100.0 / 14.78, 2)
        
    UNION ALL
    
    SELECT 
        'Human定价',
        '其他区域',
        0,
        68.58,
        54.51,
        ROUND((68.58 - 54.51) * 100.0 / 54.51, 2),
        36.68,
        27.70,
        ROUND((36.68 - 27.70) * 100.0 / 27.70, 2)
        
    UNION ALL
    
    SELECT 
        'Human定价',
        '其他区域',
        1,
        54.07,
        43.29,
        ROUND((54.07 - 43.29) * 100.0 / 43.29, 2),
        33.33,
        26.69,
        ROUND((33.33 - 26.69) * 100.0 / 26.69, 2)
        
    UNION ALL
    
    SELECT 
        'Human定价',
        '其他区域',
        2,
        41.78,
        45.83,
        ROUND((41.78 - 45.83) * 100.0 / 45.83, 2),
        17.53,
        18.75,
        ROUND((17.53 - 18.75) * 100.0 / 18.75, 2)
)

SELECT 
    '新实验效果总结报告' AS report_title,
    '2026-06-11至2026-06-17 vs 2026-06-04至2026-06-10' AS comparison_period,
    pricing_type AS 定价类型,
    region AS 区域,
    gap AS 提前天数,
    current_precision AS 实验期准确率,
    base_precision AS 基准期准确率,
    precision_change AS 准确率变化,
    CASE 
        WHEN precision_change > 10 THEN '🌟显著提升'
        WHEN precision_change > 5 THEN '✅明显提升' 
        WHEN precision_change > 0 THEN '📈小幅提升'
        WHEN precision_change < -5 THEN '⚠️明显下降'
        WHEN precision_change < 0 THEN '📉轻微下降'
        ELSE '➡️持平'
    END AS 准确率效果,
    current_recall AS 实验期召回率,
    base_recall AS 基准期召回率,
    recall_change AS 召回率变化,
    CASE 
        WHEN recall_change > 10 THEN '🌟显著提升'
        WHEN recall_change > 5 THEN '✅明显提升' 
        WHEN recall_change > 0 THEN '📈小幅提升'
        WHEN recall_change < -5 THEN '⚠️明显下降'
        WHEN recall_change < 0 THEN '📉轻微下降'
        ELSE '➡️持平'
    END AS 召回率效果,
    CASE 
        WHEN (precision_change > 5 OR recall_change > 5) THEN '🏆优秀'
        WHEN (precision_change > 0 AND recall_change > 0) THEN '✅良好'
        WHEN (precision_change > 0 OR recall_change > 0) THEN '👍改善'
        ELSE '⚠️需优化'
    END AS 综合评价
FROM experiment_summary
ORDER BY 
    CASE WHEN region = '浦东省区' THEN 1 ELSE 2 END,
    CASE WHEN pricing_type = 'Human定价' THEN 1 ELSE 2 END,
    gap;