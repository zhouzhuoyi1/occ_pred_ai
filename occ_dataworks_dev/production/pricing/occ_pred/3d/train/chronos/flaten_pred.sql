--@exclude_input=algo_workspace_dev.dws_trd_pricing_otb_occ_pred_3d_d
-- drop TABLE algo_workspace_dev.dws_trd_pricing_otb_occ_pred_3d_flatten_d;

-- 建表语句
CREATE TABLE IF NOT EXISTS algo_workspace_dev.dws_trd_pricing_otb_occ_pred_3d_flatten_d (
    hotel_id STRING COMMENT '酒店 ID',
    remain_hr DOUBLE COMMENT '剩余小时数',
    bizday STRING COMMENT '业务日期',
    occ_cur_htl DOUBLE COMMENT '当前酒店 OCC',
    occ_htl DOUBLE COMMENT '酒店 OCC',
    pred_occ_htl DOUBLE COMMENT '预测酒店 OCC',
    occ_pickup_rtd DOUBLE COMMENT '剩余OCC_pickup',
    pred_pickup_01 DOUBLE COMMENT 'pickup预测值10分位',
    pred_pickup_09 DOUBLE COMMENT 'pickup预测值90分位',
    pred_occ_rm72 DOUBLE COMMENT '拉平后 RM72 预测值',
    pred_occ_rm71 DOUBLE COMMENT '拉平后 RM71 预测值',
    pred_occ_rm70 DOUBLE COMMENT '拉平后 RM70 预测值',
    pred_occ_rm69 DOUBLE COMMENT '拉平后 RM69 预测值',
    pred_occ_rm68 DOUBLE COMMENT '拉平后 RM68 预测值',
    pred_occ_rm67 DOUBLE COMMENT '拉平后 RM67 预测值',
    pred_occ_rm66 DOUBLE COMMENT '拉平后 RM66 预测值',
    pred_occ_rm65 DOUBLE COMMENT '拉平后 RM65 预测值',
    pred_occ_rm64 DOUBLE COMMENT '拉平后 RM64 预测值',
    pred_occ_rm63 DOUBLE COMMENT '拉平后 RM63 预测值',
    pred_occ_rm62 DOUBLE COMMENT '拉平后 RM62 预测值',
    pred_occ_rm61 DOUBLE COMMENT '拉平后 RM61 预测值',
    pred_occ_rm60 DOUBLE COMMENT '拉平后 RM60 预测值',
    pred_occ_rm59 DOUBLE COMMENT '拉平后 RM59 预测值',
    pred_occ_rm58 DOUBLE COMMENT '拉平后 RM58 预测值',
    pred_occ_rm57 DOUBLE COMMENT '拉平后 RM57 预测值',
    pred_occ_rm56 DOUBLE COMMENT '拉平后 RM56 预测值',
    pred_occ_rm55 DOUBLE COMMENT '拉平后 RM55 预测值',
    pred_occ_rm54 DOUBLE COMMENT '拉平后 RM54 预测值',
    pred_occ_rm53 DOUBLE COMMENT '拉平后 RM53 预测值',
    pred_occ_rm52 DOUBLE COMMENT '拉平后 RM52 预测值',
    pred_occ_rm51 DOUBLE COMMENT '拉平后 RM51 预测值',
    pred_occ_rm50 DOUBLE COMMENT '拉平后 RM50 预测值',
    pred_occ_rm49 DOUBLE COMMENT '拉平后 RM49 预测值',
    pred_occ_rm48 DOUBLE COMMENT '拉平后 RM48 预测值',
    pred_occ_rm47 DOUBLE COMMENT '拉平后 RM47 预测值',
    pred_occ_rm46 DOUBLE COMMENT '拉平后 RM46 预测值',
    pred_occ_rm45 DOUBLE COMMENT '拉平后 RM45 预测值',
    pred_occ_rm44 DOUBLE COMMENT '拉平后 RM44 预测值',
    pred_occ_rm43 DOUBLE COMMENT '拉平后 RM43 预测值',
    pred_occ_rm42 DOUBLE COMMENT '拉平后 RM42 预测值',
    pred_occ_rm41 DOUBLE COMMENT '拉平后 RM41 预测值',
    pred_occ_rm40 DOUBLE COMMENT '拉平后 RM40 预测值',
    pred_occ_rm39 DOUBLE COMMENT '拉平后 RM39 预测值',
    pred_occ_rm38 DOUBLE COMMENT '拉平后 RM38 预测值',
    pred_occ_rm37 DOUBLE COMMENT '拉平后 RM37 预测值',
    pred_occ_rm36 DOUBLE COMMENT '拉平后 RM36 预测值',
    pred_occ_rm35 DOUBLE COMMENT '拉平后 RM35 预测值',
    pred_occ_rm34 DOUBLE COMMENT '拉平后 RM34 预测值',
    pred_occ_rm33 DOUBLE COMMENT '拉平后 RM33 预测值',
    pred_occ_rm32 DOUBLE COMMENT '拉平后 RM32 预测值',
    pred_occ_rm31 DOUBLE COMMENT '拉平后 RM31 预测值',
    pred_occ_rm30 DOUBLE COMMENT '拉平后 RM30 预测值',
    pred_occ_rm29 DOUBLE COMMENT '拉平后 RM29 预测值',
    pred_occ_rm28 DOUBLE COMMENT '拉平后 RM28 预测值',
    pred_occ_rm27 DOUBLE COMMENT '拉平后 RM27 预测值',
    pred_occ_rm26 DOUBLE COMMENT '拉平后 RM26 预测值',
    pred_occ_rm25 DOUBLE COMMENT '拉平后 RM25 预测值',
    pred_occ_rm24 DOUBLE COMMENT '拉平后 RM24 预测值',
    pred_occ_rm23 DOUBLE COMMENT '拉平后 RM23 预测值',
    pred_occ_rm22 DOUBLE COMMENT '拉平后 RM22 预测值',
    pred_occ_rm21 DOUBLE COMMENT '拉平后 RM21 预测值',
    pred_occ_rm20 DOUBLE COMMENT '拉平后 RM20 预测值',
    pred_occ_rm19 DOUBLE COMMENT '拉平后 RM19 预测值',
    pred_occ_rm18 DOUBLE COMMENT '拉平后 RM18 预测值',
    pred_occ_rm17 DOUBLE COMMENT '拉平后 RM17 预测值',
    pred_occ_rm16 DOUBLE COMMENT '拉平后 RM16 预测值',
    pred_occ_rm15 DOUBLE COMMENT '拉平后 RM15 预测值',
    pred_occ_rm14 DOUBLE COMMENT '拉平后 RM14 预测值',
    pred_occ_rm13 DOUBLE COMMENT '拉平后 RM13 预测值',
    pred_occ_rm12 DOUBLE COMMENT '拉平后 RM12 预测值',
    pred_occ_rm11 DOUBLE COMMENT '拉平后 RM11 预测值',
    pred_occ_rm10 DOUBLE COMMENT '拉平后 RM10 预测值',
    pred_occ_rm09 DOUBLE COMMENT '拉平后 RM09 预测值',
    pred_occ_rm08 DOUBLE COMMENT '拉平后 RM08 预测值',
    pred_occ_rm07 DOUBLE COMMENT '拉平后 RM07 预测值',
    pred_occ_rm06 DOUBLE COMMENT '拉平后 RM06 预测值',
    pred_occ_rm05 DOUBLE COMMENT '拉平后 RM05 预测值',
    pred_occ_rm04 DOUBLE COMMENT '拉平后 RM04 预测值',
    pred_occ_rm03 DOUBLE COMMENT '拉平后 RM03 预测值',
    pred_occ_rm02 DOUBLE COMMENT '拉平后 RM02 预测值',
    pred_occ_rm01 DOUBLE COMMENT '拉平后 RM01 预测值',
    pred_occ_rm00 DOUBLE COMMENT '拉平后 RM00 预测值'
)
COMMENT '酒店三天 OCC 预测拉平结果表'
PARTITIONED BY (pt STRING)
LIFECYCLE 365;


