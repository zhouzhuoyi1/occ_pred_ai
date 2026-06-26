-- v2_1 上线效果分析（满房PR）: 不用hotel_id inner join，分别聚合两个模型服务酒店的指标
-- 日期: ds=20260611~20260613, 营业日 bizday=2026-06-12~2026-06-14, 省份=上海市
-- 按t0/t1/t2划分PR，参考online_pr_v2.sql
-- 参数: ${real_occ_hold}=0.95, ${pred_occ_hold}=0.95

WITH tab_pred_v2 AS (
    SELECT
        request_id, hh, mm,
        split(itemid,'@')[0] as hotel_id,
        split(itemid,'@')[1] as bizday,
        cast(split(itemid,'@')[2] as int) as remain_hr,
        GET_JSON_OBJECT(after, '$.resultValues[2]') as occ_cur,
        GET_JSON_OBJECT(after, '$.resultValues[7]') as pred_pickup,
        GET_JSON_OBJECT(after, '$.resultValues[10]') as occ_final_pred_xgb,
        GET_JSON_OBJECT(after, '$.resultValues[86]') as occ_pred_rm0
    FROM algo_workspace_stand.easlog_pricing_callback_log
    WHERE ds BETWEEN '20260611' AND '20260621'
      AND module = 'predict'
    AND `model` = 'occ_pred_tft_v2'
    AND request_id RLIKE '^(prod_[0-9]{8}_)?[0-9]+$'
    -- AND MINUTE(FROM_UNIXTIME(request_time)) <= 8
    -- AND mm = '00'
    )

   ,tab_pred_v21 AS (
SELECT
    request_id, hh, mm,
    split(itemid,'@')[0] as hotel_id,
    split(itemid,'@')[1] as bizday,
    cast(split(itemid,'@')[2] as int) as remain_hr,
    GET_JSON_OBJECT(after, '$.resultValues[2]') as occ_cur,
    GET_JSON_OBJECT(after, '$.resultValues[7]') as pred_pickup,
    GET_JSON_OBJECT(after, '$.resultValues[10]') as occ_final_pred_xgb,
    GET_JSON_OBJECT(after, '$.resultValues[86]') as occ_pred_rm0
FROM algo_workspace_stand.easlog_pricing_callback_log
WHERE ds BETWEEN '20260611' AND '20260621'
  AND module = 'predict'
  AND `model` = 'occ_pred_tft_v2_1'
  AND request_id like '%prod_20260603_test%'
--   AND request_id like '%prod_20260603_%'
--   AND request_id not like '%prod_20260603_test%'
--   AND MINUTE(FROM_UNIXTIME(request_time)) <= 8
--   AND mm = '00'
    )

    ,tab_real AS (
SELECT hotel_id, bizday, occ_cur_htl
FROM algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d
WHERE pt BETWEEN '2026-06-01' AND '2026-06-21'
  AND remain_hr = 0
    )

    ,tab_valid AS (
SELECT province, hotelno AS hotel_id
FROM hz_dw_dwd.dim_hb_com_hotel_df
WHERE pt = '2026-06-11'
  AND hotelstateid = 1
  AND isinternational = 0
  AND province = '上海市'
    )

-- v2 酒店
    ,tab_merged_v2 AS (
SELECT
    'v2' AS model_label,
    p.hotel_id,
    p.bizday,
    p.remain_hr,
    CAST(p.occ_pred_rm0 AS DOUBLE) AS rm0_pred,
    r.occ_cur_htl AS occ_real
FROM tab_pred_v2 p
    INNER JOIN tab_valid v ON p.hotel_id = v.hotel_id
    inner JOIN tab_real r ON p.hotel_id = r.hotel_id AND p.bizday = r.bizday
WHERE p.bizday BETWEEN '2026-06-12' AND '2026-06-21'
    )

-- v2_1 酒店
    ,tab_merged_v21 AS (
SELECT
    'v2_1' AS model_label,
    p.hotel_id,
    p.bizday,
    p.remain_hr,
    CAST(p.occ_pred_rm0 AS DOUBLE) AS rm0_pred,
    r.occ_cur_htl AS occ_real
FROM tab_pred_v21 p
    INNER JOIN tab_valid v ON p.hotel_id = v.hotel_id
    inner JOIN tab_real r ON p.hotel_id = r.hotel_id AND p.bizday = r.bizday
WHERE p.bizday BETWEEN '2026-06-12' AND '2026-06-21'
    )

    ,tab_all_1 AS (
SELECT * FROM tab_merged_v2
UNION ALL
SELECT * FROM tab_merged_v21
    )

    ,tab_all AS (
SELECT a.* FROM tab_all_1 a
inner join
 (select distinct hotel_id from tab_merged_v2) b1 on a.hotel_id=b1.hotel_id
inner join
 (select distinct hotel_id from tab_merged_v21) b2 on a.hotel_id=b2.hotel_id
)


-- 满房标记 + t_group划分
    ,tab_full_flag AS (
SELECT
    model_label,
    hotel_id,
    bizday,
    CASE
        WHEN FLOOR(remain_hr / 24) = 0 THEN 't0'
        WHEN FLOOR(remain_hr / 24) = 1 THEN 't1'
        WHEN FLOOR(remain_hr / 24) = 2 THEN 't2'
    END AS t_group,
    CASE WHEN occ_real >= ${real_occ_hold} THEN 1 ELSE 0 END AS real_full_flag,
    CASE WHEN rm0_pred >= ${pred_occ_hold} THEN 1 ELSE 0 END AS pred_full_flag
FROM tab_all
WHERE occ_real IS NOT NULL
    )

-- 酒店级别去重：同一酒店同一bizday同一t_group取MAX
    ,tab_hotel_bizday_flag AS (
SELECT
    model_label,
    t_group,
    hotel_id,
    bizday,
    MAX(real_full_flag) AS real_full_flag,
    MAX(pred_full_flag) AS pred_full_flag
FROM tab_full_flag
WHERE t_group IS NOT NULL
GROUP BY model_label, t_group, hotel_id, bizday
    )

-- 按bizday先聚合
    ,tab_bizday_agg AS (
SELECT
    model_label,
    t_group,
    bizday,
    COUNT(1) AS hotel_cnt,
    SUM(real_full_flag) AS real_full_cnt,
    SUM(pred_full_flag) AS pred_full_cnt,
    SUM(CASE WHEN real_full_flag = 1 AND pred_full_flag = 1 THEN 1 ELSE 0 END) AS tp_cnt
FROM tab_hotel_bizday_flag
GROUP BY model_label, t_group, bizday
    )

    SELECT  * from tab_bizday_agg;

-- 汇总
SELECT
    model_label,
    t_group,
    SUM(hotel_cnt) AS hotel_cnt,
    SUM(real_full_cnt) AS real_full_cnt,
    SUM(pred_full_cnt) AS pred_full_cnt,
    SUM(tp_cnt) AS tp_cnt,
    round(SUM(tp_cnt) / NULLIF(SUM(pred_full_cnt), 0), 4) AS precision,
    round(SUM(tp_cnt) / NULLIF(SUM(real_full_cnt), 0), 4) AS recall,
    round(2.0 * SUM(tp_cnt) / NULLIF(SUM(pred_full_cnt) + SUM(real_full_cnt), 0), 4) AS f1
FROM tab_bizday_agg
where ((bizday BETWEEN '2026-06-11' AND '2026-06-14') or (bizday BETWEEN '2026-06-19' AND '2026-06-21'))
GROUP BY model_label, t_group
ORDER BY model_label, t_group;
