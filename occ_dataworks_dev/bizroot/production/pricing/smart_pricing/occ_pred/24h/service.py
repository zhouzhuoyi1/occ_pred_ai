import pandas as pd
from datetime import datetime, timedelta
import numpy as np
from neuralforecast import NeuralForecast
import os
import pickle
import logging

# import warnings
# from pandas.errors import PerformanceWarning
#
# with warnings.catch_warnings():
#     warnings.simplefilter('ignore', PerformanceWarning)

# 配置日志记录器
logging.basicConfig(level=logging.DEBUG,
                    format='%(asctime)s - %(levelname)s - %(message)s',
                    handlers=[logging.FileHandler("app.log"),  # 输出到文件
                              logging.StreamHandler()])        # 同时输出到控制台

class PredictionService:
    def __init__(self,dev=0,debug=0):
        """
        debug: 在本地调试用
        dev:在跳板机调试用
        """
        # 模型加载
        self.model_version = os.environ['MODEL_VERSION']
        self.model_cache = {}
        self.dev = dev
        self.debug = debug
        # 新老特征名字映射
        self.fea_name_map = {
            "hotel_id": "unique_id",
            "bizday": "ds",
            "occ_remain_cur_htl": "y",

            "occ_cur_htl": "otb_l24h",
            "occ_cur_htl_fewrm_ord": "idv_3_otb_hotel_l24h",
            "occ_cur_htl_multirm_ord": "bb_3_otb_hotel_l24h",
            "occ_4w_htl_dow_ldh_avg": "otb_avg_hotel_l24h",
            "occ_4w_htl_dow_ldh_fewrm_ord_avg": "idv_3_otb_avg_hotel_l24h",
            "occ_4w_htl_dow_ldh_multirm_ord_avg": "bb_3_otb_avg_hotel_l24h",
            "occ_remain_4w_htl_dow_ldh_avg": "last_day_otb_avg_hotel",
            "occ_remain_4w_htl_dow_ldh_fewrm_ord_avg": "last_day_idv_3_otb_avg_hotel",
            "occ_remain_4w_htl_dow_ldh_multirm_ord_avg": "last_day_bb_3_otb_avg_hotel",
            "exp_uv_l3dtr_htl_hr_sum": "cumulative_exposure_cnt_dist_hotel_l24h",
            "clk_uv_l3dtr_htl_hr_sum": "cumulative_click_cnt_dist_hotel_l24h",
            "exp_uv_ord_prob_l3dtr_htl_hr_sum": "cum_exp_user_order_prob_sum_hotel_l24h",
            "clk_uv_ord_prob_l3dtr_htl_hr_sum": "cum_clk_user_order_prob_sum_hotel_l24h",
            "occ_1y_htl_lstyr": "last_y_otb",
            "rt_mktprice_cur_htl_basicroom": "marketprice_basic_l24h",
            "rt_mktprice_cur_htl_basicroom_circle": "marketprice_basic_competc_l24h",
            "weekday": "week_day",
            "is_holiday": "is_holiday",

            "occ_remain_cur_htl_fewrm_ord": "last_day_idv_3_otb_hotel",
            "occ_remain_cur_htl_multirm_ord": "last_day_bb_3_otb_hotel",
            "exp_uv_rtd_htl_hr_sum": "last_day_cumulative_exposure_cnt_dist_hotel",
            "clk_uv_rtd_htl_hr_sum": "last_day_cumulative_click_cnt_dist_hotel",
            "exp_uv_ord_prob_rtd_htl_hr_sum": "last_day_cum_exp_user_order_prob_sum_hotel",
            "clk_uv_ord_prob_rtd_htl_hr_sum": "last_day_cum_clk_user_order_prob_sum_hotel",
            "rt_mktprice_l0d_htl_basicroom_final": "marketprice_basic",
            "rt_mktprice_l0d_htl_basicroom_circle_final": "marketprice_basic_competc",

            "brand_id": "brandid",
            "provinceno": "provinceno",
            "cityno": "cityno",
            "countyno": "countyno",
            "areano": "trade_area_code",

            "hotel_subway_dist_min": "hotel_nearest_subway_distance_1",
            "hotel_trainstation_dist_min": "hotel_nearest_trainstations_distance_1",
            "hotel_coachstation_dist_min": "hotel_nearest_coachstations_distance_1",
            "hotel_airport_dist_min": "hotel_nearest_airports_distance_1",
            "hotel_venue_dist_min": "hotel_nearest_venues_distance_1",
            "hotel_scenicspot_dist_min": "hotel_nearest_scenicspots_distance_1",
            "hotel_hospital_dist_min": "hotel_nearest_hospitals_distance_1",
            "hotel_university_dist_min": "hotel_nearest_universities_distance_1",
            "hotel_hotpoi_dist_min": "hotel_nearest_hotpoi_distance_1",
            "hotel_nearest_subway_score": "hotel_nearest_subway_score_1",
            "hotel_nearest_trainstation_score": "hotel_nearest_trainstations_score_1",
            "hotel_nearest_coachstation_score": "hotel_nearest_coachstations_score_1",
            "hotel_nearest_airport_score": "hotel_nearest_airports_score_1",
            "hotel_nearest_venue_score": "hotel_nearest_venues_score_1",
            "hotel_nearest_scenicspot_score": "hotel_nearest_scenicspots_score_1",
            "hotel_nearest_hospital_score": "hotel_nearest_hospitals_score_1",
            "hotel_nearest_university_score": "hotel_nearest_universities_score_1",
            "hotel_nearest_hotpoi_score": "hotel_nearest_hotpoi_score_1"

        }

        # featureNames checklist
        self.rule_feature_check_list = {
            "occ_cur_htl",
            "is_holiday",
            "weekday",
            "occ_10w_htl_dow_ldh_avg_rm0",
            "occ_10w_htl_dow_ldh_avg_rm1",
            "occ_10w_htl_dow_ldh_avg_rm10",
            "occ_10w_htl_dow_ldh_avg_rm11",
            "occ_10w_htl_dow_ldh_avg_rm12",
            "occ_10w_htl_dow_ldh_avg_rm13",
            "occ_10w_htl_dow_ldh_avg_rm14",
            "occ_10w_htl_dow_ldh_avg_rm15",
            "occ_10w_htl_dow_ldh_avg_rm16",
            "occ_10w_htl_dow_ldh_avg_rm17",
            "occ_10w_htl_dow_ldh_avg_rm18",
            "occ_10w_htl_dow_ldh_avg_rm19",
            "occ_10w_htl_dow_ldh_avg_rm2",
            "occ_10w_htl_dow_ldh_avg_rm20",
            "occ_10w_htl_dow_ldh_avg_rm21",
            "occ_10w_htl_dow_ldh_avg_rm22",
            "occ_10w_htl_dow_ldh_avg_rm23",
            "occ_10w_htl_dow_ldh_avg_rm24",
            "occ_10w_htl_dow_ldh_avg_rm25",
            "occ_10w_htl_dow_ldh_avg_rm26",
            "occ_10w_htl_dow_ldh_avg_rm27",
            "occ_10w_htl_dow_ldh_avg_rm28",
            "occ_10w_htl_dow_ldh_avg_rm29",
            "occ_10w_htl_dow_ldh_avg_rm3",
            "occ_10w_htl_dow_ldh_avg_rm30",
            "occ_10w_htl_dow_ldh_avg_rm31",
            "occ_10w_htl_dow_ldh_avg_rm32",
            "occ_10w_htl_dow_ldh_avg_rm33",
            "occ_10w_htl_dow_ldh_avg_rm34",
            "occ_10w_htl_dow_ldh_avg_rm35",
            "occ_10w_htl_dow_ldh_avg_rm36",
            "occ_10w_htl_dow_ldh_avg_rm37",
            "occ_10w_htl_dow_ldh_avg_rm38",
            "occ_10w_htl_dow_ldh_avg_rm39",
            "occ_10w_htl_dow_ldh_avg_rm4",
            "occ_10w_htl_dow_ldh_avg_rm40",
            "occ_10w_htl_dow_ldh_avg_rm41",
            "occ_10w_htl_dow_ldh_avg_rm42",
            "occ_10w_htl_dow_ldh_avg_rm43",
            "occ_10w_htl_dow_ldh_avg_rm44",
            "occ_10w_htl_dow_ldh_avg_rm45",
            "occ_10w_htl_dow_ldh_avg_rm46",
            "occ_10w_htl_dow_ldh_avg_rm47",
            "occ_10w_htl_dow_ldh_avg_rm48",
            "occ_10w_htl_dow_ldh_avg_rm5",
            "occ_10w_htl_dow_ldh_avg_rm6",
            "occ_10w_htl_dow_ldh_avg_rm7",
            "occ_10w_htl_dow_ldh_avg_rm8",
            "occ_10w_htl_dow_ldh_avg_rm9",

            "occ_cur_htl_p10h",
            "occ_cur_htl_p11h",
            "occ_cur_htl_p12h",
            "occ_cur_htl_p13h",
            "occ_cur_htl_p14h",
            "occ_cur_htl_p15h",
            "occ_cur_htl_p16h",
            "occ_cur_htl_p17h",
            "occ_cur_htl_p18h",
            "occ_cur_htl_p19h",
            "occ_cur_htl_p1h",
            "occ_cur_htl_p20h",
            "occ_cur_htl_p21h",
            "occ_cur_htl_p22h",
            "occ_cur_htl_p23h",
            "occ_cur_htl_p24h",
            "occ_cur_htl_p2h",
            "occ_cur_htl_p3h",
            "occ_cur_htl_p4h",
            "occ_cur_htl_p5h",
            "occ_cur_htl_p6h",
            "occ_cur_htl_p7h",
            "occ_cur_htl_p8h",
            "occ_cur_htl_p9h"
        }
        # featureNames checklist
        # 判断batch中是个有这些特征字段。
        # 并没有判断值的对错、没有判断值是否为空
        self.model_feature_check_list = {
            "occ_cur_htl",
            "occ_cur_htl_fewrm_ord",
            "occ_cur_htl_multirm_ord",
            "exp_uv_l3dtr_htl_hr_sum",
            "clk_uv_l3dtr_htl_hr_sum",
            "exp_uv_ord_prob_l3dtr_htl_hr_sum",
            "clk_uv_ord_prob_l3dtr_htl_hr_sum",
            "rt_mktprice_cur_htl_basicroom",
            "rt_mktprice_cur_htl_basicroom_circle",
            "occ_4w_htl_dow_ldh_avg",
            "occ_4w_htl_dow_ldh_fewrm_ord_avg",
            "occ_4w_htl_dow_ldh_multirm_ord_avg",
            "occ_remain_4w_htl_dow_ldh_avg",
            "occ_remain_4w_htl_dow_ldh_fewrm_ord_avg",
            "occ_remain_4w_htl_dow_ldh_multirm_ord_avg",
            "occ_1y_htl_lstyr",
            "is_holiday",
            "weekday",
            "occ_cur_htl_seq",
            "occ_cur_htl_fewrm_ord_seq",
            "occ_cur_htl_multirm_ord_seq",
            "exp_uv_l3dtr_htl_hr_sum_seq",
            "clk_uv_l3dtr_htl_hr_sum_seq",
            "exp_uv_ord_prob_l3dtr_htl_hr_sum_seq",
            "clk_uv_ord_prob_l3dtr_htl_hr_sum_seq",
            "rt_mktprice_cur_htl_basicroom_seq",
            "rt_mktprice_cur_htl_basicroom_circle_seq",
            "occ_4w_htl_dow_ldh_avg_seq",
            "occ_4w_htl_dow_ldh_fewrm_ord_avg_seq",
            "occ_4w_htl_dow_ldh_multirm_ord_avg_seq",
            "occ_remain_4w_htl_dow_ldh_avg_seq",
            "occ_remain_4w_htl_dow_ldh_fewrm_ord_avg_seq",
            "occ_remain_4w_htl_dow_ldh_multirm_ord_avg_seq",
            "occ_1y_htl_lstyr_seq",
            "is_holiday_seq",
            "weekday_seq",
            "occ_remain_cur_htl_seq",
            "occ_remain_cur_htl_fewrm_ord_seq",
            "occ_remain_cur_htl_multirm_ord_seq",
            "exp_uv_rtd_htl_hr_sum_seq",
            "clk_uv_rtd_htl_hr_sum_seq",
            "exp_uv_ord_prob_rtd_htl_hr_sum_seq",
            "clk_uv_ord_prob_rtd_htl_hr_sum_seq",
            "rt_mktprice_l0d_htl_basicroom_final_seq",
            "rt_mktprice_l0d_htl_basicroom_circle_final_seq",
            "brand_id",
            "provinceno",
            "cityno",
            "countyno",
            "areano",
            "hotel_subway_dist_min",
            "hotel_trainstation_dist_min",
            "hotel_coachstation_dist_min",
            "hotel_airport_dist_min",
            "hotel_venue_dist_min",
            "hotel_scenicspot_dist_min",
            "hotel_hospital_dist_min",
            "hotel_university_dist_min",
            "hotel_hotpoi_dist_min",
            "hotel_nearest_subway_score",
            "hotel_nearest_trainstation_score",
            "hotel_nearest_coachstation_score",
            "hotel_nearest_airport_score",
            "hotel_nearest_venue_score",
            "hotel_nearest_scenicspot_score",
            "hotel_nearest_hospital_score",
            "hotel_nearest_university_score",
            "hotel_nearest_hotpoi_score",

            "occ_10w_city_dow_ldh_avg_rm0",
            "occ_10w_city_dow_ldh_avg_rm1",
            "occ_10w_city_dow_ldh_avg_rm10",
            "occ_10w_city_dow_ldh_avg_rm11",
            "occ_10w_city_dow_ldh_avg_rm12",
            "occ_10w_city_dow_ldh_avg_rm13",
            "occ_10w_city_dow_ldh_avg_rm14",
            "occ_10w_city_dow_ldh_avg_rm15",
            "occ_10w_city_dow_ldh_avg_rm16",
            "occ_10w_city_dow_ldh_avg_rm17",
            "occ_10w_city_dow_ldh_avg_rm18",
            "occ_10w_city_dow_ldh_avg_rm19",
            "occ_10w_city_dow_ldh_avg_rm2",
            "occ_10w_city_dow_ldh_avg_rm20",
            "occ_10w_city_dow_ldh_avg_rm21",
            "occ_10w_city_dow_ldh_avg_rm22",
            "occ_10w_city_dow_ldh_avg_rm23",
            "occ_10w_city_dow_ldh_avg_rm24",
            "occ_10w_city_dow_ldh_avg_rm25",
            "occ_10w_city_dow_ldh_avg_rm26",
            "occ_10w_city_dow_ldh_avg_rm27",
            "occ_10w_city_dow_ldh_avg_rm28",
            "occ_10w_city_dow_ldh_avg_rm29",
            "occ_10w_city_dow_ldh_avg_rm3",
            "occ_10w_city_dow_ldh_avg_rm30",
            "occ_10w_city_dow_ldh_avg_rm31",
            "occ_10w_city_dow_ldh_avg_rm32",
            "occ_10w_city_dow_ldh_avg_rm33",
            "occ_10w_city_dow_ldh_avg_rm34",
            "occ_10w_city_dow_ldh_avg_rm35",
            "occ_10w_city_dow_ldh_avg_rm36",
            "occ_10w_city_dow_ldh_avg_rm37",
            "occ_10w_city_dow_ldh_avg_rm38",
            "occ_10w_city_dow_ldh_avg_rm39",
            "occ_10w_city_dow_ldh_avg_rm4",
            "occ_10w_city_dow_ldh_avg_rm40",
            "occ_10w_city_dow_ldh_avg_rm41",
            "occ_10w_city_dow_ldh_avg_rm42",
            "occ_10w_city_dow_ldh_avg_rm43",
            "occ_10w_city_dow_ldh_avg_rm44",
            "occ_10w_city_dow_ldh_avg_rm45",
            "occ_10w_city_dow_ldh_avg_rm46",
            "occ_10w_city_dow_ldh_avg_rm47",
            "occ_10w_city_dow_ldh_avg_rm48",
            "occ_10w_city_dow_ldh_avg_rm5",
            "occ_10w_city_dow_ldh_avg_rm6",
            "occ_10w_city_dow_ldh_avg_rm7",
            "occ_10w_city_dow_ldh_avg_rm8",
            "occ_10w_city_dow_ldh_avg_rm9",

        }
        self.rule_filter_value = {
            "occ_10w_htl_dow_ldh_avg_rm0":0,
            "occ_10w_htl_dow_ldh_avg_rm1":0,
            "occ_10w_htl_dow_ldh_avg_rm10":0,
            "occ_10w_htl_dow_ldh_avg_rm11":0,
            "occ_10w_htl_dow_ldh_avg_rm12":0,
            "occ_10w_htl_dow_ldh_avg_rm13":0,
            "occ_10w_htl_dow_ldh_avg_rm14":0,
            "occ_10w_htl_dow_ldh_avg_rm15":0,
            "occ_10w_htl_dow_ldh_avg_rm16":0,
            "occ_10w_htl_dow_ldh_avg_rm17":0,
            "occ_10w_htl_dow_ldh_avg_rm18":0,
            "occ_10w_htl_dow_ldh_avg_rm19":0,
            "occ_10w_htl_dow_ldh_avg_rm2":0,
            "occ_10w_htl_dow_ldh_avg_rm20":0,
            "occ_10w_htl_dow_ldh_avg_rm21":0,
            "occ_10w_htl_dow_ldh_avg_rm22":0,
            "occ_10w_htl_dow_ldh_avg_rm23":0,
            "occ_10w_htl_dow_ldh_avg_rm24":0,
            "occ_10w_htl_dow_ldh_avg_rm25":0,
            "occ_10w_htl_dow_ldh_avg_rm26":0,
            "occ_10w_htl_dow_ldh_avg_rm27":0,
            "occ_10w_htl_dow_ldh_avg_rm28":0,
            "occ_10w_htl_dow_ldh_avg_rm29":0,
            "occ_10w_htl_dow_ldh_avg_rm3":0,
            "occ_10w_htl_dow_ldh_avg_rm30":0,
            "occ_10w_htl_dow_ldh_avg_rm31":0,
            "occ_10w_htl_dow_ldh_avg_rm32":0,
            "occ_10w_htl_dow_ldh_avg_rm33":0,
            "occ_10w_htl_dow_ldh_avg_rm34":0,
            "occ_10w_htl_dow_ldh_avg_rm35":0,
            "occ_10w_htl_dow_ldh_avg_rm36":0,
            "occ_10w_htl_dow_ldh_avg_rm37":0,
            "occ_10w_htl_dow_ldh_avg_rm38":0,
            "occ_10w_htl_dow_ldh_avg_rm39":0,
            "occ_10w_htl_dow_ldh_avg_rm4":0,
            "occ_10w_htl_dow_ldh_avg_rm40":0,
            "occ_10w_htl_dow_ldh_avg_rm41":0,
            "occ_10w_htl_dow_ldh_avg_rm42":0,
            "occ_10w_htl_dow_ldh_avg_rm43":0,
            "occ_10w_htl_dow_ldh_avg_rm44":0,
            "occ_10w_htl_dow_ldh_avg_rm45":0,
            "occ_10w_htl_dow_ldh_avg_rm46":0,
            "occ_10w_htl_dow_ldh_avg_rm47":0,
            "occ_10w_htl_dow_ldh_avg_rm48":0,
            "occ_10w_htl_dow_ldh_avg_rm5":0,
            "occ_10w_htl_dow_ldh_avg_rm6":0,
            "occ_10w_htl_dow_ldh_avg_rm7":0,
            "occ_10w_htl_dow_ldh_avg_rm8":0,
            "occ_10w_htl_dow_ldh_avg_rm9":0,

            "occ_cur_htl_p10h":0,
            "occ_cur_htl_p11h":0,
            "occ_cur_htl_p12h":0,
            "occ_cur_htl_p13h":0,
            "occ_cur_htl_p14h":0,
            "occ_cur_htl_p15h":0,
            "occ_cur_htl_p16h":0,
            "occ_cur_htl_p17h":0,
            "occ_cur_htl_p18h":0,
            "occ_cur_htl_p19h":0,
            "occ_cur_htl_p1h":0,
            "occ_cur_htl_p20h":0,
            "occ_cur_htl_p21h":0,
            "occ_cur_htl_p22h":0,
            "occ_cur_htl_p23h":0,
            "occ_cur_htl_p24h":0,
            "occ_cur_htl_p2h":0,
            "occ_cur_htl_p3h":0,
            "occ_cur_htl_p4h":0,
            "occ_cur_htl_p5h":0,
            "occ_cur_htl_p6h":0,
            "occ_cur_htl_p7h":0,
            "occ_cur_htl_p8h":0,
            "occ_cur_htl_p9h":0,

            "occ_cur_htl":0
        }
        # 这些特征缺失时，预测出来也是不对的。
        # 部分特征已经在rule_value_check中校验过了，这里就不重复校验了
        self.model_filter_value = {
            "occ_cur_htl_seq": "",
            "occ_cur_htl_fewrm_ord_seq": "",
            "occ_4w_htl_dow_ldh_avg_seq": "",
            "occ_4w_htl_dow_ldh_fewrm_ord_avg_seq": "",
            "occ_remain_4w_htl_dow_ldh_avg_seq": "",
            "occ_remain_4w_htl_dow_ldh_fewrm_ord_avg_seq": "",
            "is_holiday_seq": "",
            "weekday_seq": "",
            "occ_remain_cur_htl_seq": "",
            "occ_remain_cur_htl_fewrm_ord_seq": "",


            "rt_mktprice_cur_htl_basicroom_seq":"",
            "rt_mktprice_cur_htl_basicroom_circle_seq":"",
            "rt_mktprice_l0d_htl_basicroom_final_seq":"",
            "rt_mktprice_l0d_htl_basicroom_circle_final_seq":"",
            "occ_cur_htl_multirm_ord_seq":"",
            "exp_uv_l3dtr_htl_hr_sum_seq":"",
            "clk_uv_l3dtr_htl_hr_sum_seq":"",
            "exp_uv_ord_prob_l3dtr_htl_hr_sum_seq":"",
            "clk_uv_ord_prob_l3dtr_htl_hr_sum_seq":"",
            "occ_4w_htl_dow_ldh_multirm_ord_avg_seq":"",
            "occ_remain_4w_htl_dow_ldh_multirm_ord_avg_seq":"",
            "occ_1y_htl_lstyr_seq":"",
            "occ_remain_cur_htl_multirm_ord_seq":"",
            "exp_uv_rtd_htl_hr_sum_seq":"",
            "clk_uv_rtd_htl_hr_sum_seq":"",
            "exp_uv_ord_prob_rtd_htl_hr_sum_seq":"",
            "clk_uv_ord_prob_rtd_htl_hr_sum_seq":"",
        }

        self.invalid_list = ['None', 'none', '', ' ', 'NULL', 'null',-1999999,'-1999999'
            ,';'.join(["-1999999"]*56)
            ,';'.join(["0"]*56)
            ,';'.join(["300"]*56)]

    def load_all_models(self):
        """
        加载所有模型的方法
        将映射关系存储到model_cache中
        """
        logging.info("加载所有模型...")
        if self.debug:
            model_date='2026-03-16'
            for hour in [8]:
                model_root_path = f'ckpt/tft_24h_pertrain_v2/{model_date}'
                model_path = f'{model_root_path}/tft_model_24h_{model_date}_{hour}oclock'
                index_path = f'{model_root_path}/index_{model_date}_{hour}.pkl'
                self.model_cache[hour] = {
                    "model": self.load_model(model_path),
                    "index": self.load_index_encoding_mappings(index_path)
                }
        elif self.dev:
            model_date='2026-01-29'
            for hour in range(24):
                model_root_path = f'ckpt/tft_24h_pertrain_v2/{model_date}'
                model_path = f'{model_root_path}/tft_model_24h_{model_date}_{hour}oclock'
                index_path = f'{model_root_path}/index_{model_date}_{hour}.pkl'
                self.model_cache[hour] = {
                    "model": self.load_model(model_path),
                    "index": self.load_index_encoding_mappings(index_path)
                }
        else:
            for hour in range(24):
                model_root_path = f'/mnt/data/model/{hour}'
                model_path = f'{model_root_path}/occ_model'
                index_path = f'{model_root_path}/index.pkl'
                self.model_cache[hour] = {
                    "model": self.load_model(model_path),
                    "index": self.load_index_encoding_mappings(index_path)
                }

        logging.info("模型全部加载完成，映射关系已存储到缓存中")
        # return self.model_cache

    def rule_feature_check(self, all_features):

        for key in self.rule_feature_check_list:
            if key not in all_features:
                raise ValueError(f"特征 {key} 不在 featureNames 中")


    def model_feature_check(self, all_features):


        for key in self.model_feature_check_list:
            if key not in all_features:
                raise ValueError(f"特征 {key} 不在 featureNames 中")

    def rule_value_check(self, hotel_id, feature_dict, ctx):
        # 这些特征缺失时，无规则值，就没有后续的必要了。

        for k,v in self.rule_filter_value.items():
            if (feature_dict[k] in self.invalid_list) or (feature_dict[k] is None):
                ctx['envalid_hotel_ids'].append(hotel_id)
                logging.warning(f"{hotel_id}特征{k}为空值，无法进行预测")
                return 0
        return 1


    def model_value_check(self, hotel_id, feature_dict, ctx):

        for k,v in self.model_filter_value.items():
            if (feature_dict[k] in self.invalid_list) or (feature_dict[k] is None):
                ctx['nomodel_hotel_ids'].append(hotel_id)
                logging.warning(f"{hotel_id}特征{k}为空值，无法进行预测")
                return 0
        return 1


    def input2df(self, data_input, ctx):
        """
        将 data_input 转换为 pandas DataFrame
        - featureNames 作为列名
        - 添加 hotel_id 列
        - featureValues 中的 key 作为 hotel_id 的值
        - featureValues 中的 value 作为对应行的数值
        - 根据 bizday 生成 bizday-56 到 bizday 的日期
        - _seq 特征展开到 bizday-56 到 bizday-1
        - 非 _seq 特征放在 bizday
        """

        feature_names = data_input["featureNames"]
        bizday_str = data_input["requests"]["bizday"]
        bizday_hour = data_input["requests"]["hour"]
        remain_hour = 24-data_input["requests"]["hour"]
        # 解析 bizday 日期
        bizday = datetime.strptime(bizday_str, "%Y-%m-%d")

        # 创建从 bizday-56 到 bizday 的日期范围
        date_range = [(bizday - timedelta(days=i)).strftime("%Y-%m-%d") for i in range(56, -1, -1)]

        # 分离 _seq 和非 _seq 特征
        seq_features = [f for f in feature_names if f.endswith('_seq')]
        non_seq_features = [f for f in feature_names if not f.endswith('_seq')]

        self.rule_feature_check(all_features =seq_features + non_seq_features)
        self.model_feature_check(all_features =seq_features + non_seq_features)

        # try:
        #     self.rule_feature_check(all_features =seq_features + non_seq_features)
        # except Exception as e:
        #     logging.error(f"{e}")
        #
        # try:
        #     self.model_feature_check(all_features =seq_features + non_seq_features)
        # except Exception as e:
        #     logging.error(f"{e}")

        # 存储结果的列表
        result_rows = []

        ctx['envalid_hotel_ids'] = [] # 无法预测的酒店
        ctx['nomodel_hotel_ids'] = []  # 无法预测的酒店
        for hotel_id, values in data_input["featureValues"].items():
            # 解析特征值
            feature_dict = {}
            for i, feature_name in enumerate(feature_names):
                feature_dict[feature_name] = values[i]

            if self.rule_value_check(hotel_id, feature_dict, ctx)==0:
                # 酒店缺少关键特征，直接过滤不预测
                continue
            if self.model_value_check(hotel_id, feature_dict, ctx)==0:
                # 酒店缺少关键特征，直接过滤不预测
                pass
            # 处理 _seq 特征
            for date in date_range[:-1]:  # bizday-56 到 bizday-1
                row = {'hotel_id': hotel_id, 'bizday': date, 'hour': bizday_hour}

                # 添加 _seq 特征的对应值
                for feature in seq_features:
                    # 获取 _seq 特征的值列表（以分号分隔）
                    seq_values_str = feature_dict[feature]
                    if isinstance(seq_values_str, str):
                        seq_values = seq_values_str.split(';')

                        # 计算当前日期距离 bizday-1 的天数差
                        current_date = datetime.strptime(date, "%Y-%m-%d")
                        bizday_minus_1 = bizday - timedelta(days=1)
                        day_diff = (bizday_minus_1 - current_date).days

                        # 确保索引有效
                        if 0 <= day_diff < len(seq_values):
                            row[feature[:-4]] = seq_values[-day_diff-1] # 序列是从远到近排序的
                        else:
                            row[feature[:-4]] = None  # 或者使用默认值
                    else:
                        row[feature[:-4]] = None

                result_rows.append(row)

            # 处理 bizday 当天的数据
            bizday_row = {'hotel_id': hotel_id, 'bizday': bizday_str, 'hour': bizday_hour,'remain_hour':remain_hour}

            # 添加非 _seq 特征
            for feature in non_seq_features:
                bizday_row[feature] = feature_dict[feature]

            result_rows.append(bizday_row)

        # 创建 DataFrame
        df = pd.DataFrame(result_rows)

        return df


    def strategy(self, df, ctx):
        hour = ctx['hour']
        remain_hour = 24-hour
        cal_cols = [f"occ_10w_htl_dow_ldh_avg_rm{i}" for i in range(49)] \
                   + [f"occ_cur_htl_p{i}h" for i in range(1,25)] \
                   + [f"occ_10w_city_dow_ldh_avg_rm{i}" for i in range(49)] \
                   + ["occ_cur_htl"]


        # for col in cal_cols:
        #     df[col] = df[col].astype(np.float32)
        df = df.replace(self.invalid_list, np.nan)
        df = df.astype({col: np.float64 for col in cal_cols if col in df.columns})

        # for i in range(1,25):
        #     if i <= remain_hour:
        #         # pred_i = cur_occ + h2 + a * (t1-h1)
        #         # h2 历时未来i小时pickup、h1历时过去i小时pickup、t1今天过去i小时pickup
        #         df[f"rule_pred_{i}"] = df[f"occ_cur_htl"] \
        #                                + (df[f"occ_10w_htl_dow_ldh_avg_rm{remain_hour - i}"] - df[f"occ_10w_htl_dow_ldh_avg_rm{remain_hour}"]) \
        #                                + a * ((df[f"occ_cur_htl"] - df[f"occ_cur_htl_p{i}h"])-
        #                                (df[f"occ_10w_htl_dow_ldh_avg_rm{remain_hour}"] - df[f"occ_10w_htl_dow_ldh_avg_rm{remain_hour + i}"]))
        #     else:
        #         df[f"rule_pred_{i}"]=-1

        new_columns = {}
        for i in range(1, 25):
            if i <= remain_hour:
                # 计算差值部分
                # t1 - h1
                diff_part = (df[f"occ_cur_htl"] - df[f"occ_cur_htl_p{i}h"]) \
                            - (df[f"occ_10w_htl_dow_ldh_avg_rm{remain_hour}"] - df[f"occ_10w_htl_dow_ldh_avg_rm{remain_hour + i}"])
                # t1 / h1
                div_part = (df[f"occ_cur_htl"] - df[f"occ_cur_htl_p{i}h"]) \
                           / (df[f"occ_10w_htl_dow_ldh_avg_rm{remain_hour}"] - df[f"occ_10w_htl_dow_ldh_avg_rm{remain_hour + i}"])

                # 确定a值
                condition1 = (i >= 8) & (i <= 16) & (np.abs(diff_part) > 0.01)
                condition2 = (i >= 3) & (i <= 20) & (div_part >= 0.2)
                a = np.where(condition1 | condition2, 0.3, 0)

                # 限制diff_part的值在[-0.1, 0.1]范围内
                diff_part_clipped = np.clip(diff_part, -0.1, 0.1)
                # pred_i = cur_occ + h2 + a * (t1-h1)
                # h2 历史未来i小时pickup、h1历史过去i小时pickup、t1今天过去i小时pickup
                new_columns[f"rule_pred_{i}"] = np.clip(
                    (df[f"occ_cur_htl"]
                     + (df[f"occ_10w_htl_dow_ldh_avg_rm{remain_hour - i}"] - df[f"occ_10w_htl_dow_ldh_avg_rm{remain_hour}"])
                     + a * diff_part_clipped)
                    ,0,1 # 最小值限制为0,最大值限制为1
                )
            else:
                # 创建全为-1的Series
                new_columns[f"rule_pred_{i}"] = pd.Series([-1] * len(df), index=df.index, dtype=np.float32)

        # 一次性将所有新列添加到DataFrame
        df = pd.concat([df, pd.DataFrame(new_columns)], axis=1)
        return df



    def load_model(self, model_path):
        """加载模型"""
        return NeuralForecast.load(path=model_path)

    def load_index_encoding_mappings(self, load_path):
        """从文件加载索引编码映射"""
        if os.path.exists(load_path):
            with open(load_path, 'rb') as f:
                return pickle.load(f)
        else:
            return {}

    def encode_with_existing_mapping(self, df, cols, existing_mappings):
        """使用现有映射对多列进行编码，对于未见过的和nan值编码为-1"""
        for col in cols:
            if col not in existing_mappings:
                raise ValueError(f"列 '{col}' 不在现有映射中")
            existing_mapping = existing_mappings[col]  # 这是 pd.factorize 生成的 Index
            def map_value(x):
                if pd.isna(x):  # 处理 NaN 值
                    return -1
                try:
                    return existing_mapping.get_loc(x)
                except KeyError:  # 处理未见过的值
                    return -1
            df[col + '_index'] = df[col].apply(map_value)
        return df



    def model_pred(self, df, ctx):
        hour = ctx['hour']
        bizday = ctx['bizday']
        # 检查模型缓存中是否存在当前小时的模型
        if hour not in self.model_cache:
            raise KeyError(f"模型未找到: 小时 {hour} 的模型未加载")

        model = self.model_cache[hour]["model"]
        # 未来特征
        futr_cols = [
            "otb_l24h",
            "idv_3_otb_hotel_l24h",
            "bb_3_otb_hotel_l24h",
            "otb_avg_hotel_l24h",
            "idv_3_otb_avg_hotel_l24h",
            "bb_3_otb_avg_hotel_l24h",
            "last_day_otb_avg_hotel",
            "last_day_idv_3_otb_avg_hotel",
            "last_day_bb_3_otb_avg_hotel",
            "cumulative_exposure_cnt_dist_hotel_l24h",
            "cumulative_click_cnt_dist_hotel_l24h",
            "cum_exp_user_order_prob_sum_hotel_l24h",
            "cum_clk_user_order_prob_sum_hotel_l24h",
            "last_y_otb",
            "marketprice_basic_l24h",
            "marketprice_basic_competc_l24h",
            "week_day",
            "is_holiday",
        ]
        # 历史特征
        hist_cols = [
            "last_day_idv_3_otb_hotel",
            "last_day_bb_3_otb_hotel",
            "last_day_cumulative_exposure_cnt_dist_hotel",
            "last_day_cumulative_click_cnt_dist_hotel",
            "last_day_cum_exp_user_order_prob_sum_hotel",
            "last_day_cum_clk_user_order_prob_sum_hotel",
            "marketprice_basic",
            "marketprice_basic_competc",
        ]
        # 静态特征
        stat_feas1 = [
            "brandid",
            "provinceno",
            "cityno",
            "countyno",
            "trade_area_code",
        ]
        stat_feas2 = [
            "hotel_nearest_subway_distance_1",
            "hotel_nearest_trainstations_distance_1",
            "hotel_nearest_coachstations_distance_1",
            "hotel_nearest_airports_distance_1",
            "hotel_nearest_venues_distance_1",
            "hotel_nearest_scenicspots_distance_1",
            "hotel_nearest_hospitals_distance_1",
            "hotel_nearest_universities_distance_1",
            "hotel_nearest_hotpoi_distance_1",
            "hotel_nearest_subway_score_1",
            "hotel_nearest_trainstations_score_1",
            "hotel_nearest_coachstations_score_1",
            "hotel_nearest_airports_score_1",
            "hotel_nearest_venues_score_1",
            "hotel_nearest_scenicspots_score_1",
            "hotel_nearest_hospitals_score_1",
            "hotel_nearest_universities_score_1",
            "hotel_nearest_hotpoi_score_1",
        ]
        ## -------------------- 预测 --------------------
        df.rename(columns=self.fea_name_map, inplace=True)

        # df["occ_cur_htl"]=df["otb_l24h"] # 特殊处理
        # 使用concat方式一次性添加新列，避免DataFrame碎片化
        new_col_data = pd.DataFrame({'occ_cur_htl': df["otb_l24h"]}, index=df.index)
        df = pd.concat([df, new_col_data], axis=1)

        df['ds'] = pd.to_datetime(df['ds'])
        df['unique_id'] = df['unique_id'].astype(str)
        # 数据类型变换
        for col in ['y'] + futr_cols + hist_cols+ stat_feas2:
            df[col] = df[col].astype(np.float32)

        for col in stat_feas1:
            df[col] = df[col].fillna("0")
            if col == "brandid":
                df[col] = df[col].astype(int)
            else:
                df[col] = df[col].astype(str)


        passed_df = df[df['ds']<bizday][['unique_id', 'ds', 'y'] + hist_cols + futr_cols]
        today_df = df[df['ds']==bizday][["unique_id", 'ds'] + futr_cols + ctx['rule_pred_cols']+ctx['today_occ_cols']+ctx['city_occ_cols']]
        stat_fea_df = df[df['ds']==bizday][["unique_id"] + stat_feas1 + stat_feas2]

        ## 使用编码文件
        if self.debug or self.dev:
            # index_encoded_columns = {}
            # for col in stat_feas1:
            #     stat_fea_df[col + '_index'], index_encoded_columns[col] = pd.factorize(stat_fea_df[col])
            stat_fea_df = self.encode_with_existing_mapping(stat_fea_df, stat_feas1, self.model_cache[hour]['index'])
        else:
            # print('使用已保存的编码文件')
            stat_fea_df = self.encode_with_existing_mapping(stat_fea_df, stat_feas1, self.model_cache[hour]['index'])


        stat_feas = [col + '_index' for col in stat_feas1] + stat_feas2
        stat_fea_df = stat_fea_df[['unique_id'] + stat_feas]

        # pred_df = pred_df.fillna(0)


        # 不在模型中的酒店不预测。输出日志不返回值 # 这个不需要，所有酒店，只要有完整的特征，都能预测
        # futr_df_complete = model.make_future_dataframe()

        # 只显示有空值的列
        def check_null_columns(df):
            null_counts = df.isnull().sum()
            null_counts_with_nulls = null_counts[null_counts > 0]
            if len(null_counts_with_nulls) > 0:
                logging.warning("有空值的列:")
                logging.warning(null_counts_with_nulls)

        check_null_columns(passed_df)
        check_null_columns(today_df)
        check_null_columns(stat_fea_df)

        passed_df.fillna(0, inplace=True)
        today_df.fillna(0, inplace=True)
        stat_fea_df.fillna(0, inplace=True)

        if self.dev:
            passed_df.to_csv("passed_df.csv", index=False)
            today_df.to_csv("today_df.csv", index=False)
            stat_fea_df.to_csv("stat_fea_df.csv", index=False)

        y_pred_df = model.predict(df=passed_df, futr_df=today_df, static_df=stat_fea_df)
        # 整理输出结果
        pcol = 'model_pickup'
        y_pred_df[pcol] = y_pred_df['TFT']
        if self.dev:
            print(y_pred_df[pcol])
        y_pred_df = y_pred_df.drop(columns=['TFT'])

        final_merged_df = pd.merge(today_df[['unique_id', 'ds', 'otb_l24h']+ctx['rule_pred_cols']+ctx['today_occ_cols']+ctx['city_occ_cols']], y_pred_df, on=['unique_id', 'ds'], how='inner')
        final_merged_df.rename(columns={"otb_l24h":"occ_cur", "unique_id":"hotel_id", "ds":"bizday"}, inplace=True)
        final_merged_df['occ_final'] = final_merged_df[pcol] + final_merged_df['occ_cur']
        final_merged_df['hour']=hour
        # print(final_merged_df)
        return final_merged_df



    def flatten(self, df, ctx):
        hour = ctx['hour']
        bizday = ctx['bizday']
        # remain_hour=24-hour
        # for i in range(1, 25):
        #     if i<=remain_hour:
        #         df[f'pred_{i}'] = round(df["occ_cur"] + (df["occ_final"]-df["occ_cur"]) / (24-df["hour"])* i,6)
        #     else:
        #         df[f'pred_{i}'] = -1
        # pred_cols = [f'pred_{i}' for i in range(1, 25)]
        # df['pred_seq'] = df[pred_cols].apply(lambda row: ';'.join(row.astype(str)), axis=1)
        # # print(df)
        # return df

        ########### 利用策略数据将拉平到
        remain_hour=24-hour
        # 规则值
        df_strategy_temp = df[(df['bizday'] == bizday)][['hour', 'hotel_id', 'bizday']+ ctx['rule_pred_cols']]
        # 预测值
        df_preds_temp = df[(df['bizday'] == bizday)][['hotel_id', 'bizday', 'hour', 'occ_final']]
        # 今天过去的各个小时的真实值
        df_occ_temp = df[(df['bizday'] == bizday)][['hour', 'hotel_id', 'bizday']+ ctx['today_occ_cols']]

        # # 这里的聚合值，为批聚合值，不是真正的城市均值。城市均值需要额外的输入
        # # 聚合大盘真实值
        # columns_to_average = ["occ_cur_htl"]
        # agg_dict = {col: 'mean' for col in columns_to_average}
        # rename_dict = {col: col+'_total' for col in columns_to_average}
        # df_occ_total = df_occ_temp.groupby(['bizday', 'hour']).agg(agg_dict).rename(columns=rename_dict).reset_index()

        # # 聚合规则值
        # columns_to_average = ctx['rule_pred_cols']
        # agg_dict = {col: 'mean' for col in columns_to_average}
        # rename_dict = {col: col + '_total' for col in columns_to_average}
        # df_strategy_total = df_strategy_temp.groupby(['bizday', 'hour']).agg(agg_dict).rename(columns=rename_dict).reset_index()

        # 城市历史值
        df_occ_city_his = df[(df['bizday'] == bizday)][['hour', 'hotel_id', 'bizday']+ ctx['city_occ_cols']]

        # 执行连接操作
        base = df_strategy_temp.merge(df_preds_temp,
                                      on=['bizday', 'hotel_id', 'hour'],
                                      how='left')

        base = base.merge(df_occ_temp,
                          on=['bizday', 'hotel_id', 'hour'],
                          how='inner')

        base = base.merge(df_occ_city_his,
                          on=['hotel_id','bizday', 'hour'],
                          how='left')

        # base = base.merge(df_occ_total,
        #                   on=['bizday', 'hour'],
        #                   how='left')
        #
        # base = base.merge(df_strategy_total,
        #                   on=['bizday', 'hour'],
        #                   how='left')

        # 计算预测值
        for i in range(1, 25):  # pred_1 到 pred_24
            pred_col = f'rule_pred_{i}'  # 酒店当前小时规则预测值  # 这个当前和当前occ的当前不是同一个当前，这个目前在修正的预测值所属的小时，occ的当前为现实当前
            pred_col_l1 = f'rule_pred_{i - 1}'  # 酒店前一小时的规则预测值
            pred_final_col = f'rule_pred_{remain_hour}'  # 结束时规则预测值
            #
            result_col = f'pred_{i}_temp'  # 修正后当前小时的预测值
            result_col_l1 = f'pred_{i - 1}_temp'  # 修正后前一小时的预测值
            #
            model_col = 'occ_final'  # 模型预测值
            #
            occ_col = 'occ_cur_htl'  # 当前occ
            occ_col_total = 'occ_cur_htl_total'  # 当前大盘occ
            #
            # pred_col_total = f'rule_pred_{i}_total'  # 大盘当前的规则预测值
            # pred_col_l1_total = f'rule_pred_{i - 1}_total'  # 大盘前一小时的规则预测值
            # pred_final_col_total = f'rule_pred_{remain_hour}_total'  # 结束时大盘规则预测值
            #
            occ_col_city = f"occ_10w_city_dow_ldh_avg_rm{remain_hour-i+1}"  # 城市历史当前时刻occ
            occ_col_n1_city = f"occ_10w_city_dow_ldh_avg_rm{remain_hour-i}"  # 城市历史下一个1小时occ
            occ_col_final_city = f"occ_10w_city_dow_ldh_avg_rm0" # 城市历史最终occ


            #
            # 优化逻辑
            # 1.在单店的斜率不满足条件时，使用城市的斜率作为拉平依据
            # 2.所有点的拉平依赖上一个已经拉平的点。原本是依赖当前的occ
            # 3.默认城市的斜率是一直为正的
            # 4.无模型预测值时，用规则值填充
            #
            def f_hotel_p1(row):
                # 酒店当前occ + (酒店模型预测值 - 酒店当前occ) * (酒店当前规则值 - 酒店当前occ) / (酒店最终规则值 - 酒店当前occ)
                return min(
                    max(row[occ_col] + (row[model_col] - row[occ_col]) * (row[pred_col] - row[occ_col]) / (row[pred_final_col] - row[occ_col]), 0.0), 1.0)

            # #
            # def f_total_p1(row):
            #     # 酒店当前occ + (酒店模型预测酒 - 酒店当前occ) * (大盘当前规则值 - 大盘当前occ) / (大盘最终规则大 - 大盘当前occ)
            #     return min(max(row[occ_col] + (row[model_col] - row[occ_col]) * (row[pred_col_total] - row[occ_col_total]) / (
            #                 row[pred_final_col_total] - row[occ_col_total]), 0), 1)

            # 由于没有大盘的当前occ。因此用近似公式替代
            def f_total_p1(row):
                # 酒店当前occ + (酒店模型预测酒 - 酒店当前occ) * (大盘当前预测时刻occ - 大盘历史当前时刻occ) / (大盘最终occ - 大盘历史当前时刻occ)
                return min(max(row[occ_col] + (row[model_col] - row[occ_col]) * (row[occ_col_n1_city] - row[occ_col_city]) / (
                        row[occ_col_final_city] - row[occ_col_city]), 0.0), 1.0)


            #
            def f_hotel_pn(row):
                # 酒店前一个的修正值 + (酒店模型预测값 - 酒店前一个的修正값) * (酒店当前规则값 - 酒店前一个的规则값) / (酒店最终规则값 - 酒店前一个的规则값)
                return min(max(row[result_col_l1] + (row[model_col] - row[result_col_l1]) * (row[pred_col] - row[pred_col_l1]) / (
                        row[pred_final_col] - row[pred_col_l1]), 0.0), 1.0)

            # #
            # def f_total_pn(row):
            #     # 酒店前一个的修正값 + (酒店模型预测값 - 酒店前一个的修正값) * (大盘预测값 - 大盘前一个的规则값) / (大盘最终规则값 - 大盘前一个的规则값)
            #     return min(max(row[result_col_l1] + (row[model_col] - row[result_col_l1]) * (row[pred_col_total] - row[pred_col_l1_total]) / (
            #                 row[pred_final_col_total] - row[pred_col_l1_total]), 0), 1)
            # #
            def f_total_pn(row):
                # 酒店前一个的修正酒 + (酒店模型预测酒 - 酒店前一个的修正酒) * (大盘当前预测时刻occ - 大盘历史当前时刻occ) / (大盘最终occ - 大盘历史当前时刻occ)
                return min(max(row[result_col_l1] + (row[model_col] - row[result_col_l1]) * (row[occ_col_n1_city] - row[occ_col_city]) / (
                        row[occ_col_final_city] - row[occ_col_city]), 0.0), 1.0)

            #
            def fix_pred_1(row):
                if row[occ_col] > 1:
                    return 1
                elif pd.isna(row[model_col]) or row[pred_col] < 0:
                    return row[pred_col]
                elif (row[pred_col] - row[occ_col]) >= 0.001 and (row[pred_final_col] - row[occ_col]) >= 0.001 and (
                        row[model_col] - row[occ_col]) >= 0.001:
                    return f_hotel_p1(row)
                else:
                    if self.dev:
                        logging.info(f"hour {hour-i} 触发城市兜底")
                    return f_total_p1(row)

            #
            def fix_pred_n(row):
                if row[occ_col] > 1:
                    return 1
                elif pd.isna(row[model_col]) or row[pred_col] < 0:
                    return row[pred_col]
                elif (row[pred_col] - row[pred_col_l1]) >= 0.001 and (row[pred_final_col] - row[pred_col_l1]) >= 0.001 and (
                        row[model_col] - row[pred_col_l1]) >= 0.001:
                    return f_hotel_pn(row)
                else:
                    if self.dev:
                        logging.info(f"hour {hour-i} 触发城市兜底")
                    return f_total_pn(row)

            #
            # 第一个预测值用otb为基准拉平
            if i == 1:
                base[result_col] = base.apply(fix_pred_1, axis=1)
            else:
                base[result_col] = base.apply(fix_pred_n, axis=1)

        # 对于缺少特征的酒店，用规则的值填充模型预测的值。
        # df，df的hotel_id列在ctx['nomodel_hotel_ids']中时，ctx['model_pred_cols']中的列值，依次用ctx['rule_pred_cols']中的列的值替代
        for hotel_id in ctx['nomodel_hotel_ids']:
            for col in ctx['model_pred_cols']:
                if col in base.columns:
                    base.loc[base['hotel_id'] == hotel_id, col] = base.loc[base['hotel_id'] == hotel_id, ctx['rule_pred_cols'][ctx['model_pred_cols'].index(col)]]


        # 用实时特征修正预测结果
        # 对于每个 hotel_id，进行判断：
        # 对比 pred_1 列的值与 occ_cur_htl_real 列的值，若 pred_1>=occ_cur_htl_real，则无事发生
        # 若 pred_1<occ_cur_htl_real，则用 occ_cur_htl_real 列的值替代 pred_1 列的值
        # 对于 n>=2，若 pred_n!=-1，则 pred_n = pred_n-pred_1+occ_cur_htl_real

        # 检查是否存在 occ_cur_htl_real 列
        if 'occ_cur_htl_real' in base.columns:
            # 修正 pred_1
            base[ctx['fix_pred_cols'][0]] = base.apply(
                lambda row: min(max(max(row[ctx['model_pred_cols'][0]], row['occ_cur_htl_real']) , 0), 1)
                if pd.notna(row['occ_cur_htl_real']) else row[ctx['model_pred_cols'][0]],
                axis=1
            )

            # 修正 pred_n (n>=2)
            for n in range(2, 25):
                pred_n_col = ctx['model_pred_cols'][n-1]
                if pred_n_col in base.columns:
                    base[ctx['fix_pred_cols'][n-1]] = base.apply(
                        lambda row: min(max(row[pred_n_col] - row[ctx['model_pred_cols'][0]] + row['occ_cur_htl_real'], 0), 1)
                        if (pd.notna(row['occ_cur_htl_real']) and
                            row[pred_n_col] != -1 and
                            pd.notna(row[pred_n_col]) and
                            (row[ctx['model_pred_cols'][0]] < row['occ_cur_htl_real'])
                            )
                        else row[pred_n_col],
                        axis=1
                    )

            # for n in range(1,25):
            #     pred_n_col = f'pred_{n}'
            #     pred_n_fix_col = f'pred_{n}_fix'
            #     if pred_n_fix_col in base.columns:
            #         base[pred_n_col] = base[pred_n_fix_col]
            #         # 可选：删除临时的 fix 列
            #         # base.drop(columns=[pred_n_fix_col], inplace=True)



        base['pred_seq'] = base[ctx['fix_pred_cols']].apply(lambda row: ';'.join(round(row,6).astype(str)), axis=1)

        return base
    def df2output(self, df, ctx):
        bizday = ctx['bizday']
        hour = ctx['hour']
        """
        将flatten后的df转换为类似data_input的格式
        """
        # 构建输出格式
        output = {
            "resultNames": [],
            "resultValues": {},
            "requests": {}
        }

        # 设置日期
        output["requests"]["bizday"] = bizday
        output["requests"]["hour"] = hour
        output["requests"]["model_version"] = self.model_version
        output["requests"]["no_result_hotel"] = ctx['envalid_hotel_ids']
        output["requests"]["no_model_hotel"] = ctx['nomodel_hotel_ids']


        # 获取所有预测列
        pred_cols = ctx['model_pred_cols'] + ["pred_seq"] + ctx['rule_pred_cols']+ctx['fix_pred_cols']

        # # 对于缺少特征的酒店，用规则的值填充模型预测的值。
        # # df，df的hotel_id列在ctx['nomodel_hotel_ids']中时，ctx['model_pred_cols']中的列值，依次用ctx['rule_pred_cols']中的列的值替代
        # for hotel_id in ctx['nomodel_hotel_ids']:
        #     for col in ctx['model_pred_cols']:
        #         if col in df.columns:
        #             df.loc[df['hotel_id'] == hotel_id, col] = df.loc[df['hotel_id'] == hotel_id, ctx['rule_pred_cols'][ctx['model_pred_cols'].index(col)]]

        # resultNames
        output["resultNames"] = pred_cols.copy()

        # 按酒店ID组织数据
        for hotel_id in df['hotel_id'].unique():
            hotel_data = df[df['hotel_id'] == hotel_id]
            values = []

            for col in pred_cols:
                # 获取该列的值，去除numpy类型包装
                val = hotel_data[col].iloc[0] if not hotel_data.empty else None
                if val is not None:
                    # 转换numpy标量类型为Python原生类型
                    if hasattr(val, 'item'):
                        # 对于numpy标量，使用.item()获取Python原生值
                        native_val = val.item()
                        values.append((round(native_val,6)))
                    else:
                        # 对于已经是Python原生类型的值
                        values.append((val))
                else:
                    values.append("")

            output["resultValues"][hotel_id] = values

        return output


    def predict(self, data_input):
        # 创建线程私有的上下文变量，避免多线程并发问题
        ctx = {}

        # 提取必要的参数
        ctx['hour'] = data_input["requests"]["hour"]
        ctx['bizday'] = data_input["requests"]["bizday"]
        ctx['remain_hour'] = 24 - data_input["requests"]["hour"]

        ctx['model_pred_cols'] = [f"pred_{i}_temp" for i in range(1, 25)]
        ctx['rule_pred_cols'] = [f"rule_pred_{i}" for i in range(1, 25)]
        ctx['fix_pred_cols'] = [f"pred_{i}" for i in range(1, 25)]
        ctx['today_occ_cols'] = [f'occ_cur_htl_p{i}h' for i in range(1, 25)] + ["occ_cur_htl"]+ ["occ_cur_htl_real"]
        ctx['city_occ_cols'] = [f'occ_10w_city_dow_ldh_avg_rm{i}' for i in range(0, 49)]

        df = self.input2df(data_input, ctx)
        df = self.strategy(df, ctx)
        df = self.model_pred(df, ctx)
        df = self.flatten(df, ctx)
        data_ouput = self.df2output(df, ctx)
        return data_ouput


if __name__ == '__main__':
    from pprint import pprint
    import json

    with open('test/aa2.json', 'r', encoding='utf-8') as f:
        data_input = json.load(f)

    # pprint(data_input)
    server = PredictionService(dev=1, debug=1)
    server.load_all_models()
    data_ouput = server.predict(data_input)
    pprint(data_ouput)

