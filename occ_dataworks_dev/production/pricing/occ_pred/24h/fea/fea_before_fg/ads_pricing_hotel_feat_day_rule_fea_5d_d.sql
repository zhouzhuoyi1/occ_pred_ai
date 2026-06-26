--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2026-03-05 13:39:54
--********************************************************************--

INSERT OVERWRITE TABLE ads_pricing_hotel_feat_day_rule_fea_5d_d PARTITION(pt='${n0d}')
select
concat_ws('@',hotel_id,bizday) as hotel_bizday_id
, occ_10w_htl_dow_ldh_avg_map
, occ_10w_city_dow_ldh_avg_map
from algo_workspace_stand.dws_trd_pricing_otb_occ_dow_10w_map_d
where pt>='${n0d}' and pt<='${n5d}'
and bizday>='${n0d}' and bizday<='${n5d}';