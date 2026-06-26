--@exclude_input=algo_workspace_dev.dws_trd_pricing_otb_occ_pred_3d_flatten_d
--@exclude_input=algo_workspace_dev.ads_pricing_hotel_seq_feat_96h_d
-- =====================================================
-- 综合特征表建表语句
-- temp.sql 查询结果对应的建表语句
-- MaxCompute语法
-- =====================================================

-- -- -- -- drop table ads_pricing_hotel_comprehensive_features_d;
-- CREATE TABLE IF NOT EXISTS ads_pricing_hotel_comprehensive_features_d (
--     hotel_bizday_id                        STRING    COMMENT '酒店业务天ID',
--     hotel_id                               STRING    COMMENT '酒店ID',
--     bizday                                 STRING    COMMENT '业务日期',
--     cityno                                 STRING    COMMENT '城市编号',
--     areano                                 STRING    COMMENT '商圈编号',
--     hotel_inner_grade_id                   STRING    COMMENT '酒店内部等级ID',

--     -- 序列特征字段
--     remain_hr_96h_seq                      STRING    COMMENT '剩余小时序列(96h)',
--     remain_hr_ts_96h_seq                   STRING    COMMENT '时间戳剩余小时序列(96h)',
--     rt_mktprice_cur_htl_basicroom_96h_seq STRING    COMMENT '酒店当前市场价序列(96h)，分号分隔',
    
--     roomcount_cur_htl_96h_seq              STRING    COMMENT '酒店当前房型数量序列(96h)',
--     otb_cur_htl_96h_seq                    STRING    COMMENT '酒店当前OTB序列(96h)',
--     occ_cur_htl_96h_seq                    STRING    COMMENT '酒店当前入住率序列(96h)',

--     exp_uv_l3dtr_htl_hr_sum_96h_seq        STRING    COMMENT '酒店曝光UV近3天小时汇总序列(96h)',
--     clk_uv_l3dtr_htl_hr_sum_96h_seq        STRING    COMMENT '酒店点击UV近3天小时汇总序列(96h)',
--     exp_uv_ord_prob_l3dtr_htl_hr_sum_96h_seq STRING COMMENT '酒店曝光转化概率近3天小时汇总序列(96h)',
--     clk_uv_ord_prob_l3dtr_htl_hr_sum_96h_seq STRING COMMENT '酒店点击转化概率近3天小时汇总序列(96h)',

--     roomcount_dow_htl_96h_seq              STRING    COMMENT '按星期统计的酒店房型数量序列(96h)',
--     otb_dow_htl_96h_seq                    STRING    COMMENT '按星期统计的酒店OTB序列(96h)',
--     occ_dow_htl_96h_seq                    STRING    COMMENT '按星期统计的酒店入住率序列(96h)',
--     roomcount_dow_city_96h_seq             STRING    COMMENT '按星期统计的城市房型数量序列(96h)',
--     otb_dow_city_96h_seq                   STRING    COMMENT '按星期统计的城市OTB序列(96h)',
--     occ_dow_city_96h_seq                   STRING    COMMENT '按星期统计的城市入住率序列(96h)',
--     roomcount_dow_area_96h_seq             STRING    COMMENT '按星期统计的商圈房型数量序列(96h)',
--     otb_dow_area_96h_seq                   STRING    COMMENT '按星期统计的商圈OTB序列(96h)',
--     occ_dow_area_96h_seq                   STRING    COMMENT '按星期统计的商圈入住率序列(96h)',
--     roomcount_dow_city_brandlevel_96h_seq  STRING    COMMENT '按星期统计的城市品牌等级房型数量序列(96h)',
--     otb_dow_city_brandlevel_96h_seq        STRING    COMMENT '按星期统计的城市品牌等级OTB序列(96h)',
--     occ_dow_city_brandlevel_96h_seq        STRING    COMMENT '按星期统计的城市品牌等级入住率序列(96h)',
--     roomcount_dow_area_brandlevel_96h_seq  STRING    COMMENT '按星期统计的商圈品牌等级房型数量序列(96h)',
--     otb_dow_area_brandlevel_96h_seq        STRING    COMMENT '按星期统计的商圈品牌等级OTB序列(96h)',
--     occ_dow_area_brandlevel_96h_seq        STRING    COMMENT '按星期统计的商圈品牌等级入住率序列(96h)',

--     rt_mktprice_dow_htl_basicroom_96h_seq STRING    COMMENT '按星期统计的酒店基础房型市场价序列(96h)',
--     rt_mktprice_dow_city_96h_seq           STRING    COMMENT '按星期统计的城市市场价序列(96h)',
--     rt_mktprice_dow_area_96h_seq           STRING    COMMENT '按星期统计的商区市场价序列(96h)',
--     rt_mktprice_dow_city_brandlevel_96h_seq STRING  COMMENT '按星期统计的城市品牌等级市场价序列(96h)',
--     rt_mktprice_dow_area_brandlevel_96h_seq STRING  COMMENT '按星期统计的商区品牌等级市场价序列(96h)',

--     exp_uv_l3dtr_dow_htl_hr_sum_96h_seq    STRING    COMMENT '按星期统计的酒店曝光UV近3天小时汇总序列(96h)',
--     clk_uv_l3dtr_dow_htl_hr_sum_96h_seq    STRING    COMMENT '按星期统计的酒店点击UV近3天小时汇总序列(96h)',
--     exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq STRING COMMENT '按星期统计的酒店曝光转化概率近3天小时汇总序列(96h)',
--     clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_96h_seq STRING COMMENT '按星期统计的酒店点击转化概率近3天小时汇总序列(96h)',
--     exp_uv_l3dtr_dow_htl_hr_sum_city_96h_seq STRING COMMENT '按星期统计的城市酒店曝光UV近3天小时汇总序列(96h)',
--     clk_uv_l3dtr_dow_htl_hr_sum_city_96h_seq STRING COMMENT '按星期统计的城市酒店点击UV近3天小时汇总序列(96h)',
--     exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq STRING COMMENT '按星期统计的城市酒店曝光转化概率近3天小时汇总序列(96h)',
--     clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq STRING COMMENT '按星期统计的城市酒店点击转化概率近3天小时汇总序列(96h)',
--     exp_uv_l3dtr_dow_htl_hr_sum_area_96h_seq STRING COMMENT '按星期统计的商区酒店曝光UV近3天小时汇总序列(96h)',
--     clk_uv_l3dtr_dow_htl_hr_sum_area_96h_seq STRING COMMENT '按星期统计的商区酒店点击UV近3天小时汇总序列(96h)',
--     exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq STRING COMMENT '按星期统计的商区酒店曝光转化概率近3天小时汇总序列(96h)',
--     clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq STRING COMMENT '按星期统计的商区酒店点击转化概率近3天小时汇总序列(96h)',
--     exp_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq STRING COMMENT '按星期统计的城市品牌级酒店曝光UV近3天小时汇总序列(96h)',
--     clk_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq STRING COMMENT '按星期统计的城市品牌级酒店点击UV近3天小时汇总序列(96h)',
--     exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq STRING COMMENT '按星期统计的城市品牌级酒店曝光转化概率近3天小时汇总序列(96h)',
--     clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq STRING COMMENT '按星期统计的城市品牌级酒店点击转化概率近3天小时汇总序列(96h)',
--     exp_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq STRING COMMENT '按星期统计的商区品牌级酒店曝光UV近3天小时汇总序列(96h)',
--     clk_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq STRING COMMENT '按星期统计的商区品牌级酒店点击UV近3天小时汇总序列(96h)',
--     exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq STRING COMMENT '按星期统计的商区品牌级酒店曝光转化概率近3天小时汇总序列(96h)',
--     clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq STRING COMMENT '按星期统计的商区品牌级酒店点击转化概率近3天小时汇总序列(96h)',

--     -- 交叉连接产生的字段
--     cur_remain_hour                        BIGINT    COMMENT '当前剩余小时',
--     predict_remain_hour                    BIGINT    COMMENT '预测剩余小时',
--     request_time                           BIGINT    COMMENT '请求时间戳',
--     day_time                               BIGINT    COMMENT '请求时间0点时间戳',
--     window_time                            BIGINT    COMMENT '请求时间5分钟切片戳',
--     hour_time                              BIGINT    COMMENT '请求时间小时戳',
--     predict_time                           BIGINT    COMMENT '预测时间戳',

--     -- 预测字段
--     pred_pickup_01                         DOUBLE    COMMENT '预测pickup_01',
--     pred_pickup_09                         DOUBLE    COMMENT '预测pickup_09',
--     pred_pickup                            DOUBLE    COMMENT '预测pickup'
-- )
-- COMMENT '综合特征表'
-- PARTITIONED BY (pt STRING COMMENT '日期分区(yyyy-mm-dd)')
-- ;


