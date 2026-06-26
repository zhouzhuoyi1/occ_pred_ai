--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2026-01-21 10:12:17
--********************************************************************--
insert overwrite table ads_pricing_user_feat_order_prob_d partition(pt)
select 
user_id,
order_prob_v2 as ord_prob_1d_pred,
pt from
algo_workspace.search_user_stats_info_d_v5
where pt='${today}'
and order_prob_v2>0;

