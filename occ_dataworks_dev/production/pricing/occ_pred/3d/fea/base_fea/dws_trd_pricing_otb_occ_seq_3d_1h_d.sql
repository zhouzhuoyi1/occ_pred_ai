--@exclude_input=hz_dw_dwd.dim_hb_com_hotel_df
-- =====================================================
-- 酒店OTB/OCC数据序列生成SQL（V3版）
-- 使用WITH方法 + 窗口函数生成全局有序序列
-- MaxCompute兼容语法
-- =====================================================

WITH
-- =====================================================
-- Step 1: 基础数据关联（酒店事实表 + 维度表）
-- =====================================================
base_data AS (
    SELECT
        a.hotel_id,
        a.bizday,
        a.weekday,
        a.remain_hr,
        a.roomcount_cur_htl,
        a.otb_cur_htl,
        a.occ_cur_htl,
        b.cityno,
        b.trade_area_code,
        b.innerlevelcode
    FROM (
             SELECT
                 hotel_id,
                 bizday,
                 weekday,
                 remain_hr,
                 roomcount_cur_htl,
                 otb_cur_htl,
                 occ_cur_htl
             FROM algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d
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
        weekday,
        remain_hr,
        round(roomcount_cur_htl,6) as roomcount_cur_htl,
        round(otb_cur_htl,6) as otb_cur_htl,
        round(occ_cur_htl,6) as occ_cur_htl,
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
        AVG(roomcount_cur_htl) AS roomcount_cur_htl,
        AVG(otb_cur_htl) AS otb_cur_htl,
        AVG(occ_cur_htl) AS occ_cur_htl
    FROM base_data
    WHERE cityno IS NOT NULL
    GROUP BY cityno, bizday, remain_hr
),

city_ranked AS (
    SELECT
        cityno,
        bizday,
        remain_hr,
        round(roomcount_cur_htl,6) as roomcount_cur_htl,
        round(otb_cur_htl,6) as otb_cur_htl,
        round(occ_cur_htl,6) as occ_cur_htl,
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
        AVG(roomcount_cur_htl) AS roomcount_cur_htl,
        AVG(otb_cur_htl) AS otb_cur_htl,
        AVG(occ_cur_htl) AS occ_cur_htl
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
        round(roomcount_cur_htl,6) as roomcount_cur_htl,
        round(otb_cur_htl,6) as otb_cur_htl,
        round(occ_cur_htl,6) as occ_cur_htl,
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
        AVG(roomcount_cur_htl) AS roomcount_cur_htl,
        AVG(otb_cur_htl) AS otb_cur_htl,
        AVG(occ_cur_htl) AS occ_cur_htl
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
        round(roomcount_cur_htl,6) as roomcount_cur_htl,
        round(otb_cur_htl,6) as otb_cur_htl,
        round(occ_cur_htl,6) as occ_cur_htl,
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
        AVG(roomcount_cur_htl) AS roomcount_cur_htl,
        AVG(otb_cur_htl) AS otb_cur_htl,
        AVG(occ_cur_htl) AS occ_cur_htl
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
        round(roomcount_cur_htl,6) as roomcount_cur_htl,
        round(otb_cur_htl,6) as otb_cur_htl,
        round(occ_cur_htl,6) as occ_cur_htl,
        ROW_NUMBER() OVER (PARTITION BY cityno, trade_area_code, innerlevelcode, bizday ORDER BY remain_hr ASC) AS rn
    FROM trade_level_agg
),

-- =====================================================
-- Step 7: 酒店自身序列（使用窗口函数生成序列字符串）
-- =====================================================
hotel_seq AS (
    SELECT
        hotel_id,
        bizday,
        MAX(weekday) AS weekday,
        -- 使用窗口函数按行号排序生成序列，取rn=1的行
        MAX(RM_SEQ) AS remain_hr_96h_seq,
        MAX(TS_SEQ) AS remain_hr_ts_96h_seq,
        MAX(ROOMCOUNT_SEQ) AS roomcount_cur_htl_96h_seq,
        MAX(OTB_SEQ) AS otb_cur_htl_96h_seq,
        MAX(OCC_SEQ) AS occ_cur_htl_96h_seq
    FROM (
             SELECT
                 hotel_id,
                 bizday,
                 weekday,
                 rn,
                 CONCAT_WS(';', COLLECT_LIST(CAST(remain_hr AS STRING))  OVER (PARTITION BY hotel_id, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS RM_SEQ,
                 CONCAT_WS(';', COLLECT_LIST(CAST((UNIX_TIMESTAMP(TO_DATE(bizday, 'yyyy-MM-dd')) + (24 - CAST(remain_hr AS BIGINT)) * 3600) AS STRING)) OVER (PARTITION BY hotel_id, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS TS_SEQ,
                 CONCAT_WS(';', COLLECT_LIST(CAST(roomcount_cur_htl AS STRING))  OVER (PARTITION BY hotel_id, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS ROOMCOUNT_SEQ,
                 CONCAT_WS(';', COLLECT_LIST(CAST(otb_cur_htl AS STRING)) OVER (PARTITION BY hotel_id, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS OTB_SEQ,
                 CONCAT_WS(';', COLLECT_LIST(CAST(occ_cur_htl AS STRING)) OVER (PARTITION BY hotel_id, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS OCC_SEQ
             FROM hotel_ranked
         ) t
    WHERE rn = 1
      AND size(split(RM_SEQ, ';'))=97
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
    MAX(ROOMCOUNT_SEQ) AS roomcount_cur_city_96h_seq,
    MAX(OTB_SEQ) AS otb_cur_city_96h_seq,
    MAX(OCC_SEQ) AS occ_cur_city_96h_seq
FROM (
    SELECT
    cityno,
    bizday,
    rn,
    remain_hr,
    CONCAT_WS(';', COLLECT_LIST(CAST(remain_hr AS STRING))  OVER (PARTITION BY cityno, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS RM_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST((UNIX_TIMESTAMP(TO_DATE(bizday, 'yyyy-MM-dd')) + (24 - CAST(remain_hr AS BIGINT)) * 3600) AS STRING)) OVER (PARTITION BY cityno, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS TS_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(roomcount_cur_htl AS STRING) ) OVER (PARTITION BY cityno, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS ROOMCOUNT_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(otb_cur_htl AS STRING) ) OVER (PARTITION BY cityno, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS OTB_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(occ_cur_htl AS STRING) ) OVER (PARTITION BY cityno, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS OCC_SEQ
    FROM city_ranked
    ) t
WHERE rn = 1
  AND size(split(RM_SEQ, ';'))=97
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
    MAX(ROOMCOUNT_SEQ) AS roomcount_cur_area_96h_seq,
    MAX(OTB_SEQ) AS otb_cur_area_96h_seq,
    MAX(OCC_SEQ) AS occ_cur_area_96h_seq
FROM (
    SELECT
    cityno,
    trade_area_code,
    bizday,
    rn,
    remain_hr,
    CONCAT_WS(';', COLLECT_LIST(CAST(remain_hr AS STRING) ) OVER (PARTITION BY cityno,trade_area_code, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS RM_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST((UNIX_TIMESTAMP(TO_DATE(bizday, 'yyyy-MM-dd')) + (24 - CAST(remain_hr AS BIGINT)) * 3600) AS STRING)) OVER (PARTITION BY cityno,trade_area_code, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS TS_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(roomcount_cur_htl AS STRING) ) OVER (PARTITION BY cityno,trade_area_code, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS ROOMCOUNT_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(otb_cur_htl AS STRING) ) OVER (PARTITION BY cityno,trade_area_code, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS OTB_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(occ_cur_htl AS STRING) ) OVER (PARTITION BY cityno,trade_area_code, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS OCC_SEQ
    FROM trade_ranked
    ) t
WHERE rn = 1
  AND size(split(RM_SEQ, ';'))=97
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
    MAX(ROOMCOUNT_SEQ) AS roomcount_cur_city_brandlevel_96h_seq,
    MAX(OTB_SEQ) AS otb_cur_city_brandlevel_96h_seq,
    MAX(OCC_SEQ) AS occ_cur_city_brandlevel_96h_seq
FROM (
    SELECT
    cityno,
    innerlevelcode,
    bizday,
    rn,
    remain_hr,
    CONCAT_WS(';', COLLECT_LIST(CAST(remain_hr AS STRING) ) OVER (PARTITION BY cityno, innerlevelcode, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS RM_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST((UNIX_TIMESTAMP(TO_DATE(bizday, 'yyyy-MM-dd')) + (24 - CAST(remain_hr AS BIGINT)) * 3600) AS STRING)) OVER (PARTITION BY cityno, innerlevelcode, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS TS_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(roomcount_cur_htl AS STRING) ) OVER (PARTITION BY cityno, innerlevelcode, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS ROOMCOUNT_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(otb_cur_htl AS STRING) ) OVER (PARTITION BY cityno, innerlevelcode, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS OTB_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(occ_cur_htl AS STRING) ) OVER (PARTITION BY cityno, innerlevelcode, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS OCC_SEQ
    FROM city_level_ranked
    ) t
WHERE rn = 1
  AND size(split(RM_SEQ, ';'))=97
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
    MAX(ROOMCOUNT_SEQ) AS roomcount_cur_area_brandlevel_96h_seq,
    MAX(OTB_SEQ) AS otb_cur_area_brandlevel_96h_seq,
    MAX(OCC_SEQ) AS occ_cur_area_brandlevel_96h_seq
FROM (
    SELECT
    cityno,
    trade_area_code,
    innerlevelcode,
    bizday,
    rn,
    remain_hr,
    CONCAT_WS(';', COLLECT_LIST(CAST(remain_hr AS STRING) ) OVER (PARTITION BY cityno,trade_area_code, innerlevelcode, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS RM_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST((UNIX_TIMESTAMP(TO_DATE(bizday, 'yyyy-MM-dd')) + (24 - CAST(remain_hr AS BIGINT)) * 3600) AS STRING)) OVER (PARTITION BY cityno,trade_area_code, innerlevelcode, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS TS_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(roomcount_cur_htl AS STRING) ) OVER (PARTITION BY cityno,trade_area_code, innerlevelcode, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS ROOMCOUNT_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(otb_cur_htl AS STRING) ) OVER (PARTITION BY cityno,trade_area_code, innerlevelcode, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS OTB_SEQ,
    CONCAT_WS(';', COLLECT_LIST(CAST(occ_cur_htl AS STRING) ) OVER (PARTITION BY cityno,trade_area_code, innerlevelcode, bizday ORDER BY rn ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)) AS OCC_SEQ
    FROM trade_level_ranked
    ) t
WHERE rn = 1
  AND size(split(RM_SEQ, ';'))=97
GROUP BY cityno, trade_area_code, innerlevelcode, bizday
    )


-- =====================================================
-- Step 12: 关联各维度序列到酒店粒度
-- =====================================================
INSERT OVERWRITE TABLE dws_trd_pricing_otb_occ_seq_3d_1h_d PARTITION(pt)
SELECT

    b.hotel_id,
    b.bizday,
    b.cityno,
    b.trade_area_code as areano,
    b.innerlevelcode as hotel_inner_grade_id,

    h.remain_hr_96h_seq as remain_hr_96h_seq,
    h.remain_hr_ts_96h_seq as remain_hr_ts_96h_seq,
    h.roomcount_cur_htl_96h_seq as roomcount_cur_htl_96h_seq,
    h.otb_cur_htl_96h_seq as otb_cur_htl_96h_seq,
    h.occ_cur_htl_96h_seq as occ_cur_htl_96h_seq,

    c.roomcount_cur_city_96h_seq as roomcount_cur_city_96h_seq,
    c.otb_cur_city_96h_seq as otb_cur_city_96h_seq,
    c.occ_cur_city_96h_seq as occ_cur_city_96h_seq,

    t.roomcount_cur_area_96h_seq as roomcount_cur_area_96h_seq,
    t.otb_cur_area_96h_seq as otb_cur_area_96h_seq,
    t.occ_cur_area_96h_seq as occ_cur_area_96h_seq,

    cl.roomcount_cur_city_brandlevel_96h_seq as roomcount_cur_city_brandlevel_96h_seq,
    cl.otb_cur_city_brandlevel_96h_seq as otb_cur_city_brandlevel_96h_seq,
    cl.occ_cur_city_brandlevel_96h_seq as occ_cur_city_brandlevel_96h_seq,

    tl.roomcount_cur_area_brandlevel_96h_seq as roomcount_cur_area_brandlevel_96h_seq,
    tl.otb_cur_area_brandlevel_96h_seq as otb_cur_area_brandlevel_96h_seq,
    tl.occ_cur_area_brandlevel_96h_seq as occ_cur_area_brandlevel_96h_seq,

    '${p1d}' as pt
FROM base_data b

         LEFT JOIN hotel_seq h
                   ON  b.hotel_id = h.hotel_id
                       AND b.bizday = h.bizday

         LEFT JOIN city_seq c
                   ON  b.cityno = c.cityno
                       AND b.bizday = c.bizday
    -- AND h.remain_hr_96h_seq = c.remain_hr_96h_seq

         LEFT JOIN trade_seq t
                   ON  b.trade_area_code = t.trade_area_code
                       AND b.cityno = t.cityno
                       AND b.bizday = t.bizday
    -- AND h.remain_hr_96h_seq = t.remain_hr_96h_seq

         LEFT JOIN city_level_seq cl
                   ON  b.cityno = cl.cityno
                       AND b.innerlevelcode = cl.innerlevelcode
                       AND b.bizday = cl.bizday
    -- AND h.remain_hr_96h_seq = cl.remain_hr_96h_seq

         LEFT JOIN trade_level_seq tl
                   ON  b.trade_area_code = tl.trade_area_code
                       and b.cityno = tl.cityno
                       AND b.innerlevelcode = tl.innerlevelcode
                       AND b.bizday = tl.bizday
-- AND h.remain_hr_96h_seq = tl.remain_hr_96h_seq

WHERE b.remain_hr=0
;
