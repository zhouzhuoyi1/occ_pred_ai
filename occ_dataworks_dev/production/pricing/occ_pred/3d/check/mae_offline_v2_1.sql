with tab_joined as 
(
SELECT  
 c.bizday
,c.remain_hr
,c.hotel_id
,c.occ_l0d_htl as real_occ
,c.occ_cur_htl+c.occ_rtd_htl_pickup_pred as chronos_pred
,x.occ_l0d_pred_xgb_l0h_htl as xgb_pred
,x.occ_cur_htl+x.occ_rtd_pickup_htl as xgb_real

FROM algo_workspace_stand.ads_pricing_hotel_feat_chronos_pred_result_d_v2 c
INNER JOIN algo_workspace_stand.ads_pricing_sample_occ_pred_flatten_72h_d x
ON c.bizday=x.bizday
AND c.remain_hr=x.remain_hr
AND c.hotel_id=x.hotel_id
where c.pt BETWEEN '2026-06-11' and '2026-06-17'
AND x.pt BETWEEN '2026-06-11' and '2026-06-17'
-- and c.remain_hr in (24,48,72)
and c.remain_hr in (23,47,71)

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
WHERE pt = '2026-06-11'
AND hotelstateid = 1
AND isinternational = 0
and province in ('上海市','浙江省')
)

SELECT 
province
,bizday
,remain_hr
,count(1) as hotel_cnt
,avg(abs(chronos_pred - real_occ)) as chronos_mae
,avg(abs(xgb_pred - xgb_real)) as xgb_mae
,avg(chronos_pred) as chronos_pred_avg
,avg(xgb_pred) as xgb_pred_avg
,avg(real_occ) as chronos_real_avg
,avg(xgb_real) as xgb_real_avg
FROM tab_joined a

INNER JOIN tab_valid v
on a.hotel_id=v.hotel_id

GROUP BY province,bizday,remain_hr
ORDER BY province,bizday,remain_hr;



WITH tab_joined AS 
(
    SELECT  c.bizday
            ,c.remain_hr
            ,c.hotel_id
            ,c.occ_l0d_htl AS real_occ
            ,c.occ_cur_htl + c.occ_rtd_htl_pickup_pred AS chronos_pred
            ,x.occ_l0d_pred_xgb_l0h_htl AS xgb_pred
            ,x.occ_cur_htl + x.occ_rtd_pickup_htl AS xgb_real
    FROM    ads_pricing_hotel_feat_chronos_pred_result_d c
    INNER JOIN ads_pricing_sample_occ_pred_flatten_72h_d x
    ON      c.bizday = x.bizday
    AND     c.remain_hr = x.remain_hr
    AND     c.hotel_id = x.hotel_id
    WHERE   c.pt BETWEEN '2026-04-15' AND '2026-04-22'
    AND     x.pt BETWEEN '2026-04-15' AND '2026-04-22'
    AND     c.remain_hr IN (24,48,72)
)
SELECT  bizday
        ,remain_hr
        ,COUNT(1) AS hotel_cnt
        ,AVG(abs(chronos_pred - real_occ)) AS chronos_mae
        ,AVG(abs(xgb_pred - xgb_real)) AS xgb_mae
        ,AVG(chronos_pred) AS chronos_pred_avg
        ,AVG(xgb_pred) AS xgb_pred_avg
        ,AVG(real_occ) AS chronos_real_avg
        ,AVG(xgb_real) AS xgb_real_avg
FROM    tab_joined
GROUP BY bizday
         ,remain_hr
ORDER BY bizday,remain_hr
;



