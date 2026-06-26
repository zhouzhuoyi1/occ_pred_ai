-- =====================================================
-- 6个序列特征表 删除+重建DDL
-- MaxCompute语法
-- =====================================================


-- =====================================================
-- Step 1: 删除6个序列特征表
-- =====================================================
-- DROP TABLE IF EXISTS dws_rm_pricing_mktprice_dow_seq_3d_1h_d;
-- DROP TABLE IF EXISTS dws_rm_pricing_mktprice_seq_3d_1h_d;
-- DROP TABLE IF EXISTS dws_traf_pricing_htl_event_dow_seq_3d_1h_d;
-- DROP TABLE IF EXISTS dws_traf_pricing_htl_event_seq_3d_1h_d;
-- DROP TABLE IF EXISTS dws_trd_pricing_otb_occ_dow_seq_3d_1h_d;
-- DROP TABLE IF EXISTS dws_trd_pricing_otb_occ_seq_3d_1h_d;


-- =====================================================
-- Step 2: 新建表1 - 酒店历史同期市场价格特征序列表
-- =====================================================
CREATE TABLE dws_rm_pricing_mktprice_dow_seq_3d_1h_d (
    hotel_id         STRING    COMMENT '酒店ID',
    bizday           STRING    COMMENT '业务日期',
    cityno           STRING    COMMENT '城市编号',
    areano           STRING    COMMENT '商圈编号',
    innerlevelcode   STRING    COMMENT '酒店档次',

    -- 历史同期酒店自身序列
    remain_hr_dow_96h_seq                        STRING    COMMENT '历史同期剩余小时序列(96h)，分号分隔',
    remain_hr_ts_dow_96h_seq                  STRING    COMMENT '历史同期剩余小时时间戳序列(96h)，分号分隔',
    rt_mktprice_dow_96h_seq                     STRING    COMMENT '历史同期酒店市场价序列(96h)，分号分隔',

    -- 历史同期城市维度序列
    rt_mktprice_dow_city_96h_seq                STRING    COMMENT '历史同期城市市场价序列(96h)，分号分隔',

    -- 历史同期区域维度序列
    rt_mktprice_trade_dow_96h_seq              STRING    COMMENT '历史同期区域市场价序列(96h)，分号分隔',

    -- 历史同期城市+档次维度序列
    rt_mktprice_dow_city_brandlevel_96h_seq     STRING    COMMENT '历史同期城市+档次市场价序列(96h)，分号分隔',

    -- 历史同期区域+档次维度序列
    rt_mktprice_dow_area_brandlevel_96h_seq        STRING    COMMENT '历史同期区域+档次市场价序列(96h)，分号分隔'
)
COMMENT '酒店历史同期市场价格特征序列表'
PARTITIONED BY (pt STRING)
LIFECYCLE 90;


-- =====================================================
-- Step 3: 新建表2 - 酒店市场价格特征序列表
-- =====================================================
CREATE TABLE dws_rm_pricing_mktprice_seq_3d_1h_d (
    hotel_id         STRING    COMMENT '酒店ID',
    bizday           STRING    COMMENT '业务日期',
    cityno           STRING    COMMENT '城市编号',
    areano           STRING    COMMENT '商圈编号',
    innerlevelcode   STRING    COMMENT '酒店档次',

    -- 酒店自身序列
    remain_hr_96h_seq                           STRING    COMMENT '剩余小时序列(96h)，分号分隔',
    remain_hr_ts_96h_seq                         STRING    COMMENT '剩余小时时间戳序列(96h)，分号分隔',
    rt_mktprice_cur_htl_basicroom_96h_seq       STRING    COMMENT '酒店当前市场价序列(96h)，分号分隔',

    -- 城市维度序列
    rt_mktprice_cur_city_96h_seq               STRING    COMMENT '城市维度市场价序列(96h)，分号分隔',

    -- 区域维度序列
    rt_mktprice_cur_area_96h_seq               STRING    COMMENT '区域维度市场价序列(96h)，分号分隔',

    -- 城市+档次维度序列
    rt_mktprice_cur_city_brandlevel_96h_seq    STRING    COMMENT '城市+档次维度市场价序列(96h)，分号分隔',

    -- 区域+档次维度序列
    rt_mktprice_cur_area_brandlevel_96h_seq    STRING    COMMENT '区域+档次维度市场价序列(96h)，分号分隔'
)
COMMENT '酒店市场价格特征序列表'
PARTITIONED BY (pt STRING)
LIFECYCLE 90;


