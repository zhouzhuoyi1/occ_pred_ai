--MaxCompute SQL
--********************************************************************--
--author: 吴炯-数据和算法部
--create time: 2026-03-31 19:39:23
--********************************************************************--

/*
功能说明：
本脚本生成72小时（4天）内的OTB和入住率(OCC)特征序列数据
每个指标按照remain_hr从大到小排序，用;分隔形成序列

数据来源：
- algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d: 每个营业日过去3天每小时的otb、occ
- hz_dw_dwd.dim_hb_com_hotel_df: 酒店项目维度表

时间范围：remain_hr between 0 and 96（96小时，涵盖4天）
*/

-- 设置参数
SET odps.sql.allow.fullscan=true;

-- 1. 酒店级别的序列数据
-- 每个hotel_id+bizday下的每个指标形成一个序列，按remain_hr从大到小排序
SELECT
    hotel_id,
    bizday,
    -- 按remain_hr从大到小排序，用;分隔形成序列
    WM_CONCAT(';', remain_hr) AS remain_hr_seq,
    WM_CONCAT(';', roomcount_cur_htl) AS roomcount_seq,
    WM_CONCAT(';', otb_cur_htl) AS otb_seq,
    WM_CONCAT(';', CAST(occ_cur_htl AS STRING)) AS occ_seq
FROM (
    SELECT
        hotel_id,
        bizday,
        remain_hr,
        roomcount_cur_htl,
        otb_cur_htl,
        occ_cur_htl
    FROM algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d
    WHERE pt = '${bizdate}'
        AND remain_hr BETWEEN 0 AND 96
    ORDER BY hotel_id, bizday, remain_hr DESC
) t
GROUP BY hotel_id, bizday;

-- 2. 城市维度（cityno）的序列数据
SELECT
    cityno,
    bizday,
    COUNT(DISTINCT hotel_id) AS hotel_count,
    -- 按remain_hr从大到小排序，用;分隔形成序列
    WM_CONCAT(';', remain_hr) AS remain_hr_seq,
    WM_CONCAT(';', CAST(ROUND(avg_roomcount, 2) AS STRING)) AS avg_roomcount_seq,
    WM_CONCAT(';', CAST(ROUND(avg_otb, 2) AS STRING)) AS avg_otb_seq,
    WM_CONCAT(';', CAST(ROUND(avg_occ, 4) AS STRING)) AS avg_occ_seq
FROM (
    SELECT
        cityno,
        bizday,
        remain_hr,
        AVG(roomcount_cur_htl) AS avg_roomcount,
        AVG(otb_cur_htl) AS avg_otb,
        AVG(occ_cur_htl) AS avg_occ
    FROM (
        SELECT
            a.hotel_id,
            a.bizday,
            a.remain_hr,
            a.roomcount_cur_htl,
            a.otb_cur_htl,
            a.occ_cur_htl,
            b.cityno
        FROM algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d a
        INNER JOIN hz_dw_dwd.dim_hb_com_hotel_df b
            ON a.hotel_id = b.hotelno
                AND b.pt = '${bizdate}'
                AND b.hotelstateid = 1
                AND b.isinternational = 0
        WHERE a.pt = '${bizdate}'
            AND a.remain_hr BETWEEN 0 AND 96
    ) t1
    GROUP BY cityno, bizday, remain_hr
    ORDER BY cityno, bizday, remain_hr DESC
) t2
GROUP BY cityno, bizday;

-- 3. 商圈维度（trade_area_code）的序列数据
SELECT
    trade_area_code,
    bizday,
    COUNT(DISTINCT hotel_id) AS hotel_count,
    -- 按remain_hr从大到小排序，用;分隔形成序列
    WM_CONCAT(';', remain_hr) AS remain_hr_seq,
    WM_CONCAT(';', CAST(ROUND(avg_roomcount, 2) AS STRING)) AS avg_roomcount_seq,
    WM_CONCAT(';', CAST(ROUND(avg_otb, 2) AS STRING)) AS avg_otb_seq,
    WM_CONCAT(';', CAST(ROUND(avg_occ, 4) AS STRING)) AS avg_occ_seq
