-- 笛卡尔积
SET odps.sql.allow.cartesian = true
;

WITH tab_seq AS 
(
    SELECT  hotel_id
            ,bizday
            ,cityno
            ,areano
            ,hotel_inner_grade_id
            ,remain_hr_96h_seq
            ,remain_hr_ts_96h_seq
            ,roomcount_dow_htl_96h_seq
            ,otb_dow_htl_96h_seq
            ,occ_dow_htl_96h_seq
            ,roomcount_dow_city_96h_seq
            ,otb_dow_city_96h_seq
            ,occ_dow_city_96h_seq
            ,roomcount_dow_area_96h_seq
            ,otb_dow_area_96h_seq
            ,occ_dow_area_96h_seq
            ,roomcount_dow_city_brandlevel_96h_seq
            ,otb_dow_city_brandlevel_96h_seq
            ,occ_dow_city_brandlevel_96h_seq
            ,roomcount_dow_area_brandlevel_96h_seq
            ,otb_dow_area_brandlevel_96h_seq
            ,occ_dow_area_brandlevel_96h_seq
            ,rt_mktprice_dow_htl_basicroom_96h_seq
            ,rt_mktprice_dow_city_96h_seq
            ,rt_mktprice_dow_area_96h_seq
            ,rt_mktprice_dow_city_brandlevel_96h_seq
            ,rt_mktprice_dow_area_brandlevel_96h_seq
            ,exp_uv_l3dtr_dow_htl_hr_sum_96h_seq
            ,clk_uv_l3dtr_dow_htl_hr_sum_96h_seq
            ,exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq
            ,clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq
            ,exp_uv_l3dtr_dow_htl_hr_sum_city_96h_seq
            ,clk_uv_l3dtr_dow_htl_hr_sum_city_96h_seq
            ,exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq
            ,clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq
            ,exp_uv_l3dtr_dow_htl_hr_sum_area_96h_seq
            ,clk_uv_l3dtr_dow_htl_hr_sum_area_96h_seq
            ,exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq
            ,clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq
            ,exp_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
            ,clk_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
            ,exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
            ,clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
            ,exp_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
            ,clk_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
            ,exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
            ,clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
            ,snap_1152_seq__event_unix_time
            ,real_1152_seq__event_unix_time
            ,snap_1152_seq__room_count
            ,real_1152_seq__room_day_rt
            ,snap_1152_seq__base_price
            ,snap_1152_seq__base_price_avg_area_grade
            ,snap_1152_seq__exposure_uv
            ,snap_1152_seq__click_uv
            ,snap_1152_seq__exposure_order_prob
            ,snap_1152_seq__click_order_prob
            ,snap_1152_seq__room_count_area
            ,snap_1152_seq__room_day_area
            ,pt
    FROM    algo_workspace_stand.ads_pricing_sample_hotel_seq_feat_96h_d_v2
    WHERE   pt = '${p1d}'
)
,tab_hour AS 
(
    SELECT  h.cur_remain_hour
            ,p.predict_remain_hour
    FROM    (
                SELECT  EXPLODE(
                                ARRAY(1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,71,72)
                ) AS cur_remain_hour
            ) h
    CROSS JOIN  (
                    -- SELECT explode(array(0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,71)) AS predict_remain_hour
                    SELECT  EXPLODE(ARRAY(0)) AS predict_remain_hour
                ) p
    WHERE   p.predict_remain_hour < h.cur_remain_hour
)
,tab_chronos AS 
(
    SELECT   hotel_id
            ,remain_hr
            ,bizday
            ,occ_rtd_htl_pickup_pred_pctile_10 as pred_pickup_01
            ,occ_rtd_htl_pickup_pred_pctile_90 as pred_pickup_09
            ,occ_rtd_htl_pickup_pred as pred_pickup
    FROM    algo_workspace_stand.ads_pricing_hotel_feat_chronos_pred_result_d_v2
    WHERE   pt = '${p1d}'
)
-- 将tab_seq与tab_hour进行cross join，并添加request_time字段
,tab_cross_joined AS 
(
    SELECT  hotel_id
            ,bizday
            ,cityno
            ,areano
            ,hotel_inner_grade_id
            ,remain_hr_96h_seq
            ,remain_hr_ts_96h_seq
            ,roomcount_dow_htl_96h_seq
            ,otb_dow_htl_96h_seq
            ,occ_dow_htl_96h_seq
            ,roomcount_dow_city_96h_seq
            ,otb_dow_city_96h_seq
            ,occ_dow_city_96h_seq
            ,roomcount_dow_area_96h_seq
            ,otb_dow_area_96h_seq
            ,occ_dow_area_96h_seq
            ,roomcount_dow_city_brandlevel_96h_seq
            ,otb_dow_city_brandlevel_96h_seq
            ,occ_dow_city_brandlevel_96h_seq
            ,roomcount_dow_area_brandlevel_96h_seq
            ,otb_dow_area_brandlevel_96h_seq
            ,occ_dow_area_brandlevel_96h_seq
            ,rt_mktprice_dow_htl_basicroom_96h_seq
            ,rt_mktprice_dow_city_96h_seq
            ,rt_mktprice_dow_area_96h_seq
            ,rt_mktprice_dow_city_brandlevel_96h_seq
            ,rt_mktprice_dow_area_brandlevel_96h_seq
            ,exp_uv_l3dtr_dow_htl_hr_sum_96h_seq
            ,clk_uv_l3dtr_dow_htl_hr_sum_96h_seq
            ,exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq
            ,clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq
            ,exp_uv_l3dtr_dow_htl_hr_sum_city_96h_seq
            ,clk_uv_l3dtr_dow_htl_hr_sum_city_96h_seq
            ,exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq
            ,clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq
            ,exp_uv_l3dtr_dow_htl_hr_sum_area_96h_seq
            ,clk_uv_l3dtr_dow_htl_hr_sum_area_96h_seq
            ,exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq
            ,clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq
            ,exp_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
            ,clk_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
            ,exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
            ,clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
            ,exp_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
            ,clk_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
            ,exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
            ,clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
            ,snap_1152_seq__event_unix_time
            ,real_1152_seq__event_unix_time
            ,snap_1152_seq__room_count
            ,real_1152_seq__room_day_rt
            ,snap_1152_seq__base_price
            ,snap_1152_seq__base_price_avg_area_grade
            ,snap_1152_seq__exposure_uv
            ,snap_1152_seq__click_uv
            ,snap_1152_seq__exposure_order_prob
            ,snap_1152_seq__click_order_prob
            ,snap_1152_seq__room_count_area
            ,snap_1152_seq__room_day_area
            ,pt
            ,h.cur_remain_hour
            ,h.predict_remain_hour
            ,UNIX_TIMESTAMP(TO_DATE(s.bizday)) - (
                        (
                                    h.cur_remain_hour - 24
                        ) * 3600
            ) AS request_time
            ,UNIX_TIMESTAMP(TO_DATE(s.bizday)) - (
                        FLOOR(h.cur_remain_hour / 24.0) * 3600
            ) AS day_time
            ,UNIX_TIMESTAMP(TO_DATE(s.bizday)) - (
                        (
                                    h.cur_remain_hour - 24
                        ) * 3600
            ) AS window_time
            ,UNIX_TIMESTAMP(TO_DATE(s.bizday)) - (
                        (
                                    h.cur_remain_hour - 24
                        ) * 3600
            ) AS hour_time
            ,UNIX_TIMESTAMP(TO_DATE(s.bizday)) - (
                        (
                                    h.predict_remain_hour - 24
                        ) * 3600
            ) AS predict_time
    FROM    tab_seq s
    CROSS JOIN tab_hour h
)
-- 最后与tab_chronos进行left join
,final_result AS 
(
    SELECT  c.hotel_id
            ,c.bizday
            ,c.cityno
            ,c.areano
            ,c.hotel_inner_grade_id
            ,c.remain_hr_96h_seq
            ,c.remain_hr_ts_96h_seq
            ,c.roomcount_dow_htl_96h_seq
            ,c.otb_dow_htl_96h_seq
            ,c.occ_dow_htl_96h_seq
            ,c.roomcount_dow_city_96h_seq
            ,c.otb_dow_city_96h_seq
            ,c.occ_dow_city_96h_seq
            ,c.roomcount_dow_area_96h_seq
            ,c.otb_dow_area_96h_seq
            ,c.occ_dow_area_96h_seq
            ,c.roomcount_dow_city_brandlevel_96h_seq
            ,c.otb_dow_city_brandlevel_96h_seq
            ,c.occ_dow_city_brandlevel_96h_seq
            ,c.roomcount_dow_area_brandlevel_96h_seq
            ,c.otb_dow_area_brandlevel_96h_seq
            ,c.occ_dow_area_brandlevel_96h_seq
            ,c.rt_mktprice_dow_htl_basicroom_96h_seq
            ,c.rt_mktprice_dow_city_96h_seq
            ,c.rt_mktprice_dow_area_96h_seq
            ,c.rt_mktprice_dow_city_brandlevel_96h_seq
            ,c.rt_mktprice_dow_area_brandlevel_96h_seq
            ,c.exp_uv_l3dtr_dow_htl_hr_sum_96h_seq
            ,c.clk_uv_l3dtr_dow_htl_hr_sum_96h_seq
            ,c.exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq
            ,c.clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq
            ,c.exp_uv_l3dtr_dow_htl_hr_sum_city_96h_seq
            ,c.clk_uv_l3dtr_dow_htl_hr_sum_city_96h_seq
            ,c.exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq
            ,c.clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq
            ,c.exp_uv_l3dtr_dow_htl_hr_sum_area_96h_seq
            ,c.clk_uv_l3dtr_dow_htl_hr_sum_area_96h_seq
            ,c.exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq
            ,c.clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq
            ,c.exp_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
            ,c.clk_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
            ,c.exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
            ,c.clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
            ,c.exp_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
            ,c.clk_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
            ,c.exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
            ,c.clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
            ,c.snap_1152_seq__event_unix_time
            ,c.real_1152_seq__event_unix_time
            ,c.snap_1152_seq__room_count
            ,c.real_1152_seq__room_day_rt
            ,c.snap_1152_seq__base_price
            ,c.snap_1152_seq__base_price_avg_area_grade
            ,c.snap_1152_seq__exposure_uv
            ,c.snap_1152_seq__click_uv
            ,c.snap_1152_seq__exposure_order_prob
            ,c.snap_1152_seq__click_order_prob
        
            ,c.snap_1152_seq__room_count_area
            ,c.snap_1152_seq__room_day_area

            ,c.cur_remain_hour
            ,c.predict_remain_hour
            ,c.request_time
            ,c.day_time
            ,c.window_time
            ,c.hour_time
            ,c.predict_time
            ,ch.pred_pickup_01
            ,ch.pred_pickup_09
            ,ch.pred_pickup
            ,c.pt
    FROM    tab_cross_joined c
    LEFT JOIN tab_chronos ch
    ON      c.hotel_id = ch.hotel_id
    AND     c.bizday = ch.bizday
    AND     c.cur_remain_hour = ch.remain_hr
    WHERE   cityno IS NOT NULL
)
INSERT OVERWRITE TABLE ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_v2 PARTITION (pt)
SELECT   hotel_id
        ,bizday
        ,cityno
        ,areano
        ,hotel_inner_grade_id
        ,remain_hr_96h_seq
        ,remain_hr_ts_96h_seq
        ,roomcount_dow_htl_96h_seq
        ,otb_dow_htl_96h_seq
        ,occ_dow_htl_96h_seq
        ,roomcount_dow_city_96h_seq
        ,otb_dow_city_96h_seq
        ,occ_dow_city_96h_seq
        ,roomcount_dow_area_96h_seq
        ,otb_dow_area_96h_seq
        ,occ_dow_area_96h_seq
        ,roomcount_dow_city_brandlevel_96h_seq
        ,otb_dow_city_brandlevel_96h_seq
        ,occ_dow_city_brandlevel_96h_seq
        ,roomcount_dow_area_brandlevel_96h_seq
        ,otb_dow_area_brandlevel_96h_seq
        ,occ_dow_area_brandlevel_96h_seq
        ,rt_mktprice_dow_htl_basicroom_96h_seq
        ,rt_mktprice_dow_city_96h_seq
        ,rt_mktprice_dow_area_96h_seq
        ,rt_mktprice_dow_city_brandlevel_96h_seq
        ,rt_mktprice_dow_area_brandlevel_96h_seq
        ,exp_uv_l3dtr_dow_htl_hr_sum_96h_seq
        ,clk_uv_l3dtr_dow_htl_hr_sum_96h_seq
        ,exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq
        ,clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq
        ,exp_uv_l3dtr_dow_htl_hr_sum_city_96h_seq
        ,clk_uv_l3dtr_dow_htl_hr_sum_city_96h_seq
        ,exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq
        ,clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq
        ,exp_uv_l3dtr_dow_htl_hr_sum_area_96h_seq
        ,clk_uv_l3dtr_dow_htl_hr_sum_area_96h_seq
        ,exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq
        ,clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq
        ,exp_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
        ,clk_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
        ,exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
        ,clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq
        ,exp_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
        ,clk_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
        ,exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
        ,clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq
        ,snap_1152_seq__event_unix_time
        ,real_1152_seq__event_unix_time
        ,snap_1152_seq__room_count
        ,real_1152_seq__room_day_rt
        ,snap_1152_seq__base_price
        ,snap_1152_seq__base_price_avg_area_grade
        ,snap_1152_seq__exposure_uv
        ,snap_1152_seq__click_uv
        ,snap_1152_seq__exposure_order_prob
        ,snap_1152_seq__click_order_prob

        ,snap_1152_seq__room_count_area
        ,snap_1152_seq__room_day_area
        
        ,cur_remain_hour as remain_hour
        ,predict_remain_hour
        ,request_time
        ,day_time
        ,window_time
        ,hour_time
        ,predict_time
        ,pred_pickup_01
        ,pred_pickup_09
        ,pred_pickup
        ,pt
