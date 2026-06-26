with tab_online_raw as (
  -- 从回调日志中提取在线特征数据
  SELECT
    itemid,
    SPLIT(itemid,'@')[0] as hotel_id,
    SPLIT(itemid,'@')[1] as bizday,
    CAST(SPLIT(itemid,'@')[2] AS INT) as remain_hr,
    FROM_UNIXTIME(request_time) as request_time,
    model,
    module,
    ds,
    hh,
    mm,
    -- 提取JSON特征名称和值
    regexp_extract_all(
      REGEXP_REPLACE(GET_JSON_OBJECT(`after`, '$.resultNames'), '^\\[|\\]$', ''),
      '(\\[\\d+(?:,\\d+)*\\]|"[^"]*"|\\d+\\.?\\d*|null)',
      0
    ) AS names_array,
    regexp_extract_all(
      REGEXP_REPLACE(GET_JSON_OBJECT(`after`, '$.resultValues'), '^\\[|\\]$', ''),
      '(\\[\\d+(?:,\\d+)*\\]|"[^"]*"|\\d+\\.?\\d*|null)',
      0
    ) AS values_array
  FROM algo_workspace_stand.easlog_pricing_callback_log
  WHERE ds <= '${ds}'
  and ds >= '${ds_end}'
    AND model = 'occ_pred_tft_v1'
    AND module = 'fg'
    AND request_id NOT LIKE '%prepub%'
    and mm='00'
    -- and hh='07'
)

,tab_online_features as (
  -- 只提取后续需要的特征字段，提升性能
  SELECT
    hotel_id,
    bizday,
    remain_hr,
    request_time,
    hh,
    mm,
    -- 提取并转换为数值类型
    REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl"')],'[\"]','') as occ_cur_htl,
    REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_fewrm_ord"')],'[\"]','') as occ_cur_htl_fewrm_ord,
    REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_multirm_ord"')],'[\"]','') as occ_cur_htl_multirm_ord,
    REGEXP_REPLACE(values_array[-1+array_position(names_array,'"exp_uv_l3dtr_htl_hr_sum"')],'[\"]','') as exp_uv_l3dtr_htl_hr_sum,
    REGEXP_REPLACE(values_array[-1+array_position(names_array,'"clk_uv_l3dtr_htl_hr_sum"')],'[\"]','') as clk_uv_l3dtr_htl_hr_sum,
    REGEXP_REPLACE(values_array[-1+array_position(names_array,'"exp_uv_ord_prob_l3dtr_htl_hr_sum"')],'[\"]','') as exp_uv_ord_prob_l3dtr_htl_hr_sum,
    REGEXP_REPLACE(values_array[-1+array_position(names_array,'"clk_uv_ord_prob_l3dtr_htl_hr_sum"')],'[\"]','') as clk_uv_ord_prob_l3dtr_htl_hr_sum,
    REGEXP_REPLACE(values_array[-1+array_position(names_array,'"rt_mktprice_cur_htl_basicroom"')],'[\"]','') as rt_mktprice_cur_htl_basicroom,
    REGEXP_REPLACE(values_array[-1+array_position(names_array,'"rt_mktprice_cur_htl_basicroom_circle"')],'[\"]','') as rt_mktprice_cur_htl_basicroom_circle,
    REGEXP_REPLACE(values_array[-1+array_position(names_array,'"is_holiday"')],'[\"]','') as is_holiday,
    REGEXP_REPLACE(values_array[-1+array_position(names_array,'"weekday"')],'[\"]','') as weekday
  FROM tab_online_raw
  where EXTRACT(MINUTE FROM request_time) < 5
)

,yun_fea as (
  -- 过滤有效的在线特征数据
  SELECT
    hotel_id,
    bizday,
    remain_hr,
    request_time,
    hh,
    mm,
    is_holiday,
    weekday,
    -- 确保数值不为NULL
    occ_cur_htl,
    occ_cur_htl_fewrm_ord,
    occ_cur_htl_multirm_ord,
    exp_uv_l3dtr_htl_hr_sum,
    clk_uv_l3dtr_htl_hr_sum,
    exp_uv_ord_prob_l3dtr_htl_hr_sum,
    clk_uv_ord_prob_l3dtr_htl_hr_sum,
    rt_mktprice_cur_htl_basicroom,
    rt_mktprice_cur_htl_basicroom_circle
  FROM tab_online_features
  WHERE occ_cur_htl IS NOT NULL
)

,idc_fea as (
  -- 从离线特征表读取数据
  SELECT
    bizday,
    hotelno,
    remain_hour,
    -- 使用COALESCE处理可能的NULL值
    COALESCE(otb_l24h, 0) as otb_l24h,
    COALESCE(idv_3_otb_hotel_l24h, 0) as idv_3_otb_hotel_l24h,
    COALESCE(bb_3_otb_hotel_l24h, 0) as bb_3_otb_hotel_l24h,
    COALESCE(cumulative_exposure_cnt_dist_hotel_l24h, 0) as cumulative_exposure_cnt_dist_hotel_l24h,
    COALESCE(cumulative_click_cnt_dist_hotel_l24h, 0) as cumulative_click_cnt_dist_hotel_l24h,
    COALESCE(cum_exp_user_order_prob_sum_hotel_l24h, 0) as cum_exp_user_order_prob_sum_hotel_l24h,
    COALESCE(cum_clk_user_order_prob_sum_hotel_l24h, 0) as cum_clk_user_order_prob_sum_hotel_l24h,
    COALESCE(marketprice_basic_l24h, 300) as marketprice_basic_l24h,
    COALESCE(marketprice_basic_competc_l24h, 300) as marketprice_basic_competc_l24h
  FROM algo_workspace_stand.price_v0730_predict_fea_sh_mc
  WHERE bizday <= '${bizday}'
  and bizday >= '${bizday_end}'
)

