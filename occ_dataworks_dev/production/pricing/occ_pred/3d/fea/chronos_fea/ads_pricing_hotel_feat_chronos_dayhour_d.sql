--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2026-04-01 16:04:16
--********************************************************************--

-- 基础56天序列（第一段：pt_l56-pt_l1，remain_hr 0-72）
with tab_base_1 as (
select
  concat_ws('@',hotel_id,fs_key_bizday,cast(cast(remain_hr as int) as string)) as hotel_bizday_hour_id
, concat_ws('@',hotel_id,fs_key_bizday) as hotel_bizday_id
, hotel_id
, remain_hr
, fs_key_bizday
, roomcount_cur_htl_seq
, otb_cur_htl_seq
, occ_cur_htl_seq
from
    (
    select
          hotel_id
        , bizday as bizday_final
        ,TO_CHAR(DATE_ADD(TO_DATE(bizday,'yyyy-mm-dd'), 1),'yyyy-mm-dd') as fs_key_bizday
        , min(bizday) OVER (PARTITION BY hotel_id, remain_hr) as bizday_begain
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
    from algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d
    where pt between '${pt_l56}' and '${pt_l1}'
    and remain_hr between 0 and 72
    ) a
    ) b
where 1=1
and size (split(bizday_seq, ';'))=56
and remain_hr between 0 and 72
)

-- 基础56天序列（第二段：pt_l57-pt_l2，remain_hr 24/48/72）
, tab_base_2 as (
select
  concat_ws('@',hotel_id,fs_key_bizday,cast(cast(remain_hr as int) as string)) as hotel_bizday_hour_id
, concat_ws('@',hotel_id,fs_key_bizday) as hotel_bizday_id
, hotel_id
, remain_hr
, fs_key_bizday
, roomcount_cur_htl_seq
, otb_cur_htl_seq
, occ_cur_htl_seq
from
    (
    select
          hotel_id
        , bizday as bizday_final
        ,TO_CHAR(DATE_ADD(TO_DATE(bizday,'yyyy-mm-dd'), 1),'yyyy-mm-dd') as fs_key_bizday
        , min(bizday) OVER (PARTITION BY hotel_id, remain_hr) as bizday_begain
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
    from algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d
    where pt between '${pt_l57}' and '${pt_l2}'
    and remain_hr in (24,48,72)
    ) a
    ) b
where 1=1
and size (split(bizday_seq, ';'))=56
and remain_hr in (24,48,72)
)

-- 至多150天连续序列（连续岛方法）：第一段从pt_l1往前找最长连续段，遇断点截断
-- Step1: 用 bizday - rank 标识连续岛，同组内日期连续
, tab_150_1_src as (
select
    hotel_id
  , bizday
  , remain_hr
  , roomcount_cur_htl
  , otb_cur_htl
  , occ_cur_htl
  , dateadd(to_date(bizday, 'yyyy-mm-dd')
          , -1 * (row_number() over (partition by hotel_id, remain_hr order by bizday) - 1)
          , 'dd') as island_start
from algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d
where pt between '${pt_l150}' and '${pt_l1}'
and remain_hr between 0 and 72
)
-- Step2: 同一 island_start 为同一连续岛；从远到近编号，包含 pt_l1 的岛 = 0
, tab_150_1_grp as (
select
    hotel_id
  , bizday
  , remain_hr
  , roomcount_cur_htl
  , otb_cur_htl
  , occ_cur_htl
  , dense_rank() over (partition by hotel_id, remain_hr order by island_start desc) - 1 as island_grp
from tab_150_1_src
)
-- Step3: 只保留包含最新营业日的最近连续岛(island_grp=0)，构建序列
-- 注意：bizday 与 pt 不是 1:1，不同 remain_hr 下 bizday = pt + offset。
-- 末位锚定"该 (hotel_id, remain_hr) 在 pt 范围内的最大 bizday"，与 56d 末位对齐。
, tab_150_1 as (
select
    hotel_id
  , remain_hr
  , roomcount_cur_htl_seq as roomcount_cur_htl_seq_150d
  , otb_cur_htl_seq as otb_cur_htl_seq_150d
  , occ_cur_htl_seq as occ_cur_htl_seq_150d
from (
    select
        hotel_id
      , bizday
      , remain_hr
      , concat_ws(';', COLLECT_LIST(COALESCE(cast(round(roomcount_cur_htl, 1) as string), 'null'))
          OVER (PARTITION BY hotel_id, remain_hr, island_grp ORDER BY bizday)) as roomcount_cur_htl_seq
      , concat_ws(';', COLLECT_LIST(COALESCE(cast(round(otb_cur_htl, 1) as string), 'null'))
          OVER (PARTITION BY hotel_id, remain_hr, island_grp ORDER BY bizday)) as otb_cur_htl_seq
      , concat_ws(';', COLLECT_LIST(COALESCE(cast(round(occ_cur_htl, 6) as string), 'null'))
          OVER (PARTITION BY hotel_id, remain_hr, island_grp ORDER BY bizday)) as occ_cur_htl_seq
      , size(split(
          concat_ws(';', COLLECT_LIST(cast(bizday as string))
          OVER (PARTITION BY hotel_id, remain_hr, island_grp ORDER BY bizday)), ';')) as seq_len
      , max(bizday) over (partition by hotel_id, remain_hr) as max_bizday
    from tab_150_1_grp
    where island_grp = 0
) t
where bizday = max_bizday
and seq_len <= 150
)