-- =====================================================
-- Step 4: 新建表3 - 酒店历史同期事件特征序列表
-- =====================================================
CREATE TABLE dws_traf_pricing_htl_event_dow_seq_3d_1h_d (
    hotel_id         STRING    COMMENT '酒店ID',
    bizday           STRING    COMMENT '业务日期',
    cityno           STRING    COMMENT '城市编号',
    areano           STRING    COMMENT '商圈编号',
    innerlevelcode   STRING    COMMENT '酒店档次',

    -- 历史同期酒店自身序列
    remain_hr_dow_96h_seq                      STRING    COMMENT '历史同期剩余小时序列(96h)，分号分隔',
    remain_hr_ts_dow_96h_seq                   STRING    COMMENT '历史同期剩余小时时间戳序列(96h)，分号分隔',
    exp_uv_l3dtr_htl_hr_sum_dow_96h_seq        STRING    COMMENT '历史同期酒店曝光UV序列(96h)，分号分隔',
    clk_uv_l3dtr_htl_hr_sum_dow_96h_seq        STRING    COMMENT '历史同期酒店点击UV序列(96h)，分号分隔',
    exp_uv_ord_prob_l3dtr_htl_hr_sum_dow_96h_seq STRING  COMMENT '历史同期酒店曝光下单概率序列(96h)，分号分隔',
    clk_uv_ord_prob_l3dtr_htl_hr_sum_dow_96h_seq STRING  COMMENT '历史同期酒店点击下单概率序列(96h)，分号分隔',

    -- 历史同期城市维度序列
    exp_uv_l3dtr_dow_htl_hr_sum_city_96h_seq   STRING    COMMENT '历史同期城市曝光UV序列(96h)，分号分隔',
    clk_uv_l3dtr_dow_htl_hr_sum_city_96h_seq   STRING    COMMENT '历史同期城市点击UV序列(96h)，分号分隔',
    exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq STRING COMMENT '历史同期城市曝光下单概率序列(96h)，分号分隔',
    clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_96h_seq STRING COMMENT '历史同期城市点击下单概率序列(96h)，分号分隔',

    -- 历史同期区域维度序列
    exp_uv_l3dtr_dow_htl_hr_sum_area_96h_seq   STRING    COMMENT '历史同期区域曝光UV序列(96h)，分号分隔',
    clk_uv_l3dtr_dow_htl_hr_sum_area_96h_seq  STRING    COMMENT '历史同期区域点击UV序列(96h)，分号分隔',
    exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq STRING COMMENT '历史同期区域曝光下单概率序列(96h)，分号分隔',
    clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_96h_seq STRING COMMENT '历史同期区域点击下单概率序列(96h)，分号分隔',

    -- 历史同期城市+档次维度序列
    exp_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq STRING  COMMENT '历史同期城市+档次曝光UV序列(96h)，分号分隔',
    clk_uv_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq STRING  COMMENT '历史同期城市+档次点击UV序列(96h)，分号分隔',
    exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq STRING COMMENT '历史同期城市+档次曝光下单概率序列(96h)，分号分隔',
    clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_city_brandlevel_96h_seq STRING COMMENT '历史同期城市+档次点击下单概率序列(96h)，分号分隔',

    -- 历史同期区域+档次维度序列
    exp_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq STRING  COMMENT '历史同期区域+档次曝光UV序列(96h)，分号分隔',
    clk_uv_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq STRING  COMMENT '历史同期区域+档次点击UV序列(96h)，分号分隔',
    exp_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq STRING COMMENT '历史同期区域+档次曝光下单概率序列(96h)，分号分隔',
    clk_uv_ord_prob_l3dtr_dow_htl_hr_sum_area_brandlevel_96h_seq STRING COMMENT '历史同期区域+档次点击下单概率序列(96h)，分号分隔'
)
COMMENT '酒店历史同期事件特征序列表'
PARTITIONED BY (pt STRING)
LIFECYCLE 90;


