--@exclude_input=hz_dw_dwd.dim_hb_com_hotel_df
-- =====================================================
-- 酒店历史事件特征序列生成SQL（历史同期：过去4周同星期均值）
-- 历史同期定义：过去4周与今天同星期的日期取均值
-- 如今天是2026-04-01，历史同期为2026-03-25, 2026-03-18, 2026-03-11, 2026-03-04
-- MaxCompute兼容语法
-- =====================================================

WITH
-- =====================================================
-- Step 1: 基础数据关联（今日数据 + 历史同期数据）
-- =====================================================
base_data AS (
    SELECT
        a.hotel_id,
        a.bizday,
        a.remain_hr,
        a.exp_uv_l3dtr_htl_hr_sum,
        a.clk_uv_l3dtr_htl_hr_sum,
        a.exp_uv_ord_prob_l3dtr_htl_hr_sum,
        a.clk_uv_ord_prob_l3dtr_htl_hr_sum,
        b.cityno,
        b.trade_area_code,
        b.innerlevelcode
    FROM (
             -- 历史同期数据（过去5周同星期）
             SELECT
                 hotel_id,
                 bizday,
                 remain_hr,
                 exp_uv_l3dtr_htl_hr_sum,
                 clk_uv_l3dtr_htl_hr_sum,
                 exp_uv_ord_prob_l3dtr_htl_hr_sum,
                 clk_uv_ord_prob_l3dtr_htl_hr_sum
             FROM algo_workspace_stand.dws_traf_pricing_htl_all_fea_3d_d
             WHERE pt IN ('${p1d}','${p8d}','${p15d}','${p22d}')
               AND remain_hr BETWEEN 0 AND 96
         ) a
             LEFT JOIN (
        SELECT
            hotelno AS hotel_id,
            cityno,
            trade_area_code,
            innerlevelcode
        FROM hz_dw_dwd.dim_hb_com_hotel_df
        WHERE pt = '${p1d}'
          AND hotelstateid = 1
          AND isinternational = 0
    ) b
                       ON a.hotel_id = b.hotel_id
),

-- =====================================================
-- Step 2: 历史同期数据聚合（按hotel_id, remain_hr取均值）
-- =====================================================
dow_agg AS (
    SELECT
        hotel_id,
        remain_hr,
        ROUND(AVG(exp_uv_l3dtr_htl_hr_sum), 6) AS exp_uv_l3dtr_htl_hr_sum,
        ROUND(AVG(clk_uv_l3dtr_htl_hr_sum), 6) AS clk_uv_l3dtr_htl_hr_sum,
        ROUND(AVG(exp_uv_ord_prob_l3dtr_htl_hr_sum), 6) AS exp_uv_ord_prob_l3dtr_htl_hr_sum,
        ROUND(AVG(clk_uv_ord_prob_l3dtr_htl_hr_sum), 6) AS clk_uv_ord_prob_l3dtr_htl_hr_sum
    FROM base_data
GROUP BY hotel_id, remain_hr
    ),

-- =====================================================
-- Step 3: 历史同期酒店维度：带行号（按remain_hr降序）
-- =====================================================
    dow_hotel_ranked AS (
SELECT
    da.hotel_id,
    '${n6d}' AS bizday,
    da.remain_hr,
    da.exp_uv_l3dtr_htl_hr_sum,
    da.clk_uv_l3dtr_htl_hr_sum,
    da.exp_uv_ord_prob_l3dtr_htl_hr_sum,
    da.clk_uv_ord_prob_l3dtr_htl_hr_sum,
    db.cityno,
    db.trade_area_code,
    db.innerlevelcode,
    ROW_NUMBER() OVER (PARTITION BY da.hotel_id ORDER BY da.remain_hr ASC) AS rn
FROM dow_agg da
    LEFT JOIN (
    SELECT DISTINCT hotel_id, cityno, trade_area_code, innerlevelcode
    FROM base_data
    ) db ON da.hotel_id = db.hotel_id
    ),

    -- =====================================================
