-- 核验：150天序列长度分布（应<=150，且>0）
select
  '150天序列长度' as check_item
, size(split(roomcount_htl_seq_150d, ';')) as seq_len_150d
, count(*) as cnt
from ads_pricing_hotel_feat_chronos_day_d
where pt = '2026-06-25'
and roomcount_htl_seq_150d is not null
group by size(split(roomcount_htl_seq_150d, ';'))
order by seq_len_150d;



select * from ads_pricing_hotel_feat_chronos_day_d
where pt = '2026-06-25'
and size(split(roomcount_htl_seq_150d, ';'))=58;

SELECT * from 
algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d
where pt>'2026-01-01'
and remain_hr=0
and hotel_id='9036006';