FROM (
    SELECT
        trade_area_code,
        bizday,
        remain_hr,
        AVG(roomcount_cur_htl) AS avg_roomcount,
        AVG(otb_cur_htl) AS avg_otb,
        AVG(occ_cur_htl) AS avg_occ
    FROM (
        SELECT
            a.hotel_id,
            a.bizday,
            a.remain_hr,
            a.roomcount_cur_htl,
            a.otb_cur_htl,
            a.occ_cur_htl,
            b.trade_area_code
        FROM algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d a
        INNER JOIN hz_dw_dwd.dim_hb_com_hotel_df b
            ON a.hotel_id = b.hotelno
                AND b.pt = '${bizdate}'
                AND b.hotelstateid = 1
                AND b.isinternational = 0
        WHERE a.pt = '${bizdate}'
            AND a.remain_hr BETWEEN 0 AND 96
    ) t1
    GROUP BY trade_area_code, bizday, remain_hr
    ORDER BY trade_area_code, bizday, remain_hr DESC
) t2
GROUP BY trade_area_code, bizday;

-- 4. 城市+档次维度（cityno + innerlevelcode）的序列数据
SELECT
    cityno,
    innerlevelcode,
    bizday,
    COUNT(DISTINCT hotel_id) AS hotel_count,
    -- 按remain_hr从大到小排序，用;分隔形成序列
    WM_CONCAT(';', remain_hr) AS remain_hr_seq,
    WM_CONCAT(';', CAST(ROUND(avg_roomcount, 2) AS STRING)) AS avg_roomcount_seq,
    WM_CONCAT(';', CAST(ROUND(avg_otb, 2) AS STRING)) AS avg_otb_seq,
    WM_CONCAT(';', CAST(ROUND(avg_occ, 4) AS STRING)) AS avg_occ_seq
FROM (
    SELECT
        cityno,
        innerlevelcode,
        bizday,
        remain_hr,
        AVG(roomcount_cur_htl) AS avg_roomcount,
        AVG(otb_cur_htl) AS avg_otb,
        AVG(occ_cur_htl) AS avg_occ
    FROM (
        SELECT
            a.hotel_id,
            a.bizday,
            a.remain_hr,
            a.roomcount_cur_htl,
            a.otb_cur_htl,
            a.occ_cur_htl,
            b.cityno,
            b.innerlevelcode
        FROM algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d a
        INNER JOIN hz_dw_dwd.dim_hb_com_hotel_df b
            ON a.hotel_id = b.hotelno
                AND b.pt = '${bizdate}'
                AND b.hotelstateid = 1
                AND b.isinternational = 0
        WHERE a.pt = '${bizdate}'
            AND a.remain_hr BETWEEN 0 AND 96
    ) t1
    GROUP BY cityno, innerlevelcode, bizday, remain_hr
    ORDER BY cityno, innerlevelcode, bizday, remain_hr DESC
) t2
GROUP BY cityno, innerlevelcode, bizday;

-- 5. 商圈+档次维度（trade_area_code + innerlevelcode）的序列数据
SELECT
    trade_area_code,
    innerlevelcode,
    bizday,
    COUNT(DISTINCT hotel_id) AS hotel_count,
    -- 按remain_hr从大到小排序，用;分隔形成序列
    WM_CONCAT(';', remain_hr) AS remain_hr_seq,
    WM_CONCAT(';', CAST(ROUND(avg_roomcount, 2) AS STRING)) AS avg_roomcount_seq,
    WM_CONCAT(';', CAST(ROUND(avg_otb, 2) AS STRING)) AS avg_otb_seq,
    WM_CONCAT(';', CAST(ROUND(avg_occ, 4) AS STRING)) AS avg_occ_seq
FROM (
    SELECT
        trade_area_code,
        innerlevelcode,
        bizday,
        remain_hr,
        AVG(roomcount_cur_htl) AS avg_roomcount,
        AVG(otb_cur_htl) AS avg_otb,
        AVG(occ_cur_htl) AS avg_occ
    FROM (
        SELECT
            a.hotel_id,
            a.bizday,
            a.remain_hr,
            a.roomcount_cur_htl,
            a.otb_cur_htl,
            a.occ_cur_htl,
            b.trade_area_code,
            b.innerlevelcode
        FROM algo_workspace_stand.dws_trd_pricing_otb_occ_biz_3d_1h_d a
        INNER JOIN hz_dw_dwd.dim_hb_com_hotel_df b
            ON a.hotel_id = b.hotelno
                AND b.pt = '${bizdate}'
                AND b.hotelstateid = 1
                AND b.isinternational = 0
        WHERE a.pt = '${bizdate}'
            AND a.remain_hr BETWEEN 0 AND 96
    ) t1
    GROUP BY trade_area_code, innerlevelcode, bizday, remain_hr
    ORDER BY trade_area_code, innerlevelcode, bizday, remain_hr DESC
) t2
GROUP BY trade_area_code, innerlevelcode, bizday;