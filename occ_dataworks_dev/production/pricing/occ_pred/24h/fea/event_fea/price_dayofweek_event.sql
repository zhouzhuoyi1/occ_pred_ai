--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2025-12-25 09:31:29
--********************************************************************--

 -- 全表扫描
set odps.sql.allow.fullscan=true;
 --hive兼容
set odps.sql.hive.compatible=true;
-- 笛卡尔积
set odps.sql.allow.cartesian=true; 
--group by 1,2,3,4 写法
set odps.sql.groupby.position.alias=true;

SET hive.exec.dynamic.partition.mode = nonstrict;


CREATE TABLE if not exists price_dayofweek_event (

    hotelno string COMMENT '酒店id',

    exposure_cnt_avg_hotel STRING COMMENT '酒店维度 均值 曝光次数, 聚合为remain_hour:value的map',
    exposure_cnt_dist_avg_hotel STRING COMMENT '酒店维度 均值 去重曝光用户数, 聚合为remain_hour:value的map',
    cumulative_exposure_cnt_avg_hotel STRING COMMENT '酒店维度 均值 累计曝光次数, 聚合为remain_hour:value的map',
    cumulative_exposure_cnt_dist_avg_hotel STRING COMMENT '酒店维度 均值 去重累计曝光用户数, 聚合为remain_hour:value的map',
    click_cnt_avg_hotel STRING COMMENT '酒店维度 均值 点击次数, 聚合为remain_hour:value的map',
    click_cnt_dist_avg_hotel STRING COMMENT '酒店维度 均值 去重点击用户数, 聚合为remain_hour:value的map',
    cumulative_click_cnt_avg_hotel STRING COMMENT '酒店维度 均值 累计点击次数, 聚合为remain_hour:value的map',
    cumulative_click_cnt_dist_avg_hotel STRING COMMENT '酒店维度 均值 去重累计点击用户数, 聚合为remain_hour:value的map',

    exposure_cnt_std_hotel STRING COMMENT '酒店维度 标准差 曝光次数, 聚合为remain_hour:value的map',
    exposure_cnt_dist_std_hotel STRING COMMENT '酒店维度 标准差 去重曝光用户数, 聚合为remain_hour:value的map',
    cumulative_exposure_cnt_std_hotel STRING COMMENT '酒店维度 标准差 累计曝光次数, 聚合为remain_hour:value的map',
    cumulative_exposure_cnt_dist_std_hotel STRING COMMENT '酒店维度 标准差 去重累计曝光用户数, 聚合为remain_hour:value的map',
    click_cnt_std_hotel STRING COMMENT '酒店维度 标准差 点击次数, 聚合为remain_hour:value的map',
    click_cnt_dist_std_hotel STRING COMMENT '酒店维度 标准差 去重点击用户数, 聚合为remain_hour:value的map',
    cumulative_click_cnt_std_hotel STRING COMMENT '酒店维度 标准差 累计点击次数, 聚合为remain_hour:value的map',
    cumulative_click_cnt_dist_std_hotel STRING COMMENT '酒店维度 标准差 去重累计点击用户数, 聚合为remain_hour:value的map',

    exposure_cnt_diff_hotel STRING COMMENT '酒店维度 最近一周与最远一周的diff 曝光次数, 聚合为remain_hour:value的map',
    exposure_cnt_dist_diff_hotel STRING COMMENT '酒店维度 最近一周与最远一周的diff 去重曝光用户数, 聚合为remain_hour:value的map',
    cumulative_exposure_cnt_diff_hotel STRING COMMENT '酒店维度 最近一周与最远一周的diff 累计曝光次数, 聚合为remain_hour:value的map',
    cumulative_exposure_cnt_dist_diff_hotel STRING COMMENT '酒店维度 最近一周与最远一周的diff 去重累计曝光用户数, 聚合为remain_hour:value的map',
    click_cnt_diff_hotel STRING COMMENT '酒店维度 最近一周与最远一周的diff 点击次数, 聚合为remain_hour:value的map',
    click_cnt_dist_diff_hotel STRING COMMENT '酒店维度 最近一周与最远一周的diff 去重点击用户数, 聚合为remain_hour:value的map',
    cumulative_click_cnt_diff_hotel STRING COMMENT '酒店维度 最近一周与最远一周的diff 累计点击次数, 聚合为remain_hour:value的map',
    cumulative_click_cnt_dist_diff_hotel STRING COMMENT '酒店维度 最近一周与最远一周的diff 去重累计点击用户数, 聚合为remain_hour:value的map',

    cum_exp_user_order_prob_sum_avg_hotel STRING COMMENT '酒店维度 均值 曝光去重用户的下单概率之和, 聚合为remain_hour:value的map',
    cum_exp_user_order_prob_avg_avg_hotel STRING COMMENT '酒店维度 均值 曝光去重用户的下单概率均值, 聚合为remain_hour:value的map',
    cum_clk_user_order_prob_sum_avg_hotel STRING COMMENT '酒店维度 均值 点击去重用户的下单概率之和, 聚合为remain_hour:value的map',
    cum_clk_user_order_prob_avg_avg_hotel STRING COMMENT '酒店维度 均值 点击去重用户的下单概率均值, 聚合为remain_hour:value的map',
    cum_exp_user_order_prob_sum_std_hotel STRING COMMENT '酒店维度 标准差 曝光去重用户的下单概率之和, 聚合为remain_hour:value的map',
    cum_exp_user_order_prob_avg_std_hotel STRING COMMENT '酒店维度 标准差 曝光去重用户的下单概率均值, 聚合为remain_hour:value的map',
    cum_clk_user_order_prob_sum_std_hotel STRING COMMENT '酒店维度 标准差 点击去重用户的下单概率之和, 聚合为remain_hour:value的map',
    cum_clk_user_order_prob_avg_std_hotel STRING COMMENT '酒店维度 标准差 点击去重用户的下单概率均值, 聚合为remain_hour:value的map',
    cum_exp_user_order_prob_sum_diff_hotel STRING COMMENT '酒店维度 最近一周与最远一周的diff 曝光去重用户的下单概率之和, 聚合为remain_hour:value的map',
    cum_exp_user_order_prob_avg_diff_hotel STRING COMMENT '酒店维度 最近一周与最远一周的diff 曝光去重用户的下单概率均值, 聚合为remain_hour:value的map',
    cum_clk_user_order_prob_sum_diff_hotel STRING COMMENT '酒店维度 最近一周与最远一周的diff 点击去重用户的下单概率之和, 聚合为remain_hour:value的map',
    cum_clk_user_order_prob_avg_diff_hotel STRING COMMENT '酒店维度 最近一周与最远一周的diff 点击去重用户的下单概率均值, 聚合为remain_hour:value的map'
)
partitioned by ( bizday string COMMENT '营业日')
TBLPROPERTIES ('columnar.nested.type'='true');


