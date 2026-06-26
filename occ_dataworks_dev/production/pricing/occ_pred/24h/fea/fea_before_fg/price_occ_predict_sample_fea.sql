--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2025-12-30 11:10:35
--********************************************************************--

-- 全表扫描
set odps.sql.allow.fullscan=true;
--hive兼容
set odps.sql.hive.compatible=true;
-- 笛卡尔积
-- set odps.sql.allow.cartesian=true;
--group by 1,2,3,4 写法
set odps.sql.groupby.position.alias=true;

SET hive.exec.dynamic.partition.mode = nonstrict;


CREATE TABLE if not EXISTS price_occ_predict_sample_fea (
    -- 基础信息
    hotelno STRING COMMENT '酒店编号',

    -- 标签(label)
    otb_end FLOAT COMMENT '当前OTB值',
    idv_3_otb_end FLOAT COMMENT '散客OTB',
    bb_3_otb_end FLOAT COMMENT '团单OTB',
    
    -- 未来特征(futr)
    otb_cur FLOAT COMMENT '当前的OTB值',
    idv_3_otb_cur FLOAT COMMENT '当前的散客otb',
    bb_3_otb_cur FLOAT COMMENT '当前的团单otb',
    
    -- 周同期特征
    avg_otb_map string COMMENT '过去4周同星期的otb_map',
    avg_idv_3_otb_map string COMMENT '过去4周同星期的散客单otb_map',
    avg_bb_3_otb_map string COMMENT '过去4周同星期的团单otb_map',
    
    -- 去年同期特征(futr)
    last_y_otb FLOAT COMMENT '去年同期OTB',

    -- 历史特征(hist)  -- fg加工
    -- last_day_idv_3_otb_hotel FLOAT COMMENT '剩余的散客otb增量',
    -- last_day_bb_3_otb_hotel FLOAT COMMENT '剩余的团单otb增量',
    
    -- 周同期特征 -- fg加工
    -- otb_avg_hotel FLOAT COMMENT '过去4周同星期的最终OTB',
    -- idv_3_otb_avg_hotel FLOAT COMMENT '过去4周同星期的最终散客OTB',
    -- bb_3_otb_avg_hotel FLOAT COMMENT '过去4周同星期的最终团单OTB',
    -- otb_avg_hotel_l24h FLOAT COMMENT '过去4周同星期的此刻的OTB',
    -- idv_3_otb_avg_hotel_l24h FLOAT COMMENT '过去4周同星期的此刻散客OTB',
    -- bb_3_otb_avg_hotel_l24h FLOAT COMMENT '过去4周同星期的此刻团单OTB',
    -- last_day_otb_avg_hotel FLOAT COMMENT '过去4周同星期的otb剩余增量',
    -- last_day_idv_3_otb_avg_hotel FLOAT COMMENT '过去4周同星期的散客otb剩余增量',
    -- last_day_bb_3_otb_avg_hotel FLOAT COMMENT '过去4周同星期的团单otb剩余增量',
    

    -- 流量特征(futr)
    cumulative_exposure_cnt_dist_cur FLOAT COMMENT '过去3天到此刻累计曝光用户数',
    cumulative_click_cnt_dist_cur FLOAT COMMENT '过去3天到此刻累计点击用户数',
    cum_exp_user_order_prob_sum_cur FLOAT COMMENT '过去3天到此刻曝光用户下单概率和',
    cum_clk_user_order_prob_sum_cur FLOAT COMMENT '过去3天到此刻点击用户下单概率和',

    -- 流量特征(futr)
    cumulative_exposure_cnt_dist_end FLOAT COMMENT '过去3天到营业日结束累计曝光用户数',
    cumulative_click_cnt_dist_end FLOAT COMMENT '过去3天到营业日结束累计点击用户数',
    cum_exp_user_order_prob_sum_end FLOAT COMMENT '过去3天到此刻营业日结束用户下单概率和',
    cum_clk_user_order_prob_sum_end FLOAT COMMENT '过去3天到此刻营业日结束用户下单概率和',
    
    cumulative_exposure_cnt_dist_avg_hotel_map string COMMENT '过去4周同星期的每小时去重用户累计曝光量map',
    cumulative_click_cnt_dist_avg_hotel_map string COMMENT '过去4周同星期的每小时去重用户累计点击量map',
    cum_exp_user_order_prob_sum_avg_hotel_map string COMMENT '过去4周同星期的每小时去重用户累计曝光下单概率map',
    cum_clk_user_order_prob_sum_avg_hotel_map string COMMENT '过去4周同星期的每小时去重用户累计点击下单概率map',

    -- -- 流量特征(hist) -- fg加工
    -- last_day_cumulative_exposure_cnt_dist_hotel FLOAT COMMENT '剩余累计曝光用户数',
    -- last_day_cumulative_click_cnt_dist_hotel FLOAT COMMENT '剩余累计点击用户数',
    -- last_day_cum_exp_user_order_prob_sum_hotel FLOAT COMMENT '剩余曝光用户下单概率和',
    -- last_day_cum_clk_user_order_prob_sum_hotel FLOAT COMMENT '剩余点击用户下单概率和',

    -- -- 周同期流量特征(hist) -- fg加工
    -- last_day_cumulative_exposure_cnt_dist_avg_hotel FLOAT COMMENT '周同期剩余累计曝光用户数',
    -- last_day_cumulative_click_cnt_dist_avg_hotel FLOAT COMMENT '周同期剩余累计点击用户数',
    -- last_day_cum_exp_user_order_prob_sum_avg_hotel FLOAT COMMENT '周同期剩余曝光用户下单概率和',
    -- last_day_cum_clk_user_order_prob_sum_avg_hotel FLOAT COMMENT '周同期剩余点击用户下单概率和',
    
    -- -- 周同期流量特征(futr)
    -- cumulative_exposure_cnt_dist_avg_hotel_l24h FLOAT COMMENT '周同期此刻累计曝光用户数',
    -- cumulative_click_cnt_dist_avg_hotel_l24h FLOAT COMMENT '周同期此刻累计点击用户数',
    -- cum_exp_user_order_prob_sum_avg_hotel_l24h FLOAT COMMENT '周同期此刻曝光用户下单概率和',
    -- cum_clk_user_order_prob_sum_avg_hotel_l24h FLOAT COMMENT '周同期此刻点击用户下单概率和',
    

    -- 价格特征(futr)
    marketprice_basic_biz_hotel_cur FLOAT COMMENT '当前基础房价',
    marketprice_basic_biz_competc_cur FLOAT COMMENT '当前竞争圈基础房价',

    -- 价格特征(hist)
    marketprice_basic_biz_hotel_end FLOAT COMMENT '营业日结束时基础房价',
    marketprice_basic_biz_competc_end FLOAT COMMENT '营业日结束时竞争圈基础房价',
    remain_hour int COMMENt '距离营业日结束小时数'

)
PARTITIONED BY (
    bizday string COMMENT '营业日'
)
TBLPROPERTIES ('columnar.nested.type'='true');



