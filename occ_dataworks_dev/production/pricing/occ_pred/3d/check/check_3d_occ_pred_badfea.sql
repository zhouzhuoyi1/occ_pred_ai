
SELECT
request_time,
split(itemid,'@')[0] as hotel_id,
split(itemid,'@')[1] as bizday,
cast(split(itemid,'@')[2] as int) as remain_hr,
case when request_id not like 'test%' then 'dev'
     when request_id like 'test%' then 'online'
     end as channel,
hh,mm,
-- SIZE(split(REGEXP_REPLACE(GET_JSON_OBJECT(after, '$.resultNames'), '^\\[|\\]$', ''),',')) as  fea_length,
-- split(REGEXP_REPLACE(GET_JSON_OBJECT(after, '$.resultNames'), '^\\[|\\]$', ''),',') AS names_array,
-- split(REGEXP_REPLACE(GET_JSON_OBJECT(after, '$.resultValues'), '^\\[|\\]$', ''),',') AS values_array,

SIZE(split(REGEXP_REPLACE(GET_JSON_OBJECT(before, '$.featureNames'), '^\\[|\\]$', ''),',')) as  fea_length,
split(REGEXP_REPLACE(GET_JSON_OBJECT(before, '$.featureNames'), '^\\[|\\]$', ''),',') AS names_array,
split(REGEXP_REPLACE(GET_JSON_OBJECT(before, '$.featureValues'), '^\\[|\\]$', ''),',') AS values_array
FROM algo_workspace_stand.easlog_pricing_callback_log 
WHERE ds BETWEEN '20260514' and '20260514'
AND `model` = 'occ_pred_tft_v2' 
and request_id not like 'test%'
AND module = 'predict' 
and hh='10'
and mm='00'
and request_time<=1778724300;






SELECT
request_time,
split(itemid,'@')[0] as hotel_id,
split(itemid,'@')[1] as bizday,
cast(split(itemid,'@')[2] as int) as remain_hr,
case when request_id not like 'test%' then 'dev'
     when request_id like 'test%' then 'online'
     end as channel,
hh,mm,
-- SIZE(split(REGEXP_REPLACE(GET_JSON_OBJECT(after, '$.resultNames'), '^\\[|\\]$', ''),',')) as  fea_length,
-- split(REGEXP_REPLACE(GET_JSON_OBJECT(after, '$.resultNames'), '^\\[|\\]$', ''),',') AS names_array,
-- split(REGEXP_REPLACE(GET_JSON_OBJECT(after, '$.resultValues'), '^\\[|\\]$', ''),',') AS values_array,
before,
SIZE(split(REGEXP_REPLACE(GET_JSON_OBJECT(after, '$.resultNames'), '^\\[|\\]$', ''),',')) as  fea_length,
split(REGEXP_REPLACE(GET_JSON_OBJECT(after, '$.resultNames'), '^\\[|\\]$', ''),',') AS names_array,
split(REGEXP_REPLACE(GET_JSON_OBJECT(after, '$.resultValues'), '^\\[|\\]$', ''),',') AS values_array
FROM algo_workspace_stand.easlog_pricing_callback_log 
WHERE ds BETWEEN '20260514' and '20260514'
AND `model` = 'occ_pred_tft_v2' 
and request_id not like 'test%'
AND module = 'fg' 
and hh='10'
and mm='00'
and request_time<=1778724300
and SIZE(split(REGEXP_REPLACE(GET_JSON_OBJECT(after, '$.resultNames'), '^\\[|\\]$', ''),','))<132
;


SELECT * from hz_dw_dwd.dim_hb_com_hotel_df
where pt='2026-05-13'
and hotelno in (
'9011601')
;

select * from ads_pricing_hotel_seq_feat_dow_4w_96h_d
where pt='2026-05-13'
and hotel_id in (
'9011601')
;



