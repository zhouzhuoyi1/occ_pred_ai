-- SELECT remain_hr
-- ,avg(abs(prec_final_occ-real_final_occ)) as mae
-- ,avg(prec_final_occ) as prec_final_occ
-- ,avg(real_final_occ) as real_final_occ
-- from
-- (
-- select 
-- hotel_id
-- ,remain_hr
-- ,bizday
-- ,LEAST(
--     CAST(occ_cur_htl AS DOUBLE) + CAST(occ_rtd_htl_pickup_pred AS DOUBLE),
--     1.0
--   ) as prec_final_occ
-- ,occ_l0d_htl as real_final_occ
--  from algo_workspace_stand.ads_pricing_hotel_feat_chronos_pred_result_d
-- WHERE pt BETWEEN '2026-03-10' and '2026-03-23'
-- and remain_hr in (24,48,72)
-- ) a GROUP BY remain_hr
-- ;



with tab_hotel as (
    SELECT
    hotelno as hotel_id,
    cityareaname as province
    -- '全国' as province
    from hz_dw_dwd.dim_hb_com_hotel_df 
    where pt='${pt_end}'
    and hotelstateid = 1 AND isinternational = 0
    -- and province in ('浙江省')
    -- and province in ('上海市')
    and cityareaname in ('上海大区')
    -- and cityareaname in ('浙江大区')
    
)

-- SELECT count(1) from tab_hotel;

-- ,tab_pred as 
-- (
-- SELECT 
-- a.*,
-- b.province
-- from
-- (
--     select 
--     hotel_id
--     ,remain_hr
--     ,bizday
--     ,(occ_cur_htl+occ_rtd_htl_pickup_pred) as prec_final_occ
--     , occ_cur_htl
--     from algo_workspace_stand.ads_pricing_hotel_feat_chronos_pred_result_d_v2
--     WHERE pt BETWEEN '${pt_start}' and '${pt_end}'
--     and remain_hr BETWEEN ${remain_hr_start} and ${remain_hr_end}
-- ) a 
-- inner JOIN tab_hotel b  
-- on a.hotel_id=b.hotel_id
-- )


-- ,tab_pred as 
-- (
-- SELECT 
-- a.*,
-- b.province
-- from
-- (
--     select 
--     hotel_id
--     ,remain_hr
--     ,bizday
--     , occ_l0d_pred_xgb_l0h_htl as prec_final_occ
--     , occ_cur_htl
--     from algo_workspace_stand.ads_pricing_sample_occ_pred_flatten_72h_d
--     -- 0605开始为新版本
--     WHERE pt BETWEEN '${pt_start}' and '${pt_end}'
--     and remain_hr BETWEEN ${remain_hr_start} and ${remain_hr_end}
-- ) a 
-- inner JOIN tab_hotel b  
-- on a.hotel_id=b.hotel_id
-- )


,tab_pred as 
(
SELECT 
a.*,
b.province
from
    (
    select 
    hotel_id
    ,bizday
    ,remain_hr
    ,max(occ_cur_htl) as occ_cur_htl
    ,max(prec_final_occ) as prec_final_occ
    from
    (    
    SELECT
        split(itemid,'@')[0] as hotel_id,
        split(itemid,'@')[1] as bizday,
        cast(split(itemid,'@')[2] as int) as remain_hr,
        GET_JSON_OBJECT(after, '$.resultValues[2]') as occ_cur_htl,
        GET_JSON_OBJECT(after, '$.resultValues[84]') as prec_final_occ
        -- GET_JSON_OBJECT(after, '$.resultValues[86]') as prec_final_occ
    FROM algo_workspace_stand.easlog_pricing_callback_log
    WHERE ds BETWEEN '${ds_start}' AND '${ds_end}'
      AND module = 'predict'

    AND `model` = 'occ_pred_tft_v2'
    AND request_id RLIKE '^(prod_[0-9]{8}_)?[0-9]+$'


    -- AND `model` = 'occ_pred_tft_v2_1'
    -- AND request_id like '%prod_20260603_%'


    ) a 
    group by hotel_id,bizday,remain_hr
    ) a 
inner JOIN tab_hotel b  
on a.hotel_id=b.hotel_id
where remain_hr BETWEEN ${remain_hr_start} and ${remain_hr_end}
)


