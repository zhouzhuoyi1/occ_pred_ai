--@exclude_input=hz_dw_dwd.dwd_bizday_baseroom_baseprice
--@exclude_input=hz_dw_dws.dws_future_hotel_bizday_revenue_d
--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2026-03-03 10:04:45
--********************************************************************--
-- 上周
with tab_lastweek_occ as (
SELECT 
hotel_id,
bizday,
remain_hr,
occ_cur_htl
from algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d
where pt='${p7d}'
)

-- 上周4hpickup
,tab_lastweek_pickup as (
SELECT 
a.hotel_id,
a.bizday,
a.remain_hr,
a.occ_cur_htl-b.occ_cur_htl as pickup_4h
from tab_lastweek_occ a
left join tab_lastweek_occ b
on a.hotel_id=b.hotel_id
and a.bizday=b.bizday
and a.remain_hr=b.remain_hr-4 -- b为4h之前的occ
)

-- 最终OCC 取夜审表数据
,tab_lastweek_finalocc as (
select 
hotelid as hotel_id
,bizday
,roomday/roomcount as final_occ
from hz_dw_dws.dws_future_hotel_bizday_revenue_d
where dt=SUBSTR('${p7d}',1,7)
and bizday='${p7d}'
and roomcount>0
)

,tab_lastyear_finalocc as (
select 
hotelid as hotel_id
,bizday
,roomday/roomcount as final_occ
from hz_dw_dws.dws_future_hotel_bizday_revenue_d
where dt=SUBSTR('${p364d}',1,7)
and bizday='${p364d}'
and roomcount>0
)

,tab_lastyear_occ as (
-- select
-- hotel_id,
-- bizday,
-- remain_hr,
-- occ_cur_htl
-- from algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d
-- where pt=(select bizday_lstyr from algo_workspace_stand.dim_time_pricing_bizday_map_y where year='${year}' and bizday='${p1d}')
-- and bizday=(select bizday_lstyr from algo_workspace_stand.dim_time_pricing_bizday_map_y where year='${year}' and bizday='${p1d}')

-- 产品经理要t-364的逻辑作为去年同期，与rms一致

SELECT 
hotel_id,
bizday,
remain_hr,
occ_cur_htl
from algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d
where pt='${p364d}'
)


,tab_lastyear_pickup as (
SELECT 
a.hotel_id,
a.bizday,
a.remain_hr,
a.occ_cur_htl-b.occ_cur_htl as pickup_4h
from tab_lastyear_occ a
left join tab_lastyear_occ b
on a.hotel_id=b.hotel_id
and a.bizday=b.bizday
and a.remain_hr=b.remain_hr-4 -- b为4h之前的occ
)


,tab_lastweek_price as (
select 
hotel_id
,bizday
,cast(leadtimeh as int) as remain_hr
,base_price
from hz_dw_dwd.dwd_bizday_baseroom_baseprice
WHERE dt=SUBSTR('${p7d}',1,7)
and bizday='${p7d}'
and oberseveday='${p7d}'
)

,tab_lastyear_price as (
select 
hotel_id
,bizday
,cast(leadtimeh as int) as remain_hr
,base_price
from hz_dw_dwd.dwd_bizday_baseroom_baseprice
WHERE dt=SUBSTR('${p364d}',1,7)
and bizday='${p364d}'
and oberseveday='${p364d}'
)


INSERT OVERWRITE TABLE ads_pricing_hotel_feat_explain_d PARTITION(pt='${today}')
select 
  concat_ws('@',wo.hotel_id,'${today}',cast(cast(wo.remain_hr as int) as string)) as hotel_bizday_hour_id

-- , wo.bizday as lastweek_bizday
-- , yo.bizday as lastyear_bizday
, cast(wof.final_occ as double) as occ_1w_htl_dow
, cast(yof.final_occ as double) as occ_1y_htl_lstyr
, cast(wo.occ_cur_htl as double)  as occ_1w_htl_dow_ldh
, cast(yo.occ_cur_htl as double)  as occ_1y_htl_lstyr_ldh
, cast(wp.pickup_4h as double)    as occ_4h_htl_dow_ldh_pickup
, cast(yp.pickup_4h as double)    as occ_4h_htl_lstyr_ldh_pickup
, cast(wr.base_price as double)   as mktprice_1w_htl_dow_ldh
, cast(yr.base_price as double)   as mktprice_1y_htl_lstyr_ldh
, concat_ws('@',wo.hotel_id,'${today}') as hotel_bizday_id

from 
tab_lastweek_occ wo

left join 
tab_lastweek_finalocc wof
on  wo.hotel_id=wof.hotel_id

left join 
tab_lastyear_finalocc yof
on  wo.hotel_id=yof.hotel_id

left join 
tab_lastyear_occ yo 
on  wo.hotel_id=yo.hotel_id
and wo.remain_hr=yo.remain_hr

left join 
tab_lastweek_pickup wp
on  wo.hotel_id=wp.hotel_id
and wo.remain_hr=wp.remain_hr

left join 
tab_lastyear_pickup yp
on  wo.hotel_id=yp.hotel_id
and wo.remain_hr=yp.remain_hr


left join 
tab_lastweek_price wr
on  wo.hotel_id=wr.hotel_id
and wo.remain_hr=wr.remain_hr

left join 
tab_lastyear_price yr
on  wo.hotel_id=yr.hotel_id
and wo.remain_hr=yr.remain_hr

where wo.remain_hr<=23

-- where wo.hotel_id='9001060'
-- and wo.remain_hr<=23
-- order by wo.remain_hr
;