-- 营业日历史4周的同星期过去96小时的曝光、点击序列。
with dayofweek_detail_tmp as (
SELECT
     hotelno
    ,exposure_cnt
    ,exposure_cnt_dist
    ,cumulative_exposure_cnt
    ,cumulative_exposure_cnt_dist
    ,click_cnt
    ,click_cnt_dist
    ,cumulative_click_cnt
    ,cumulative_click_cnt_dist

    ,cum_exp_user_order_prob_sum
    ,cum_exp_user_order_prob_avg
    ,cum_clk_user_order_prob_sum
    ,cum_clk_user_order_prob_avg

    ,bizday as his_bizday

    ,remain_hour
    ,'${_bizday}' as bizday
  FROM
    price_bizday_event
  WHERE 1=1
    AND bizday IN (
        date_format(date_add(date('${_bizday}'), -28), 'yyyy-MM-dd'),
        date_format(date_add(date('${_bizday}'), -21), 'yyyy-MM-dd'),
        date_format(date_add(date('${_bizday}'), -14), 'yyyy-MM-dd'),
        date_format(date_add(date('${_bizday}'), -7), 'yyyy-MM-dd')
        )
)

,valid_hotel as (
select
  hotelno from
  (
    SELECT 
    hotelno,count(1) as cnt
    FROM dayofweek_detail_tmp
    group by hotelno
  ) a where cnt=97*4  -- 要求过去4周都有数据，所以至少是开业4周的酒店才会有这个特征。
)
   
,dayofweek_detail as (
SELECT
     hotelno
    ,exposure_cnt
    ,exposure_cnt_dist
    ,cumulative_exposure_cnt
    ,cumulative_exposure_cnt_dist
    ,click_cnt
    ,click_cnt_dist
    ,cumulative_click_cnt
    ,cumulative_click_cnt_dist
    
    ,cum_exp_user_order_prob_sum
    ,cum_exp_user_order_prob_avg
    ,cum_clk_user_order_prob_sum
    ,cum_clk_user_order_prob_avg
    
    ,his_bizday
    ,MAX(his_bizday) OVER (PARTITION BY hotelno, remain_hour) AS max_his_bizday
    ,MIN(his_bizday) OVER (PARTITION BY hotelno, remain_hour) AS min_his_bizday
    ,remain_hour
    ,bizday
  FROM
    dayofweek_detail_tmp
  WHERE 1=1
)

