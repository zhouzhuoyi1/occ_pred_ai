-- 测试修复方案：使用正确的日期格式
SELECT 
    COUNT(*) as cnt,
    MIN(bizday) as min_bizday,
    MAX(bizday) as max_bizday
FROM (
    SELECT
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
WHERE p.bizday BETWEEN '2026-06-12' AND '2026-06-14';