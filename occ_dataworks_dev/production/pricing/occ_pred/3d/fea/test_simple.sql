-- 测试简单查询
SELECT
    '整体对比' AS comparison_type,
    'v2版本' AS model_version,
    pred.remain_hr,
    COUNT(*) AS sample_count,
    AVG(ABS((CAST(pred.occ_cur_htl AS DOUBLE) + CAST(pred.occ_rtd_htl_pickup_pred AS DOUBLE)) - CAST(pred.occ_l0d_htl AS DOUBLE))) AS mae_value
FROM algo_workspace_stand.ads_pricing_hotel_feat_chronos_pred_result_d_v2 pred
WHERE pred.pt >= '2026-04-01' AND pred.pt <= '2026-06-01'
AND pred.remain_hr IN (24,48,72)
GROUP BY pred.remain_hr;