WITH tab_joined AS 
(
    SELECT  c.bizday
            ,c.remain_hr
            ,c.hotel_id
            ,c.occ_l0d_htl AS real_occ
            ,c.occ_cur_htl + c.occ_rtd_htl_pickup_pred AS chronos_pred
    FROM    ads_pricing_hotel_feat_chronos_pred_result_d_150 c
        -- FROM    algo_workspace_stand.ads_pricing_hotel_feat_chronos_pred_result_d c
--     FROM    ads_pricing_hotel_feat_chronos_pred_result_d_holiday c
    WHERE   c.pt BETWEEN '2026-03-01' AND '2026-05-30'
    AND     c.remain_hr IN (24,48,72)
)
SELECT  bizday
        ,remain_hr
        ,COUNT(1) AS hotel_cnt
        ,AVG(abs(chronos_pred - real_occ)) AS chronos_mae
        ,AVG(chronos_pred) AS chronos_pred_avg
        ,AVG(real_occ) AS chronos_real_avg
FROM    tab_joined
GROUP BY bizday
         ,remain_hr
ORDER BY bizday,remain_hr
;




WITH tab_a AS 
(
    SELECT  c.bizday
            ,c.remain_hr
            ,c.hotel_id
            ,c.occ_l0d_htl AS real_occ
            ,c.occ_cur_htl + c.occ_rtd_htl_pickup_pred AS chronos_pred
    FROM    ads_pricing_hotel_feat_chronos_pred_result_d_holiday c
    WHERE   c.pt BETWEEN '2026-01-01' AND '2026-05-30'
    AND     c.remain_hr IN (24,48,72)
)
,tab_b AS 
(
    SELECT  c.bizday
            ,c.remain_hr
            ,c.hotel_id
            ,c.occ_l0d_htl AS real_occ
            ,c.occ_cur_htl + c.occ_rtd_htl_pickup_pred AS chronos_pred
    FROM    ads_pricing_hotel_feat_chronos_pred_result_d_150 c
    WHERE   c.pt BETWEEN '2026-01-01' AND '2026-05-30'
    AND     c.remain_hr IN (24,48,72)
)

,tab_h as (
SELECT 
 a.bizday
,a.remain_hr
,case when a.bizday in ('2026-01-01','2026-01-02','2026-01-03',
 '2026-02-15','2026-02-16','2026-02-17','2026-02-18','2026-02-19',
 '2026-02-20','2026-02-21','2026-02-22','2026-02-23',
 '2026-04-04','2026-04-05','2026-04-06',
 '2026-05-01','2026-05-02','2026-05-03','2026-05-04','2026-05-05',
 '2026-06-19','2026-06-20','2026-06-21',
 '2026-09-25','2026-09-26','2026-09-27',
 '2026-10-01','2026-10-02','2026-10-03','2026-10-04',
 '2026-10-05','2026-10-06','2026-10-07') then 1 else 0 end as is_holiday
,AVG(abs(a.chronos_pred - a.real_occ)) AS h_mae
,AVG(abs(b.chronos_pred - b.real_occ)) AS nh_mae
,AVG(a.chronos_pred) AS h_pred_avg
,AVG(b.chronos_pred) AS nh_pred_avg
,AVG(a.real_occ) AS real_avg
,AVG(b.real_occ) AS real_avg_2
from tab_a a 
INNER join
tab_b b
on a.bizday=b.bizday
and a.hotel_id=b.hotel_id
and a.remain_hr=b.remain_hr
GROUP BY a.bizday,a.remain_hr
)

SELECT  * from tab_h


-- SELECT 
-- is_holiday,remain_hr
-- ,avg(h_mae) as h_mae
-- ,avg(nh_mae) as nh_mae
-- ,avg(h_pred_avg) as h_pred_avg
-- ,avg(nh_pred_avg) as nh_pred_avg
-- ,avg(real_avg) as real_avg
-- ,avg(real_avg_2) as real_avg_2

-- ,sum(case when (h_mae<=nh_mae) then 1 else 0 end) as h_better_days
-- ,count(1) as  total_days
-- ,(1.0000*sum(case when (h_mae<=nh_mae) then 1 else 0 end) / count(1)) as h_better_rate