INSERT OVERWRITE TABLE algo_workspace_dev.dws_trd_pricing_otb_occ_pred_3d_flatten_d PARTITION (pt='${pt}')
WITH hist_base AS (
    -- 预聚合历史均值数据，减少 JOIN 次数
    SELECT 
        hotel_id,
        bizday,
        MAX(CASE WHEN remain_hr = 0 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_0,
        MAX(CASE WHEN remain_hr = 1 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_1,
        MAX(CASE WHEN remain_hr = 2 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_2,
        MAX(CASE WHEN remain_hr = 3 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_3,
        MAX(CASE WHEN remain_hr = 4 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_4,
        MAX(CASE WHEN remain_hr = 5 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_5,
        MAX(CASE WHEN remain_hr = 6 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_6,
        MAX(CASE WHEN remain_hr = 7 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_7,
        MAX(CASE WHEN remain_hr = 8 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_8,
        MAX(CASE WHEN remain_hr = 9 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_9,
        MAX(CASE WHEN remain_hr = 10 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_10,
        MAX(CASE WHEN remain_hr = 11 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_11,
        MAX(CASE WHEN remain_hr = 12 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_12,
        MAX(CASE WHEN remain_hr = 13 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_13,
        MAX(CASE WHEN remain_hr = 14 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_14,
        MAX(CASE WHEN remain_hr = 15 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_15,
        MAX(CASE WHEN remain_hr = 16 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_16,
        MAX(CASE WHEN remain_hr = 17 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_17,
        MAX(CASE WHEN remain_hr = 18 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_18,
        MAX(CASE WHEN remain_hr = 19 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_19,
        MAX(CASE WHEN remain_hr = 20 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_20,
        MAX(CASE WHEN remain_hr = 21 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_21,
        MAX(CASE WHEN remain_hr = 22 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_22,
        MAX(CASE WHEN remain_hr = 23 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_23,
        MAX(CASE WHEN remain_hr = 24 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_24,
        MAX(CASE WHEN remain_hr = 25 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_25,
        MAX(CASE WHEN remain_hr = 26 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_26,
        MAX(CASE WHEN remain_hr = 27 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_27,
        MAX(CASE WHEN remain_hr = 28 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_28,
        MAX(CASE WHEN remain_hr = 29 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_29,
        MAX(CASE WHEN remain_hr = 30 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_30,
        MAX(CASE WHEN remain_hr = 31 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_31,
        MAX(CASE WHEN remain_hr = 32 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_32,
        MAX(CASE WHEN remain_hr = 33 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_33,
        MAX(CASE WHEN remain_hr = 34 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_34,
        MAX(CASE WHEN remain_hr = 35 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_35,
        MAX(CASE WHEN remain_hr = 36 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_36,
        MAX(CASE WHEN remain_hr = 37 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_37,
        MAX(CASE WHEN remain_hr = 38 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_38,
        MAX(CASE WHEN remain_hr = 39 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_39,
        MAX(CASE WHEN remain_hr = 40 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_40,
        MAX(CASE WHEN remain_hr = 41 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_41,
        MAX(CASE WHEN remain_hr = 42 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_42,
        MAX(CASE WHEN remain_hr = 43 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_43,
        MAX(CASE WHEN remain_hr = 44 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_44,
        MAX(CASE WHEN remain_hr = 45 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_45,
        MAX(CASE WHEN remain_hr = 46 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_46,
        MAX(CASE WHEN remain_hr = 47 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_47,
        MAX(CASE WHEN remain_hr = 48 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_48,
        MAX(CASE WHEN remain_hr = 49 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_49,
        MAX(CASE WHEN remain_hr = 50 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_50,
        MAX(CASE WHEN remain_hr = 51 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_51,
        MAX(CASE WHEN remain_hr = 52 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_52,
        MAX(CASE WHEN remain_hr = 53 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_53,
        MAX(CASE WHEN remain_hr = 54 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_54,
        MAX(CASE WHEN remain_hr = 55 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_55,
        MAX(CASE WHEN remain_hr = 56 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_56,
        MAX(CASE WHEN remain_hr = 57 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_57,
        MAX(CASE WHEN remain_hr = 58 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_58,
        MAX(CASE WHEN remain_hr = 59 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_59,
        MAX(CASE WHEN remain_hr = 60 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_60,
        MAX(CASE WHEN remain_hr = 61 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_61,
        MAX(CASE WHEN remain_hr = 62 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_62,
        MAX(CASE WHEN remain_hr = 63 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_63,
        MAX(CASE WHEN remain_hr = 64 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_64,
        MAX(CASE WHEN remain_hr = 65 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_65,
        MAX(CASE WHEN remain_hr = 66 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_66,
        MAX(CASE WHEN remain_hr = 67 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_67,
        MAX(CASE WHEN remain_hr = 68 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_68,
        MAX(CASE WHEN remain_hr = 69 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_69,
        MAX(CASE WHEN remain_hr = 70 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_70,
        MAX(CASE WHEN remain_hr = 71 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_71,
        MAX(CASE WHEN remain_hr = 72 THEN occ_4w_htl_dow_ldh_avg END) AS hist_rm_72
    FROM algo_workspace_stand.dws_trd_pricing_otb_occ_dow_4w_1h_d
    WHERE pt = '${pt}'
    -- and hotel_id='8916581'
    GROUP BY hotel_id, bizday
),
pred_with_hist AS (
    -- 关联预测数据和历史均值
    SELECT 
        a.hotel_id,
        a.remain_hr,
        a.bizday,
        a.occ_cur_htl,
        a.occ_htl,
        a.occ_cur_htl+a.pred_occ_htl as pred_occ_htl,
        a.occ_pickup_rtd,
        a.pred_occ_htl_01,
        a.pred_occ_htl_09,
        b.hist_rm_0,
        b.hist_rm_1,
        b.hist_rm_2,
        b.hist_rm_3,
        b.hist_rm_4,
        b.hist_rm_5,
        b.hist_rm_6,
        b.hist_rm_7,
        b.hist_rm_8,
        b.hist_rm_9,
        b.hist_rm_10,
        b.hist_rm_11,
        b.hist_rm_12,
        b.hist_rm_13,
        b.hist_rm_14,
        b.hist_rm_15,
        b.hist_rm_16,
        b.hist_rm_17,
        b.hist_rm_18,
        b.hist_rm_19,
        b.hist_rm_20,
        b.hist_rm_21,
        b.hist_rm_22,
        b.hist_rm_23,
        b.hist_rm_24,
        b.hist_rm_25,
        b.hist_rm_26,
        b.hist_rm_27,
        b.hist_rm_28,
        b.hist_rm_29,
        b.hist_rm_30,
        b.hist_rm_31,
        b.hist_rm_32,
        b.hist_rm_33,
        b.hist_rm_34,
        b.hist_rm_35,
        b.hist_rm_36,
        b.hist_rm_37,
        b.hist_rm_38,
        b.hist_rm_39,
        b.hist_rm_40,
        b.hist_rm_41,
        b.hist_rm_42,
        b.hist_rm_43,
        b.hist_rm_44,
        b.hist_rm_45,
        b.hist_rm_46,
        b.hist_rm_47,
        b.hist_rm_48,
        b.hist_rm_49,
        b.hist_rm_50,
        b.hist_rm_51,
        b.hist_rm_52,
        b.hist_rm_53,
        b.hist_rm_54,
        b.hist_rm_55,
        b.hist_rm_56,
        b.hist_rm_57,
        b.hist_rm_58,
        b.hist_rm_59,
        b.hist_rm_60,
        b.hist_rm_61,
        b.hist_rm_62,
        b.hist_rm_63,
        b.hist_rm_64,
        b.hist_rm_65,
        b.hist_rm_66,
        b.hist_rm_67,
        b.hist_rm_68,
        b.hist_rm_69,
        b.hist_rm_70,
        b.hist_rm_71,
        b.hist_rm_72,
        -- 获取当前 remain_hr 对应的历史值
        CASE a.remain_hr
            WHEN 0 THEN b.hist_rm_0
            WHEN 1 THEN b.hist_rm_1
            WHEN 2 THEN b.hist_rm_2
            WHEN 3 THEN b.hist_rm_3
            WHEN 4 THEN b.hist_rm_4
            WHEN 5 THEN b.hist_rm_5
            WHEN 6 THEN b.hist_rm_6
            WHEN 7 THEN b.hist_rm_7
            WHEN 8 THEN b.hist_rm_8
            WHEN 9 THEN b.hist_rm_9
            WHEN 10 THEN b.hist_rm_10
            WHEN 11 THEN b.hist_rm_11
            WHEN 12 THEN b.hist_rm_12
            WHEN 13 THEN b.hist_rm_13
            WHEN 14 THEN b.hist_rm_14
            WHEN 15 THEN b.hist_rm_15
            WHEN 16 THEN b.hist_rm_16
            WHEN 17 THEN b.hist_rm_17
            WHEN 18 THEN b.hist_rm_18
            WHEN 19 THEN b.hist_rm_19
            WHEN 20 THEN b.hist_rm_20
            WHEN 21 THEN b.hist_rm_21
            WHEN 22 THEN b.hist_rm_22
            WHEN 23 THEN b.hist_rm_23
            WHEN 24 THEN b.hist_rm_24
            WHEN 25 THEN b.hist_rm_25
            WHEN 26 THEN b.hist_rm_26
            WHEN 27 THEN b.hist_rm_27
            WHEN 28 THEN b.hist_rm_28
            WHEN 29 THEN b.hist_rm_29
            WHEN 30 THEN b.hist_rm_30
            WHEN 31 THEN b.hist_rm_31
            WHEN 32 THEN b.hist_rm_32
            WHEN 33 THEN b.hist_rm_33
            WHEN 34 THEN b.hist_rm_34
            WHEN 35 THEN b.hist_rm_35
            WHEN 36 THEN b.hist_rm_36
            WHEN 37 THEN b.hist_rm_37
            WHEN 38 THEN b.hist_rm_38
            WHEN 39 THEN b.hist_rm_39
            WHEN 40 THEN b.hist_rm_40
            WHEN 41 THEN b.hist_rm_41
            WHEN 42 THEN b.hist_rm_42
            WHEN 43 THEN b.hist_rm_43
            WHEN 44 THEN b.hist_rm_44
            WHEN 45 THEN b.hist_rm_45
            WHEN 46 THEN b.hist_rm_46
            WHEN 47 THEN b.hist_rm_47
            WHEN 48 THEN b.hist_rm_48
            WHEN 49 THEN b.hist_rm_49
            WHEN 50 THEN b.hist_rm_50
            WHEN 51 THEN b.hist_rm_51
            WHEN 52 THEN b.hist_rm_52
            WHEN 53 THEN b.hist_rm_53
            WHEN 54 THEN b.hist_rm_54
            WHEN 55 THEN b.hist_rm_55
            WHEN 56 THEN b.hist_rm_56
            WHEN 57 THEN b.hist_rm_57
            WHEN 58 THEN b.hist_rm_58
            WHEN 59 THEN b.hist_rm_59
            WHEN 60 THEN b.hist_rm_60
            WHEN 61 THEN b.hist_rm_61
            WHEN 62 THEN b.hist_rm_62
            WHEN 63 THEN b.hist_rm_63
            WHEN 64 THEN b.hist_rm_64
            WHEN 65 THEN b.hist_rm_65
            WHEN 66 THEN b.hist_rm_66
            WHEN 67 THEN b.hist_rm_67
            WHEN 68 THEN b.hist_rm_68
            WHEN 69 THEN b.hist_rm_69
            WHEN 70 THEN b.hist_rm_70
            WHEN 71 THEN b.hist_rm_71
            WHEN 72 THEN b.hist_rm_72
        END AS hist_rm_now
    FROM algo_workspace_dev.dws_trd_pricing_otb_occ_pred_3d_d a
    LEFT JOIN hist_base b 
        ON a.hotel_id = b.hotel_id 
        AND a.bizday = b.bizday
    WHERE a.pt = '${pt}'
        AND a.remain_hr >= 0 
        AND a.remain_hr <= 72
        -- and a.hotel_id='8916581'
)


SELECT 
    hotel_id,
    remain_hr,
    bizday,
    occ_cur_htl,
    occ_htl,
    pred_occ_htl,
    occ_pickup_rtd,
    pred_occ_htl_01 as pred_pickup_01,
    pred_occ_htl_09 as pred_pickup_09,
    -- 计算拉平后的预测值 (带除零保护和 remain_hr 判断)
    CASE 
        WHEN remain_hr <= 72 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_72 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm72,
    CASE 
        WHEN remain_hr <= 71 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_71 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm71,
    CASE 
        WHEN remain_hr <= 70 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_70 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm70,
    CASE 
        WHEN remain_hr <= 69 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_69 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm69,
    CASE 
        WHEN remain_hr <= 68 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_68 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm68,
    CASE 
        WHEN remain_hr <= 67 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_67 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm67,
    CASE 
        WHEN remain_hr <= 66 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_66 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm66,
    CASE 
        WHEN remain_hr <= 65 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_65 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm65,
    CASE 
        WHEN remain_hr <= 64 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_64 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm64,
    CASE 
        WHEN remain_hr <= 63 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_63 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm63,
    CASE 
        WHEN remain_hr <= 62 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_62 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm62,
    CASE 
        WHEN remain_hr <= 61 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_61 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm61,
    CASE 
        WHEN remain_hr <= 60 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_60 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm60,
    CASE 
        WHEN remain_hr <= 59 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_59 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm59,
    CASE 
        WHEN remain_hr <= 58 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_58 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm58,
    CASE 
        WHEN remain_hr <= 57 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_57 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm57,
    CASE 
        WHEN remain_hr <= 56 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_56 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm56,
    CASE 
        WHEN remain_hr <= 55 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_55 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm55,
    CASE 
        WHEN remain_hr <= 54 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_54 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm54,
    CASE 
        WHEN remain_hr <= 53 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_53 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm53,
    CASE 
        WHEN remain_hr <= 52 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_52 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm52,
    CASE 
        WHEN remain_hr <= 51 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_51 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm51,
    CASE 
        WHEN remain_hr <= 50 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_50 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm50,
    CASE 
        WHEN remain_hr <= 49 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_49 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm49,
    CASE 
        WHEN remain_hr <= 48 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_48 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm48,
    CASE 
        WHEN remain_hr <= 47 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_47 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm47,
    CASE 
        WHEN remain_hr <= 46 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_46 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm46,
    CASE 
        WHEN remain_hr <= 45 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_45 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm45,
    CASE 
        WHEN remain_hr <= 44 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_44 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm44,
    CASE 
        WHEN remain_hr <= 43 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_43 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm43,
    CASE 
        WHEN remain_hr <= 42 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_42 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm42,
    CASE 
        WHEN remain_hr <= 41 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_41 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm41,
    CASE 
        WHEN remain_hr <= 40 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_40 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm40,
    CASE 
        WHEN remain_hr <= 39 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_39 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm39,
    CASE 
        WHEN remain_hr <= 38 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_38 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm38,
    CASE 
        WHEN remain_hr <= 37 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_37 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm37,
    CASE 
        WHEN remain_hr <= 36 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_36 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm36,
    CASE 
        WHEN remain_hr <= 35 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_35 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm35,
    CASE 
        WHEN remain_hr <= 34 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_34 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm34,
    CASE 
        WHEN remain_hr <= 33 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_33 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm33,
    CASE 
        WHEN remain_hr <= 32 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_32 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm32,
    CASE 
        WHEN remain_hr <= 31 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_31 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm31,
    CASE 
        WHEN remain_hr <= 30 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_30 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm30,
    CASE 
        WHEN remain_hr <= 29 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_29 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm29,
    CASE 
        WHEN remain_hr <= 28 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_28 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm28,
    CASE 
        WHEN remain_hr <= 27 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_27 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm27,
    CASE 
        WHEN remain_hr <= 26 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_26 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm26,
    CASE 
        WHEN remain_hr <= 25 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_25 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm25,
    CASE 
        WHEN remain_hr <= 24 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_24 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm24,
    CASE 
        WHEN remain_hr <= 23 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_23 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm23,
    CASE 
        WHEN remain_hr <= 22 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_22 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm22,
    CASE 
        WHEN remain_hr <= 21 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_21 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm21,
    CASE 
        WHEN remain_hr <= 20 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_20 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm20,
    CASE 
        WHEN remain_hr <= 19 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_19 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm19,
    CASE 
        WHEN remain_hr <= 18 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_18 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm18,
    CASE 
        WHEN remain_hr <= 17 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_17 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm17,
    CASE 
        WHEN remain_hr <= 16 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_16 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm16,
    CASE 
        WHEN remain_hr <= 15 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_15 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm15,
    CASE 
        WHEN remain_hr <= 14 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_14 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm14,
    CASE 
        WHEN remain_hr <= 13 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_13 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm13,
    CASE 
        WHEN remain_hr <= 12 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_12 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm12,
    CASE 
        WHEN remain_hr <= 11 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_11 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm11,
    CASE 
        WHEN remain_hr <= 10 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_10 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm10,
    CASE 
        WHEN remain_hr <= 9 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_9 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm09,
    CASE 
        WHEN remain_hr <= 8 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_8 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm08,
    CASE 
        WHEN remain_hr <= 7 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_7 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm07,
    CASE 
        WHEN remain_hr <= 6 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_6 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm06,
    CASE 
        WHEN remain_hr <= 5 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_5 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm05,
    CASE 
        WHEN remain_hr <= 4 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_4 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm04,
    CASE 
        WHEN remain_hr <= 3 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_3 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm03,
    CASE 
        WHEN remain_hr <= 2 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_2 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm02,
    CASE 
        WHEN remain_hr <= 1 THEN -1
        WHEN hist_rm_0 - hist_rm_now = 0 THEN occ_cur_htl + (pred_occ_htl - occ_cur_htl) * CASE WHEN ABS(hist_rm_0 - hist_rm_now) < 0.0001 THEN 0 ELSE 1 END
        ELSE occ_cur_htl + (pred_occ_htl - occ_cur_htl) * (hist_rm_1 - hist_rm_now) / (hist_rm_0 - hist_rm_now)
    END AS pred_occ_rm01,
    pred_occ_htl AS pred_occ_rm00
FROM pred_with_hist
-- where hotel_id='8916581'
-- limit 100
;

select remain_hr,avg(abs(pred_occ_rm00-occ_htl)),count(1) from 
algo_workspace_dev.dws_trd_pricing_otb_occ_pred_3d_flatten_d
where pt>='2026-01-10' and pt<='2026-01-16'
GROUP BY remain_hr
-- limit 10
;