-- =====================================================
-- Step 5: 新建表4 - 酒店历史事件特征序列表
-- =====================================================
CREATE TABLE dws_traf_pricing_htl_event_seq_3d_1h_d (
    hotel_id         STRING    COMMENT '酒店ID',
    bizday           STRING    COMMENT '业务日期',
    cityno           STRING    COMMENT '城市编号',
    areano           STRING    COMMENT '商圈编号',
    innerlevelcode   STRING    COMMENT '酒店档次',

    -- 酒店自身序列
    remain_hr_96h_seq                          STRING    COMMENT '剩余小时序列(96h)，分号分隔',
    remain_hr_96h_ts_seq                       STRING    COMMENT '剩余小时时间戳序列(96h)，分号分隔',
    exp_uv_l3dtr_htl_hr_sum_96h_seq           STRING    COMMENT '曝光UV序列(96h)，分号分隔',
    clk_uv_l3dtr_htl_hr_sum_96h_seq           STRING    COMMENT '点击UV序列(96h)，分号分隔',
    exp_uv_ord_prob_l3dtr_htl_hr_sum_96h_seq  STRING    COMMENT '曝光下单概率序列(96h)，分号分隔',
    clk_uv_ord_prob_l3dtr_htl_hr_sum_96h_seq STRING    COMMENT '点击下单概率序列(96h)，分号分隔',

    -- 城市维度序列
    exp_uv_l3dtr_htl_hr_sum_city_96h_seq       STRING    COMMENT '城市维度曝光UV序列(96h)，分号分隔',
    clk_uv_l3dtr_htl_hr_sum_city_96h_seq       STRING    COMMENT '城市维度点击UV序列(96h)，分号分隔',
    exp_uv_ord_prob_l3dtr_htl_hr_sum_city_96h_seq STRING  COMMENT '城市维度曝光下单概率序列(96h)，分号分隔',
    clk_uv_ord_prob_l3dtr_htl_hr_sum_city_96h_seq STRING  COMMENT '城市维度点击下单概率序列(96h)，分号分隔',

    -- 区域维度序列
    exp_uv_l3dtr_htl_hr_sum_area_96h_seq       STRING    COMMENT '区域维度曝光UV序列(96h)，分号分隔',
    clk_uv_l3dtr_htl_hr_sum_area_96h_seq      STRING    COMMENT '区域维度点击UV序列(96h)，分号分隔',
    exp_uv_ord_prob_l3dtr_htl_hr_sum_area_96h_seq STRING  COMMENT '区域维度曝光下单概率序列(96h)，分号分隔',
    clk_uv_ord_prob_l3dtr_htl_hr_sum_area_96h_seq STRING  COMMENT '区域维度点击下单概率序列(96h)，分号分隔',

    -- 城市+档次维度序列
    exp_uv_l3dtr_htl_hr_sum_city_brandlevel_96h_seq STRING    COMMENT '城市+档次维度曝光UV序列(96h)，分号分隔',
    clk_uv_l3dtr_htl_hr_sum_city_brandlevel_96h_seq STRING    COMMENT '城市+档次维度点击UV序列(96h)，分号分隔',
    exp_uv_ord_prob_l3dtr_htl_hr_sum_city_brandlevel_96h_seq STRING COMMENT '城市+档次维度曝光下单概率序列(96h)，分号分隔',
    clk_uv_ord_prob_l3dtr_htl_hr_sum_city_brandlevel_96h_seq STRING COMMENT '城市+档次维度点击下单概率序列(96h)，分号分隔',

    -- 区域+档次维度序列
    exp_uv_l3dtr_htl_hr_sum_area_brandlevel_96h_seq STRING    COMMENT '区域+档次维度曝光UV序列(96h)，分号分隔',
    clk_uv_l3dtr_htl_hr_sum_area_brandlevel_96h_seq STRING    COMMENT '区域+档次维度点击UV序列(96h)，分号分隔',
    exp_uv_ord_prob_l3dtr_htl_hr_sum_area_brandlevel_96h_seq STRING COMMENT '区域+档次维度曝光下单概率序列(96h)，分号分隔',
    clk_uv_ord_prob_l3dtr_htl_hr_sum_area_brandlevel_96h_seq STRING COMMENT '区域+档次维度点击下单概率序列(96h)，分号分隔'
)
COMMENT '酒店历史事件特征序列表'
PARTITIONED BY (pt STRING)
LIFECYCLE 90;


