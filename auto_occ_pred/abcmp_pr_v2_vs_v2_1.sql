-- ============================================================
-- AB对比 P/R 分析 - occ_pred_tft_v2 vs occ_pred_tft_v2_1
-- 日志日期: 20260611-20260615
-- 营业日: 2026-06-12 到 2026-06-16
-- 省份: 上海市
-- 满房阈值: 0.95
-- ============================================================

WITH tab_pred_old AS (
    SELECT
        request_id, hh, mm,
        split(itemid,'@')[0] AS hotel_id,
        split(itemid,'@')[1] AS bizday,
        cast(split(itemid,'@')[2] AS int) AS remain_hr,
        GET_JSON_OBJECT(after, '$.resultValues[2]') AS occ_cur,
        GET_JSON_OBJECT(after, '$.resultValues[7]') AS pred_pickup,
        GET_JSON_OBJECT(after, '$.resultValues[10]') AS occ_final_pred_xgb,
        GET_JSON_OBJECT(after, '$.resultValues[86]') AS occ_pred_rm0
    FROM algo_workspace_stand.easlog_pricing_callback_log
    WHERE ds BETWEEN '20260611' AND '20260615'
      AND module = 'predict'
      AND `model` = 'occ_pred_tft_v2'
      AND request_id RLIKE '^(prod_[0-9]{8}_)?[0-9]+$'
      AND mm = '00'
      AND MINUTE(FROM_UNIXTIME(request_time)) <= 8
)

, tab_pred_new AS (
    SELECT
        request_id, hh, mm,
        split(itemid,'@')[0] AS hotel_id,
        split(itemid,'@')[1] AS bizday,
        cast(split(itemid,'@')[2] AS int) AS remain_hr,
        GET_JSON_OBJECT(after, '$.resultValues[2]') AS occ_cur,
        GET_JSON_OBJECT(after, '$.resultValues[7]') AS pred_pickup,
        GET_JSON_OBJECT(after, '$.resultValues[10]') AS occ_final_pred_xgb,
        GET_JSON_OBJECT(after, '$.resultValues[86]') AS occ_pred_rm0
    FROM algo_workspace_stand.easlog_pricing_callback_log
    WHERE ds BETWEEN '20260611' AND '20260615'
      AND module = 'predict'
      AND `model` = 'occ_pred_tft_v2_1'
      AND request_id like '%prod_20260603_test%'
      AND mm = '00'
      AND MINUTE(FROM_UNIXTIME(request_time)) <= 8
)

, tab_real AS (
    SELECT
        hotel_id,
        bizday,
        occ_cur_htl
    FROM algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d
    WHERE pt BETWEEN '2026-06-12' AND '2026-06-16'
      AND remain_hr = 0
)

, tab_valid AS (
    SELECT
        province,
        hotelno AS hotel_id
    FROM hz_dw_dwd.dim_hb_com_hotel_df
    WHERE pt = '20260615'
      AND hotelstateid = 1
      AND isinternational = 0
      AND province IN ('上海市')
)

, tab_merged AS (
    SELECT
        p_old.hotel_id,
        v.province,
        p_old.bizday,
        p_old.remain_hr,
        -- 老版本预测
        CAST(p_old.occ_pred_rm0 AS DOUBLE) AS rm0_pred_old,
        -- 新版本预测
        CAST(p_new.occ_pred_rm0 AS DOUBLE) AS rm0_pred_new,
        -- 真实值
        r.occ_cur_htl AS occ_real
    FROM tab_pred_old p_old
    INNER JOIN tab_pred_new p_new
        ON p_old.hotel_id = p_new.hotel_id
        AND p_old.bizday = p_new.bizday
        AND p_old.remain_hr = p_new.remain_hr
    LEFT JOIN tab_real r
        ON p_old.hotel_id = r.hotel_id
        AND p_old.bizday = r.bizday
    INNER JOIN tab_valid v
        ON p_old.hotel_id = v.hotel_id
)

, tab_full_flag AS (
    SELECT
        m.*,
        CASE
            WHEN FLOOR(m.remain_hr / 24) = 0 THEN 't0'
            WHEN FLOOR(m.remain_hr / 24) = 1 THEN 't1'
            WHEN FLOOR(m.remain_hr / 24) = 2 THEN 't2'
        END AS t_group,
        CASE WHEN m.occ_real >= 0.95 THEN 1 ELSE 0 END AS real_full_flag,
        CASE WHEN m.rm0_pred_old >= 0.95 THEN 1 ELSE 0 END AS rm0_full_old_flag,
        CASE WHEN m.rm0_pred_new >= 0.95 THEN 1 ELSE 0 END AS rm0_full_new_flag
    FROM tab_merged m
)

, tab_model_flag AS (
    SELECT t_group, province, hotel_id, bizday, 'rm0_old' AS model_name, real_full_flag, rm0_full_old_flag AS pred_full_flag FROM tab_full_flag
    UNION ALL
    SELECT t_group, province, hotel_id, bizday, 'rm0_new' AS model_name, real_full_flag, rm0_full_new_flag AS pred_full_flag FROM tab_full_flag
)

-- 按酒店-营业日去重
, tab_hotel_bizday_flag AS (
    SELECT
        t_group,
        province,
        hotel_id,
        bizday,
        model_name,
        MAX(real_full_flag) AS real_full_flag,
        MAX(pred_full_flag) AS pred_full_flag
    FROM tab_model_flag
    GROUP BY t_group, province, hotel_id, bizday, model_name
)

-- 按bizday聚合
, tab_bizday_agg AS (
    SELECT
        t_group,
        province,
        model_name,
        bizday,
        COUNT(1) AS bizday_cnt,
        SUM(real_full_flag) AS real_full_bizday_cnt,
        SUM(pred_full_flag) AS pred_full_bizday_cnt,
        SUM(CASE WHEN real_full_flag = 1 AND pred_full_flag = 1 THEN 1 ELSE 0 END) AS true_positive_bizday_cnt
    FROM tab_hotel_bizday_flag
    GROUP BY t_group, province, model_name, bizday
)

-- 汇总计算P/R
SELECT
    t_group,
    province,
    model_name,
    SUM(real_full_bizday_cnt) AS real_full_cnt,
    SUM(pred_full_bizday_cnt) AS pred_full_cnt,
    SUM(true_positive_bizday_cnt) AS tp_cnt,
    round(SUM(true_positive_bizday_cnt) / NULLIF(SUM(pred_full_bizday_cnt), 0), 4) AS precision,
    round(SUM(true_positive_bizday_cnt) / NULLIF(SUM(real_full_bizday_cnt), 0), 4) AS recall,
    round(2.0 * SUM(true_positive_bizday_cnt) / NULLIF(SUM(pred_full_bizday_cnt) + SUM(real_full_bizday_cnt), 0), 4) AS f1
FROM tab_bizday_agg
GROUP BY t_group, province, model_name
ORDER BY t_group, province, model_name;