-- label，otb，营业日结束时（24点）的otb
-- otb
-- idv_3_otb_hotel
-- bb_3_otb_hotel
WITH tab_otb_label AS 
(
    SELECT  hotelno
            ,bizday
            ,otb
            ,idv_3_otb
            ,bb_3_otb
    FROM    price_otb_detail
    WHERE   observe_date IN (DATE_ADD('${bizday}',1))
    AND     observe_hour = '0'
    AND     bizday = '${bizday}'
)

-- 特征，otb，营业日当前的otb
-- otb_l24h
-- idv_3_otb_hotel_l24h
-- bb_3_otb_hotel_l24h
,tab_otb_cur AS 
(
    SELECT  hotelno
            ,bizday
            ,remain_hour
            ,otb
            ,idv_3_otb
            ,bb_3_otb
    FROM    price_otb_detail
    WHERE   observe_date IN ('${bizday}')
    -- AND     observe_hour = '${hour}'
    and     remain_hour BETWEEN 1 and 24
    AND     bizday = '${bizday}'
) 

-- 特征，otb，营业日4周同期otb特征。4周同期当前；4周同期营业日结束
-- dayofweek特征是一个map，需要用fg提取各个小时的特征
-- otb_avg_hotel
-- idv_3_otb_avg_hotel
-- bb_3_otb_avg_hotel
-- otb_avg_hotel_l24h
-- idv_3_otb_avg_hotel_l24h
-- bb_3_otb_avg_hotel_l24h
,tab_otb_dow AS 
(
    SELECT  bizday
            ,hotelno
            ,avg_otb_map
            ,avg_idv_3_otb_map
            ,avg_bb_3_otb_map
    FROM    price_dayofweek_otb
    WHERE   bizday = '${bizday}'
) 

