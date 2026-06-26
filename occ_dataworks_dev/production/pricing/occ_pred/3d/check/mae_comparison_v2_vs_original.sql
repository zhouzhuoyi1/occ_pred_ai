-- 对比 v2 版本和原始版本的预测 MAE
-- 表1: ads_pricing_hotel_feat_chronos_pred_result_d_v2 (v2版本)
-- 表2: ads_pricing_hotel_feat_chronos_pred_result_d (原始版本)

WITH tab_v2 AS 
(
    SELECT  bizday
            ,remain_hr
            ,hotel_id
            ,CAST(occ_l0d_htl AS DOUBLE) AS real_occ
            ,CAST(occ_cur_htl AS DOUBLE) + CAST(occ_rtd_htl_pickup_pred AS DOUBLE) AS chronos_pred
    FROM    
    algo_workspace_stand.ads_pricing_hotel_feat_chronos_pred_result_d_v2
    WHERE   pt BETWEEN '2026-06-01' AND '2026-06-20'
    AND     remain_hr IN (24, 48, 72)
)
,tab_original AS 
(
    SELECT  bizday
            ,remain_hr
            ,hotel_id
            ,CAST(occ_l0d_htl AS DOUBLE) AS real_occ
            ,CAST(occ_cur_htl AS DOUBLE) + CAST(occ_rtd_htl_pickup_pred AS DOUBLE) AS chronos_pred
    FROM    
--     algo_workspace_stand.ads_pricing_hotel_feat_chronos_pred_result_d
    -- algo_workspace_stand.ads_pricing_hotel_feat_chronos_pred_result_d_v2
    algo_workspace_stand.ads_pricing_hotel_feat_chronos_pred_result_version_d
    WHERE   pt BETWEEN '2026-06-01' AND '2026-06-20'
    and version_str='v20260511_56'
    AND     remain_hr IN (24, 48, 72)
)
,tab_joined AS 
(
    SELECT  v2.bizday
            ,v2.remain_hr
            ,v2.hotel_id
            ,v2.real_occ
            ,v2.chronos_pred AS v2_pred
            ,orig.chronos_pred AS original_pred
    FROM    tab_v2 v2
    INNER JOIN tab_original orig
    ON      v2.bizday = orig.bizday
    AND     v2.remain_hr = orig.remain_hr
    AND     v2.hotel_id = orig.hotel_id
)

SELECT  bizday
        ,remain_hr
        ,COUNT(1) AS hotel_cnt
        -- V2 版本指标
        ,AVG(ABS(v2_pred - real_occ)) AS v2_mae

        -- 原始版本指标
        ,AVG(ABS(original_pred - real_occ)) AS original_mae

        -- 对比指标
        ,AVG(ABS(v2_pred - real_occ)) - AVG(ABS(original_pred - real_occ)) AS mae_diff
        ,AVG(ABS(v2_pred - real_occ)) / AVG(ABS(original_pred - real_occ)) AS mae_ratio
        -- 真实值统计
        ,AVG(real_occ) AS real_occ_avg
FROM    tab_joined
GROUP BY bizday, remain_hr
ORDER BY bizday, remain_hr;
