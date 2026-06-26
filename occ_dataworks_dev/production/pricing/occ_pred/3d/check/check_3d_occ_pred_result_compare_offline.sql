with tab_online_pred_org as (
  select
  a.hotel_id,
  a.bizday,
  a.remain_hr,
  a.hh,
  a.mm,

    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"room_count"')],'[\"]','')        AS room_count,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"otb_cur_htl_real"')],'[\"]','') AS otb_cur_htl_real,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_cur"')],'[\"]','')           AS occ_cur,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_cur_htl_real"')],'[\"]','')  AS occ_cur_htl_real,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_final_pred"')],'[\"]','')     AS occ_final_pred,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_lower"')],'[\"]','')          AS occ_lower,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_upper"')],'[\"]','')         AS occ_upper,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"pred_pickup"')],'[\"]','')        AS pred_pickup,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"pred_pickup10"')],'[\"]','')     AS pred_pickup10,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"pred_pickup90"')],'[\"]','')     AS pred_pickup90,

    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_final_pred_xgb"')],'[\"]','') AS occ_final_pred_xgb,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_lower_xgb"')],'[\"]','')      AS occ_lower_xgb,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_upper_xgb"')],'[\"]','')     AS occ_upper_xgb,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"pred_pickup_xgb"')],'[\"]','')    AS pred_pickup_xgb,

    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm72"')],'[\"]','')     AS occ_pred_rm72,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm71"')],'[\"]','')     AS occ_pred_rm71,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm70"')],'[\"]','')     AS occ_pred_rm70,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm69"')],'[\"]','')     AS occ_pred_rm69,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm68"')],'[\"]','')     AS occ_pred_rm68,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm67"')],'[\"]','')     AS occ_pred_rm67,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm66"')],'[\"]','')     AS occ_pred_rm66,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm65"')],'[\"]','')     AS occ_pred_rm65,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm64"')],'[\"]','')     AS occ_pred_rm64,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm63"')],'[\"]','')     AS occ_pred_rm63,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm62"')],'[\"]','')     AS occ_pred_rm62,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm61"')],'[\"]','')     AS occ_pred_rm61,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm60"')],'[\"]','')     AS occ_pred_rm60,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm59"')],'[\"]','')     AS occ_pred_rm59,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm58"')],'[\"]','')     AS occ_pred_rm58,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm57"')],'[\"]','')     AS occ_pred_rm57,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm56"')],'[\"]','')     AS occ_pred_rm56,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm55"')],'[\"]','')     AS occ_pred_rm55,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm54"')],'[\"]','')     AS occ_pred_rm54,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm53"')],'[\"]','')     AS occ_pred_rm53,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm52"')],'[\"]','')     AS occ_pred_rm52,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm51"')],'[\"]','')     AS occ_pred_rm51,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm50"')],'[\"]','')     AS occ_pred_rm50,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm49"')],'[\"]','')     AS occ_pred_rm49,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm48"')],'[\"]','')     AS occ_pred_rm48,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm47"')],'[\"]','')     AS occ_pred_rm47,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm46"')],'[\"]','')     AS occ_pred_rm46,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm45"')],'[\"]','')     AS occ_pred_rm45,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm44"')],'[\"]','')     AS occ_pred_rm44,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm43"')],'[\"]','')     AS occ_pred_rm43,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm42"')],'[\"]','')     AS occ_pred_rm42,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm41"')],'[\"]','')     AS occ_pred_rm41,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm40"')],'[\"]','')     AS occ_pred_rm40,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm39"')],'[\"]','')     AS occ_pred_rm39,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm38"')],'[\"]','')     AS occ_pred_rm38,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm37"')],'[\"]','')     AS occ_pred_rm37,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm36"')],'[\"]','')     AS occ_pred_rm36,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm35"')],'[\"]','')     AS occ_pred_rm35,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm34"')],'[\"]','')     AS occ_pred_rm34,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm33"')],'[\"]','')     AS occ_pred_rm33,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm32"')],'[\"]','')     AS occ_pred_rm32,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm31"')],'[\"]','')     AS occ_pred_rm31,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm30"')],'[\"]','')     AS occ_pred_rm30,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm29"')],'[\"]','')     AS occ_pred_rm29,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm28"')],'[\"]','')     AS occ_pred_rm28,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm27"')],'[\"]','')     AS occ_pred_rm27,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm26"')],'[\"]','')     AS occ_pred_rm26,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm25"')],'[\"]','')     AS occ_pred_rm25,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm24"')],'[\"]','')     AS occ_pred_rm24,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm23"')],'[\"]','')     AS occ_pred_rm23,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm22"')],'[\"]','')     AS occ_pred_rm22,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm21"')],'[\"]','')     AS occ_pred_rm21,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm20"')],'[\"]','')     AS occ_pred_rm20,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm19"')],'[\"]','')     AS occ_pred_rm19,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm18"')],'[\"]','')     AS occ_pred_rm18,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm17"')],'[\"]','')     AS occ_pred_rm17,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm16"')],'[\"]','')     AS occ_pred_rm16,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm15"')],'[\"]','')     AS occ_pred_rm15,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm14"')],'[\"]','')     AS occ_pred_rm14,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm13"')],'[\"]','')     AS occ_pred_rm13,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm12"')],'[\"]','')     AS occ_pred_rm12,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm11"')],'[\"]','')     AS occ_pred_rm11,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm10"')],'[\"]','')     AS occ_pred_rm10,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm9"')],'[\"]','')      AS occ_pred_rm9,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm8"')],'[\"]','')      AS occ_pred_rm8,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm7"')],'[\"]','')      AS occ_pred_rm7,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm6"')],'[\"]','')      AS occ_pred_rm6,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm5"')],'[\"]','')      AS occ_pred_rm5,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm4"')],'[\"]','')      AS occ_pred_rm4,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm3"')],'[\"]','')      AS occ_pred_rm3,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm2"')],'[\"]','')      AS occ_pred_rm2,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm1"')],'[\"]','')      AS occ_pred_rm1,
    REGEXP_REPLACE(values_array[-1 + array_position(names_array,'"occ_pred_rm0"')],'[\"]','')      AS occ_pred_rm0


  from
  (
  SELECT
  split(itemid,'@')[0] as hotel_id,
  split(itemid,'@')[1] as bizday,
  cast(split(itemid,'@')[2] as int) as remain_hr,
  hh,mm,
  split(REGEXP_REPLACE(GET_JSON_OBJECT(after, '$.resultNames'), '^\\[|\\]$', ''),',') AS names_array,
  split(REGEXP_REPLACE(GET_JSON_OBJECT(after, '$.resultValues'), '^\\[|\\]$', ''),',') AS values_array
  FROM algo_workspace_stand.easlog_pricing_callback_log 
  WHERE ds BETWEEN '20260610' and '20260615'
  AND `model` = 'occ_pred_tft_v2' 
  -- and request_id  like 'prod_20260603_%'
  AND module = 'predict' 
  and mm='00'
  AND MINUTE(FROM_UNIXTIME(request_time)) <= 8
  ) a
)

,tab_online_pred as (
SELECT 
hotel_id
,bizday
,remain_hr
,max(occ_pred_rm0) as pred_occ_0
,max(occ_pred_rm4) as pred_occ_4
from tab_online_pred_org
group by hotel_id,bizday,remain_hr
)


-- ,tab_original AS 
-- (
--     SELECT  bizday
--             ,remain_hr
--             ,hotel_id
--             ,CAST(occ_l0d_htl AS DOUBLE) AS real_occ
--             ,LEAST(CAST(occ_cur_htl AS DOUBLE) + CAST(occ_rtd_htl_pickup_pred AS DOUBLE), 1.0) AS pred_0
--     FROM    
--     -- algo_workspace_stand.ads_pricing_hotel_feat_chronos_pred_result_d
--     -- algo_workspace_dev.ads_pricing_hotel_feat_chronos_pred_result_d_20260511 -- 固定模型为20260511版本（预测输入长度为默认值150）
--       algo_workspace_dev.ads_pricing_hotel_feat_chronos_pred_result_d_20260511_56 -- 固定模型为20260511版本，限定预测输入长度为56
--     WHERE   pt BETWEEN '2026-06-01' AND '2026-06-20'
--     -- AND     remain_hr IN (40, 64)
-- )



,tab_original AS 
(
    SELECT  bizday
            ,remain_hr
            ,hotel_id
            ,occ_cur_htl+occ_rtd_pickup_htl AS real_occ
            ,occ_l0d_pred_xgb_l0h_htl AS pred_0
            ,occ_l0d_pred_xgb_l4h_htl AS pred_4

    FROM    
    algo_workspace_stand.ads_pricing_sample_occ_pred_flatten_72h_version_d -- 固定chronos模型为20260511版本，限定预测输入长度为56，拉平按照chronos结果拉平
    WHERE   pt BETWEEN '2026-06-01' AND '2026-06-23'
    and version_str='v20260511_56'
    -- AND     remain_hr IN (40, 64)
)


,tab_real_0 AS 
(
select 
 hotel_id
,bizday
,occ_cur_htl
from algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d 
WHERE pt BETWEEN '2026-05-29' and '2026-06-30'
and remain_hr=0
)

,tab_real_4 AS 
(
select 
 hotel_id
,bizday
,occ_cur_htl
from algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d 
WHERE pt BETWEEN '2026-05-29' and '2026-06-30'
and remain_hr=4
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
WHERE pt = '2026-05-18'
AND hotelstateid = 1
AND isinternational = 0
AND province in ('上海市','浙江省')
)

,tab_compare AS (
SELECT
    v.province,
    o.bizday,
    o.remain_hr,
    CAST(p.pred_occ_0 AS DOUBLE)        AS pred_occ_0,
    o.pred_0,
    r0.occ_cur_htl as real_occ_0,
    CAST(p.pred_occ_0 AS DOUBLE) - o.pred_0 AS diff_0,
    CAST(p.pred_occ_0 AS DOUBLE) - r0.occ_cur_htl     AS online_err_0,
    o.pred_0 - r0.occ_cur_htl    AS offline_err_0

    ,CAST(p.pred_occ_4 AS DOUBLE) - o.pred_4 AS diff_4,
    CAST(p.pred_occ_4 AS DOUBLE) - r4.occ_cur_htl     AS online_err_4,
    o.pred_4 - r4.occ_cur_htl    AS offline_err_4

FROM tab_online_pred p
INNER JOIN tab_original o
    ON  p.hotel_id  = o.hotel_id
    AND p.bizday    = o.bizday
    AND p.remain_hr = o.remain_hr
INNER JOIN tab_valid v
    ON  p.hotel_id  = v.hotel_id

inner join tab_real_0 r0
  on p.hotel_id=r0.hotel_id
  and p.bizday    = r0.bizday

inner join tab_real_4 r4
  on p.hotel_id=r4.hotel_id
  and p.bizday    = r4.bizday
)


-- 统计diff
SELECT  province,
        bizday,
        remain_hr,
        COUNT(*)                                       AS cnt,
        -- 两模型预测值差异
        AVG(abs(diff_0))                                 AS avg_diff_0,
        AVG(ABS(online_err_0))                             AS mae_online_0,
        AVG(ABS(offline_err_0))                          AS mae_offline_0

        ,AVG(abs(diff_4))                                 AS avg_diff_4,
        AVG(ABS(online_err_4))                             AS mae_online_4,
        AVG(ABS(offline_err_4))                          AS mae_offline_4

FROM    tab_compare
WHERE   pred_occ_0    IS NOT NULL
AND     pred_0 IS NOT NULL
AND     real_occ_0     IS NOT NULL
GROUP BY province, bizday, remain_hr
ORDER BY province, bizday, remain_hr;




-- -- 输出diff的top
-- select * from tab_compare
-- order by abs(diff) DESC 
-- limit 1000;