-- 特征，otb，营业日去年同期otb
-- last_y_otb
,tab_otb_lastyear AS 
(
    SELECT  bizday
            ,hotelno
            ,last_y_otb
            ,last_y_bizday
    FROM    price_lastyear_otb
    WHERE   bizday = '${bizday}'
) 

-- 特征，流量，营业日当前流量
-- cumulative_exposure_cnt_dist_hotel
-- cumulative_click_cnt_dist_hotel
-- cum_exp_user_order_prob_sum_hotel
-- cum_clk_user_order_prob_sum_hotel
,tab_event_cur AS 
(
    SELECT  bizday
            ,remain_hour
            ,hotelno
            ,cumulative_exposure_cnt_dist
            ,cumulative_click_cnt_dist
            ,cum_exp_user_order_prob_sum
            ,cum_clk_user_order_prob_sum
    FROM    price_bizday_event
    WHERE   bizday = '${bizday}'
    -- AND     remain_hour = 24 - ${hour}
    and     remain_hour BETWEEN 1 and 24
) 

-- 特征，流量，营业日结束时流量
-- cumulative_exposure_cnt_dist_hotel_l24h
-- cumulative_click_cnt_dist_hotel_l24h
-- cum_exp_user_order_prob_sum_hotel_l24h
-- cum_clk_user_order_prob_sum_hotel_l24h
,tab_event_end AS 
(
    SELECT  bizday
            ,hotelno
            ,cumulative_exposure_cnt_dist
            ,cumulative_click_cnt_dist
            ,cum_exp_user_order_prob_sum
            ,cum_clk_user_order_prob_sum
    FROM    price_bizday_event
    WHERE   bizday = '${bizday}'
    AND     remain_hour = 0
) 

-- 特征，流量，营业日4周同期当前流量；4周同期营业日结束时流量
-- dayofweek特征是一个map，需要用fg提取各个小时的特征
-- cumulative_exposure_cnt_dist_avg_hotel
-- cumulative_click_cnt_dist_avg_hotel
-- cum_exp_user_order_prob_sum_avg_hotel
-- cum_clk_user_order_prob_sum_avg_hotel
-- cumulative_exposure_cnt_dist_avg_hotel_l24h
-- cumulative_click_cnt_dist_avg_hotel_l24h
-- cum_exp_user_order_prob_sum_avg_hotel_l24h
-- cum_clk_user_order_prob_sum_avg_hotel_l24h
,tab_event_dow AS 
(
    SELECT  bizday
            ,hotelno
            ,cumulative_exposure_cnt_dist_avg_hotel
            ,cumulative_click_cnt_dist_avg_hotel
            ,cum_exp_user_order_prob_sum_avg_hotel
            ,cum_clk_user_order_prob_sum_avg_hotel
    FROM    price_dayofweek_event
    WHERE   bizday = '${bizday}'
) 

-- 特征，价格，营业日当前价格
-- marketprice_basic
-- marketprice_basic_competc
,tab_price_cur AS 
(
    SELECT  bizday
            ,remain_hour
            ,hotelno
            ,marketprice_basic_biz_hotel
            ,marketprice_basic_biz_competc
    FROM    price_bizday_marketprice
    WHERE   bizday = '${bizday}'
    -- AND     remain_hour = 24 - ${hour}
    and     remain_hour BETWEEN 1 and 24
) 