-- 笛卡尔积
set odps.sql.allow.cartesian=true;

with tab_seq as (
    select
        hotel_bizday_id
         ,hotel_id
         ,bizday
         ,cityno
         ,areano
         ,hotel_inner_grade_id

         ,remain_hr_96h_seq
         ,remain_hr_ts_96h_seq
         ,rt_mktprice_cur_htl_basicroom_96h_seq

         ,roomcount_cur_htl_96h_seq
         ,otb_cur_htl_96h_seq
         ,occ_cur_htl_96h_seq

         ,exp_uv_l3dtr_htl_hr_sum_96h_seq
         ,clk_uv_l3dtr_htl_hr_sum_96h_seq
         ,exp_uv_ord_prob_l3dtr_htl_hr_sum_96h_seq
         ,clk_uv_ord_prob_l3dtr_htl_hr_sum_96h_seq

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
            ,pt
    from algo_workspace_dev.ads_pricing_hotel_seq_feat_96h_d where pt='${p1d}'
    -- and hotel_id='0100006'
),

tab_hour AS (
    SELECT 
        h.cur_remain_hour,
        p.predict_remain_hour
    FROM (
        SELECT explode(array(1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,71,72)) AS cur_remain_hour
    ) h
    CROSS JOIN (
        -- SELECT explode(array(0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,71)) AS predict_remain_hour
        SELECT explode(array(0)) AS predict_remain_hour
    ) p
    WHERE p.predict_remain_hour < h.cur_remain_hour
),

