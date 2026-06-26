-- 检查 bizday 字段的实际值
SELECT 
    split(itemid,'@')[0] as hotel_id,
    split(itemid,'@')[1] as bizday,
    split(itemid,'@')[2] as remain_hr,
    itemid,
    ds,
    request_time,
    FROM_UNIXTIME(request_time) as request_time_formatted
FROM algo_workspace_stand.easlog_pricing_callback_log
WHERE ds BETWEEN '20260611' AND '20260613'
  AND module = 'predict'
  AND `model` = 'occ_pred_tft_v2'
  AND request_id RLIKE '^(prod_[0-9]{8}_)?[0-9]+$'
  AND MINUTE(FROM_UNIXTIME(request_time)) <= 8
  AND mm = '00'
LIMIT 50;