FROM    final_result
where 1=1
and hotel_id is not null
and bizday is not null
and cityno is not null
and areano is not null
and hotel_inner_grade_id is not null
and remain_hr_96h_seq is not null
and remain_hr_ts_96h_seq is not null
and roomcount_dow_htl_96h_seq is not null
and otb_dow_htl_96h_seq is not null
and occ_dow_htl_96h_seq is not null
and roomcount_dow_city_96h_seq is not null
and otb_dow_city_96h_seq is not null
and occ_dow_city_96h_seq is not null
and roomcount_dow_area_96h_seq is not null
and otb_dow_area_96h_seq is not null
and occ_dow_area_96h_seq is not null
and roomcount_dow_city_brandlevel_96h_seq is not null
and otb_dow_city_brandlevel_96h_seq is not null
and occ_dow_city_brandlevel_96h_seq is not null
and roomcount_dow_area_brandlevel_96h_seq is not null
and otb_dow_area_brandlevel_96h_seq is not null
and occ_dow_area_brandlevel_96h_seq is not null
and rt_mktprice_dow_htl_basicroom_96h_seq is not null
and rt_mktprice_dow_city_96h_seq is not null
and rt_mktprice_dow_area_96h_seq is not null
and rt_mktprice_dow_city_brandlevel_96h_seq is not null
and rt_mktprice_dow_area_brandlevel_96h_seq is not null
and exp_uv_l3dtr_dow_htl_hr_sum_96h_seq is not null
and clk_uv_l3dtr_dow_htl_hr_sum_96h_seq is not null
and exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq is not null
and clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq is not null
and exp_uv_l3dtr_dow_htl_hr_sum_city_96h_seq is not null
and clk_uv_l3dtr_dow_htl_hr_sum_city_96h_seq is not null
and exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq is not null
and clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq is not null
and exp_uv_l3dtr_dow_htl_hr_sum_area_96h_seq is not null
and clk_uv_l3dtr_dow_htl_hr_sum_area_96h_seq is not null
and exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq is not null
and clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq is not null
and exp_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq is not null
and clk_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq is not null
and exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq is not null
and clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq is not null
and exp_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq is not null
and clk_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq is not null
and exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq is not null
and clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq is not null
and snap_1152_seq__event_unix_time is not null
and real_1152_seq__event_unix_time is not null
and snap_1152_seq__room_count is not null
and real_1152_seq__room_day_rt is not null
and snap_1152_seq__base_price is not null
and snap_1152_seq__base_price_avg_area_grade is not null
and snap_1152_seq__exposure_uv is not null
and snap_1152_seq__click_uv is not null
and snap_1152_seq__exposure_order_prob is not null
and snap_1152_seq__click_order_prob is not null
and snap_1152_seq__room_count_area is not null
and snap_1152_seq__room_day_area is not null

