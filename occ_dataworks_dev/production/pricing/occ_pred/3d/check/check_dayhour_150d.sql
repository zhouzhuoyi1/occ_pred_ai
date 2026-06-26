-- 检查56天序列长度分布
select '4.56天序列长度' as check_item, size(split(roomcount_cur_htl_seq, ';')) as len, count(*) as cnt
from ads_pricing_hotel_feat_chronos_dayhour_d
where pt = '2026-06-25'
group by size(split(roomcount_cur_htl_seq, ';'))
order by len
;

-- 检查150天序列长度分布
select '5.150天序列长度' as check_item, size(split(roomcount_htl_seq_150d, ';')) as len, count(*) as cnt
from ads_pricing_hotel_feat_chronos_dayhour_d
where pt = '2026-06-25'
group by size(split(roomcount_htl_seq_150d, ';'))
order by len
;