-- ## 酒店维度
,hotel_map as (
    select
    a.hotelno,

    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(exposure_cnt_avg                   as string), 'null')  ) ) ) as exposure_cnt_avg_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(exposure_cnt_dist_avg              as string), 'null')  ) ) ) as exposure_cnt_dist_avg_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(cumulative_exposure_cnt_avg        as string), 'null')  ) ) ) as cumulative_exposure_cnt_avg_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(cumulative_exposure_cnt_dist_avg   as string), 'null')  ) ) ) as cumulative_exposure_cnt_dist_avg_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(click_cnt_avg                      as string), 'null')  ) ) ) as click_cnt_avg_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(click_cnt_dist_avg                 as string), 'null')  ) ) ) as click_cnt_dist_avg_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(cumulative_click_cnt_avg           as string), 'null')  ) ) ) as cumulative_click_cnt_avg_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(cumulative_click_cnt_dist_avg      as string), 'null')  ) ) ) as cumulative_click_cnt_dist_avg_hotel,

    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(exposure_cnt_std                  as string), 'null')  ) ) ) as exposure_cnt_std_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(exposure_cnt_dist_std             as string), 'null')  ) ) ) as exposure_cnt_dist_std_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(cumulative_exposure_cnt_std       as string), 'null')  ) ) ) as cumulative_exposure_cnt_std_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(cumulative_exposure_cnt_dist_std  as string), 'null')  ) ) ) as cumulative_exposure_cnt_dist_std_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(click_cnt_std                     as string), 'null')  ) ) ) as click_cnt_std_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(click_cnt_dist_std                as string), 'null')  ) ) ) as click_cnt_dist_std_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(cumulative_click_cnt_std          as string), 'null')  ) ) ) as cumulative_click_cnt_std_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(cumulative_click_cnt_dist_std     as string), 'null')  ) ) ) as cumulative_click_cnt_dist_std_hotel,

    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(exposure_cnt_diff                 as string), 'null')  ) ) ) as exposure_cnt_diff_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(exposure_cnt_dist_diff            as string), 'null')  ) ) ) as exposure_cnt_dist_diff_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(cumulative_exposure_cnt_diff      as string), 'null')  ) ) ) as cumulative_exposure_cnt_diff_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(cumulative_exposure_cnt_dist_diff as string), 'null')  ) ) ) as cumulative_exposure_cnt_dist_diff_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(click_cnt_diff                    as string), 'null')  ) ) ) as click_cnt_diff_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(click_cnt_dist_diff               as string), 'null')  ) ) ) as click_cnt_dist_diff_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(cumulative_click_cnt_diff         as string), 'null')  ) ) ) as cumulative_click_cnt_diff_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(cumulative_click_cnt_dist_diff    as string), 'null')    ) ) ) as cumulative_click_cnt_dist_diff_hotel,

    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(cum_exp_user_order_prob_sum_avg   as string), 'null')   ) ) ) as cum_exp_user_order_prob_sum_avg_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(cum_exp_user_order_prob_avg_avg   as string), 'null')   ) ) ) as cum_exp_user_order_prob_avg_avg_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(cum_clk_user_order_prob_sum_avg   as string), 'null')   ) ) ) as cum_clk_user_order_prob_sum_avg_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(cum_clk_user_order_prob_avg_avg   as string), 'null')   ) ) ) as cum_clk_user_order_prob_avg_avg_hotel,

    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(cum_exp_user_order_prob_sum_std   as string), 'null')   ) ) ) as cum_exp_user_order_prob_sum_std_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(cum_exp_user_order_prob_avg_std   as string), 'null')   ) ) ) as cum_exp_user_order_prob_avg_std_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(cum_clk_user_order_prob_sum_std   as string), 'null')   ) ) ) as cum_clk_user_order_prob_sum_std_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(cum_clk_user_order_prob_avg_std   as string), 'null')   ) ) ) as cum_clk_user_order_prob_avg_std_hotel,

    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(cum_exp_user_order_prob_sum_diff  as string), 'null')  ) ) ) as cum_exp_user_order_prob_sum_diff_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(cum_exp_user_order_prob_avg_diff  as string), 'null')  ) ) ) as cum_exp_user_order_prob_avg_diff_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(cum_clk_user_order_prob_sum_diff  as string), 'null')  ) ) ) as cum_clk_user_order_prob_sum_diff_hotel,
    concat_ws( chr(29), COLLECT_LIST( concat(  cast(remain_hour as string),  ':',  COALESCE(cast(cum_clk_user_order_prob_avg_diff  as string), 'null')  ) ) ) as cum_clk_user_order_prob_avg_diff_hotel,

    a.bizday
    from
    (
        select
        hotelno

        ,round(AVG(exposure_cnt),2) AS exposure_cnt_avg
        ,round(AVG(exposure_cnt_dist),2) AS exposure_cnt_dist_avg
        ,round(AVG(cumulative_exposure_cnt),2) AS cumulative_exposure_cnt_avg
        ,round(AVG(cumulative_exposure_cnt_dist),2) AS cumulative_exposure_cnt_dist_avg
        ,round(AVG(click_cnt),2) AS click_cnt_avg
        ,round(AVG(click_cnt_dist),2) AS click_cnt_dist_avg
        ,round(AVG(cumulative_click_cnt),2) AS cumulative_click_cnt_avg
        ,round(AVG(cumulative_click_cnt_dist),2) AS cumulative_click_cnt_dist_avg

        ,round(STDDEV(exposure_cnt),2) AS exposure_cnt_std
        ,round(STDDEV(exposure_cnt_dist),2) AS exposure_cnt_dist_std
        ,round(STDDEV(cumulative_exposure_cnt),2) AS cumulative_exposure_cnt_std
        ,round(STDDEV(cumulative_exposure_cnt_dist),2) AS cumulative_exposure_cnt_dist_std
        ,round(STDDEV(click_cnt),2) AS click_cnt_std
        ,round(STDDEV(click_cnt_dist),2) AS click_cnt_dist_std
        ,round(STDDEV(cumulative_click_cnt),2) AS cumulative_click_cnt_std
        ,round(STDDEV(cumulative_click_cnt_dist),2) AS cumulative_click_cnt_dist_std

        ,round((MAX(CASE WHEN his_bizday = max_his_bizday THEN exposure_cnt END) - MIN(CASE WHEN his_bizday = min_his_bizday THEN exposure_cnt END)) ,2) AS exposure_cnt_diff
        ,round((MAX(CASE WHEN his_bizday = max_his_bizday THEN exposure_cnt_dist END) - MIN(CASE WHEN his_bizday = min_his_bizday THEN exposure_cnt_dist END)) ,2) AS exposure_cnt_dist_diff
        ,round((MAX(CASE WHEN his_bizday = max_his_bizday THEN cumulative_exposure_cnt END) - MIN(CASE WHEN his_bizday = min_his_bizday THEN cumulative_exposure_cnt END)) ,2) AS cumulative_exposure_cnt_diff
        ,round((MAX(CASE WHEN his_bizday = max_his_bizday THEN cumulative_exposure_cnt_dist END) - MIN(CASE WHEN his_bizday = min_his_bizday THEN cumulative_exposure_cnt_dist END)) ,2) AS cumulative_exposure_cnt_dist_diff
        ,round((MAX(CASE WHEN his_bizday = max_his_bizday THEN click_cnt END) - MIN(CASE WHEN his_bizday = min_his_bizday THEN click_cnt END)) ,2) AS click_cnt_diff
        ,round((MAX(CASE WHEN his_bizday = max_his_bizday THEN click_cnt_dist END) - MIN(CASE WHEN his_bizday = min_his_bizday THEN click_cnt_dist END)) ,2) AS click_cnt_dist_diff
        ,round((MAX(CASE WHEN his_bizday = max_his_bizday THEN cumulative_click_cnt END) - MIN(CASE WHEN his_bizday = min_his_bizday THEN cumulative_click_cnt END)) ,2) AS cumulative_click_cnt_diff
        ,round((MAX(CASE WHEN his_bizday = max_his_bizday THEN cumulative_click_cnt_dist END) - MIN(CASE WHEN his_bizday = min_his_bizday THEN cumulative_click_cnt_dist END)) ,2) AS cumulative_click_cnt_dist_diff

        ,round(AVG(cum_exp_user_order_prob_sum),4) AS cum_exp_user_order_prob_sum_avg
        ,round(AVG(cum_exp_user_order_prob_avg),4) AS cum_exp_user_order_prob_avg_avg
        ,round(AVG(cum_clk_user_order_prob_sum),4) AS cum_clk_user_order_prob_sum_avg
        ,round(AVG(cum_clk_user_order_prob_avg),4) AS cum_clk_user_order_prob_avg_avg

        ,round(STDDEV(cum_exp_user_order_prob_sum),4) AS cum_exp_user_order_prob_sum_std
        ,round(STDDEV(cum_exp_user_order_prob_avg),4) AS cum_exp_user_order_prob_avg_std
        ,round(STDDEV(cum_clk_user_order_prob_sum),4) AS cum_clk_user_order_prob_sum_std
        ,round(STDDEV(cum_clk_user_order_prob_avg),4) AS cum_clk_user_order_prob_avg_std

        ,round((MAX(CASE WHEN his_bizday = max_his_bizday THEN cum_exp_user_order_prob_sum END) - MIN(CASE WHEN his_bizday = min_his_bizday THEN cum_exp_user_order_prob_sum END)) ,4) AS cum_exp_user_order_prob_sum_diff
        ,round((MAX(CASE WHEN his_bizday = max_his_bizday THEN cum_exp_user_order_prob_avg END) - MIN(CASE WHEN his_bizday = min_his_bizday THEN cum_exp_user_order_prob_avg END)) ,4) AS cum_exp_user_order_prob_avg_diff
        ,round((MAX(CASE WHEN his_bizday = max_his_bizday THEN cum_clk_user_order_prob_sum END) - MIN(CASE WHEN his_bizday = min_his_bizday THEN cum_clk_user_order_prob_sum END)) ,4) AS cum_clk_user_order_prob_sum_diff
        ,round((MAX(CASE WHEN his_bizday = max_his_bizday THEN cum_clk_user_order_prob_avg END) - MIN(CASE WHEN his_bizday = min_his_bizday THEN cum_clk_user_order_prob_avg END)) ,4) AS cum_clk_user_order_prob_avg_diff

        ,remain_hour
        ,bizday
        from dayofweek_detail
        group by remain_hour,bizday,hotelno
    ) a
    group by hotelno,bizday
)