and cur_remain_hour is not null
and predict_remain_hour is not null
and request_time is not null
and day_time is not null
and window_time is not null
and hour_time is not null
and predict_time is not null
and pred_pickup_01 is not null
and pred_pickup_09 is not null
and pred_pickup is not null
;


-- CREATE TABLE if not EXISTS ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_v2 (
--     hotel_id                                                     STRING COMMENT '酒店编码',
--     bizday                                                       STRING COMMENT '营业日(yyyy-mm-dd)',
--     cityno                                                       STRING COMMENT '城市No',
--     areano                                                       STRING COMMENT '商圈编码',
--     hotel_inner_grade_id                                         STRING COMMENT '酒店内部等级id',
--     remain_hr_96h_seq                                            STRING COMMENT '营业日结束剩余小时数_过去96小时序列-从近到远-从近到远',
--     remain_hr_ts_96h_seq                                         STRING COMMENT '营业日时间戳_过去96小时序列-从近到远-从近到远',
--     roomcount_dow_htl_96h_seq                                    STRING COMMENT '同星期_总房量_酒店_过去96小时序列-从近到远',
--     otb_dow_htl_96h_seq                                          STRING COMMENT '同星期_已售间夜_酒店_过去96小时序列-从近到远',
--     occ_dow_htl_96h_seq                                          STRING COMMENT '同星期_出租率_酒店_过去96小时序列-从近到远',
--     roomcount_dow_city_96h_seq                                   STRING COMMENT '同星期_总房量_城市_过去96小时序列-从近到远',
--     otb_dow_city_96h_seq                                         STRING COMMENT '同星期_已售间夜_城市_过去96小时序列-从近到远',
--     occ_dow_city_96h_seq                                         STRING COMMENT '同星期_出租率_城市_过去96小时序列-从近到远',
--     roomcount_dow_area_96h_seq                                   STRING COMMENT '同星期_总房量_商圈_过去96小时序列-从近到远',
--     otb_dow_area_96h_seq                                         STRING COMMENT '同星期_已售间夜_商圈_过去96小时序列-从近到远',
--     occ_dow_area_96h_seq                                         STRING COMMENT '同星期_出租率_商圈_过去96小时序列-从近到远',
--     roomcount_dow_city_brandlevel_96h_seq                        STRING COMMENT '同星期_总房量_品牌等级_城市_过去96小时序列-从近到远',
--     otb_dow_city_brandlevel_96h_seq                              STRING COMMENT '同星期_已售间夜_品牌等级_城市_过去96小时序列-从近到远',
--     occ_dow_city_brandlevel_96h_seq                              STRING COMMENT '同星期_出租率_品牌等级_城市_过去96小时序列-从近到远',
--     roomcount_dow_area_brandlevel_96h_seq                        STRING COMMENT '同星期_总房量_品牌等级_商圈_过去96小时序列-从近到远',
--     otb_dow_area_brandlevel_96h_seq                              STRING COMMENT '同星期_已售间夜_品牌等级_商圈_过去96小时序列-从近到远',
--     occ_dow_area_brandlevel_96h_seq                              STRING COMMENT '同星期_出租率_品牌等级_商圈_过去96小时序列-从近到远',
--     rt_mktprice_dow_htl_basicroom_96h_seq                        STRING COMMENT '同星期_门市价_酒店_基础房型_过去96小时序列-从近到远',
--     rt_mktprice_dow_city_96h_seq                                 STRING COMMENT '同星期_门市价_城市_过去96小时序列-从近到远',
--     rt_mktprice_dow_area_96h_seq                                 STRING COMMENT '同星期_门市价_商圈_过去96小时序列-从近到远',
--     rt_mktprice_dow_city_brandlevel_96h_seq                      STRING COMMENT '同星期_门市价_品牌等级_城市_过去96小时序列-从近到远',
--     rt_mktprice_dow_area_brandlevel_96h_seq                      STRING COMMENT '同星期_门市价_品牌等级_商圈_过去96小时序列-从近到远',
--     exp_uv_l3dtr_dow_htl_hr_sum_96h_seq                          STRING COMMENT '同星期_提前3天至当前_曝光独立用户数_酒店_过去96小时序列-从近到远',
--     clk_uv_l3dtr_dow_htl_hr_sum_96h_seq                          STRING COMMENT '同星期_提前3天至当前_点击独立用户数_酒店_过去96小时序列-从近到远',
--     exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq                 STRING COMMENT '同星期_提前3天至当前_曝光独立用户数的下单概率_酒店_过去96小时序列-从近到远',
--     clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq                 STRING COMMENT '同星期_提前3天至当前_点击独立用户数的下单概率_酒店_过去96小时序列-从近到远',
--     exp_uv_l3dtr_dow_htl_hr_sum_city_96h_seq                     STRING COMMENT '同星期_提前3天至当前_曝光独立用户数_酒店_城市_过去96小时序列-从近到远',
--     clk_uv_l3dtr_dow_htl_hr_sum_city_96h_seq                     STRING COMMENT '同星期_提前3天至当前_点击独立用户数_酒店_城市_过去96小时序列-从近到远',
--     exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq            STRING COMMENT '同星期_提前3天至当前_曝光独立用户数的下单概率_酒店_城市_过去96小时序列-从近到远',
--     clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq            STRING COMMENT '同星期_提前3天至当前_点击独立用户数的下单概率_酒店_城市_过去96小时序列-从近到远',
--     exp_uv_l3dtr_dow_htl_hr_sum_area_96h_seq                     STRING COMMENT '同星期_提前3天至当前_曝光独立用户数_酒店_商圈_过去96小时序列-从近到远',
--     clk_uv_l3dtr_dow_htl_hr_sum_area_96h_seq                     STRING COMMENT '同星期_提前3天至当前_点击独立用户数_酒店_商圈_过去96小时序列-从近到远',
--     exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq            STRING COMMENT '同星期_提前3天至当前_曝光独立用户数的下单概率_酒店_商圈_过去96小时序列-从近到远',
--     clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq            STRING COMMENT '同星期_提前3天至当前_点击独立用户数的下单概率_酒店_商圈_过去96小时序列-从近到远',
--     exp_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq          STRING COMMENT '同星期_提前3天至当前_曝光独立用户数_品牌等级_酒店_城市_过去96小时序列-从近到远',
--     clk_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq          STRING COMMENT '同星期_提前3天至当前_点击独立用户数_品牌等级_酒店_城市_过去96小时序列-从近到远',
--     exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq STRING COMMENT '同星期_提前3天至当前_曝光独立用户数的下单概率_品牌等级_酒店_城市_过去96小时序列-从近到远',
--     clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq STRING COMMENT '同星期_提前3天至当前_点击独立用户数的下单概率_品牌等级_酒店_城市_过去96小时序列-从近到远',
--     exp_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq          STRING COMMENT '同星期_提前3天至当前_曝光独立用户数_品牌等级_酒店_商圈_过去96小时序列-从近到远',
--     clk_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq          STRING COMMENT '同星期_提前3天至当前_点击独立用户数_品牌等级_酒店_商圈_过去96小时序列-从近到远',
--     exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq STRING COMMENT '同星期_提前3天至当前_曝光独立用户数的下单概率_品牌等级_酒店_商圈_过去96小时序列-从近到远',
--     clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq STRING COMMENT '同星期_提前3天至当前_点击独立用户数的下单概率_品牌等级_酒店_商圈_过去96小时序列-从近到远',
--     snap_1152_seq__event_unix_time                               STRING COMMENT '营业日时间戳_过去96小时序列-从近到远-从近到远',
--     real_1152_seq__event_unix_time                               STRING COMMENT '营业日时间戳_过去96小时序列-从近到远-从近到远',
--     snap_1152_seq__room_count                            STRING COMMENT '当前_总房量_酒店_过去96小时序列-从近到远',
--     real_1152_seq__room_day_rt                                   STRING COMMENT '当前_已售间夜_酒店_过去96小时序列-从近到远',
--     snap_1152_seq__base_price                                    STRING COMMENT '当前_门市价_酒店_基础房型_过去96小时序列-从近到远',
--     snap_1152_seq__base_price_avg_area_grade                     STRING COMMENT '当前_门市价_品牌等级_商圈_过去96小时序列-从近到远',
--     snap_1152_seq__exposure_uv                                   STRING COMMENT '提前3天至当前_曝光独立用户数_酒店_过去96小时序列-从近到远',
--     snap_1152_seq__click_uv                                      STRING COMMENT '提前3天至当前_点击独立用户数_酒店_过去96小时序列-从近到远',
--     snap_1152_seq__exposure_order_prob                           STRING COMMENT '提前3天至当前_曝光独立用户数的下单概率_酒店_过去96小时序列-从近到远',
--     snap_1152_seq__click_order_prob                              STRING COMMENT '提前3天至当前_点击独立用户数的下单概率_酒店_过去96小时序列-从近到远',
--     snap_1152_seq__room_count_area STRING COMMENT  '当前_总房量_商圈_过去96小时序列-从近到远',
--     snap_1152_seq__room_day_area STRING COMMENT  '当前_已售间夜_商圈_过去96小时序列-从近到远',

--     remain_hour                                              BIGINT COMMENT '当前剩余小时数',
--     predict_remain_hour                                          BIGINT COMMENT '预测剩余小时数',
--     request_time                                                 BIGINT COMMENT '请求时间戳',
--     day_time                                                     BIGINT COMMENT '日期时间戳',
--     window_time                                                  BIGINT COMMENT '窗口时间戳',
--     hour_time                                                    BIGINT COMMENT '小时时间戳',
--     predict_time                                                 BIGINT COMMENT '预测时间戳',
--     pred_pickup_01                                               DOUBLE COMMENT '预测增量_01',
--     pred_pickup_09                                               DOUBLE COMMENT '预测增量_09',
--     pred_pickup                                                  DOUBLE COMMENT '预测增量'
-- )
-- COMMENT '酒店综合特征序列汇总表（训练采样表）'
-- PARTITIONED BY (pt STRING)
-- LIFECYCLE 365;

-- ALTER TABLE ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_v2
-- CHANGE COLUMN cur_remain_hour remain_hour BIGINT COMMENT '当前剩余小时数';