-- =====================================================
-- Step 6: 新建表5 - 酒店历史同期OTB/OCC特征序列表
-- =====================================================
CREATE TABLE dws_trd_pricing_otb_occ_dow_seq_3d_1h_d (
    hotel_id         STRING    COMMENT '酒店ID',
    bizday           STRING    COMMENT '业务日期',
    cityno           STRING    COMMENT '城市编号',
    areano           STRING    COMMENT '商圈编号',
    innerlevelcode   STRING    COMMENT '酒店档次',

    -- 历史同期酒店自身序列
    remain_hr_dow_96h_seq                      STRING    COMMENT '历史同期剩余小时序列(96h)，分号分隔',
    remain_hr_ts_dow_96h_seq                   STRING    COMMENT '历史同期剩余小时时间戳序列(96h)，分号分隔',
    roomcount_dow_96h_seq                      STRING    COMMENT '历史同期酒店当前房量序列(96h)，分号分隔',
    otb_dow_96h_seq                            STRING    COMMENT '历史同期酒店OTB序列(96h)，分号分隔',
    occ_dow_96h_seq                            STRING    COMMENT '历史同期酒店OCC序列(96h)，分号分隔',

    -- 历史同期城市维度序列
    roomcount_dow_city_96h_seq                  STRING    COMMENT '历史同期城市当前房量序列(96h)，分号分隔',
    otb_dow_city_96h_seq                       STRING    COMMENT '历史同期城市OTB序列(96h)，分号分隔',
    occ_dow_city_96h_seq                       STRING    COMMENT '历史同期城市OCC序列(96h)，分号分隔',

    -- 历史同期区域维度序列
    roomcount_dow_area_96h_seq                 STRING    COMMENT '历史同期区域当前房量序列(96h)，分号分隔',
    otb_dow_area_96h_seq                       STRING    COMMENT '历史同期区域OTB序列(96h)，分号分隔',
    occ_dow_area_96h_seq                       STRING    COMMENT '历史同期区域OCC序列(96h)，分号分隔',

    -- 历史同期城市+档次维度序列
    roomcount_dow_city_brandlevel_96h_seq      STRING    COMMENT '历史同期城市+档次当前房量序列(96h)，分号分隔',
    otb_dow_city_brandlevel_96h_seq            STRING    COMMENT '历史同期城市+档次OTB序列(96h)，分号分隔',
    occ_dow_city_brandlevel_96h_seq            STRING    COMMENT '历史同期城市+档次OCC序列(96h)，分号分隔',

    -- 历史同期区域+档次维度序列
    roomcount_dow_area_brandlevel_96h_seq      STRING    COMMENT '历史同期区域+档次当前房量序列(96h)，分号分隔',
    otb_dow_area_brandlevel_96h_seq            STRING    COMMENT '历史同期区域+档次OTB序列(96h)，分号分隔',
    occ_dow_area_brandlevel_96h_seq            STRING    COMMENT '历史同期区域+档次OCC序列(96h)，分号分隔'
)
COMMENT '酒店历史同期OTB/OCC特征序列表'
PARTITIONED BY (pt STRING)
LIFECYCLE 90;