-- Step 4: 历史同期城市维度聚合 + 行号
-- =====================================================
    dow_city_agg AS (
SELECT
    cityno,
    remain_hr,
    AVG(exp_uv_l3dtr_htl_hr_sum) AS exp_uv_l3dtr_htl_hr_sum,
    AVG(clk_uv_l3dtr_htl_hr_sum) AS clk_uv_l3dtr_htl_hr_sum,
    AVG(exp_uv_ord_prob_l3dtr_htl_hr_sum) AS exp_uv_ord_prob_l3dtr_htl_hr_sum,
    AVG(clk_uv_ord_prob_l3dtr_htl_hr_sum) AS clk_uv_ord_prob_l3dtr_htl_hr_sum
FROM dow_hotel_ranked
WHERE cityno IS NOT NULL
GROUP BY cityno, remain_hr
    ),

    dow_city_ranked AS (
SELECT
    cityno,
    remain_hr,
    ROUND(exp_uv_l3dtr_htl_hr_sum, 6) AS exp_uv_l3dtr_htl_hr_sum,
    ROUND(clk_uv_l3dtr_htl_hr_sum, 6) AS clk_uv_l3dtr_htl_hr_sum,
    ROUND(exp_uv_ord_prob_l3dtr_htl_hr_sum, 6) AS exp_uv_ord_prob_l3dtr_htl_hr_sum,
    ROUND(clk_uv_ord_prob_l3dtr_htl_hr_sum, 6) AS clk_uv_ord_prob_l3dtr_htl_hr_sum,
    ROW_NUMBER() OVER (PARTITION BY cityno ORDER BY remain_hr ASC) AS rn
FROM dow_city_agg
    ),

-- =====================================================
-- Step 5: 历史同期商圈维度聚合 + 行号
-- =====================================================
    dow_trade_agg AS (
SELECT
    cityno,
    trade_area_code,
    remain_hr,
    AVG(exp_uv_l3dtr_htl_hr_sum) AS exp_uv_l3dtr_htl_hr_sum,
    AVG(clk_uv_l3dtr_htl_hr_sum) AS clk_uv_l3dtr_htl_hr_sum,
    AVG(exp_uv_ord_prob_l3dtr_htl_hr_sum) AS exp_uv_ord_prob_l3dtr_htl_hr_sum,
    AVG(clk_uv_ord_prob_l3dtr_htl_hr_sum) AS clk_uv_ord_prob_l3dtr_htl_hr_sum
FROM dow_hotel_ranked
WHERE cityno IS NOT NULL
  AND trade_area_code IS NOT NULL
GROUP BY cityno, trade_area_code, remain_hr
    ),

    dow_trade_ranked AS (
SELECT
    cityno,
    trade_area_code,
    remain_hr,
    ROUND(exp_uv_l3dtr_htl_hr_sum, 6) AS exp_uv_l3dtr_htl_hr_sum,
    ROUND(clk_uv_l3dtr_htl_hr_sum, 6) AS clk_uv_l3dtr_htl_hr_sum,
    ROUND(exp_uv_ord_prob_l3dtr_htl_hr_sum, 6) AS exp_uv_ord_prob_l3dtr_htl_hr_sum,
    ROUND(clk_uv_ord_prob_l3dtr_htl_hr_sum, 6) AS clk_uv_ord_prob_l3dtr_htl_hr_sum,
    ROW_NUMBER() OVER (PARTITION BY cityno, trade_area_code ORDER BY remain_hr ASC) AS rn
FROM dow_trade_agg
    ),

