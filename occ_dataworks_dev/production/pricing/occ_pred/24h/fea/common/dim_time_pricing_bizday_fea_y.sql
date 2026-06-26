
--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2026-01-05 13:12:54
--********************************************************************--

-- 全表扫描
-- set odps.sql.allow.fullscan=true;
 --hive兼容
-- set odps.sql.hive.compatible=true;
-- 笛卡尔积
-- set odps.sql.allow.cartesian=true;
--group by 1,2,3,4 写法
-- set odps.sql.groupby.position.alias=true;

-- SET hive.exec.dynamic.partition.mode = nonstrict;


-- CREATE TABLE IF NOT EXISTS date_feature (
--     bizday STRING COMMENT '当前日期',
--     mp_date STRING COMMENT '映射去年日期',
--     date_flag int COMMENT '1标识节假日，-1表示调休日，0表示普通工作日',
--     `weekday` int COMMENT '星期几，周一～周天分别对应0～6'
-- )
-- COMMENT '日期映射表 - 用于业务日期对齐';

-- 
-- CREATE TABLE IF NOT EXISTS dim_time_pricing_bizday_fea (
--     bizday STRING COMMENT '当前日期',
--     bizday_lstyr STRING COMMENT '映射去年日期',
--     is_holiday int COMMENT '1标识节假日，-1表示调休日，0表示普通工作日',
--     `weekday` int COMMENT '星期几，周一～周天分别对应0～6'
-- )
-- COMMENT '日期映射表 - 用于业务日期对齐';

INSERT OVERWRITE TABLE dim_time_pricing_bizday_fea_y partition(year)
select
 a.bizday as bizday
,a.bizday_lstyr
,COALESCE(b.is_holiday,0) as is_holiday
,WEEKDAY(TO_DATE(a.bizday, 'yyyy-mm-dd')) as `weekday`
,a.year
from (select bizday,bizday_lstyr,`year` from algo_workspace_stand.dim_time_pricing_bizday_map_y where year='${year}') a
left join (select bizday,is_holiday,`year` from algo_workspace_stand.dim_time_pricing_bizday_special_y where year='${year}') b
on a.bizday=b.bizday;