-- =====================================================
-- Step 7: 新建表6 - 酒店OTB/OCC特征序列表
-- =====================================================
CREATE TABLE dws_trd_pricing_otb_occ_seq_3d_1h_d (
    hotel_id         STRING    COMMENT '酒店ID',
    bizday           STRING    COMMENT '业务日期',
    cityno           STRING    COMMENT '城市编号',
    areano           STRING    COMMENT '商圈编号',
    innerlevelcode   STRING    COMMENT '酒店档次',

    -- 酒店自身序列
    remain_hr_96h_seq                          STRING    COMMENT '剩余小时序列(96h)，分号分隔',
    remain_hr_96h_ts_seq                       STRING    COMMENT '剩余小时时间戳序列(96h)，分号分隔',
    roomcount_cur_htl_96h_seq                  STRING    COMMENT '酒店当前房量序列(96h)，分号分隔',
    otb_cur_htl_96h_seq                        STRING    COMMENT '酒店OTB序列(96h)，分号分隔',
    occ_cur_htl_96h_seq                        STRING    COMMENT '酒店OCC序列(96h)，分号分隔',

    -- 城市维度序列
    roomcount_cur_city_96h_seq                 STRING    COMMENT '城市维度当前房量序列(96h)，分号分隔',
    otb_cur_city_96h_seq                       STRING    COMMENT '城市维度OTB序列(96h)，分号分隔',
    occ_cur_city_96h_seq                       STRING    COMMENT '城市维度OCC序列(96h)，分号分隔',

    -- 区域维度序列
    roomcount_cur_area_96h_seq                STRING    COMMENT '区域维度当前房量序列(96h)，分号分隔',
    otb_cur_area_96h_seq                      STRING    COMMENT '区域维度OTB序列(96h)，分号分隔',
    occ_cur_area_96h_seq                      STRING    COMMENT '区域维度OCC序列(96h)，分号分隔',

    -- 城市+档次维度序列
    roomcount_cur_city_brandlevel_96h_seq     STRING    COMMENT '城市+档次维度当前房量序列(96h)，分号分隔',
    otb_cur_city_brandlevel_96h_seq           STRING    COMMENT '城市+档次维度OTB序列(96h)，分号分隔',
    occ_cur_city_brandlevel_96h_seq           STRING    COMMENT '城市+档次维度OCC序列(96h)，分号分隔',

    -- 区域+档次维度序列
    roomcount_cur_area_brandlevel_96h_seq     STRING    COMMENT '区域+档次维度当前房量序列(96h)，分号分隔',
    otb_cur_area_brandlevel_96h_seq           STRING    COMMENT '区域+档次维度OTB序列(96h)，分号分隔',
    occ_cur_area_brandlevel_96h_seq           STRING    COMMENT '区域+档次维度OCC序列(96h)，分号分隔'
)
COMMENT '酒店OTB/OCC特征序列表'
PARTITIONED BY (pt STRING)
LIFECYCLE 90;




-- 修改字段
-- 修改dws_rm_pricing_mktprice_dow_seq_3d_1h_d表字段
ALTER TABLE dws_rm_pricing_mktprice_dow_seq_3d_1h_d CHANGE COLUMN innerlevelcode hotel_inner_grade_id STRING COMMENT '酒店档次';

-- 修改dws_rm_pricing_mktprice_seq_3d_1h_d表字段
ALTER TABLE dws_rm_pricing_mktprice_seq_3d_1h_d CHANGE COLUMN innerlevelcode hotel_inner_grade_id STRING COMMENT '酒店档次';