-- ,occ_cur as (
-- SELECT hotel_id,bizday,occ_cur_htl,remain_hr
-- case when occ_cur_htl>= 0 and occ_cur_htl<0.3  then 'occ_0_3'
--      when occ_cur_htl>= 0.3 and occ_cur_htl<0.5  then 'occ_3_5'
--      when occ_cur_htl>= 0.5 and occ_cur_htl<0.7  then 'occ_5_7'
--      when occ_cur_htl>= 0.7 and occ_cur_htl<0.8  then 'occ_7_8'
--      when occ_cur_htl>= 0.8 and occ_cur_htl<0.9  then 'occ_8_9'
--      when occ_cur_htl>= 0.9   then 'occ_9_'
--     end as cur_occ_level
--    from algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d
-- WHERE pt BETWEEN '${pt_start}' and '${pt_end}'
-- -- and remain_hr BETWEEN ${remain_hr_start} and ${remain_hr_end}
-- and remain_hr=48
-- )

,final_occ_tmp as (
select hotel_id,bizday,max(final_occ) as final_occ from (
SELECT hotel_id,bizday,occ_cur_htl as final_occ
   from algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d
WHERE pt BETWEEN '${pt_start}' and '${pt_end}'
and remain_hr=0
union all
select
    hotelid as hotel_id
        ,bizday
        ,roomday/roomcount as final_occ
from hz_dw_dws.dws_future_hotel_bizday_revenue_d
where dt BETWEEN '${yyyy_mm_start}' and '${yyyy_mm_end}'
    and bizday BETWEEN '${pt_start}' and '${pt_end}'
    and roomcount>0
) a
 GROUP BY hotel_id,bizday
)


,final_occ as (
SELECT 
a.*,
b.province
from final_occ_tmp a 
inner JOIN tab_hotel b  
on a.hotel_id=b.hotel_id
)

-- SELECT count(1),sum(case when province is not null then 1 end) from final_occ;

,pred_full as (
select 
     hotel_id
    -- ,province
    ,bizday
    ,1 as pred_full_flag
from (
select 
        hotel_id
        -- ,province
        ,bizday
        ,remain_hr
        ,              case when prec_final_occ>=${occ_threshold} then 1 else 0 end as occ_flag
        ,COALESCE(lead(case when prec_final_occ>=${occ_threshold} then 1 else 0 end) over(partition by hotel_id,bizday order by remain_hr) ,0) as last1_occ_flag
        ,COALESCE(lead(case when prec_final_occ>=${occ_threshold} then 1 else 0 end, 2) over(partition by hotel_id,bizday order by remain_hr) ,0) as last2_occ_flag
        ,COALESCE(lead(case when prec_final_occ>=${occ_threshold} then 1 else 0 end, 3) over(partition by hotel_id,bizday order by remain_hr) ,0) as last3_occ_flag
        ,COALESCE(lead(case when prec_final_occ>=${occ_threshold} then 1 else 0 end, 4) over(partition by hotel_id,bizday order by remain_hr) ,0) as last4_occ_flag
        ,COALESCE(lead(case when prec_final_occ>=${occ_threshold} then 1 else 0 end, 5) over(partition by hotel_id,bizday order by remain_hr) ,0) as last5_occ_flag
        ,COALESCE(lead(case when prec_final_occ>=${occ_threshold} then 1 else 0 end, 6) over(partition by hotel_id,bizday order by remain_hr) ,0) as last6_occ_flag
        ,COALESCE(lead(case when prec_final_occ>=${occ_threshold} then 1 else 0 end, 7) over(partition by hotel_id,bizday order by remain_hr) ,0) as last7_occ_flag
        ,COALESCE(lead(case when prec_final_occ>=${occ_threshold} then 1 else 0 end, 8) over(partition by hotel_id,bizday order by remain_hr) ,0) as last8_occ_flag
        ,COALESCE(lead(case when prec_final_occ>=${occ_threshold} then 1 else 0 end, 9) over(partition by hotel_id,bizday order by remain_hr) ,0) as last9_occ_flag
        ,COALESCE(lead(case when prec_final_occ>=${occ_threshold} then 1 else 0 end, 10) over(partition by hotel_id,bizday order by remain_hr) ,0) as last10_occ_flag
        ,COALESCE(lead(case when prec_final_occ>=${occ_threshold} then 1 else 0 end, 11) over(partition by hotel_id,bizday order by remain_hr) ,0) as last11_occ_flag

    from tab_pred
) t
where 
-- 此处需要根据num_threshold值做调整。num_threshold为多大，就开放多少个值
occ_flag
-- +last1_occ_flag
-- +last2_occ_flag
-- +last3_occ_flag
-- +last4_occ_flag
-- +last5_occ_flag
-- +last6_occ_flag
-- +last7_occ_flag
-- +last8_occ_flag
-- +last9_occ_flag
-- +last10_occ_flag
-- +last11_occ_flag
>=${num_threshold}
group by hotel_id,bizday
)