tab_chronos as (
select hotel_id,remain_hr,bizday
     ,pred_pickup_01,pred_pickup_09,pred_occ_rm00-occ_cur_htl as pred_pickup
from  algo_workspace_dev.dws_trd_pricing_otb_occ_pred_3d_flatten_d
where pt='${p1d}'
),

-- 将tab_seq与tab_hour进行cross join，并添加request_time字段
tab_cross_joined as (
    select 
hotel_bizday_id
         ,hotel_id
         ,bizday
         ,cityno
         ,areano
         ,hotel_inner_grade_id

         ,remain_hr_96h_seq
         ,remain_hr_ts_96h_seq
         ,rt_mktprice_cur_htl_basicroom_96h_seq

         ,roomcount_cur_htl_96h_seq
         ,otb_cur_htl_96h_seq
         ,occ_cur_htl_96h_seq

         ,exp_uv_l3dtr_htl_hr_sum_96h_seq
         ,clk_uv_l3dtr_htl_hr_sum_96h_seq
         ,exp_uv_ord_prob_l3dtr_htl_hr_sum_96h_seq
         ,clk_uv_ord_prob_l3dtr_htl_hr_sum_96h_seq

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
         ,pt
        , h.cur_remain_hour
        , h.predict_remain_hour

        , UNIX_TIMESTAMP(TO_DATE(s.bizday)) - ((h.cur_remain_hour-24) * 3600) as request_time
        , UNIX_TIMESTAMP(TO_DATE(s.bizday)) - (FLOOR(h.cur_remain_hour / 24.0) * 3600) as day_time
        , UNIX_TIMESTAMP(TO_DATE(s.bizday)) - ((h.cur_remain_hour-24) * 3600) as window_time
        , UNIX_TIMESTAMP(TO_DATE(s.bizday)) - ((h.cur_remain_hour-24) * 3600) as hour_time
        , UNIX_TIMESTAMP(TO_DATE(s.bizday)) - ((h.predict_remain_hour-24) * 3600) as predict_time
    from tab_seq s
    cross join tab_hour h
),

