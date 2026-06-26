--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2025-12-24 11:38:06
--********************************************************************--

--  -- 全表扫描
-- set odps.sql.allow.fullscan=true;
--  --hive兼容
set odps.sql.hive.compatible=true;
-- -- 笛卡尔积
set odps.sql.allow.cartesian=true;
-- --group by 1,2,3,4 写法
-- set odps.sql.groupby.position.alias=true;

-- SET hive.exec.dynamic.partition.mode = nonstrict;


-- 营业日过去96小时的曝光、点击明细
-- # 曝光
-- 生成0-96小时的所有可能值（Hive使用LATERAL VIEW和explode替代UNNEST）
WITH all_hours AS (
  SELECT 96 - cast(value as int) as remain_hour
  FROM (SELECT explode(sequence(0, 96)) as value)
)


-- 获取所有不重复的酒店ID
,distinct_hotels_exp AS (
  SELECT DISTINCT
    hotel_id
  FROM
    algo_workspace_stand.dws_traf_pricing_htl_exp_stat_1h_d
  WHERE
    pt >= '${_bizday_before3}'
    AND pt <= '${_bizday}'
    AND bizday = '${_bizday}'
)

-- 原始数据计算剩余小时数
,original_data_exp AS (
  SELECT
    hotel_id,
    exp_pv_1h_htl,
    exp_uv_1h_htl,
    exp_uv_ord_prob_1h_htl_sum,
    bizday,
    -- -1 是 loghour 相对于hour是-1的，如hour=11，remain_hour=24-11，统计的是10点~11点的数据，而loghour为截断行，对应为10
    24 - CAST(hr AS int) - 1 +
    (CAST((unix_timestamp(bizday, 'yyyy-MM-dd') - unix_timestamp(pt, 'yyyy-MM-dd'))/3600 AS int)) AS remain_hour
  FROM
    algo_workspace_stand.dws_traf_pricing_htl_exp_stat_1h_d
  WHERE
    pt >= '${_bizday_before3}'
    AND pt <= '${_bizday}'
    AND bizday = '${_bizday}'
)

-- 基础数据（交叉连接确保每个酒店都有完整的小时数据）
,base_data_exp AS (
  SELECT
    h.hotel_id,
    COALESCE(d.exp_pv_1h_htl, 0) as exp_pv_1h_htl,
    COALESCE(d.exp_uv_1h_htl, 0) as exp_uv_1h_htl,
    COALESCE(d.exp_uv_ord_prob_1h_htl_sum, 0) as exp_uv_ord_prob_1h_htl_sum,

    COALESCE(d.bizday,'${_bizday}') as bizday,
    hr.remain_hour
  FROM
    distinct_hotels_exp h
  CROSS JOIN
    all_hours hr
  LEFT JOIN
    original_data_exp d ON h.hotel_id = d.hotel_id AND hr.remain_hour = d.remain_hour
)

-- 最终查询：计算倒序累计值（Hive窗口函数语法与Presto相同）
,exp_detail as (
SELECT
  hotel_id,
  exp_pv_1h_htl,
  exp_uv_1h_htl,
  bizday,
  remain_hour,
  -- 计算exposure_cnt累计量（从96到当前remain_hour的和）
  SUM(exp_pv_1h_htl) OVER (
    PARTITION BY hotel_id
    ORDER BY remain_hour DESC
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
  ) AS cumulative_exposure_cnt,

  -- 计算exposure_cnt_dist累计量
  SUM(exp_uv_1h_htl) OVER (
    PARTITION BY hotel_id
    ORDER BY remain_hour DESC
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
  ) AS cumulative_exposure_cnt_dist,

  SUM(exp_uv_ord_prob_1h_htl_sum) OVER (
    PARTITION BY hotel_id
    ORDER BY remain_hour DESC
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
  ) AS cum_exp_user_order_prob_sum

FROM
  base_data_exp
ORDER BY
  hotel_id, remain_hour DESC
)

-- 获取所有不重复的酒店ID
,distinct_hotels_clk AS (
  SELECT DISTINCT
    hotel_id
  FROM
    algo_workspace_stand.dws_traf_pricing_htl_clk_stat_1h_d
  WHERE
    pt >= '${_bizday_before3}'
    AND pt <= '${_bizday}'
    AND bizday = '${_bizday}'
)

-- 原始数据计算剩余小时数（Hive使用unix_timestamp和from_unixtime处理日期）
,original_data_clk AS (
  SELECT
    hotel_id,
    clk_pv_1h_htl,
    clk_uv_1h_htl,
    clk_uv_ord_prob_1h_htl_sum,

    bizday,
    24 - CAST(hr AS int) - 1 +
    (CAST((unix_timestamp(bizday, 'yyyy-MM-dd') - unix_timestamp(pt, 'yyyy-MM-dd'))/3600 AS int)) AS remain_hour
  FROM
    algo_workspace_stand.dws_traf_pricing_htl_clk_stat_1h_d
  WHERE
    pt >= '${_bizday_before3}'
    AND pt <= '${_bizday}'
    AND bizday = '${_bizday}'
),

-- 基础数据（交叉连接确保每个酒店都有完整的小时数据）
base_data_clk AS (
  SELECT
    h.hotel_id,
    COALESCE(d.clk_pv_1h_htl, 0) AS clk_pv_1h_htl,
    COALESCE(d.clk_uv_1h_htl, 0) AS clk_uv_1h_htl,
    COALESCE(d.clk_uv_ord_prob_1h_htl_sum, 0) AS clk_uv_ord_prob_1h_htl_sum,

    COALESCE(d.bizday,'${_bizday}') as bizday,
    hr.remain_hour
  FROM
    distinct_hotels_clk h
  CROSS JOIN
    all_hours hr
  LEFT JOIN
    original_data_clk d ON h.hotel_id = d.hotel_id AND hr.remain_hour = d.remain_hour
)