-- 修改dws_traf_pricing_htl_event_dow_seq_3d_1h_d表字段
ALTER TABLE dws_traf_pricing_htl_event_dow_seq_3d_1h_d CHANGE COLUMN innerlevelcode hotel_inner_grade_id STRING COMMENT '酒店档次';

-- 修改dws_traf_pricing_htl_event_seq_3d_1h_d表字段
ALTER TABLE dws_traf_pricing_htl_event_seq_3d_1h_d CHANGE COLUMN innerlevelcode hotel_inner_grade_id STRING COMMENT '酒店档次';

-- 修改dws_trd_pricing_otb_occ_dow_seq_3d_1h_d表字段
ALTER TABLE dws_trd_pricing_otb_occ_dow_seq_3d_1h_d CHANGE COLUMN innerlevelcode hotel_inner_grade_id STRING COMMENT '酒店档次';

-- 修改dws_trd_pricing_otb_occ_seq_3d_1h_d表字段
ALTER TABLE dws_trd_pricing_otb_occ_seq_3d_1h_d CHANGE COLUMN innerlevelcode hotel_inner_grade_id STRING COMMENT '酒店档次';



ALTER TABLE dws_rm_pricing_mktprice_dow_seq_3d_1h_d CHANGE COLUMN remain_hr_dow_96h_seq remain_hr_96h_seq STRING    COMMENT '营业日剩余小时序列(96h)，分号分隔';
ALTER TABLE dws_traf_pricing_htl_event_dow_seq_3d_1h_d CHANGE COLUMN remain_hr_dow_96h_seq remain_hr_96h_seq STRING    COMMENT '营业日剩余小时序列(96h)，分号分隔';
ALTER TABLE dws_trd_pricing_otb_occ_dow_seq_3d_1h_d CHANGE COLUMN remain_hr_dow_96h_seq remain_hr_96h_seq STRING    COMMENT '营业日剩余小时序列(96h)，分号分隔';


ALTER TABLE dws_rm_pricing_mktprice_dow_seq_3d_1h_d CHANGE COLUMN remain_hr_ts_dow_96h_seq remain_hr_ts_96h_seq STRING    COMMENT '营业日剩余小时时间戳序列(96h)，分号分隔';
ALTER TABLE dws_traf_pricing_htl_event_dow_seq_3d_1h_d CHANGE COLUMN remain_hr_ts_dow_96h_seq remain_hr_ts_96h_seq STRING    COMMENT '营业日剩余小时时间戳序列(96h)，分号分隔';
ALTER TABLE dws_trd_pricing_otb_occ_dow_seq_3d_1h_d CHANGE COLUMN remain_hr_ts_dow_96h_seq remain_hr_ts_96h_seq STRING    COMMENT '营业日剩余小时时间戳序列(96h)，分号分隔';

ALTER TABLE dws_traf_pricing_htl_event_seq_3d_1h_d CHANGE COLUMN remain_hr_96h_ts_seq  remain_hr_ts_96h_seq  STRING    COMMENT '剩余小时时间戳序列(96h)，分号分隔';
ALTER TABLE dws_trd_pricing_otb_occ_seq_3d_1h_d CHANGE COLUMN remain_hr_96h_ts_seq  remain_hr_ts_96h_seq  STRING    COMMENT '剩余小时时间戳序列(96h)，分号分隔';


ALTER TABLE dws_rm_pricing_mktprice_dow_seq_3d_1h_d CHANGE COLUMN rt_mktprice_trade_dow_96h_seq  rt_mktprice_dow_area_96h_seq  STRING    COMMENT '历史同期区域市场价序列(96h)，分号分隔';
ALTER TABLE dws_rm_pricing_mktprice_dow_seq_3d_1h_d CHANGE COLUMN rt_mktprice_trade_level_dow_96h_seq  rt_mktprice_dow_area_brandlevel_96h_seq STRING    COMMENT '历史同期区域+档次市场价序列(96h)，分号分隔';



