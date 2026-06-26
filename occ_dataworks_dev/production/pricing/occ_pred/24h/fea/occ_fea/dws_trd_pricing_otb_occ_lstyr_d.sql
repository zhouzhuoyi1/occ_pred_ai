--@exclude_input=hz_dw_dwd.dim_hb_com_hotel_df
--@exclude_input=algo_workspace_stand.dim_time_pricing_bizday_map_y
-- 笛卡尔积
set odps.sql.allow.cartesian=true;

with tab_last_year_2 as (
select
 hotel_id
,roomcount_cur_htl as roomcount_1y_htl_lstyr
,otb_cur_htl as otb_1y_htl_lstyr
,occ_cur_htl as occ_1y_htl_lstyr
,bizday as  bizday_lstyr
from algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d
where pt=(select bizday_lstyr from algo_workspace_stand.dim_time_pricing_bizday_map_y where year='${year}' and   bizday='${bizday}')
and bizday=(select bizday_lstyr from algo_workspace_stand.dim_time_pricing_bizday_map_y where year='${year}' and   bizday='${bizday}')
and remain_hr=0
)
,
agg_trade_area as (
  select
     b.trade_area_code
    ,b.cityno
    , cast(avg(roomcount_cur_htl) as int)  as trade_area_roomcount_mean
    , cast(avg(otb_cur_htl) as int)       as trade_area_otb_mean
    , 1.000000*sum(otb_cur_htl) / sum(roomcount_cur_htl)  as trade_area_occ_mean
    , bizday as  bizday_lstyr
  from algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d a
    inner JOIN (select hotelno,trade_area_code,cityno from hz_dw_dwd.dim_hb_com_hotel_df WHERE pt = '${p1d}'
    and trade_area_code is not null
    and trade_area_code<>''
    and cityno is not null
    and cityno<>''
    ) b 
    on a.hotel_id = b.hotelno
  where a.pt = (select bizday_lstyr from algo_workspace_stand.dim_time_pricing_bizday_map_y where year='${year}' and bizday='${bizday}')
  and bizday=(select bizday_lstyr from algo_workspace_stand.dim_time_pricing_bizday_map_y where year='${year}' and   bizday='${bizday}')
  and remain_hr = 0
  group by cityno,trade_area_code, bizday
)
,
agg_city as (
  select
    b.cityno
    , cast(avg(roomcount_cur_htl) as int)   as city_roomcount_mean
    , cast(avg(otb_cur_htl) as int)      as city_otb_mean
    , 1.000000*sum(otb_cur_htl) / sum(roomcount_cur_htl)    as city_occ_mean
    , bizday as  bizday_lstyr
  from algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d a
    inner JOIN (select hotelno,cityno from hz_dw_dwd.dim_hb_com_hotel_df WHERE pt = '${p1d}'
    and cityno is not null
    and cityno<>'') b 
    on a.hotel_id = b.hotelno
  where a.pt = (select bizday_lstyr from algo_workspace_stand.dim_time_pricing_bizday_map_y where year='${year}' and bizday='${bizday}')
  and bizday=(select bizday_lstyr from algo_workspace_stand.dim_time_pricing_bizday_map_y where year='${year}' and   bizday='${bizday}')
  and remain_hr = 0
  group by cityno, bizday
)
,
base_hotel_current as (
select
   a.hotel_id,b.cityno,b.trade_area_code
  from algo_workspace_stand.dws_trd_pricing_otb_occ_1h_d a
    left JOIN (select hotelno,cityno,trade_area_code from hz_dw_dwd.dim_hb_com_hotel_df WHERE pt = '${p1d}') b 
    on a.hotel_id = b.hotelno
  where a.pt = '${p1d}'
  and a.bizday ='${p1d}'
  and a.remain_hr = 0
)

INSERT OVERWRITE TABLE dws_trd_pricing_otb_occ_lstyr_d partition(pt)
select hotel_id
,roomcount_1y_htl_lstyr
,otb_1y_htl_lstyr
,occ_1y_htl_lstyr
,bizday_lstyr
,bizday
,pt
from
(
    select
     bc.hotel_id as hotel_id
    , coalesce(ty.roomcount_1y_htl_lstyr,
          coalesce(at.trade_area_roomcount_mean, ac.city_roomcount_mean)
         ) as roomcount_1y_htl_lstyr
    , coalesce(ty.otb_1y_htl_lstyr,
          coalesce(at.trade_area_otb_mean, ac.city_otb_mean)
         ) as otb_1y_htl_lstyr
    , coalesce(ty.occ_1y_htl_lstyr,
          coalesce(at.trade_area_occ_mean, ac.city_occ_mean)
         ) as occ_1y_htl_lstyr
    ,a.bizday_lstyr as bizday_lstyr
    ,a.bizday as bizday
    ,a.bizday as pt
    
    from (select bizday,bizday_lstyr from algo_workspace_stand.dim_time_pricing_bizday_map_y where year='${year}' and   bizday='${bizday}') a
    cross join base_hotel_current bc
    
    left join agg_city ac
        on bc.cityno = ac.cityno
        and a.bizday_lstyr = ac.bizday_lstyr
    
    left join agg_trade_area at
        on bc.trade_area_code = at.trade_area_code
        and bc.cityno = at.cityno
        and a.bizday_lstyr = at.bizday_lstyr

    left join tab_last_year_2 ty
        on bc.hotel_id = ty.hotel_id
        and a.bizday_lstyr = ty.bizday_lstyr

) a where hotel_id is not null
and occ_1y_htl_lstyr is not null;