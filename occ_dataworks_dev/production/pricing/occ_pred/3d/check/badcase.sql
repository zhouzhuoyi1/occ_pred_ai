--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2026-05-25 14:43:07
--********************************************************************--
with tab_h as (
 SELECT
    hotelno as hotel_id,
    province
    from hz_dw_dwd.dim_hb_com_hotel_df 
    where pt='2026-05-24'
    and hotelstateid = 1 AND isinternational = 0
    and province in ('上海市','浙江省')
)



,tab_rise as (
select
bizday,province
,a.hotel_id
,rise_price_time_occ
,bizday_end_occ
,HOUR(auto_rise_price_time) AS hour_value
,auto_rise_price_time
,case when bizday_end_occ<0.92 then 1 else 0 end as is_bad

from hz_dw_ads.ads_hb_smart_pricing_hotel_income_statistics_1d a 
inner join tab_h b on a.hotel_id=b.hotel_id

where dt BETWEEN  '2026-05-11' and '2026-05-24'
and bizday between '2026-05-11' and '2026-05-24'
-- and bizday_audit_occ<0.92
-- and bizday_end_occ<0.92
)

,tab_pred as (
SELECT
  request_id,
     SPLIT(itemid,'@')[0] as hotel_id,
     SPLIT(itemid,'@')[1] as bizday,
     cast(SPLIT(itemid,'@')[2] as int) as remain_hr,
     cast(hh as int) as hour_value,
     itemid,request_time,`model`,module,ds,hh,mm
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl"')],'[\"]','') as occ_cur_htl
    ,REGEXP_REPLACE(values_array[-1+array_position(names_array,'"occ_cur_htl_real"')],'[\"]','') as occ_cur_htl_real
from (
SELECT
    request_id,
    itemid,

    split(REGEXP_REPLACE(GET_JSON_OBJECT(before, '$.featureNames'), '^\\[|\\]$', ''),',') AS names_array,
    split(REGEXP_REPLACE(GET_JSON_OBJECT(before, '$.featureValues'), '^\\[|\\]$', ''),',') AS values_array,

    -- GET_JSON_OBJECT(`before`, '$.featureNames') AS resultNames_str,
    -- GET_JSON_OBJECT(`before`, '$.featureValues') AS resultValues_str,

    -- GET_JSON_OBJECT(`after`, '$.resultNames') AS resultNames_str,
    -- GET_JSON_OBJECT(`after`, '$.resultValues') AS resultValues_str,
    FROM_UNIXTIME(request_time) as request_time,model,module,ds,hh,mm
    FROM algo_workspace_stand.easlog_pricing_callback_log
    WHERE ds BETWEEN '20260511' and '20260524'
      AND model='occ_pred_tft_v1'
      AND module='predict' 
      and request_id not like '%prepub%'

    )
)


,tab_joined as (
SELECT
    r.bizday
    ,r.province
    ,r.hotel_id
    ,r.rise_price_time_occ
    ,r.bizday_end_occ
    ,r.hour_value
    ,r.auto_rise_price_time
    ,p.request_time
    ,p.occ_cur_htl
    ,p.occ_cur_htl_real
    ,ABS(UNIX_TIMESTAMP(r.auto_rise_price_time) - UNIX_TIMESTAMP(p.request_time)) as time_diff_sec
FROM tab_rise r
JOIN tab_pred p
ON r.hotel_id = p.hotel_id
    AND r.bizday = p.bizday
    AND r.hour_value = p.hour_value
)

SELECT
    bizday
    ,province
    ,hotel_id
    ,rise_price_time_occ
    ,bizday_end_occ
    ,hour_value
    ,auto_rise_price_time
    ,request_time
    ,occ_cur_htl
    ,occ_cur_htl_real
    ,occ_cur_htl_real - occ_cur_htl as hour_pickup
FROM (
    SELECT
        *
        ,ROW_NUMBER() OVER (PARTITION BY hotel_id, bizday, hour_value ORDER BY time_diff_sec ASC) as rn
    FROM tab_joined
    where time_diff_sec<=5*60
) t
WHERE rn = 1;

