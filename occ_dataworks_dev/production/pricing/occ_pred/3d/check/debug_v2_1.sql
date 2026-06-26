-- 调试脚本：检查各个步骤的数据量

-- 1. 检查 tab_pred_v2 原始数据量
SELECT 'tab_pred_v2_raw' as step, COUNT(*) as cnt
FROM algo_workspace_stand.easlog_pricing_callback_log
WHERE ds BETWEEN '20260611' AND '20260613'
  AND module = 'predict'
  AND `model` = 'occ_pred_tft_v2'
  AND request_id RLIKE '^(prod_[0-9]{8}_)?[0-9]+$'
  AND MINUTE(FROM_UNIXTIME(request_time)) <= 8
  AND mm = '00';

-- 2. 检查 tab_pred_v2 过滤后数据量（bizday条件）
SELECT 'tab_pred_v2_after_bizday_filter' as step, COUNT(*) as cnt
FROM (
    SELECT
        request_id, hh, mm,
        split(itemid,'@')[0] as hotel_id,
        split(itemid,'@')[1] as bizday,
        cast(split(itemid,'@')[2] as int) as remain_hr
    FROM algo_workspace_stand.easlog_pricing_callback_log
    WHERE ds BETWEEN '20260611' AND '20260613'
      AND module = 'predict'
      AND `model` = 'occ_pred_tft_v2'
      AND request_id RLIKE '^(prod_[0-9]{8}_)?[0-9]+$'
      AND MINUTE(FROM_UNIXTIME(request_time)) <= 8
      AND mm = '00'
) p
WHERE p.bizday BETWEEN '20260612' AND '20260614';

-- 3. 检查 tab_valid 数据量
SELECT 'tab_valid' as step, COUNT(*) as cnt
FROM hz_dw_dwd.dim_hb_com_hotel_df
WHERE pt = '2026-06-11'
  AND hotelstateid = 1
  AND isinternational = 0
  AND province = '上海市';

-- 4. 检查 INNER JOIN tab_valid 后的数据量
SELECT 'tab_pred_v2_after_inner_join_tab_valid' as step, COUNT(*) as cnt
FROM (
    SELECT
        request_id, hh, mm,
        split(itemid,'@')[0] as hotel_id,
        split(itemid,'@')[1] as bizday,
        cast(split(itemid,'@')[2] as int) as remain_hr
    FROM algo_workspace_stand.easlog_pricing_callback_log
    WHERE ds BETWEEN '20260611' AND '20260613'
      AND module = 'predict'
      AND `model` = 'occ_pred_tft_v2'
      AND request_id RLIKE '^(prod_[0-9]{8}_)?[0-9]+$'
      AND MINUTE(FROM_UNIXTIME(request_time)) <= 8
      AND mm = '00'
) p
INNER JOIN hz_dw_dwd.dim_hb_com_hotel_df v 
  ON p.hotel_id = v.hotelno 
WHERE p.bizday BETWEEN '20260612' AND '20260614'
  AND v.pt = '2026-06-11'
  AND v.hotelstateid = 1
  AND v.isinternational = 0
  AND v.province = '上海市';

-- 5. 检查 tab_real 数据量
SELECT 'tab_real' as step, COUNT(*) as cnt
FROM algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d
WHERE pt BETWEEN '2026-06-01' AND '2026-06-30'
  AND remain_hr = 0;

-- 6. 检查 LEFT JOIN tab_real 后的数据量
SELECT 'tab_merged_v2_final' as step, COUNT(*) as cnt
FROM (
    SELECT
        request_id, hh, mm,
        split(itemid,'@')[0] as hotel_id,
        split(itemid,'@')[1] as bizday,
        cast(split(itemid,'@')[2] as int) as remain_hr
    FROM algo_workspace_stand.easlog_pricing_callback_log
    WHERE ds BETWEEN '20260611' AND '20260613'
      AND module = 'predict'
      AND `model` = 'occ_pred_tft_v2'
      AND request_id RLIKE '^(prod_[0-9]{8}_)?[0-9]+$'
      AND MINUTE(FROM_UNIXTIME(request_time)) <= 8
      AND mm = '00'
) p
INNER JOIN hz_dw_dwd.dim_hb_com_hotel_df v 
  ON p.hotel_id = v.hotelno 
LEFT JOIN algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d r 
  ON p.hotel_id = r.hotel_id AND p.bizday = r.bizday
WHERE p.bizday BETWEEN '20260612' AND '20260614'
  AND v.pt = '2026-06-11'
  AND v.hotelstateid = 1
  AND v.isinternational = 0
  AND v.province = '上海市'
  AND r.pt BETWEEN '2026-06-01' AND '2026-06-30'
  AND r.remain_hr = 0;

-- 7. 查看一些样例数据
SELECT 'tab_pred_v2_sample' as info, p.hotel_id, p.bizday, p.remain_hr, v.province, v.hotelno, v.hotelstateid, v.isinternational
FROM (
    SELECT
        request_id, hh, mm,
        split(itemid,'@')[0] as hotel_id,
        split(itemid,'@')[1] as bizday,
        cast(split(itemid,'@')[2] as int) as remain_hr
    FROM algo_workspace_stand.easlog_pricing_callback_log
    WHERE ds BETWEEN '20260611' AND '20260613'
      AND module = 'predict'
      AND `model` = 'occ_pred_tft_v2'
      AND request_id RLIKE '^(prod_[0-9]{8}_)?[0-9]+$'
      AND MINUTE(FROM_UNIXTIME(request_time)) <= 8
      AND mm = '00'
      AND split(itemid,'@')[1] BETWEEN '20260612' AND '20260614'
    LIMIT 20
) p
LEFT JOIN hz_dw_dwd.dim_hb_com_hotel_df v 
  ON p.hotel_id = v.hotelno 
  AND v.pt = '2026-06-11'
  AND v.hotelstateid = 1
  AND v.isinternational = 0
  AND v.province = '上海市';