-- 最后与tab_chronos进行left join
final_result as (
    select 
          c.hotel_bizday_id
         ,c.hotel_id
         ,c.bizday
         ,c.cityno
         ,c.areano
         ,c.hotel_inner_grade_id
         ,c.remain_hr_96h_seq
         ,c.remain_hr_ts_96h_seq
         ,c.rt_mktprice_cur_htl_basicroom_96h_seq
         ,c.roomcount_cur_htl_96h_seq
         ,c.otb_cur_htl_96h_seq
         ,c.occ_cur_htl_96h_seq
         ,c.exp_uv_l3dtr_htl_hr_sum_96h_seq
         ,c.clk_uv_l3dtr_htl_hr_sum_96h_seq
         ,c.exp_uv_ord_prob_l3dtr_htl_hr_sum_96h_seq
         ,c.clk_uv_ord_prob_l3dtr_htl_hr_sum_96h_seq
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
    from tab_cross_joined c
    left join tab_chronos ch 
        on c.hotel_id = ch.hotel_id 
        and c.bizday = ch.bizday 
        and c.cur_remain_hour = ch.remain_hr
    where cityno is not NULL
    and size(split(occ_cur_htl_96h_seq,';'))=97
    and size(split(occ_dow_htl_96h_seq,';'))=97
    and size(split(rt_mktprice_cur_htl_basicroom_96h_seq,';'))=97
    and size(split(rt_mktprice_dow_htl_basicroom_96h_seq,';'))=97
    and size(split(clk_uv_l3dtr_htl_hr_sum_96h_seq,';'))=97
    and size(split(clk_uv_l3dtr_dow_htl_hr_sum_96h_seq,';'))=97

)

insert OVERWRITE TABLE ads_pricing_hotel_comprehensive_features_d PARTITION(pt)
select 
 hotel_bizday_id
,hotel_id
,bizday
,cityno
,areano
,hotel_inner_grade_id
,remain_hr_96h_seq
,remain_hr_ts_96h_seq
,rt_mktprice_cur_htl_basicroom_96h_seq
,roomcount_cur_htl_96h_seq
,otb_cur_htl_96h_seq
,occ_cur_htl_96h_seq
,exp_uv_l3dtr_htl_hr_sum_96h_seq
,clk_uv_l3dtr_htl_hr_sum_96h_seq
,exp_uv_ord_prob_l3dtr_htl_hr_sum_96h_seq
,clk_uv_ord_prob_l3dtr_htl_hr_sum_96h_seq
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
,cur_remain_hour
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

from final_result;




-- select rt_mktprice_dow_htl_basicroom_96h_seq,* from ads_pricing_hotel_comprehensive_features_d 
-- where pt='2026-03-21'
-- and size(split(rt_mktprice_dow_htl_basicroom_96h_seq,';'))<>97
-- limit 10
-- ;

-- select rt_mktprice_dow_htl_basicroom_96h_seq,* from algo_workspace_dev.ads_pricing_hotel_seq_feat_96h_d
-- where pt='2026-03-21'
-- and size(split(rt_mktprice_dow_htl_basicroom_96h_seq,';'))<>97
-- limit 10;

-- select rt_mktprice_dow_htl_basicroom_96h_seq,* from algo_workspace_stand.dws_rm_pricing_mktprice_dow_seq_3d_1h_d
-- where pt='2026-03-21'
-- and size(split(rt_mktprice_dow_htl_basicroom_96h_seq,';'))<>97
-- ;