-- 最终查询：计算倒序累计值（Hive窗口函数语法与Presto相同）
,clk_detail as (
SELECT
  hotel_id,
  clk_pv_1h_htl,
  clk_uv_1h_htl,
  bizday,
  remain_hour,
  -- 计算click_cnt累计量（从96到当前remain_hour的和）
  SUM(clk_pv_1h_htl) OVER (
    PARTITION BY hotel_id
    ORDER BY remain_hour DESC
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
  ) AS cumulative_click_cnt,

  -- 计算click_cnt_dist累计量
  SUM(clk_uv_1h_htl) OVER (
    PARTITION BY hotel_id
    ORDER BY remain_hour DESC
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
  ) AS cumulative_click_cnt_dist,

  SUM(clk_uv_ord_prob_1h_htl_sum) OVER (
    PARTITION BY hotel_id
    ORDER BY remain_hour DESC
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
  ) AS cum_clk_user_order_prob_sum

FROM
  base_data_clk
ORDER BY
  hotel_id, remain_hour DESC
)


,joined_exp_clk_detail as (
SELECT
  exp.hotel_id AS hotel_id,
  exp.bizday as bizday,
  exp.remain_hour AS remain_hr,
  exp.exp_pv_1h_htl as exp_pv_1h_htl,
  exp.exp_uv_1h_htl as exp_uv_1h_htl,
  exp.cumulative_exposure_cnt_dist as exp_uv_l3dtr_htl_hr_sum,
  COALESCE(clk.clk_pv_1h_htl,0) as clk_pv_1h_htl,
  COALESCE(clk.clk_uv_1h_htl,0) as clk_uv_1h_htl,
  COALESCE(clk.cumulative_click_cnt_dist,0) as clk_uv_l3dtr_htl_hr_sum,
  exp.cum_exp_user_order_prob_sum as exp_uv_ord_prob_l3dtr_htl_hr_sum,
  COALESCE(clk.cum_clk_user_order_prob_sum,0) as clk_uv_ord_prob_l3dtr_htl_hr_sum,
  exp.bizday as pt
FROM
  exp_detail exp
LEFT JOIN
  clk_detail clk
ON
  exp.hotel_id = clk.hotel_id
  AND exp.bizday = clk.bizday
  AND exp.remain_hour = clk.remain_hour
ORDER BY
  exp.hotel_id, exp.remain_hour DESC
)

-- 2026-0
-- 新增逻辑，增加此刻到24点结束时的pickup计算
,final_result as (
select
a.hotel_id,
a.bizday,
a.remain_hr,
a.exp_pv_1h_htl,
a.exp_uv_1h_htl,
a.exp_uv_l3dtr_htl_hr_sum,
a.clk_pv_1h_htl,
a.clk_uv_1h_htl,
a.clk_uv_l3dtr_htl_hr_sum,

a.exp_uv_ord_prob_l3dtr_htl_hr_sum,
a.clk_uv_ord_prob_l3dtr_htl_hr_sum,

r0.exp_uv_l3dtr_htl_hr_sum - a.exp_uv_l3dtr_htl_hr_sum as exp_uv_rtd_htl_hr_sum,
r0.clk_uv_l3dtr_htl_hr_sum - a.clk_uv_l3dtr_htl_hr_sum as clk_uv_rtd_htl_hr_sum,
r0.exp_uv_ord_prob_l3dtr_htl_hr_sum - a.exp_uv_ord_prob_l3dtr_htl_hr_sum as exp_uv_ord_prob_rtd_htl_hr_sum,
r0.clk_uv_ord_prob_l3dtr_htl_hr_sum - a.clk_uv_ord_prob_l3dtr_htl_hr_sum as clk_uv_ord_prob_rtd_htl_hr_sum,

a.pt

from joined_exp_clk_detail a
inner join (
  select 
    hotel_id,
    bizday,
    remain_hr,
    exp_pv_1h_htl,
    exp_uv_1h_htl,
    exp_uv_l3dtr_htl_hr_sum,
    clk_pv_1h_htl,
    clk_uv_1h_htl,
    clk_uv_l3dtr_htl_hr_sum,
    exp_uv_ord_prob_l3dtr_htl_hr_sum,
    clk_uv_ord_prob_l3dtr_htl_hr_sum,
    pt
 from joined_exp_clk_detail where remain_hr = 0) r0
on  a.bizday=r0.bizday
and a.hotel_id=r0.hotel_id
)

insert overwrite table dws_traf_pricing_htl_all_fea_3d_d partition(pt)
select 
hotel_id,
bizday,
remain_hr,
exp_pv_1h_htl,
exp_uv_1h_htl,
exp_uv_l3dtr_htl_hr_sum,
clk_pv_1h_htl,
clk_uv_1h_htl,
clk_uv_l3dtr_htl_hr_sum,
exp_uv_ord_prob_l3dtr_htl_hr_sum,
clk_uv_ord_prob_l3dtr_htl_hr_sum,
exp_uv_rtd_htl_hr_sum,
clk_uv_rtd_htl_hr_sum,
exp_uv_ord_prob_rtd_htl_hr_sum,
clk_uv_ord_prob_rtd_htl_hr_sum,
pt
from final_result;