,dayofweek_event_map as (
select 
 a.hotelno

,b1.exposure_cnt_avg_hotel
,b1.exposure_cnt_dist_avg_hotel
,b1.cumulative_exposure_cnt_avg_hotel
,b1.cumulative_exposure_cnt_dist_avg_hotel
,b1.click_cnt_avg_hotel
,b1.click_cnt_dist_avg_hotel
,b1.cumulative_click_cnt_avg_hotel
,b1.cumulative_click_cnt_dist_avg_hotel

,b1.exposure_cnt_std_hotel
,b1.exposure_cnt_dist_std_hotel
,b1.cumulative_exposure_cnt_std_hotel
,b1.cumulative_exposure_cnt_dist_std_hotel
,b1.click_cnt_std_hotel
,b1.click_cnt_dist_std_hotel
,b1.cumulative_click_cnt_std_hotel
,b1.cumulative_click_cnt_dist_std_hotel

,b1.exposure_cnt_diff_hotel
,b1.exposure_cnt_dist_diff_hotel
,b1.cumulative_exposure_cnt_diff_hotel
,b1.cumulative_exposure_cnt_dist_diff_hotel
,b1.click_cnt_diff_hotel
,b1.click_cnt_dist_diff_hotel
,b1.cumulative_click_cnt_diff_hotel
,b1.cumulative_click_cnt_dist_diff_hotel

,b1.cum_exp_user_order_prob_sum_avg_hotel
,b1.cum_exp_user_order_prob_avg_avg_hotel
,b1.cum_clk_user_order_prob_sum_avg_hotel
,b1.cum_clk_user_order_prob_avg_avg_hotel
,b1.cum_exp_user_order_prob_sum_std_hotel
,b1.cum_exp_user_order_prob_avg_std_hotel
,b1.cum_clk_user_order_prob_sum_std_hotel
,b1.cum_clk_user_order_prob_avg_std_hotel
,b1.cum_exp_user_order_prob_sum_diff_hotel
,b1.cum_exp_user_order_prob_avg_diff_hotel
,b1.cum_clk_user_order_prob_sum_diff_hotel
,b1.cum_clk_user_order_prob_avg_diff_hotel

,'${_bizday}' as bizday
from valid_hotel a 
inner join hotel_map b1
on a.hotelno=b1.hotelno
)

insert overwrite table price_dayofweek_event partition(bizday)
select * from dayofweek_event_map;

