--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2026-04-01 16:04:16
--********************************************************************--


-- 基础56天序列：用于产出3个预测日（p0d、n1d、n2d）
with tab_base as (
select
  hotel_id
, roomcount_cur_htl_seq as roomcount_htl_seq 
, otb_cur_htl_seq as otb_htl_seq 
, occ_cur_htl_seq as occ_htl_seq 

from
    (
    select
          hotel_id
        , bizday as bizday_final
        , min (bizday) OVER (PARTITION BY hotel_id, remain_hr) as bizday_begain
        , remain_hr
        , concat_ws(';', COLLECT_LIST(COALESCE (cast (round(roomcount_cur_htl, 1) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as roomcount_cur_htl_seq
        , concat_ws(';', COLLECT_LIST(COALESCE (cast (round(otb_cur_htl, 1) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as otb_cur_htl_seq
        , concat_ws(';', COLLECT_LIST(COALESCE (cast (round(occ_cur_htl, 6) as string), 'null')) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as occ_cur_htl_seq

        , concat_ws(';', COLLECT_LIST(cast (bizday as string)) OVER (PARTITION BY hotel_id, remain_hr ORDER BY bizday)) as bizday_seq
    from
    (
    select
    hotel_id
        , bizday
        , remain_hr
        , roomcount_cur_htl
        , otb_cur_htl
        , occ_cur_htl
    from algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d
    where pt between '${pt_l56}' and '${pt_l1}'
    and remain_hr=0
    -- and hotel_id='9029805'
    ) a
    ) b
where bizday_final='${pt_l1}'
and size (split(bizday_seq, ';'))=56
)
-- 至多150天连续序列（连续岛方法）：从pt_l1往前找最长连续段，遇断点截断，只保留断点之后的连续部分
-- Step1: 用 bizday - rank 标识连续岛，同组内日期连续
, tab_150_src as (
select
    hotel_id
  , bizday
  , roomcount_cur_htl
  , otb_cur_htl
  , occ_cur_htl
  , dateadd(to_date(bizday, 'yyyy-mm-dd')
          , -1 * (row_number() over (partition by hotel_id order by bizday) - 1)
          , 'dd') as island_start
from algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d
where pt between '${pt_l150}' and '${pt_l1}'
and remain_hr = 0
)
-- Step2: 同一 island_start 为同一连续岛；从远到近编号，包含 pt_l1 的岛 = 0
, tab_150_grp as (
select
    hotel_id
  , bizday
  , roomcount_cur_htl
  , otb_cur_htl
  , occ_cur_htl
  , dense_rank() over (partition by hotel_id order by island_start desc) - 1 as island_grp
from tab_150_src
)
-- Step3: 只保留包含 pt_l1 的最近连续岛(island_grp=0)，构建序列
, tab_150 as (
select
    hotel_id
  , roomcount_cur_htl_seq as roomcount_htl_seq_150d
  , otb_cur_htl_seq as otb_htl_seq_150d
  , occ_cur_htl_seq as occ_htl_seq_150d
from (
    select
        hotel_id
      , bizday
      , concat_ws(';', COLLECT_LIST(COALESCE(cast(round(roomcount_cur_htl, 1) as string), 'null'))
          OVER (PARTITION BY hotel_id, island_grp ORDER BY bizday)) as roomcount_cur_htl_seq
      , concat_ws(';', COLLECT_LIST(COALESCE(cast(round(otb_cur_htl, 1) as string), 'null'))
          OVER (PARTITION BY hotel_id, island_grp ORDER BY bizday)) as otb_cur_htl_seq
      , concat_ws(';', COLLECT_LIST(COALESCE(cast(round(occ_cur_htl, 6) as string), 'null'))
          OVER (PARTITION BY hotel_id, island_grp ORDER BY bizday)) as occ_cur_htl_seq
      , size(split(
          concat_ws(';', COLLECT_LIST(cast(bizday as string))
          OVER (PARTITION BY hotel_id, island_grp ORDER BY bizday)), ';')) as seq_len
    from tab_150_grp
    where island_grp = 0
) t
where bizday = '${pt_l1}'
and seq_len <= 150
)

INSERT OVERWRITE TABLE ads_pricing_hotel_feat_chronos_day_d PARTITION (pt)
(
-- 预测日 p0d
select
  concat_ws('@', a.hotel_id, '${p0d}') as hotel_bizday_id
, a.hotel_id
, a.roomcount_htl_seq 
, a.otb_htl_seq 
, a.occ_htl_seq 
, b.roomcount_htl_seq_150d
, b.otb_htl_seq_150d
, b.occ_htl_seq_150d
, '${p0d}' as pt
from tab_base a
left join tab_150 b on a.hotel_id = b.hotel_id

union all

-- 预测日 n1d
select
  concat_ws('@', a.hotel_id, '${n1d}') as hotel_bizday_id
, a.hotel_id
, a.roomcount_htl_seq 
, a.otb_htl_seq 
, a.occ_htl_seq 
, b.roomcount_htl_seq_150d
, b.otb_htl_seq_150d
, b.occ_htl_seq_150d
, '${p0d}' as pt
from tab_base a
left join tab_150 b on a.hotel_id = b.hotel_id

union all

-- 预测日 n2d
select
  concat_ws('@', a.hotel_id, '${n2d}') as hotel_bizday_id
, a.hotel_id
, a.roomcount_htl_seq 
, a.otb_htl_seq 
, a.occ_htl_seq 
, b.roomcount_htl_seq_150d
, b.otb_htl_seq_150d
, b.occ_htl_seq_150d
, '${p0d}' as pt
from tab_base a
left join tab_150 b on a.hotel_id = b.hotel_id
);