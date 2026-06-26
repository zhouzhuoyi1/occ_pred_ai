--@exclude_input=hz_dw_dwd.dim_hb_com_hotel_df
-- =====================================================
-- 酒店历史事件特征序列生成SQL（UV、点击、转化相关）
-- 使用WITH方法 + 窗口函数生成全局有序序列
-- MaxCompute兼容语法
-- =====================================================

WITH
-- =====================================================
-- Step 1: 基础数据关联（今日数据 + 维度表）
-- =====================================================
base_data AS (
    SELECT
        a.hotel_id,
        a.bizday,
        a.weekday,
        a.remain_hr,
        a.exp_uv_l3dtr_htl_hr_sum,
        a.clk_uv_l3dtr_htl_hr_sum,
        a.exp_uv_ord_prob_l3dtr_htl_hr_sum,
        a.clk_uv_ord_prob_l3dtr_htl_hr_sum,
        b.cityno,
        b.trade_area_code,
        b.innerlevelcode
    FROM (
             SELECT
                 hotel_id,
                 bizday,
                 remain_hr,
                 0 AS weekday,
                 exp_uv_l3dtr_htl_hr_sum,
                 clk_uv_l3dtr_htl_hr_sum,
                 exp_uv_ord_prob_l3dtr_htl_hr_sum,
                 clk_uv_ord_prob_l3dtr_htl_hr_sum
             FROM algo_workspace_stand.dws_traf_pricing_htl_all_fea_3d_d
             WHERE pt = '${p1d}'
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
-- Step 2: 酒店维度：带行号（按remain_hr降序）
-- =====================================================
hotel_ranked AS (
    SELECT
        hotel_id,
        bizday,
        remain_hr,
        ROUND(exp_uv_l3dtr_htl_hr_sum, 6) AS exp_uv_l3dtr_htl_hr_sum,
        ROUND(clk_uv_l3dtr_htl_hr_sum, 6) AS clk_uv_l3dtr_htl_hr_sum,
        ROUND(exp_uv_ord_prob_l3dtr_htl_hr_sum, 6) AS exp_uv_ord_prob_l3dtr_htl_hr_sum,
        ROUND(clk_uv_ord_prob_l3dtr_htl_hr_sum, 6) AS clk_uv_ord_prob_l3dtr_htl_hr_sum,
        ROW_NUMBER() OVER (PARTITION BY hotel_id, bizday ORDER BY remain_hr ASC) AS rn
    FROM base_data
),

-- =====================================================
-- Step 3: 城市维度聚合 + 行号
-- =====================================================
city_agg AS (
    SELECT
        cityno,
        bizday,
        remain_hr,
        AVG(exp_uv_l3dtr_htl_hr_sum) AS exp_uv_l3dtr_htl_hr_sum,
        AVG(clk_uv_l3dtr_htl_hr_sum) AS clk_uv_l3dtr_htl_hr_sum,
        AVG(exp_uv_ord_prob_l3dtr_htl_hr_sum) AS exp_uv_ord_prob_l3dtr_htl_hr_sum,
        AVG(clk_uv_ord_prob_l3dtr_htl_hr_sum) AS clk_uv_ord_prob_l3dtr_htl_hr_sum
    FROM base_data
    WHERE cityno IS NOT NULL
    GROUP BY cityno, bizday, remain_hr
),

city_ranked AS (
    SELECT
        cityno,
        bizday,
        remain_hr,
        ROUND(exp_uv_l3dtr_htl_hr_sum, 6) AS exp_uv_l3dtr_htl_hr_sum,
        ROUND(clk_uv_l3dtr_htl_hr_sum, 6) AS clk_uv_l3dtr_htl_hr_sum,
        ROUND(exp_uv_ord_prob_l3dtr_htl_hr_sum, 6) AS exp_uv_ord_prob_l3dtr_htl_hr_sum,
        ROUND(clk_uv_ord_prob_l3dtr_htl_hr_sum, 6) AS clk_uv_ord_prob_l3dtr_htl_hr_sum,
        ROW_NUMBER() OVER (PARTITION BY cityno, bizday ORDER BY remain_hr ASC) AS rn
    FROM city_agg
),

-- =====================================================
-- Step 4: 商圈维度聚合 + 行号
-- =====================================================
trade_agg AS (
    SELECT
        cityno,
        trade_area_code,
        bizday,
        remain_hr,
        AVG(exp_uv_l3dtr_htl_hr_sum) AS exp_uv_l3dtr_htl_hr_sum,
        AVG(clk_uv_l3dtr_htl_hr_sum) AS clk_uv_l3dtr_htl_hr_sum,
        AVG(exp_uv_ord_prob_l3dtr_htl_hr_sum) AS exp_uv_ord_prob_l3dtr_htl_hr_sum,
        AVG(clk_uv_ord_prob_l3dtr_htl_hr_sum) AS clk_uv_ord_prob_l3dtr_htl_hr_sum
    FROM base_data
    WHERE cityno IS NOT NULL
      AND trade_area_code IS NOT NULL
    GROUP BY cityno, trade_area_code, bizday, remain_hr
),

trade_ranked AS (
    SELECT
        cityno,
        trade_area_code,
        bizday,
        remain_hr,
        ROUND(exp_uv_l3dtr_htl_hr_sum, 6) AS exp_uv_l3dtr_htl_hr_sum,
        ROUND(clk_uv_l3dtr_htl_hr_sum, 6) AS clk_uv_l3dtr_htl_hr_sum,
        ROUND(exp_uv_ord_prob_l3dtr_htl_hr_sum, 6) AS exp_uv_ord_prob_l3dtr_htl_hr_sum,
        ROUND(clk_uv_ord_prob_l3dtr_htl_hr_sum, 6) AS clk_uv_ord_prob_l3dtr_htl_hr_sum,
        ROW_NUMBER() OVER (PARTITION BY cityno, trade_area_code, bizday ORDER BY remain_hr ASC) AS rn
    FROM trade_agg
),

-- =====================================================
-- Step 5: 城市+档次维度聚合 + 行号
-- =====================================================
city_level_agg AS (
    SELECT
        cityno,
        innerlevelcode,
        bizday,
        remain_hr,
        AVG(exp_uv_l3dtr_htl_hr_sum) AS exp_uv_l3dtr_htl_hr_sum,
        AVG(clk_uv_l3dtr_htl_hr_sum) AS clk_uv_l3dtr_htl_hr_sum,
        AVG(exp_uv_ord_prob_l3dtr_htl_hr_sum) AS exp_uv_ord_prob_l3dtr_htl_hr_sum,
        AVG(clk_uv_ord_prob_l3dtr_htl_hr_sum) AS clk_uv_ord_prob_l3dtr_htl_hr_sum
    FROM base_data
    WHERE cityno IS NOT NULL
      AND innerlevelcode IS NOT NULL
    GROUP BY cityno, innerlevelcode, bizday, remain_hr
),

city_level_ranked AS (
    SELECT
        cityno,
        innerlevelcode,
        bizday,
        remain_hr,
        ROUND(exp_uv_l3dtr_htl_hr_sum, 6) AS exp_uv_l3dtr_htl_hr_sum,
        ROUND(clk_uv_l3dtr_htl_hr_sum, 6) AS clk_uv_l3dtr_htl_hr_sum,
        ROUND(exp_uv_ord_prob_l3dtr_htl_hr_sum, 6) AS exp_uv_ord_prob_l3dtr_htl_hr_sum,
        ROUND(clk_uv_ord_prob_l3dtr_htl_hr_sum, 6) AS clk_uv_ord_prob_l3dtr_htl_hr_sum,
        ROW_NUMBER() OVER (PARTITION BY cityno, innerlevelcode, bizday ORDER BY remain_hr ASC) AS rn
    FROM city_level_agg
),

-- =====================================================
-- Step 6: 商圈+档次维度聚合 + 行号
-- =====================================================
trade_level_agg AS (
    SELECT
        cityno,
        trade_area_code,
        innerlevelcode,
        bizday,
        remain_hr,
        AVG(exp_uv_l3dtr_htl_hr_sum) AS exp_uv_l3dtr_htl_hr_sum,
        AVG(clk_uv_l3dtr_htl_hr_sum) AS clk_uv_l3dtr_htl_hr_sum,
        AVG(exp_uv_ord_prob_l3dtr_htl_hr_sum) AS exp_uv_ord_prob_l3dtr_htl_hr_sum,
        AVG(clk_uv_ord_prob_l3dtr_htl_hr_sum) AS clk_uv_ord_prob_l3dtr_htl_hr_sum
    FROM base_data
    WHERE cityno IS NOT NULL
      AND trade_area_code IS NOT NULL
      AND innerlevelcode IS NOT NULL
    GROUP BY cityno, trade_area_code, innerlevelcode, bizday, remain_hr
),

trade_level_ranked AS (
    SELECT
        cityno,
        trade_area_code,
        innerlevelcode,
        bizday,
        remain_hr,
        ROUND(exp_uv_l3dtr_htl_hr_sum, 6) AS exp_uv_l3dtr_htl_hr_sum,
        ROUND(clk_uv_l3dtr_htl_hr_sum, 6) AS clk_uv_l3dtr_htl_hr_sum,
        ROUND(exp_uv_ord_prob_l3dtr_htl_hr_sum, 6) AS exp_uv_ord_prob_l3dtr_htl_hr_sum,
        ROUND(clk_uv_ord_prob_l3dtr_htl_hr_sum, 6) AS clk_uv_ord_prob_l3dtr_htl_hr_sum,
        ROW_NUMBER() OVER (PARTITION BY cityno, trade_area_code, innerlevelcode, bizday ORDER BY remain_hr ASC) AS rn
    FROM trade_level_agg
),

-- =====================================================
-- Step 7: 酒店自身序列
-- =====================================================
hotel_seq AS (
    SELECT
        hotel_id,
        bizday,
        MAX(RM_SEQ) AS remain_hr_96h_seq,
        MAX(TS_SEQ) AS remain_hr_ts_96h_seq,
        MAX(EXP_UV_SEQ) AS exp_uv_l3dtr_htl_hr_sum_96h_seq,
        MAX(CLK_UV_SEQ) AS clk_uv_l3dtr_htl_hr_sum_96h_seq,
        MAX(EXP_PROB_SEQ) AS exp_uv_ord_prob_l3dtr_htl_hr_sum_96h_seq,
        MAX(CLK_PROB_SEQ) AS clk_uv_ord_prob_l3dtr_htl_hr_sum_96h_seq
    FROM (
             SELECT
                 hotel_id,
                 bizday,
                 rn,
                 remain_hr,
                 CONCAT_WS(';', COLLECT_LIST(CAST(remain_hr AS STRING)) OVER (PARTITION BY hotel_id, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS RM_SEQ,
                 CONCAT_WS(';', COLLECT_LIST(CAST((UNIX_TIMESTAMP(TO_DATE(bizday, 'yyyy-MM-dd')) + (24 - CAST(remain_hr AS BIGINT)) * 3600) AS STRING)) OVER (PARTITION BY hotel_id, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS TS_SEQ,
                 CONCAT_WS(';', COLLECT_LIST(CAST(exp_uv_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY hotel_id, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS EXP_UV_SEQ,
                 CONCAT_WS(';', COLLECT_LIST(CAST(clk_uv_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY hotel_id, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS CLK_UV_SEQ,
                 CONCAT_WS(';', COLLECT_LIST(CAST(exp_uv_ord_prob_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY hotel_id, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS EXP_PROB_SEQ,
                 CONCAT_WS(';', COLLECT_LIST(CAST(clk_uv_ord_prob_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY hotel_id, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS CLK_PROB_SEQ
             FROM hotel_ranked
         ) t
    WHERE rn = 1
      AND size(split(RM_SEQ, ';')) = 97
GROUP BY hotel_id, bizday
    ),

-- =====================================================
-- Step 8: 城市维度序列
-- =====================================================
    city_seq AS (
SELECT
    cityno,
    bizday,
    MAX(RM_SEQ) AS remain_hr_96h_seq,
    MAX(TS_SEQ) AS remain_hr_ts_96h_seq,
    MAX(EXP_UV_SEQ) AS exp_uv_l3dtr_htl_hr_sum_city_96h_seq,
    MAX(CLK_UV_SEQ) AS clk_uv_l3dtr_htl_hr_sum_city_96h_seq,
    MAX(EXP_PROB_SEQ) AS exp_uv_ord_prob_l3dtr_htl_hr_sum_city_96h_seq,
    MAX(CLK_PROB_SEQ) AS clk_uv_ord_prob_l3dtr_htl_hr_sum_city_96h_seq
FROM (
    SELECT
    cityno,
    bizday,
    rn,
    remain_hr,
    CONCAT_WS(';', COLLECT_LIST(CAST(remain_hr AS STRING)) OVER (PARTITION BY cityno, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS RM_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST((UNIX_TIMESTAMP(TO_DATE(bizday, 'yyyy-MM-dd')) + (24 - CAST(remain_hr AS BIGINT)) * 3600) AS STRING)) OVER (PARTITION BY cityno, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS TS_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(exp_uv_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS EXP_UV_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(clk_uv_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS CLK_UV_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(exp_uv_ord_prob_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS EXP_PROB_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(clk_uv_ord_prob_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS CLK_PROB_SEQ
    FROM city_ranked
    ) t
WHERE rn = 1
  AND size(split(RM_SEQ, ';')) = 97
GROUP BY cityno, bizday
    ),

-- =====================================================
-- Step 9: 商圈维度序列
-- =====================================================
    trade_seq AS (
SELECT
    cityno,
    trade_area_code,
    bizday,
    MAX(RM_SEQ) AS remain_hr_96h_seq,
    MAX(TS_SEQ) AS remain_hr_ts_96h_seq,
    MAX(EXP_UV_SEQ) AS exp_uv_l3dtr_htl_hr_sum_area_96h_seq,
    MAX(CLK_UV_SEQ) AS clk_uv_l3dtr_htl_hr_sum_area_96h_seq,
    MAX(EXP_PROB_SEQ) AS exp_uv_ord_prob_l3dtr_htl_hr_sum_area_96h_seq,
    MAX(CLK_PROB_SEQ) AS clk_uv_ord_prob_l3dtr_htl_hr_sum_area_96h_seq
FROM (
    SELECT
    cityno,
    trade_area_code,
    bizday,
    rn,
    remain_hr,
    CONCAT_WS(';', COLLECT_LIST(CAST(remain_hr AS STRING)) OVER (PARTITION BY cityno, trade_area_code, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS RM_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST((UNIX_TIMESTAMP(TO_DATE(bizday, 'yyyy-MM-dd')) + (24 - CAST(remain_hr AS BIGINT)) * 3600) AS STRING)) OVER (PARTITION BY cityno, trade_area_code, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS TS_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(exp_uv_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, trade_area_code, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS EXP_UV_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(clk_uv_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, trade_area_code, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS CLK_UV_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(exp_uv_ord_prob_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, trade_area_code, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS EXP_PROB_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(clk_uv_ord_prob_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, trade_area_code, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS CLK_PROB_SEQ
    FROM trade_ranked
    ) t
WHERE rn = 1
  AND size(split(RM_SEQ, ';')) = 97
GROUP BY cityno, trade_area_code, bizday
    ),

-- =====================================================
-- Step 10: 城市+档次维度序列
-- =====================================================
    city_level_seq AS (
SELECT
    cityno,
    innerlevelcode,
    bizday,
    MAX(RM_SEQ) AS remain_hr_96h_seq,
    MAX(TS_SEQ) AS remain_hr_ts_96h_seq,
    MAX(EXP_UV_SEQ) AS exp_uv_l3dtr_htl_hr_sum_city_brandlevel_96h_seq,
    MAX(CLK_UV_SEQ) AS clk_uv_l3dtr_htl_hr_sum_city_brandlevel_96h_seq,
    MAX(EXP_PROB_SEQ) AS exp_uv_ord_prob_l3dtr_htl_hr_sum_city_brandlevel_96h_seq,
    MAX(CLK_PROB_SEQ) AS clk_uv_ord_prob_l3dtr_htl_hr_sum_city_brandlevel_96h_seq
FROM (
    SELECT
    cityno,
    innerlevelcode,
    bizday,
    rn,
    remain_hr,
    CONCAT_WS(';', COLLECT_LIST(CAST(remain_hr AS STRING)) OVER (PARTITION BY cityno, innerlevelcode, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS RM_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST((UNIX_TIMESTAMP(TO_DATE(bizday, 'yyyy-MM-dd')) + (24 - CAST(remain_hr AS BIGINT)) * 3600) AS STRING)) OVER (PARTITION BY cityno, innerlevelcode, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS TS_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(exp_uv_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, innerlevelcode, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS EXP_UV_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(clk_uv_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, innerlevelcode, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS CLK_UV_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(exp_uv_ord_prob_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, innerlevelcode, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS EXP_PROB_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(clk_uv_ord_prob_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, innerlevelcode, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS CLK_PROB_SEQ
    FROM city_level_ranked
    ) t
WHERE rn = 1
  AND size(split(RM_SEQ, ';')) = 97
GROUP BY cityno, innerlevelcode, bizday
    ),

-- =====================================================
-- Step 11: 商圈+档次维度序列
-- =====================================================
    trade_level_seq AS (
SELECT
    cityno,
    trade_area_code,
    innerlevelcode,
    bizday,
    MAX(RM_SEQ) AS remain_hr_96h_seq,
    MAX(TS_SEQ) AS remain_hr_ts_96h_seq,
    MAX(EXP_UV_SEQ) AS exp_uv_l3dtr_htl_hr_sum_area_brandlevel_96h_seq,
    MAX(CLK_UV_SEQ) AS clk_uv_l3dtr_htl_hr_sum_area_brandlevel_96h_seq,
    MAX(EXP_PROB_SEQ) AS exp_uv_ord_prob_l3dtr_htl_hr_sum_area_brandlevel_96h_seq,
    MAX(CLK_PROB_SEQ) AS clk_uv_ord_prob_l3dtr_htl_hr_sum_area_brandlevel_96h_seq
FROM (
    SELECT
    cityno,
    trade_area_code,
    innerlevelcode,
    bizday,
    rn,
    remain_hr,
    CONCAT_WS(';', COLLECT_LIST(CAST(remain_hr AS STRING)) OVER (PARTITION BY cityno, trade_area_code, innerlevelcode, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS RM_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST((UNIX_TIMESTAMP(TO_DATE(bizday, 'yyyy-MM-dd')) + (24 - CAST(remain_hr AS BIGINT)) * 3600) AS STRING)) OVER (PARTITION BY cityno, trade_area_code, innerlevelcode, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS TS_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(exp_uv_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, trade_area_code, innerlevelcode, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS EXP_UV_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(clk_uv_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, trade_area_code, innerlevelcode, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS CLK_UV_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(exp_uv_ord_prob_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, trade_area_code, innerlevelcode, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS EXP_PROB_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(clk_uv_ord_prob_l3dtr_htl_hr_sum AS STRING)) OVER (PARTITION BY cityno, trade_area_code, innerlevelcode, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS CLK_PROB_SEQ
    FROM trade_level_ranked
    ) t
WHERE rn = 1
  AND size(split(RM_SEQ, ';')) = 97
GROUP BY cityno, trade_area_code, innerlevelcode, bizday
    )

-- =====================================================
-- Step 12: 关联各维度序列到酒店粒度
-- =====================================================
INSERT OVERWRITE TABLE dws_traf_pricing_htl_event_seq_3d_1h_d PARTITION(pt)
SELECT
    b.hotel_id,
    b.bizday,
    b.cityno,
    b.trade_area_code AS areano,
    b.innerlevelcode as hotel_inner_grade_id,

    -- 剩余小时数序列和时间戳序列
    h.remain_hr_96h_seq AS remain_hr_96h_seq,
    h.remain_hr_ts_96h_seq AS remain_hr_ts_96h_seq,

    -- 酒店自身序列
    h.exp_uv_l3dtr_htl_hr_sum_96h_seq AS exp_uv_l3dtr_htl_hr_sum_96h_seq,
    h.clk_uv_l3dtr_htl_hr_sum_96h_seq AS clk_uv_l3dtr_htl_hr_sum_96h_seq,
    h.exp_uv_ord_prob_l3dtr_htl_hr_sum_96h_seq AS exp_uv_ord_prob_l3dtr_htl_hr_sum_96h_seq,
    h.clk_uv_ord_prob_l3dtr_htl_hr_sum_96h_seq AS clk_uv_ord_prob_l3dtr_htl_hr_sum_96h_seq,

    -- 城市维度序列
    c.exp_uv_l3dtr_htl_hr_sum_city_96h_seq AS exp_uv_l3dtr_htl_hr_sum_city_96h_seq,
    c.clk_uv_l3dtr_htl_hr_sum_city_96h_seq AS clk_uv_l3dtr_htl_hr_sum_city_96h_seq,
    c.exp_uv_ord_prob_l3dtr_htl_hr_sum_city_96h_seq AS exp_uv_ord_prob_l3dtr_htl_hr_sum_city_96h_seq,
    c.clk_uv_ord_prob_l3dtr_htl_hr_sum_city_96h_seq AS clk_uv_ord_prob_l3dtr_htl_hr_sum_city_96h_seq,

    -- 区域维度序列
    t.exp_uv_l3dtr_htl_hr_sum_area_96h_seq AS exp_uv_l3dtr_htl_hr_sum_area_96h_seq,
    t.clk_uv_l3dtr_htl_hr_sum_area_96h_seq AS clk_uv_l3dtr_htl_hr_sum_area_96h_seq,
    t.exp_uv_ord_prob_l3dtr_htl_hr_sum_area_96h_seq AS exp_uv_ord_prob_l3dtr_htl_hr_sum_area_96h_seq,
    t.clk_uv_ord_prob_l3dtr_htl_hr_sum_area_96h_seq AS clk_uv_ord_prob_l3dtr_htl_hr_sum_area_96h_seq,

    -- 城市+档次维度序列
    cl.exp_uv_l3dtr_htl_hr_sum_city_brandlevel_96h_seq AS exp_uv_l3dtr_htl_hr_sum_city_brandlevel_96h_seq,
    cl.clk_uv_l3dtr_htl_hr_sum_city_brandlevel_96h_seq AS clk_uv_l3dtr_htl_hr_sum_city_brandlevel_96h_seq,
    cl.exp_uv_ord_prob_l3dtr_htl_hr_sum_city_brandlevel_96h_seq AS exp_uv_ord_prob_l3dtr_htl_hr_sum_city_brandlevel_96h_seq,
    cl.clk_uv_ord_prob_l3dtr_htl_hr_sum_city_brandlevel_96h_seq AS clk_uv_ord_prob_l3dtr_htl_hr_sum_city_brandlevel_96h_seq,

    -- 区域+品牌等级维度序列
    tl.exp_uv_l3dtr_htl_hr_sum_area_brandlevel_96h_seq AS exp_uv_l3dtr_htl_hr_sum_area_brandlevel_96h_seq,
    tl.clk_uv_l3dtr_htl_hr_sum_area_brandlevel_96h_seq AS clk_uv_l3dtr_htl_hr_sum_area_brandlevel_96h_seq,
    tl.exp_uv_ord_prob_l3dtr_htl_hr_sum_area_brandlevel_96h_seq AS exp_uv_ord_prob_l3dtr_htl_hr_sum_area_brandlevel_96h_seq,
    tl.clk_uv_ord_prob_l3dtr_htl_hr_sum_area_brandlevel_96h_seq AS clk_uv_ord_prob_l3dtr_htl_hr_sum_area_brandlevel_96h_seq,

    '${p1d}' AS pt
FROM base_data b

         LEFT JOIN hotel_seq h
                   ON b.hotel_id = h.hotel_id
                       AND b.bizday = h.bizday

         LEFT JOIN city_seq c
                   ON b.cityno = c.cityno
                       AND b.bizday = c.bizday

         LEFT JOIN trade_seq t
                   ON b.trade_area_code = t.trade_area_code
                       AND b.cityno = t.cityno
                       AND b.bizday = t.bizday

         LEFT JOIN city_level_seq cl
                   ON b.cityno = cl.cityno
                       AND b.innerlevelcode = cl.innerlevelcode
                       AND b.bizday = cl.bizday

         LEFT JOIN trade_level_seq tl
                   ON b.trade_area_code = tl.trade_area_code
                       AND b.cityno = tl.cityno
                       AND b.innerlevelcode = tl.innerlevelcode
                       AND b.bizday = tl.bizday
WHERE b.remain_hr=0
;