-- =====================================================
-- Step 6: 历史同期城市+档次维度聚合 + 行号
-- =====================================================
    dow_city_level_agg AS (
SELECT
    cityno,
    innerlevelcode,
    remain_hr,
    AVG(exp_uv_l3dtr_htl_hr_sum) AS exp_uv_l3dtr_htl_hr_sum,
    AVG(clk_uv_l3dtr_htl_hr_sum) AS clk_uv_l3dtr_htl_hr_sum,
    AVG(exp_uv_ord_prob_l3dtr_htl_hr_sum) AS exp_uv_ord_prob_l3dtr_htl_hr_sum,
    AVG(clk_uv_ord_prob_l3dtr_htl_hr_sum) AS clk_uv_ord_prob_l3dtr_htl_hr_sum
FROM dow_hotel_ranked
WHERE cityno IS NOT NULL
  AND innerlevelcode IS NOT NULL
GROUP BY cityno, innerlevelcode, remain_hr
    ),

    dow_city_level_ranked AS (
SELECT
    cityno,
    innerlevelcode,
    remain_hr,
    ROUND(exp_uv_l3dtr_htl_hr_sum, 6) AS exp_uv_l3dtr_htl_hr_sum,
    ROUND(clk_uv_l3dtr_htl_hr_sum, 6) AS clk_uv_l3dtr_htl_hr_sum,
    ROUND(exp_uv_ord_prob_l3dtr_htl_hr_sum, 6) AS exp_uv_ord_prob_l3dtr_htl_hr_sum,
    ROUND(clk_uv_ord_prob_l3dtr_htl_hr_sum, 6) AS clk_uv_ord_prob_l3dtr_htl_hr_sum,
    ROW_NUMBER() OVER (PARTITION BY cityno, innerlevelcode ORDER BY remain_hr ASC) AS rn
FROM dow_city_level_agg
    ),

-- =====================================================
-- Step 7: 历史同期商圈+档次维度聚合 + 行号
-- =====================================================
    dow_trade_level_agg AS (
SELECT
    cityno,
    trade_area_code,
    innerlevelcode,
    remain_hr,
    AVG(exp_uv_l3dtr_htl_hr_sum) AS exp_uv_l3dtr_htl_hr_sum,
    AVG(clk_uv_l3dtr_htl_hr_sum) AS clk_uv_l3dtr_htl_hr_sum,
    AVG(exp_uv_ord_prob_l3dtr_htl_hr_sum) AS exp_uv_ord_prob_l3dtr_htl_hr_sum,
    AVG(clk_uv_ord_prob_l3dtr_htl_hr_sum) AS clk_uv_ord_prob_l3dtr_htl_hr_sum
FROM dow_hotel_ranked
WHERE cityno IS NOT NULL
  AND trade_area_code IS NOT NULL
  AND innerlevelcode IS NOT NULL
GROUP BY cityno, trade_area_code, innerlevelcode, remain_hr
    ),

    dow_trade_level_ranked AS (
SELECT
    cityno,
    trade_area_code,
    innerlevelcode,
    remain_hr,
    ROUND(exp_uv_l3dtr_htl_hr_sum, 6) AS exp_uv_l3dtr_htl_hr_sum,
    ROUND(clk_uv_l3dtr_htl_hr_sum, 6) AS clk_uv_l3dtr_htl_hr_sum,
    ROUND(exp_uv_ord_prob_l3dtr_htl_hr_sum, 6) AS exp_uv_ord_prob_l3dtr_htl_hr_sum,
    ROUND(clk_uv_ord_prob_l3dtr_htl_hr_sum, 6) AS clk_uv_ord_prob_l3dtr_htl_hr_sum,
    ROW_NUMBER() OVER (PARTITION BY cityno, trade_area_code, innerlevelcode ORDER BY remain_hr ASC) AS rn
FROM dow_trade_level_agg
    ),