-- 聚合统计：按小时级别聚合计算MAE指标
,tab_final as (
SELECT
  a.bizday,
  a.request_time,
  a.hh,
  a.is_holiday,
  a.weekday,
  COUNT(1) AS hotel_cnt,
  
  -- MAE指标计算：显式类型转换，使用COALESCE处理NULL
  ROUND(AVG(ABS(CAST(occ_cur_htl AS DOUBLE) - CAST(b.otb_l24h AS DOUBLE))), 4) AS occ_cur_htl_mae,
  ROUND(AVG(ABS(CAST(occ_cur_htl_fewrm_ord AS DOUBLE) - CAST(b.idv_3_otb_hotel_l24h AS DOUBLE))), 4) AS occ_cur_htl_fewrm_ord_mae,
  ROUND(AVG(ABS(CAST(occ_cur_htl_multirm_ord AS DOUBLE) - CAST(b.bb_3_otb_hotel_l24h AS DOUBLE))), 4) AS occ_cur_htl_multirm_ord_mae,
  ROUND(AVG(ABS(CAST(exp_uv_l3dtr_htl_hr_sum AS DOUBLE) - CAST(b.cumulative_exposure_cnt_dist_hotel_l24h AS DOUBLE))), 4) AS exp_uv_l3dtr_htl_hr_sum_mae,
  ROUND(AVG(ABS(CAST(clk_uv_l3dtr_htl_hr_sum AS DOUBLE) - CAST(b.cumulative_click_cnt_dist_hotel_l24h AS DOUBLE))), 4) AS clk_uv_l3dtr_htl_hr_sum_mae,
  ROUND(AVG(ABS(CAST(exp_uv_ord_prob_l3dtr_htl_hr_sum AS DOUBLE) - CAST(b.cum_exp_user_order_prob_sum_hotel_l24h AS DOUBLE))), 4) AS exp_uv_ord_prob_l3dtr_htl_hr_sum_mae,
  ROUND(AVG(ABS(CAST(clk_uv_ord_prob_l3dtr_htl_hr_sum AS DOUBLE) - CAST(b.cum_clk_user_order_prob_sum_hotel_l24h AS DOUBLE))), 4) AS clk_uv_ord_prob_l3dtr_htl_hr_sum_mae,
  ROUND(AVG(ABS(CAST(rt_mktprice_cur_htl_basicroom AS DOUBLE) - CAST(b.marketprice_basic_l24h AS DOUBLE))), 4) AS rt_mktprice_cur_htl_basicroom_mae,
  ROUND(AVG(ABS(CAST(rt_mktprice_cur_htl_basicroom_circle AS DOUBLE) - CAST(b.marketprice_basic_competc_l24h AS DOUBLE))), 4) AS rt_mktprice_cur_htl_basicroom_circle_mae

FROM yun_fea a
INNER JOIN idc_fea b
  ON a.hotel_id = b.hotelno
  AND a.remain_hr = b.remain_hour
  AND a.bizday = b.bizday
GROUP BY a.bizday, request_time, a.hh, a.is_holiday, a.weekday
ORDER BY a.bizday, request_time, a.hh, a.is_holiday, a.weekday
)


select 
bizday,
-- avg(hotel_cnt) as hotel_cnt,
round(avg(occ_cur_htl_mae),4) as  occ_cur_htl_mae ,
round(avg(occ_cur_htl_fewrm_ord_mae),4) as  occ_cur_htl_fewrm_ord_mae ,
round(avg(occ_cur_htl_multirm_ord_mae),4) as  occ_cur_htl_multirm_ord_mae ,
round(avg(exp_uv_l3dtr_htl_hr_sum_mae),4) as  exp_uv_l3dtr_htl_hr_sum_mae ,
round(avg(clk_uv_l3dtr_htl_hr_sum_mae),4) as  clk_uv_l3dtr_htl_hr_sum_mae ,
round(avg(exp_uv_ord_prob_l3dtr_htl_hr_sum_mae),4) as  exp_uv_ord_prob_l3dtr_htl_hr_sum_mae ,
round(avg(clk_uv_ord_prob_l3dtr_htl_hr_sum_mae),4) as  clk_uv_ord_prob_l3dtr_htl_hr_sum_mae ,
round(avg(rt_mktprice_cur_htl_basicroom_mae),4) as  rt_mktprice_cur_htl_basicroom_mae ,
round(avg(rt_mktprice_cur_htl_basicroom_circle_mae),4) as  rt_mktprice_cur_htl_basicroom_circle_mae 

from tab_final
-- where hotel_cnt>100
GROUP BY bizday
ORDER BY bizday;

-- SELECT
--   a.bizday,
--   a.request_time,
--   a.hh,
--   a.is_holiday,
--   a.weekday,
--   a.hotel_id,
-- rt_mktprice_cur_htl_basicroom,
-- marketprice_basic_l24h,
-- CAST(rt_mktprice_cur_htl_basicroom AS DOUBLE),
-- CAST(b.marketprice_basic_l24h AS DOUBLE)


--   FROM yun_fea a
-- INNER JOIN idc_fea b
--   ON a.hotel_id = b.hotelno
--   AND a.remain_hr = b.remain_hour
--   AND a.bizday = b.bizday