-- from tab_h
-- GROUP BY is_holiday,remain_hr

;







WITH tab_joined AS 
(
    SELECT  c.bizday
            ,c.remain_hr
            ,c.hotel_id
            ,c.occ_l0d_htl AS real_occ
            ,c.occ_cur_htl + c.occ_rtd_htl_pickup_pred AS chronos_pred
    FROM    ads_pricing_hotel_feat_chronos_pred_result_d c
    
    WHERE   c.pt BETWEEN '2026-04-15' AND '2026-04-22'
    AND     c.remain_hr IN (24,48,72)
    
)
SELECT  bizday,remain_hr
        ,COUNT(1) AS hotel_cnt
        ,AVG(abs(chronos_pred - real_occ)) AS chronos_mae
        -- ,AVG(abs(xgb_pred - xgb_real)) AS xgb_mae
        ,AVG(chronos_pred) AS chronos_pred_avg
        -- ,AVG(xgb_pred) AS xgb_pred_avg
        ,AVG(real_occ) AS chronos_real_avg
        -- ,AVG(xgb_real) AS xgb_real_avg
FROM    tab_joined
GROUP BY bizday,remain_hr
ORDER BY bizday,remain_hr
;




with tab_joined as 
(
SELECT  
 c.bizday
,c.remain_hr
,c.hotel_id
,c.occ_l0d_htl as real_occ
,c.occ_cur_htl+c.occ_rtd_htl_pickup_pred as chronos_pred
FROM 
-- algo_workspace_stand.ads_pricing_hotel_feat_chronos_pred_result_d c
algo_workspace_dev.ads_pricing_hotel_feat_chronos_pred_result_d_holiday c
where c.pt BETWEEN '2026-05-21' and '2026-05-21'
and c.remain_hr in (72)
)

,tab_real as (
select hotel_id,bizday,remain_hr,occ_cur_htl from algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d
WHERE pt BETWEEN '2026-05-21' and '2026-06-01'
and remain_hr=0
)

SELECT 
a.bizday,
a.remain_hr
,count(1) as hotel_cnt
,avg(abs(chronos_pred - real_occ)) as chronos_mae
,avg(abs(chronos_pred - occ_cur_htl)) as chronos_mae
-- ,avg(abs(xgb_pred - xgb_real)) as xgb_mae
,avg(chronos_pred) as chronos_pred_avg
-- ,avg(xgb_pred) as xgb_pred_avg
,avg(real_occ) as chronos_real_avg
,avg(occ_cur_htl) as real_avg
-- ,avg(xgb_real) as xgb_real_avg
FROM tab_joined a
INNER  JOIN tab_real b
on a.hotel_id=b.hotel_id
and a.bizday=b.bizday
-- GROUP BY bizday,remain_hr
-- ORDER BY bizday,remain_hr;
GROUP BY a.bizday,a.remain_hr
ORDER BY a.bizday,a.remain_hr;


SELECT  
 c.bizday
,c.remain_hr
,c.hotel_id
,c.occ_l0d_htl as real_occ
,c.occ_cur_htl+c.occ_rtd_htl_pickup_pred as chronos_pred
FROM 
algo_workspace_stand.ads_pricing_hotel_feat_chronos_pred_result_d c
-- algo_workspace_dev.ads_pricing_hotel_feat_chronos_pred_result_d_holiday c
where c.pt BETWEEN '2026-03-19' and '2026-03-25'
and c.remain_hr in (72)
;





-- stand 库
SELECT COUNT(*) AS cnt_stand
FROM algo_workspace_stand.ads_pricing_hotel_feat_chronos_pred_result_d
WHERE pt = '2026-04-15';

-- dev 库
SELECT COUNT(*) AS cnt_dev
FROM algo_workspace_dev.ads_pricing_hotel_feat_chronos_pred_result_d
WHERE pt = '2026-04-15';