-- =====================================================
-- Step 8: 历史同期酒店自身序列
-- =====================================================
    dow_hotel_seq AS (
SELECT
    hotel_id,
    bizday,
    MAX(RM_SEQ) AS remain_hr_96h_seq,
    MAX(TS_SEQ) AS remain_hr_ts_96h_seq,
    MAX(EXP_UV_SEQ) AS exp_uv_l3dtr_dow_htl_hr_sum_96h_seq,
    MAX(CLK_UV_SEQ) AS clk_uv_l3dtr_dow_htl_hr_sum_96h_seq,
    MAX(EXP_PROB_SEQ) AS exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq,
    MAX(CLK_PROB_SEQ) AS clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq
FROM (
    SELECT
    hotel_id,
    bizday,
    rn,
    remain_hr,
    CONCAT_WS(';', COLLECT_LIST(CAST(remain_hr AS STRING)) OVER (PARTITION BY hotel_id ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS RM_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST((UNIX_TIMESTAMP(TO_DATE('${n6d}', 'yyyy-MM-dd')) + (24 - CAST(remain_hr AS BIGINT)) * 3600) AS STRING)) OVER (PARTITION BY hotel_id ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS TS_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(exp_uv_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY hotel_id ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS EXP_UV_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(clk_uv_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY hotel_id ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS CLK_UV_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(exp_uv_ord_prob_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY hotel_id ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS EXP_PROB_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(clk_uv_ord_prob_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY hotel_id ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS CLK_PROB_SEQ
    FROM dow_hotel_ranked
    ) t
WHERE rn = 1
  AND size(split(RM_SEQ, ';')) = 97
GROUP BY hotel_id, bizday
    ),

-- =====================================================
-- Step 9: 历史同期城市维度序列
-- =====================================================
    dow_city_seq AS (
SELECT
    cityno,
    MAX(RM_SEQ) AS remain_hr_96h_seq,
    MAX(TS_SEQ) AS remain_hr_ts_96h_seq,
    MAX(EXP_UV_SEQ) AS exp_uv_l3dtr_htl_hr_sum_city_dow_96h_seq,
    MAX(CLK_UV_SEQ) AS clk_uv_l3dtr_htl_hr_sum_city_dow_96h_seq,
    MAX(EXP_PROB_SEQ) AS exp_uv_ord_prob_l3dtr_htl_hr_sum_city_dow_96h_seq,
    MAX(CLK_PROB_SEQ) AS clk_uv_ord_prob_l3dtr_htl_hr_sum_city_dow_96h_seq
FROM (
    SELECT
    cityno,
    rn,
    remain_hr,
    CONCAT_WS(';', COLLECT_LIST(CAST(remain_hr AS STRING)) OVER (PARTITION BY cityno ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS RM_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST((UNIX_TIMESTAMP(TO_DATE('${n6d}', 'yyyy-MM-dd')) + (24 - CAST(remain_hr AS BIGINT)) * 3600) AS STRING)) OVER (PARTITION BY cityno ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS TS_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(exp_uv_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS EXP_UV_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(clk_uv_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS CLK_UV_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(exp_uv_ord_prob_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS EXP_PROB_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(clk_uv_ord_prob_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS CLK_PROB_SEQ
    FROM dow_city_ranked
    ) t
WHERE rn = 1
  AND size(split(RM_SEQ, ';')) = 97
GROUP BY cityno
    ),

-- =====================================================
-- Step 10: 历史同期商圈维度序列
-- =====================================================
    dow_trade_seq AS (
SELECT
    cityno,
    trade_area_code,
    MAX(RM_SEQ) AS remain_hr_96h_seq,
    MAX(TS_SEQ) AS remain_hr_ts_96h_seq,
    MAX(EXP_UV_SEQ) AS exp_uv_l3dtr_dow_htl_hr_sum_area_96h_seq,
    MAX(CLK_UV_SEQ) AS clk_uv_l3dtr_dow_htl_hr_sum_area_96h_seq,
    MAX(EXP_PROB_SEQ) AS exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq,
    MAX(CLK_PROB_SEQ) AS clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq
FROM (
    SELECT
    cityno,
    trade_area_code,
    rn,
    remain_hr,
    CONCAT_WS(';', COLLECT_LIST(CAST(remain_hr AS STRING)) OVER (PARTITION BY cityno, trade_area_code ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS RM_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST((UNIX_TIMESTAMP(TO_DATE('${n6d}', 'yyyy-MM-dd')) + (24 - CAST(remain_hr AS BIGINT)) * 3600) AS STRING)) OVER (PARTITION BY cityno, trade_area_code ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS TS_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(exp_uv_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, trade_area_code ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS EXP_UV_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(clk_uv_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, trade_area_code ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS CLK_UV_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(exp_uv_ord_prob_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, trade_area_code ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS EXP_PROB_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(clk_uv_ord_prob_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, trade_area_code ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS CLK_PROB_SEQ
    FROM dow_trade_ranked
    ) t
WHERE rn = 1
  AND size(split(RM_SEQ, ';')) = 97
GROUP BY cityno, trade_area_code
    ),

-- =====================================================
-- Step 11: 历史同期城市+档次维度序列
-- =====================================================
    dow_city_level_seq AS (
SELECT
    cityno,
    innerlevelcode,
    MAX(RM_SEQ) AS remain_hr_96h_seq,
    MAX(TS_SEQ) AS remain_hr_ts_96h_seq,
    MAX(EXP_UV_SEQ) AS exp_uv_l3dtr_htl_hr_sum_city_brandlevel_dow_96h_seq,
    MAX(CLK_UV_SEQ) AS clk_uv_l3dtr_htl_hr_sum_city_brandlevel_dow_96h_seq,
    MAX(EXP_PROB_SEQ) AS exp_uv_ord_prob_l3dtr_htl_hr_sum_city_brandlevel_dow_96h_seq,
    MAX(CLK_PROB_SEQ) AS clk_uv_ord_prob_l3dtr_htl_hr_sum_city_brandlevel_dow_96h_seq
FROM (
    SELECT
    cityno,
    innerlevelcode,
    rn,
    remain_hr,
    CONCAT_WS(';', COLLECT_LIST(CAST(remain_hr AS STRING)) OVER (PARTITION BY cityno, innerlevelcode ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS RM_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST((UNIX_TIMESTAMP(TO_DATE('${n6d}', 'yyyy-MM-dd')) + (24 - CAST(remain_hr AS BIGINT)) * 3600) AS STRING)) OVER (PARTITION BY cityno, innerlevelcode ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS TS_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(exp_uv_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, innerlevelcode ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS EXP_UV_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(clk_uv_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, innerlevelcode ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS CLK_UV_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(exp_uv_ord_prob_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, innerlevelcode ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS EXP_PROB_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(clk_uv_ord_prob_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, innerlevelcode ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS CLK_PROB_SEQ
    FROM dow_city_level_ranked
    ) t
WHERE rn = 1
  AND size(split(RM_SEQ, ';')) = 97
GROUP BY cityno, innerlevelcode
    ),

-- =====================================================
-- Step 12: 历史同期商圈+档次维度序列
-- =====================================================
    dow_trade_level_seq AS (
SELECT
    cityno,
    trade_area_code,
    innerlevelcode,
    MAX(RM_SEQ) AS remain_hr_96h_seq,
    MAX(TS_SEQ) AS remain_hr_ts_96h_seq,
    MAX(EXP_UV_SEQ) AS exp_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq,
    MAX(CLK_UV_SEQ) AS clk_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq,
    MAX(EXP_PROB_SEQ) AS exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq,
    MAX(CLK_PROB_SEQ) AS clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
FROM (
    SELECT
    cityno,
    trade_area_code,
    innerlevelcode,
    rn,
    remain_hr,
    CONCAT_WS(';', COLLECT_LIST(CAST(remain_hr AS STRING)) OVER (PARTITION BY cityno, trade_area_code, innerlevelcode ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS RM_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST((UNIX_TIMESTAMP(TO_DATE('${n6d}', 'yyyy-MM-dd')) + (24 - CAST(remain_hr AS BIGINT)) * 3600) AS STRING)) OVER (PARTITION BY cityno, trade_area_code, innerlevelcode ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS TS_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(exp_uv_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, trade_area_code, innerlevelcode ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS EXP_UV_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(clk_uv_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, trade_area_code, innerlevelcode ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS CLK_UV_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(exp_uv_ord_prob_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, trade_area_code, innerlevelcode ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS EXP_PROB_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(clk_uv_ord_prob_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, trade_area_code, innerlevelcode ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS CLK_PROB_SEQ
    FROM dow_trade_level_ranked
    ) t
WHERE rn = 1
  AND size(split(RM_SEQ, ';')) = 97
GROUP BY cityno, trade_area_code, innerlevelcode
    ),

-- =====================================================
-- Step 13: 获取酒店基础信息（用于输出）
-- =====================================================
    hotel_base AS (
SELECT DISTINCT
    hotel_id,
    '${n6d}' AS bizday,
    cityno,
    trade_area_code AS areano,
    innerlevelcode
FROM dow_hotel_ranked
    )

-- =====================================================
-- Step 14: 关联各维度序列输出
-- =====================================================
INSERT OVERWRITE TABLE dws_traf_pricing_htl_event_dow_seq_3d_1h_d PARTITION(pt)
SELECT
    h.hotel_id,
    h.bizday,
    h.cityno,
    h.areano,
    h.innerlevelcode as hotel_inner_grade_id,

    -- 历史同期酒店维度序列
    dh.remain_hr_96h_seq AS remain_hr_96h_seq,
    dh.remain_hr_ts_96h_seq AS remain_hr_ts_96h_seq,
    dh.exp_uv_l3dtr_dow_htl_hr_sum_96h_seq AS exp_uv_l3dtr_dow_htl_hr_sum_96h_seq,
    dh.clk_uv_l3dtr_dow_htl_hr_sum_96h_seq AS clk_uv_l3dtr_dow_htl_hr_sum_96h_seq,
    dh.exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq AS exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq,
    dh.clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq AS clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq,

    -- 历史同期城市维度序列
    dc.exp_uv_l3dtr_htl_hr_sum_city_dow_96h_seq AS exp_uv_l3dtr_htl_hr_sum_city_dow_96h_seq,
    dc.clk_uv_l3dtr_htl_hr_sum_city_dow_96h_seq AS clk_uv_l3dtr_htl_hr_sum_city_dow_96h_seq,
    dc.exp_uv_ord_prob_l3dtr_htl_hr_sum_city_dow_96h_seq AS exp_uv_ord_prob_l3dtr_htl_hr_sum_city_dow_96h_seq,
    dc.clk_uv_ord_prob_l3dtr_htl_hr_sum_city_dow_96h_seq AS clk_uv_ord_prob_l3dtr_htl_hr_sum_city_dow_96h_seq,

    -- 历史同期区域维度序列
    dt.exp_uv_l3dtr_dow_htl_hr_sum_area_96h_seq AS exp_uv_l3dtr_dow_htl_hr_sum_area_96h_seq,
    dt.clk_uv_l3dtr_dow_htl_hr_sum_area_96h_seq AS clk_uv_l3dtr_dow_htl_hr_sum_area_96h_seq,
    dt.exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq AS exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq,
    dt.clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq AS clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq,

    -- 历史同期城市+档次维度序列
    dcl.exp_uv_l3dtr_htl_hr_sum_city_brandlevel_dow_96h_seq AS exp_uv_l3dtr_htl_hr_sum_city_brandlevel_dow_96h_seq,
    dcl.clk_uv_l3dtr_htl_hr_sum_city_brandlevel_dow_96h_seq AS clk_uv_l3dtr_htl_hr_sum_city_brandlevel_dow_96h_seq,
    dcl.exp_uv_ord_prob_l3dtr_htl_hr_sum_city_brandlevel_dow_96h_seq AS exp_uv_ord_prob_l3dtr_htl_hr_sum_city_brandlevel_dow_96h_seq,
    dcl.clk_uv_ord_prob_l3dtr_htl_hr_sum_city_brandlevel_dow_96h_seq AS clk_uv_ord_prob_l3dtr_htl_hr_sum_city_brandlevel_dow_96h_seq,

    -- 历史同期区域+品牌等级维度序列
    dtl.exp_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq AS exp_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq,
    dtl.clk_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq AS clk_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq,
    dtl.exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq AS exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq,
    dtl.clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq AS clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq,

    '${n6d}' AS pt
FROM hotel_base h

         LEFT JOIN dow_hotel_seq dh
                   ON h.hotel_id = dh.hotel_id
                       AND h.bizday = dh.bizday

         LEFT JOIN dow_city_seq dc
                   ON h.cityno = dc.cityno

         LEFT JOIN dow_trade_seq dt
                   ON h.cityno = dt.cityno
                       AND h.areano = dt.trade_area_code

         LEFT JOIN dow_city_level_seq dcl
                   ON h.cityno = dcl.cityno
                       AND h.innerlevelcode = dcl.innerlevelcode

         LEFT JOIN dow_trade_level_seq dtl
                   ON h.cityno = dtl.cityno
                       AND h.areano = dtl.trade_area_code
                       AND h.innerlevelcode = dtl.innerlevelcode
;