-- 特征，价格，营业日结束时价格
-- marketprice_basic_l24h
-- marketprice_basic_competc_l24h
,tab_price_end AS 
(
    SELECT  bizday
            ,hotelno
            ,marketprice_basic_biz_hotel
            ,marketprice_basic_biz_competc
    FROM    price_bizday_marketprice
    WHERE   bizday = '${bizday}'
    AND     remain_hour = 0
)

INSERT OVERWRITE TABLE price_occ_predict_sample_fea PARTITION(bizday)

SELECT  a.hotelno
        ,a.otb AS otb_end
        ,a.idv_3_otb AS idv_3_otb_end
        ,a.bb_3_otb AS bb_3_otb_end
        ,b1.otb AS otb_cur
        ,b1.idv_3_otb AS idv_3_otb_cur
        ,b1.bb_3_otb AS bb_3_otb_cur
        ,b2.avg_otb_map
        ,b2.avg_idv_3_otb_map
        ,b2.avg_bb_3_otb_map
        ,b3.last_y_otb

        ,c1.cumulative_exposure_cnt_dist AS cumulative_exposure_cnt_dist_cur
        ,c1.cumulative_click_cnt_dist AS cumulative_click_cnt_dist_cur
        ,c1.cum_exp_user_order_prob_sum AS cum_exp_user_order_prob_sum_cur
        ,c1.cum_clk_user_order_prob_sum AS cum_clk_user_order_prob_sum_cur
        ,c2.cumulative_exposure_cnt_dist AS cumulative_exposure_cnt_dist_end
        ,c2.cumulative_click_cnt_dist AS cumulative_click_cnt_dist_end
        ,c2.cum_exp_user_order_prob_sum AS cum_exp_user_order_prob_sum_end
        ,c2.cum_clk_user_order_prob_sum AS cum_clk_user_order_prob_sum_end
        ,c3.cumulative_exposure_cnt_dist_avg_hotel AS cumulative_exposure_cnt_dist_avg_hotel_map
        ,c3.cumulative_click_cnt_dist_avg_hotel AS cumulative_click_cnt_dist_avg_hotel_map
        ,c3.cum_exp_user_order_prob_sum_avg_hotel AS cum_exp_user_order_prob_sum_avg_hotel_map
        ,c3.cum_clk_user_order_prob_sum_avg_hotel AS cum_clk_user_order_prob_sum_avg_hotel_map
        
        ,d1.marketprice_basic_biz_hotel AS marketprice_basic_biz_hotel_cur
        ,d1.marketprice_basic_biz_competc AS marketprice_basic_biz_competc_cur
        ,d2.marketprice_basic_biz_hotel AS marketprice_basic_biz_hotel_end
        ,d2.marketprice_basic_biz_competc AS marketprice_basic_biz_competc_end
        ,b1.remain_hour
        ,a.bizday
        
FROM    tab_otb_label a
LEFT JOIN tab_otb_cur b1
ON      a.hotelno = b1.hotelno
AND     a.bizday = b1.bizday
LEFT JOIN tab_otb_dow b2
ON      a.hotelno = b2.hotelno
AND     a.bizday = b2.bizday
LEFT JOIN tab_otb_lastyear b3
ON      a.hotelno = b3.hotelno
AND     a.bizday = b3.bizday

LEFT JOIN tab_event_cur c1
ON      a.hotelno = c1.hotelno
AND     a.bizday = c1.bizday
and     b1.remain_hour=c1.remain_hour
LEFT JOIN tab_event_end c2
ON      a.hotelno = c2.hotelno
AND     a.bizday = c2.bizday
LEFT JOIN tab_event_dow c3
ON      a.hotelno = c3.hotelno
AND     a.bizday = c3.bizday

LEFT JOIN tab_price_cur d1
ON      a.hotelno = d1.hotelno
AND     a.bizday = d1.bizday
and     b1.remain_hour=d1.remain_hour
LEFT JOIN tab_price_end d2
ON      a.hotelno = d2.hotelno
AND     a.bizday = d2.bizday
WHERE   a.otb IS NOT NULL
AND     b1.remain_hour IS NOT NULL
;