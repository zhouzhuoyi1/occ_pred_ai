--@exclude_output=algo_workspace_stand.temp
--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2026-01-29 19:13:39
--********************************************************************--

-- 全表扫描
-- set odps.sql.allow.fullscan=true;
--hive兼容
set odps.sql.hive.compatible=true;
-- 笛卡尔积
-- set odps.sql.allow.cartesian=true;
--group by 1,2,3,4 写法
-- set odps.sql.groupby.position.alias=true;

SET hive.exec.dynamic.partition.mode = nonstrict;

with dayofweek_otb as (
SELECT
  hotel_id
, remain_hr
, occ_cur_htl
, bizday as his_bizday
, '${_bizday}' as bizday
FROM algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d
WHERE 1=1
AND pt IN (
    date_format(date_add(date('${_bizday}'), -7*1), 'yyyy-MM-dd'),
    date_format(date_add(date('${_bizday}'), -7*2), 'yyyy-MM-dd'),
    date_format(date_add(date('${_bizday}'), -7*3), 'yyyy-MM-dd'),
    date_format(date_add(date('${_bizday}'), -7*4), 'yyyy-MM-dd'),
    date_format(date_add(date('${_bizday}'), -7*5), 'yyyy-MM-dd'),
    date_format(date_add(date('${_bizday}'), -7*6), 'yyyy-MM-dd'),
    date_format(date_add(date('${_bizday}'), -7*7), 'yyyy-MM-dd'),
    date_format(date_add(date('${_bizday}'), -7*8), 'yyyy-MM-dd'),
    date_format(date_add(date('${_bizday}'), -7*9), 'yyyy-MM-dd'),
    date_format(date_add(date('${_bizday}'), -7*10), 'yyyy-MM-dd')
    )

AND bizday IN (
    date_format(date_add(date('${_bizday}'), -7*1), 'yyyy-MM-dd'),
    date_format(date_add(date('${_bizday}'), -7*2), 'yyyy-MM-dd'),
    date_format(date_add(date('${_bizday}'), -7*3), 'yyyy-MM-dd'),
    date_format(date_add(date('${_bizday}'), -7*4), 'yyyy-MM-dd'),
    date_format(date_add(date('${_bizday}'), -7*5), 'yyyy-MM-dd'),
    date_format(date_add(date('${_bizday}'), -7*6), 'yyyy-MM-dd'),
    date_format(date_add(date('${_bizday}'), -7*7), 'yyyy-MM-dd'),
    date_format(date_add(date('${_bizday}'), -7*8), 'yyyy-MM-dd'),
    date_format(date_add(date('${_bizday}'), -7*9), 'yyyy-MM-dd'),
    date_format(date_add(date('${_bizday}'), -7*10), 'yyyy-MM-dd')
    )
AND remain_hr BETWEEN 0 AND 48
)

, valid_hotel as (
  select
  hotel_id from
  (
    SELECT
    hotel_id,count(1) as cnt
    FROM dayofweek_otb
    group by hotel_id
  ) a where cnt>48*4  -- 至少有4周以上的数据
)

,historical_groupby AS (
-- 聚合值
  SELECT
     a.hotel_id
   , bizday
   , remain_hr
   , round(AVG(occ_cur_htl) ,6) AS occ_cur_htl_avg
   ,bizday as pt

  from dayofweek_otb a

  inner join valid_hotel v
  on a.hotel_id=v.hotel_id

  GROUP BY a.hotel_id, bizday, remain_hr
)


insert overwrite table dws_trd_pricing_otb_occ_dow_10w_1h_d partition(pt)
select
  hotel_id
, bizday
, remain_hr
, occ_cur_htl_avg as occ_10w_htl_dow_ldh_avg
, pt
from historical_groupby
;
