WITH source_data AS (
    SELECT 
        hotel_id,
        bizday,
        remain_hr,
        roomcount_cur_htl,
        otb_cur_htl,
        round(occ_cur_htl,6) as occ_cur_htl,
        unix_timestamp(to_date(bizday)) + (24-cast(remain_hr as int))*3600  as timestamp_sec
    FROM algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d
    WHERE pt>='2026-03-01'
    and remain_hr BETWEEN 0 and 96
    and hotel_id='0100202'
),
ranked_data AS (
    SELECT 
        hotel_id,
        bizday,
        remain_hr,
        roomcount_cur_htl,
        otb_cur_htl,
        occ_cur_htl,
        timestamp_sec,
        ROW_NUMBER() OVER (PARTITION BY bizday,hotel_id ORDER BY timestamp_sec ASC) as rn
    FROM source_data
    -- where hotel_id='0100001'
)

select 
  bizday
, hotel_id
, remain_hr_seq
, timestamp_seq
, roomcount_cur_htl_seq
, otb_cur_htl_seq
, occ_cur_htl_seq
 from 
(
SELECT 
    bizday,
    hotel_id,
    rn,
    concat_ws(';', 
        collect_list(cast(remain_hr as string)) OVER (PARTITION BY bizday,hotel_id ORDER BY rn ASC)
    ) AS remain_hr_seq,
    concat_ws(';', 
        collect_list(cast(timestamp_sec as string)) OVER (PARTITION BY bizday,hotel_id ORDER BY rn ASC)
    ) AS timestamp_seq,
    concat_ws(';', 
        collect_list(cast(roomcount_cur_htl as string)) OVER (PARTITION BY bizday,hotel_id ORDER BY rn ASC)
    ) AS roomcount_cur_htl_seq,
    concat_ws(';', 
        collect_list(cast(otb_cur_htl as string)) OVER (PARTITION BY bizday,hotel_id ORDER BY rn ASC)
    ) AS otb_cur_htl_seq,
    concat_ws(';', 
        collect_list(cast(occ_cur_htl as string)) OVER (PARTITION BY bizday,hotel_id ORDER BY rn ASC)
    ) AS occ_cur_htl_seq
FROM ranked_data
) a
WHERE rn = 97
limit 100
;