-- 至多150天连续序列（连续岛方法）：第二段从pt_l2往前找最长连续段，遇断点截断
, tab_150_2_src as (
select
    hotel_id
  , bizday
  , remain_hr
  , roomcount_cur_htl
  , otb_cur_htl
  , occ_cur_htl
  , dateadd(to_date(bizday, 'yyyy-mm-dd')
          , -1 * (row_number() over (partition by hotel_id, remain_hr order by bizday) - 1)
          , 'dd') as island_start
from algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d
where pt between '${pt_l151}' and '${pt_l2}'
and remain_hr in (24,48,72)
)
, tab_150_2_grp as (
select
    hotel_id
  , bizday
  , remain_hr
  , roomcount_cur_htl
  , otb_cur_htl
  , occ_cur_htl
  , dense_rank() over (partition by hotel_id, remain_hr order by island_start desc) - 1 as island_grp
from tab_150_2_src
)
, tab_150_2 as (
select
    hotel_id
  , remain_hr
  , roomcount_cur_htl_seq as roomcount_cur_htl_seq_150d
  , otb_cur_htl_seq as otb_cur_htl_seq_150d
  , occ_cur_htl_seq as occ_cur_htl_seq_150d
from (
    select
        hotel_id
      , bizday
      , remain_hr
      , concat_ws(';', COLLECT_LIST(COALESCE(cast(round(roomcount_cur_htl, 1) as string), 'null'))
          OVER (PARTITION BY hotel_id, remain_hr, island_grp ORDER BY bizday)) as roomcount_cur_htl_seq
      , concat_ws(';', COLLECT_LIST(COALESCE(cast(round(otb_cur_htl, 1) as string), 'null'))
          OVER (PARTITION BY hotel_id, remain_hr, island_grp ORDER BY bizday)) as otb_cur_htl_seq
      , concat_ws(';', COLLECT_LIST(COALESCE(cast(round(occ_cur_htl, 6) as string), 'null'))
          OVER (PARTITION BY hotel_id, remain_hr, island_grp ORDER BY bizday)) as occ_cur_htl_seq
      , size(split(
          concat_ws(';', COLLECT_LIST(cast(bizday as string))
          OVER (PARTITION BY hotel_id, remain_hr, island_grp ORDER BY bizday)), ';')) as seq_len
      , max(bizday) over (partition by hotel_id, remain_hr) as max_bizday
    from tab_150_2_grp
    where island_grp = 0
) t
where bizday = max_bizday
and seq_len <= 150
)

INSERT OVERWRITE TABLE ads_pricing_hotel_feat_chronos_dayhour_d PARTITION (pt)

-- 第一段：pt_l56-pt_l1，remain_hr 0-72
select
  a.hotel_bizday_hour_id
, a.hotel_bizday_id
, a.hotel_id
, a.remain_hr
, a.roomcount_cur_htl_seq
, a.otb_cur_htl_seq
, a.occ_cur_htl_seq
, b.roomcount_cur_htl_seq_150d
, b.otb_cur_htl_seq_150d
, b.occ_cur_htl_seq_150d
,'${p0d}' as pt
from tab_base_1 a
left join tab_150_1 b
  on a.hotel_id = b.hotel_id
 and a.remain_hr = b.remain_hr

union all

-- 第二段：pt_l57-pt_l2，remain_hr 24/48/72
select
  a.hotel_bizday_hour_id
, a.hotel_bizday_id
, a.hotel_id
, a.remain_hr
, a.roomcount_cur_htl_seq
, a.otb_cur_htl_seq
, a.occ_cur_htl_seq
, b.roomcount_cur_htl_seq_150d
, b.otb_cur_htl_seq_150d
, b.occ_cur_htl_seq_150d
,'${p0d}' as pt
from tab_base_2 a
left join tab_150_2 b
  on a.hotel_id = b.hotel_id
 and a.remain_hr = b.remain_hr
;
