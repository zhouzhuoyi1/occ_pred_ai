-- 分析occ为95%以上的酒店，高价房型和普通房型的售卖情况
-- 高价房型定义：房型价格为酒店基础房型价格的3倍以上
-- 普通房型：其余房型

-- 第一步：获取酒店基础房型价格
with base_price_cte as (
select 
    hotel_id,
    bizday,
    room_code as base_room_code,
    base_price
from hz_dw_dwd.dwd_bizday_baseroom_baseprice
where dt=SUBSTR('${p1d}',1,7)
and bizday='${p1d}'
and oberseveday='${p1d}'
-- and hotel_id='9031919'
and leadtimeh=1
),

-- 第二步：获取酒店所有房型的当前价格和物理房量
room_price_cte as (
    select 
        hotel_id,
        bizday,
        room_code,
        room_name,
        pr_count as room_count,
        amount_after_tax as current_price
    from hz_dw_dwd.dwd_future_room_count_hi
    where dt='${p1d}'
        and hour='8'
        and bizday='${p1d}'
        and is_valid = 1 
        and is_delete = 0
        -- and hotel_id='9031919'
),

-- 第三步：标记每个房型的类型（高价房型/普通房型）
-- 高价房型：当前价格 >= 3倍基础房型价格
room_type_cte as (
    select 
        rp.hotel_id,
        rp.bizday,
        rp.room_code,
        rp.room_name,
        rp.room_count,
        rp.current_price,
        bp.base_price,
        case 
            when bp.base_price is null then 'unknown'
            when rp.current_price >= bp.base_price * 2 then 'high_price'
            else 'normal_price'
        end as room_type,
        bp.base_room_code
    from room_price_cte rp
    left join base_price_cte bp
        on rp.hotel_id = bp.hotel_id
        and rp.bizday = bp.bizday
),


-- 第四步：获取每个房型的售卖数量（售卖明细）
order_count_cte as (
    select 
        hotel_id,
        bizday,
        room_code,
        count(distinct resv_daily_price_id) as order_count
    from hz_dw_dwd.dwd_future_order_resv_daily_price_hi
    where dt = date_add('${p1d}', 1) and hour in ('0')
        and bizday = '${p1d}'
        and checkintype != 'hour'
        and status not in ('X', 'O', 'S', 'N')
        -- and hotel_id='9031919'
    group by hotel_id, bizday, room_code
),

-- 第五步：筛选出occ>=95%的酒店
high_occ_hotels as (
    select 
        hotelid as hotel_id,
        bizday,
        roomday,
        (roomcount-roomday_repair) as roomcount,
        roomday/(roomcount-roomday_repair) as final_occ
    from hz_dw_dws.dws_future_hotel_bizday_revenue_d
    where dt=SUBSTR('${p1d}',1,7)
    and bizday='${p1d}'
        and roomcount > 0
        and (roomcount-roomday_repair)<>0
        -- and roomday/(roomcount-roomday_repair) >= 0.8
        -- and roomday/(roomcount-roomday_repair) < 1
        -- and hotelid='9031919'
)

-- 第六步：汇总分析结果
select * from
(
select 
    h.hotel_id,
    h.bizday,
    hh.final_occ,
    -- 高价房型统计
    sum(case when h.room_type = 'high_price' then h.room_count else 0 end) as high_price_room_total,
    sum(case when h.room_type = 'high_price' then coalesce(o.order_count, 0) else 0 end) as high_price_room_sold,
    sum(case when h.room_type = 'high_price' then h.room_count - coalesce(o.order_count, 0) else 0 end) as high_price_room_remaining,
    -- 普通房型统计
    sum(case when h.room_type = 'normal_price' then h.room_count else 0 end) as normal_price_room_total,
    sum(case when h.room_type = 'normal_price' then coalesce(o.order_count, 0) else 0 end) as normal_price_room_sold,
    sum(case when h.room_type = 'normal_price' then h.room_count - coalesce(o.order_count, 0) else 0 end) as normal_price_room_remaining,
    -- 总计
    sum(h.room_count) as room_total,
    sum(coalesce(o.order_count, 0)) as room_sold,
    sum(h.room_count - coalesce(o.order_count, 0)) as room_remaining,
    -- 出售率
    sum(coalesce(o.order_count, 0)) / sum(h.room_count) as sales_rate
from high_occ_hotels hh
inner join room_type_cte h
    on hh.hotel_id = h.hotel_id
    and hh.bizday = h.bizday
left join order_count_cte o
    on h.hotel_id = o.hotel_id
    and h.bizday = o.bizday
    and h.room_code = o.room_code
group by h.hotel_id, h.bizday, hh.final_occ
order by hh.final_occ desc, h.hotel_id
) a 
where high_price_room_total>0

-- -- 第七步：按房型类型汇总（全局视角）
-- select 
--     room_type,
--     count(distinct hotel_id) as hotel_count,
--     sum(room_count) as total_rooms,
--     sum(coalesce(order_count, 0)) as total_sold,
--     sum(room_count - coalesce(order_count, 0)) as total_remaining,
--     round(sum(coalesce(order_count, 0)) / sum(room_count) * 100, 2) as sales_rate_percentage
-- from (
--     select distinct
--         hh.hotelid as hotel_id,
--         rt.room_type,
--         rt.room_code,
--         rt.room_count,
--         coalesce(o.order_count, 0) as order_count
--     from high_occ_hotels hh
--     inner join room_type_cte rt
--         on hh.hotelid = rt.hotel_id
--         and hh.bizday = rt.bizday
--     left join order_count_cte o
--         on rt.hotel_id = o.hotel_id
--         and rt.bizday = o.bizday
--         and rt.room_code = o.room_code
-- ) t
-- group by room_type
-- order by room_type;