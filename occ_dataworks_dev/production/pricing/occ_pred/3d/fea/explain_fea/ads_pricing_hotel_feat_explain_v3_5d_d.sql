
--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2026-03-05 11:26:49
--********************************************************************--

INSERT OVERWRITE TABLE ads_pricing_hotel_feat_explain_v3_5d_d PARTITION(pt='${n0d}')
select 
  hotel_bizday_hour_id
, occ_1w_htl_dow
, occ_1y_htl_lstyr
, occ_1w_htl_dow_ldh
, occ_1y_htl_lstyr_ldh
, occ_4h_htl_dow_ldh_pickup
, occ_4h_htl_lstyr_ldh_pickup
, occ_1d_htl_dow_ldh_pickup
, occ_1d_htl_lstyr_ldh_pickup
, mktprice_1w_htl_dow_ldh
, mktprice_4w_htl_dow_ldh
, mktprice_1y_htl_lstyr_ldh
, hotel_bizday_id
from algo_workspace_stand.ads_pricing_hotel_feat_explain_v3_d
where pt BETWEEN '${n0d}' and'${n5d}';