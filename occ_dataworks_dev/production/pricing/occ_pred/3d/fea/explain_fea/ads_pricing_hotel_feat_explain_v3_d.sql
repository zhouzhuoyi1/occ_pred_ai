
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
        a.occ_cur_htl-b.occ_cur_htl as pickup_4h,
        a.occ_cur_htl-c.occ_cur_htl as pickup_24h
    from tab_lastweek_occ a
             left join tab_lastweek_occ b
                       on a.hotel_id=b.hotel_id
                           and a.bizday=b.bizday
                           and a.remain_hr=b.remain_hr-4 -- b为4h之前的occ
             left join tab_lastweek_occ c
                       on a.hotel_id=c.hotel_id
                           and a.bizday=c.bizday
                           and a.remain_hr=c.remain_hr-24 -- c为24h之前的occ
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
        a.occ_cur_htl-b.occ_cur_htl as pickup_4h,
        a.occ_cur_htl-c.occ_cur_htl as pickup_24h
    from tab_lastyear_occ a
             left join tab_lastyear_occ b
                       on a.hotel_id=b.hotel_id
                           and a.bizday=b.bizday
                           and a.remain_hr=b.remain_hr-4 -- b为4h之前的occ
             left join tab_lastyear_occ c
                       on a.hotel_id=c.hotel_id
                           and a.bizday=c.bizday
                           and a.remain_hr=c.remain_hr-24 -- c为24h之前的occ
)


   ,tab_lastweek_price as (
    select
        hotel_id
            ,bizday
            ,(DATEDIFF(
                TO_DATE(bizday, 'yyyy-mm-dd'),
                TO_DATE(dt, 'yyyy-mm-dd'),
                'dd'
                ))*24+24-CAST(hour as int) as remain_hr
            ,price as base_price
        from hz_dw_dwd.dwd_future_room_count_hi
        WHERE dt BETWEEN '${p10d}' and '${p6d}'
        and bizday='${p7d}'
        and base_room=1

        -- hz_dw_dwd.dwd_future_room_count_hi 表有一个缺陷，基础房型没有基础房价时，会无法获取到价格
        -- 改用hz_dw_dwd.dwd_rms_admin_r_rms_authdb_base_price_info_hi可以避免以上的问题。
        -- 但是这个表只有25-06之后的数据，无法获取到当前去年同期的价格。后续再做迭代。
)

   ,tab_lastyear_price as (
    select
    hotel_id
        ,bizday
        ,(DATEDIFF(
            TO_DATE(bizday, 'yyyy-mm-dd'),
            TO_DATE(dt, 'yyyy-mm-dd'),
            'dd'
            ))*24+24-CAST(hour as int) as remain_hr
        ,price as base_price
    from hz_dw_dwd.dwd_future_room_count_hi
    WHERE dt BETWEEN '${p367d}' and '${p363d}'
    and bizday='${p364d}'
    and base_room=1
)

,tab_4week_price_avg as (
    select 
    hotel_id
    ,remain_hr
    ,avg(base_price) as base_price
    from
    (
    select
        hotel_id
        ,bizday
        ,(DATEDIFF(
            TO_DATE(bizday, 'yyyy-mm-dd'),
            TO_DATE(dt, 'yyyy-mm-dd'),
            'dd'
            ))*24+24-CAST(hour as int) as remain_hr
        ,price as base_price
    from hz_dw_dwd.dwd_future_room_count_hi
    WHERE dt BETWEEN '${p31d}' and '${p6d}'
    and bizday in ('${p7d}','${p14d}','${p21d}','${p28d}')
    and base_room=1
    )  a GROUP BY hotel_id,remain_hr
)




INSERT OVERWRITE TABLE ads_pricing_hotel_feat_explain_v3_d PARTITION(pt='${today}')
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
     , cast(wp.pickup_24h as double)   as occ_1d_htl_dow_ldh_pickup
     , cast(yp.pickup_24h as double)   as occ_1d_htl_lstyr_ldh_pickup
     , cast(wr.base_price as double)   as mktprice_1w_htl_dow_ldh
     , cast(4wr.base_price as double)  as mktprice_4w_htl_dow_ldh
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
    tab_4week_price_avg 4wr
    on  wo.hotel_id=4wr.hotel_id
        and wo.remain_hr=4wr.remain_hr

        left join
    tab_lastyear_price yr
    on  wo.hotel_id=yr.hotel_id
        and wo.remain_hr=yr.remain_hr

where wo.remain_hr<=72
;