-- SELECT * from pred_full;

-- 预测满房准确率与召回率
,tab_each_day as (
select 
bbb.province,bbb.bizday,
${occ_threshold} as occ_hold,
${num_threshold} as n,
    -- b.bizday,
     sum(case when pred_full_flag=1 and final_occ>=0.95 then 1 else 0 end) as TP  -- 预测满房且实际满房的酒店数(满房预测正确)
    ,sum(case when pred_full_flag=1 and final_occ<0.95 then 1 else 0 end) as FP  -- 预测满房但实际不满房的酒店数(满房预测错误)
    ,sum(case when pred_full_flag is null and final_occ>=0.95 then 1 else 0 end) as FN  -- 预测不满房但实际满房的酒店数(漏召回)
    ,sum(case when pred_full_flag=1 then 1 else 0 end) as pred_full_count  -- 预测满房的酒店总数
    ,sum(case when final_occ>=0.95 then 1 else 0 end) as actual_full_count  -- 实际满房的酒店总数
    ,sum(case when pred_full_flag=1 and final_occ>=0.95 then 1 else 0 end)*1.0 / sum(case when pred_full_flag=1 then 1 else 0 end) as precision_rate  -- 准确率 = TP / 预测满房数
    ,sum(case when pred_full_flag=1 and final_occ>=0.95 then 1 else 0 end)*1.0 / sum(case when final_occ>=0.95 then 1 else 0 end) as recall_rate  -- 召回率 = TP / 实际满房数
from final_occ bbb
left join pred_full a 
on a.hotel_id=bbb.hotel_id and a.bizday=bbb.bizday

-- left join occ_cur cur
-- on bbb.hotel_id=cur.hotel_id and bbb.bizday=cur.bizday
-- and a.hotel_id=cur.hotel_id and a.bizday=cur.bizday

GROUP BY bbb.province,bbb.bizday
)

-- SELECT * from tab_each_day;


SELECT 
province,occ_hold,n
,sum(TP) as TP
,sum(FP) as FP
,sum(FN) as FN
,sum(pred_full_count) as pred_full_count
,sum(actual_full_count) as actual_full_count
,sum(TP) / sum(pred_full_count) as precision_rate
,sum(TP) / sum(actual_full_count) as recall_rate
from tab_each_day
-- where ((bizday BETWEEN '2026-06-12' AND '2026-06-14') or (bizday BETWEEN '2026-06-19' AND '2026-06-21'))
GROUP BY  province,occ_hold,n;
 