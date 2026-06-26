-- 预测值MAE对比分析脚本
-- 对比v2版本和v2_1版本预测值的MAE，包含整体和上海酒店的对比
-- 预测值 = occ_cur_htl + occ_rtd_htl_pickup_pred
-- 真实值 = occ_l0d_htl (当天_酒店_出租率)

SELECT 
comparison_type, model_version, remain_hr
,AVG(mae_value) AS mae_value
,AVG(sample_count) AS sample_count
from
(
-- 第一部分：整体MAE对比（所有酒店）
SELECT
    '整体对比' AS comparison_type,
    'v2_1版本' AS model_version,
    bizday,
    pred.remain_hr,
    COUNT(*) AS sample_count,
    AVG(ABS((CAST(pred.occ_cur_htl AS DOUBLE) + CAST(pred.occ_rtd_htl_pickup_pred AS DOUBLE)) - CAST(pred.occ_l0d_htl AS DOUBLE))) AS mae_value
FROM algo_workspace_stand.ads_pricing_hotel_feat_chronos_pred_result_d_v2 pred
WHERE pred.pt >= '2026-01-01' AND pred.pt <= '2026-06-03'
AND pred.remain_hr IN (24,48,72)
GROUP BY bizday,pred.remain_hr

UNION ALL

SELECT
    '整体对比' AS comparison_type,
    'v2版本' AS model_version,
    bizday,
    pred.remain_hr,
    COUNT(*) AS sample_count,
    AVG(ABS((CAST(pred.occ_cur_htl AS DOUBLE) + CAST(pred.occ_rtd_htl_pickup_pred AS DOUBLE)) - CAST(pred.occ_l0d_htl AS DOUBLE))) AS mae_value
FROM algo_workspace_stand.ads_pricing_hotel_feat_chronos_pred_result_d pred
WHERE pred.pt >= '2026-01-01' AND pred.pt <= '2026-06-03'
AND pred.remain_hr IN (24,48,72)
GROUP BY pred.remain_hr,bizday

UNION ALL

-- 第二部分：上海酒店MAE对比
SELECT
    '上海酒店对比' AS comparison_type,
    'v2_1版本' AS model_version,
    bizday,
    pred.remain_hr,
    COUNT(*) AS sample_count,
    AVG(ABS((CAST(pred.occ_cur_htl AS DOUBLE) + CAST(pred.occ_rtd_htl_pickup_pred AS DOUBLE)) - CAST(pred.occ_l0d_htl AS DOUBLE))) AS mae_value
FROM algo_workspace_stand.ads_pricing_hotel_feat_chronos_pred_result_d_v2 pred
WHERE pred.pt >= '2026-01-01' AND pred.pt <= '2026-06-03'
AND pred.remain_hr IN (24,48,72)
AND pred.hotel_id IN (
    SELECT hotelno AS hotel_id
    FROM hz_dw_dwd.dim_hb_com_hotel_df
    WHERE pt = '2026-06-11'
    AND hotelstateid = 1
    AND isinternational = 0
    AND province = '上海市'
)
GROUP BY pred.remain_hr,bizday

UNION ALL

SELECT
    '上海酒店对比' AS comparison_type,
    'v2版本' AS model_version,
    bizday,
    pred.remain_hr,
    COUNT(*) AS sample_count,
    AVG(ABS((CAST(pred.occ_cur_htl AS DOUBLE) + CAST(pred.occ_rtd_htl_pickup_pred AS DOUBLE)) - CAST(pred.occ_l0d_htl AS DOUBLE))) AS mae_value
FROM algo_workspace_stand.ads_pricing_hotel_feat_chronos_pred_result_d pred
WHERE pred.pt >= '2026-01-01' AND pred.pt <= '2026-06-03'
AND pred.remain_hr IN (24,48,72)
AND pred.hotel_id IN (
    SELECT hotelno AS hotel_id
    FROM hz_dw_dwd.dim_hb_com_hotel_df
    WHERE pt = '2026-06-11'
    AND hotelstateid = 1
    AND isinternational = 0
    AND province = '上海市'
)
GROUP BY pred.remain_hr ,bizday
) a GROUP BY comparison_type, model_version, remain_hr
ORDER BY comparison_type, model_version, remain_hr;