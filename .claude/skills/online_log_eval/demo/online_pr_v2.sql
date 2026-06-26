WITH tab_pred_v2 AS (
    SELECT
        request_id,hh,mm,
        split(itemid,'@')[0] as hotel_id,
        split(itemid,'@')[1] as bizday,
        cast(split(itemid,'@')[2] as int) as remain_hr,
        GET_JSON_OBJECT(after, '$.resultValues[2]') as occ_cur,
        GET_JSON_OBJECT(after, '$.resultValues[7]') as pred_pickup,
        GET_JSON_OBJECT(after, '$.resultValues[10]') as occ_final_pred_xgb,
        GET_JSON_OBJECT(after, '$.resultValues[86]') as occ_pred_rm0
    FROM algo_workspace_stand.easlog_pricing_callback_log
    WHERE ds BETWEEN '20260601' and '20260608'
      AND module = 'predict'
    AND `model` = 'occ_pred_tft_v2'
    AND request_id RLIKE '^(prod_[0-9]{8}_)?[0-9]+$'
    AND MINUTE(FROM_UNIXTIME(request_time)) <= 8
    AND mm='00'
    )

   ,tab_real AS (
SELECT
    hotel_id,
    bizday,
    occ_cur_htl
FROM algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d
WHERE pt BETWEEN '2026-05-29' and '2026-06-30'
  AND remain_hr=0
    )

    ,tab_valid as (
SELECT
    province,
    hotelno AS hotel_id,
    cityno,
    trade_area_code as areano,
    innerlevelcode as hotel_inner_grade_id,
    brandid as brandid
FROM hz_dw_dwd.dim_hb_com_hotel_df
WHERE pt = '2026-05-31'
  AND hotelstateid = 1
  AND isinternational = 0
  AND province in ('上海市','浙江省')
-- AND province in ('浙江省')

    )

    ,tab_merged AS (
SELECT
    p2.hotel_id,
    v.province,
    p2.bizday,
    p2.remain_hr,
    CAST(p2.occ_cur AS DOUBLE) + CAST(p2.pred_pickup AS DOUBLE) AS chronos_pred_v2,
    CAST(p2.occ_final_pred_xgb AS DOUBLE) AS xgb_pred_v2,
    CAST(p2.occ_pred_rm0 AS DOUBLE) AS rm0_pred_v2,
    (CAST(p2.occ_cur AS DOUBLE) + CAST(p2.pred_pickup AS DOUBLE) + CAST(p2.occ_final_pred_xgb AS DOUBLE))/2 AS ensemble_pred_v2,
    r.occ_cur_htl AS occ_real
FROM tab_pred_v2 p2
    LEFT JOIN tab_real r
ON p2.hotel_id = r.hotel_id
    AND p2.bizday = r.bizday
    INNER JOIN tab_valid v ON p2.hotel_id = v.hotel_id
    )

    -- select province,bizday,remain_hr,
-- avg(abs(rm0_pred_v2-occ_real)) as mae,
-- avg(rm0_pred_v2) as rm0_pred_v2,
-- avg(occ_real) as occ_real
--  from tab_merged
-- group by province,bizday,remain_hr
-- ;


    ,tab_full_flag AS (
SELECT
    m.*,
    CASE
    WHEN FLOOR(m.remain_hr / 24) = 0 THEN 't0'
    WHEN FLOOR(m.remain_hr / 24) = 1 THEN 't1'
    WHEN FLOOR(m.remain_hr / 24) = 2 THEN 't2'
    END AS t_group,
    CASE WHEN m.occ_real >= 0.95 THEN 1 ELSE 0 END AS real_full_flag,
    CASE WHEN m.chronos_pred_v2 >= 0.95 THEN 1 ELSE 0 END AS chronos_full_v2_flag,
    CASE WHEN m.xgb_pred_v2 >= 0.95 THEN 1 ELSE 0 END AS xgb_full_v2_flag,
    CASE WHEN m.rm0_pred_v2 >= 0.95 THEN 1 ELSE 0 END AS rm0_full_v2_flag,
    CASE WHEN m.ensemble_pred_v2 >= 0.95 THEN 1 ELSE 0 END AS ensemble_full_v2_flag
FROM tab_merged m)



        ,tab_model_flag AS (
SELECT t_group, province, hotel_id, bizday, 'chronos_pred_v2' AS model_name, real_full_flag, chronos_full_v2_flag AS pred_full_flag FROM tab_full_flag
-- UNION ALL
-- SELECT t_group, province, hotel_id, bizday, 'xgb_pred_v2' AS model_name, real_full_flag, xgb_full_v2_flag AS pred_full_flag FROM tab_full_flag
-- UNION ALL
-- SELECT t_group, province, hotel_id, bizday, 'rm0_pred_v2' AS model_name, real_full_flag, rm0_full_v2_flag AS pred_full_flag FROM tab_full_flag
-- UNION ALL
-- SELECT t_group, province, hotel_id, bizday, 'ensemble_pred_v2' AS model_name, real_full_flag, ensemble_full_v2_flag AS pred_full_flag FROM tab_full_flag
    )

        ,tab_hotel_bizday_flag AS (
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

SELECT
    t_group,
    province,
    model_name,
    sum(real_full_bizday_cnt) as real_full_bizday_cnt,
    sum(pred_full_bizday_cnt) as pred_full_bizday_cnt,
    sum(true_positive_bizday_cnt) as true_positive_bizday_cnt,

    sum(true_positive_bizday_cnt) / sum(pred_full_bizday_cnt) as p,
    sum(true_positive_bizday_cnt) / sum(real_full_bizday_cnt) as r
from
    (
        SELECT
            t_group,
            province,
            model_name,
            bizday,
            COUNT(1) AS bizday_cnt,
            SUM(real_full_flag) AS real_full_bizday_cnt,
            SUM(pred_full_flag) AS pred_full_bizday_cnt,
            SUM(CASE WHEN real_full_flag = 1 AND pred_full_flag = 1 THEN 1 ELSE 0 END) AS true_positive_bizday_cnt

        -- CASE WHEN SUM(pred_full_flag) = 0 THEN NULL
        --      ELSE SUM(CASE WHEN real_full_flag = 1 AND pred_full_flag = 1 THEN 1 ELSE 0 END) / SUM(pred_full_flag)
        -- END AS precision,
        -- CASE WHEN SUM(real_full_flag) = 0 THEN NULL
        --      ELSE SUM(CASE WHEN real_full_flag = 1 AND pred_full_flag = 1 THEN 1 ELSE 0 END) / SUM(real_full_flag)
        -- END AS recall
        FROM tab_hotel_bizday_flag
        GROUP BY t_group,bizday, province, model_name
        ORDER BY t_group,province,bizday, model_name
    ) a
group by
    t_group,
    province,
    model_name
;