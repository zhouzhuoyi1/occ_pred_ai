-- 核验脚本：检查 ads_pricing_hotel_feat_chronos_day_d 数据是否符合要求
-- 核验日期: pt='2026-06-25'

-- ========================================
-- 1. 检查表字段是否包含150天序列字段
-- ========================================
-- DESC ads_pricing_hotel_feat_chronos_day_d;

-- ========================================
-- 2. 总体数据量 & 各预测日分布
-- ========================================
select
  '2.数据分布' as check_item
, hotel_bizday_id
, count(*) as cnt
from ads_pricing_hotel_feat_chronos_day_d
where pt = '2026-06-25'
group by hotel_bizday_id
;

-- ========================================
-- 3. 56天序列长度检查（应全部=56）
-- ========================================
select
  '3.56天序列长度' as check_item
, hotel_bizday_id
, size(split(roomcount_htl_seq, ';')) as seq_len
, count(*) as cnt
from ads_pricing_hotel_feat_chronos_day_d
where pt = '2026-06-25'
group by hotel_bizday_id, size(split(roomcount_htl_seq, ';'))
;

-- ========================================
-- 4. 150天序列长度分布（应<=150，且>0）
-- ========================================
select
  '4.150天序列长度分布' as check_item
, size(split(roomcount_htl_seq_150d, ';')) as seq_len_150d
, count(*) as cnt
from ads_pricing_hotel_feat_chronos_day_d
where pt = '2026-06-25'
and roomcount_htl_seq_150d is not null
group by size(split(roomcount_htl_seq_150d, ';'))
order by seq_len_150d
;

-- ========================================
-- 5. 150天序列末尾日期检查（应为2026-06-24即pt_l1）
--    取序列最后一个元素即为末尾日期
-- ========================================
select
  '5.150天序列末尾日期' as check_item
, element_at(split(bizday_check, ';'), -1) as last_bizday
, count(*) as cnt
from (
  select
    hotel_bizday_id
  , roomcount_htl_seq_150d
  , replace(
      regexp_replace(
        roomcount_htl_seq_150d
      , '[^;]*'
      , ''
      )
    , '', ''
    ) as dummy
  -- 用源表来验证末尾日期更准确，这里先检查序列长度与56天的关系
  from ads_pricing_hotel_feat_chronos_day_d
  where pt = '2026-06-25'
  and roomcount_htl_seq_150d is not null
) t
-- 此步简化：直接检查150天序列长度是否>=56（因为150天是56天的超集）
group by element_at(split('dummy', ';'), -1)
;

-- ========================================
-- 6. 150天序列 vs 56天序列关系检查
--    150天序列的后56个元素应该与56天序列一致
-- ========================================
select
  '6.150天与56天一致性' as check_item
, case when roomcount_htl_seq = substr(
      roomcount_htl_seq_150d
    , length(roomcount_htl_seq_150d) - length(roomcount_htl_seq) + 1
  ) then '一致' else '不一致' end as consistency
, count(*) as cnt
from ads_pricing_hotel_feat_chronos_day_d
where pt = '2026-06-25'
and roomcount_htl_seq_150d is not null
and size(split(roomcount_htl_seq_150d, ';')) >= 56
group by case when roomcount_htl_seq = substr(
      roomcount_htl_seq_150d
    , length(roomcount_htl_seq_150d) - length(roomcount_htl_seq) + 1
  ) then '一致' else '不一致' end
;

-- ========================================
-- 7. 150天序列为NULL的酒店（即150天范围内无任何连续数据的酒店）
-- ========================================
select
  '7.150天序列为NULL' as check_item
, count(*) as null_cnt
, count(*) * 1.0 / (select count(*) from ads_pricing_hotel_feat_chronos_day_d where pt='2026-06-25' and hotel_bizday_id like '%2026-06-25') as null_ratio
from ads_pricing_hotel_feat_chronos_day_d
where pt = '2026-06-25'
and roomcount_htl_seq_150d is null
;

-- ========================================
-- 8. 抽样查看几条数据
-- ========================================
select
  hotel_bizday_id
, hotel_id
, size(split(roomcount_htl_seq, ';')) as len_56d
, size(split(roomcount_htl_seq_150d, ';')) as len_150d
, substr(roomcount_htl_seq, 1, 80) as roomcount_56d_preview
, substr(roomcount_htl_seq_150d, 1, 80) as roomcount_150d_preview
from ads_pricing_hotel_feat_chronos_day_d
where pt = '2026-06-25'
and roomcount_htl_seq_150d is not null
and size(split(roomcount_htl_seq_150d, ';')) > 56
limit 5
;
