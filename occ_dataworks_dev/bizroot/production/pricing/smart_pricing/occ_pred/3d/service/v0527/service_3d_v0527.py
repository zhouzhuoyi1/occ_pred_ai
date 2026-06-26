"""
酒店入住率预测服务 - Chronos2微调模型
基于 chronos2_finetune_v3.py 训练后的模型进行服务化推理

支持多模型动态选择：
- remain_hr ∈ [0, 24):   使用 2026-03-30_remain_hr_24_0 模型
- remain_hr ∈ [24, 48): 使用 2026-03-30_remain_hr_48_24 模型
- remain_hr ∈ [48, 72): 使用 2026-03-30_remain_hr_72_48 模型
"""

import pandas as pd
from datetime import datetime, timedelta
import os
os.environ["MKL_NUM_THREADS"] = "8"
os.environ["OMP_NUM_THREADS"] = "8"
os.environ["OPENBLAS_NUM_THREADS"] = "8"
os.environ["VECLIB_MAXIMUM_THREADS"] = "8"
os.environ["NUMBA_NUM_THREADS"] = "8"

import numpy as np
import logging
import gc

# 配置日志记录器
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler("chronos2_service.log"),
        logging.StreamHandler()
    ]
)


class PredictionService:
    def __init__(self, chronos_model_dir=None, xgboost_model_dir=None, use_gpu=False, dev=0, debug=0):
        """
        初始化服务

        Args:
            chronos_model_dir: 模型根目录路径，默认 'chronos2_finetuned'
            use_gpu: 是否使用 GPU 加载模型，默认 False (使用 CPU)
            dev: 开发模式标志（用于本地调试）
            debug: 调试模式标志
        """

        # ==================== 2024-2026 节假日集合 ====================
        self.HOLIDAYS_SET = {
            # 2024
            "2024-01-01",
            "2024-02-10","2024-02-11","2024-02-12","2024-02-13","2024-02-14","2024-02-15","2024-02-16","2024-02-17",
            "2024-04-04","2024-04-05","2024-04-06",
            "2024-05-01","2024-05-02","2024-05-03","2024-05-04","2024-05-05",
            "2024-06-08","2024-06-09","2024-06-10",
            "2024-09-15","2024-09-16","2024-09-17",
            "2024-10-01","2024-10-02","2024-10-03","2024-10-04","2024-10-05","2024-10-06","2024-10-07",
            # 2025
            "2025-01-01",
            "2025-01-28","2025-01-30","2025-01-31","2025-02-01","2025-02-02","2025-02-03","2025-02-04",
            "2025-04-04","2025-04-05","2025-04-06",
            "2025-05-01","2025-05-02","2025-05-03","2025-05-04","2025-05-05",
            "2025-05-31","2025-06-01","2025-06-02",
            "2025-10-01","2025-10-02","2025-10-03","2025-10-04","2025-10-05","2025-10-06","2025-10-07","2025-10-08",
            # 2026
            "2026-01-01","2026-01-02","2026-01-03",
            "2026-02-15","2026-02-16","2026-02-17","2026-02-18","2026-02-19","2026-02-20","2026-02-21","2026-02-22","2026-02-23",
            "2026-04-04","2026-04-05","2026-04-06",
            "2026-05-01","2026-05-02","2026-05-03","2026-05-04","2026-05-05",
            "2026-06-19","2026-06-20","2026-06-21",
            "2026-09-25","2026-09-26","2026-09-27",
            "2026-10-01","2026-10-02","2026-10-03","2026-10-04","2026-10-05","2026-10-06","2026-10-07",
        }

        self.chronos_model_dir = chronos_model_dir or '/mnt/data/chronos'
        self.xgboost_model_dir = xgboost_model_dir or '/mnt/data/xgboost'
        cuda_visible_devices = os.environ.get('CUDA_VISIBLE_DEVICES', '')
        self.use_gpu = cuda_visible_devices == '0'
        logging.info(f"CUDA_VISIBLE_DEVICES={cuda_visible_devices}, use_gpu={self.use_gpu}")
        self.pipelines = {}  # 存储多个模型
        self.dev = dev
        self.debug = debug

        # XGBoost 模型相关（支持多模型）
        self.xgb_models = {}  # 存储多个XGBoost模型: {model_key: model}
        self.xgb_encoders_dict = {}  # 存储多个编码器: {model_key: encoders}
        self.xgb_metadata_dict = {}  # 存储多个元数据: {model_key: metadata}
        self.xgb_feature_columns_dict = {}  # 存储多个特征列: {model_key: feature_columns}

        # XGBoost 模型范围配置 (min_remain_hr, max_remain_hr) -> 模型标识
        self.xgb_model_ranges = [
            (1, 24, '1_24h'),
            (25, 48, '25_48h'),
            (49, 72, '49_72h')
        ]
        # 配置参数
        self.context_length = 56  # 历史上下文长度
        # self.prediction_length = 1  # 预测长度
        self.quantile_levels = [0.1, 0.5, 0.9]  # 预测分位数

        # 模型范围配置 (min_remain_hr, max_remain_hr) -> 模型子目录名
        self.model_ranges = []  # 初始化为空，后面会动态填充
        self._load_model_ranges_from_directory()
        # 示例：
        # [(0, 24, '2026-03-30_remain_hr_24_0'),  (0,24] remain_hour用
        #  (24, 48, '2026-03-30_remain_hr_48_24'), (24,48] remain_hour用
        #  (48, 72, '2026-03-30_remain_hr_72_48')] (48,72] remain_hour用
        # 无效值列表
        self.invalid_list = [
            'None', 'none', '', ' ', 'NULL', 'null',
            '-1999999', '-1999999',
            ';'.join(["-1999999"] * 56),
            ';'.join(["0"] * 56),
            ';'.join(["300"] * 56)
        ]

        # 协变量列名
        self.futr_cols = ['occ_cur',
                          'target_is_holiday',
                          "target_holiday_before_1d",
                          "target_holiday_before_2d",
                          "target_holiday_before_3d",
                          "target_holiday_after_1d",
                          "target_holiday_after_2d",
                          "target_holiday_after_3d"]
        self.hist_cols = []
        self.stat_feas1 = []
        self.known_covariates = self.futr_cols + self.stat_feas1
        self.past_covariates = self.hist_cols

        # 特征名称映射（输入格式 -> 模型格式）
        self.fea_name_map = {
            "occ_cur_htl": "occ_cur",
            "occ_final": "occ_0",
        }
        self.target = "occ_pickup_target"

        # self.load_xgboost_model()

    def _load_model_ranges_from_directory(self):
        """
        从模型目录中加载模型范围
        根据self.model_dir获取目录下的所有子目录，动态构建model_ranges
        """
        import re
        if os.path.exists(self.chronos_model_dir):
            # 获取model_dir下的所有子目录
            subdirs = [d for d in os.listdir(self.chronos_model_dir) if os.path.isdir(os.path.join(self.chronos_model_dir, d))]

            # 解析子目录名以提取小时范围信息
            # 假设目录名格式为: YYYY-MM-DD_remain_hr_MAX_MIN (例如: 2026-03-30_remain_hr_24_0)
            parsed_dirs = []
            for subdir in subdirs:
                match = re.search(r'_hr_(\d+)_(\d+)$', subdir)
                if match:
                    max_hr = int(match.group(1))
                    min_hr = int(match.group(2))
                    parsed_dirs.append((min_hr, max_hr, subdir))

            # 按照最小小时排序
            parsed_dirs.sort(key=lambda x: x[0])

            # 更新model_ranges
            self.model_ranges = parsed_dirs

            logging.info(f"Loaded {len(self.model_ranges)} models from directory {self.chronos_model_dir}: {self.model_ranges}")
        else:
            logging.warning(f"Model directory does not exist: {self.chronos_model_dir}")
            self.model_ranges = []

    def _load_xgboost_model(self):
        """
        加载所有 XGBoost 模型和编码器
        根据 remain_hour 范围加载对应的3个模型
        """
        import joblib
        import xgboost as xgb
        import glob

        # XGBoost 模型目录（与训练脚本保持一致）
        xgboost_model_dir = self.xgboost_model_dir

        if not os.path.exists(xgboost_model_dir):
            logging.warning(f"XGBoost model directory not found: {xgboost_model_dir}")
            return False

        loaded_count = 0

        # 遍历每个模型的配置范围
        for min_hr, max_hr, model_key in self.xgb_model_ranges:
            # 查找对应范围的模型文件
            model_pattern = f'xgb_model_*{model_key}*.json'
            encoder_pattern = f'label_encoders_*{model_key}*.pkl'
            metadata_pattern = f'model_metadata_*{model_key}*.pkl'

            model_files = sorted(glob.glob(os.path.join(xgboost_model_dir, model_pattern)))
            encoder_files = sorted(glob.glob(os.path.join(xgboost_model_dir, encoder_pattern)))
            metadata_files = sorted(glob.glob(os.path.join(xgboost_model_dir, metadata_pattern)))

            # if not model_files or not encoder_files:
            #     logging.warning(f"No model files found for range {model_key} ({min_hr}-{max_hr}h)")
            #     continue

            # 使用最新的文件
            latest_model = model_files[-1]
            # latest_encoder = encoder_files[-1]
            latest_metadata = metadata_files[-1] if metadata_files else None

            # 加载模型
            model = xgb.Booster({'nthread': 8})
            model.load_model(latest_model)

            # # 加载编码器
            # encoders = joblib.load(latest_encoder)
            encoders = {}

            # 加载元数据
            metadata = None
            feature_columns = []
            if latest_metadata:
                metadata = joblib.load(latest_metadata)
                feature_columns = metadata.get('feature_columns', [])

            # 存储到字典中
            self.xgb_models[model_key] = model
            self.xgb_encoders_dict[model_key] = encoders
            self.xgb_metadata_dict[model_key] = metadata
            self.xgb_feature_columns_dict[model_key] = feature_columns

            logging.info(f"✓ XGBoost model loaded: {model_key} (remain_hr: [{min_hr}, {max_hr}])")
            logging.info(f"  Model file: {latest_model}")
            # logging.info(f"  Encoder file: {latest_encoder}")
            loaded_count += 1

        if loaded_count == 0:
            logging.warning("No XGBoost models loaded successfully")
            return False

        logging.info(f"✓ Successfully loaded {loaded_count} XGBoost models")
        return True


    def select_xgboost_model(self, remain_hr):
        """
        根据 remain_hr 选择合适的 XGBoost 模型

        Args:
            remain_hr: 剩余小时数

        Returns:
            tuple: (model_key, model, encoders, metadata, feature_columns) 或 (None, None, None, None, None)
        """
        for min_hr, max_hr, model_key in self.xgb_model_ranges:
            if min_hr <= remain_hr <= max_hr:
                if model_key in self.xgb_models:
                    return (
                        model_key,
                        self.xgb_models[model_key],
                        self.xgb_encoders_dict[model_key],
                        self.xgb_metadata_dict[model_key],
                        self.xgb_feature_columns_dict[model_key]
                    )
                else:
                    logging.warning(f"XGBoost model for range {model_key} not loaded")
                    return None, None, None, None, None

        logging.warning(f"No XGBoost model found for remain_hr={remain_hr}")
        return None, None, None, None, None

    def load_xgboost_model(self):
        """
        公共方法：手动加载 XGBoost 模型
        可在初始化后调用此方法加载模型

        Returns:
            bool: 加载成功返回 True，失败返回 False
        """
        return self._load_xgboost_model()

    def calculate_remain_hr(self, bizday_str, hour, today_str=None):
        """
        计算剩余小时数 (remain_hr)

        remain_hr = bizday 24点 与 今天 hour点 相差的小时数

        Args:
            bizday_str: 入住日期字符串，格式 "YYYY-MM-DD"
            hour: 当前时间点 (0-23)
            today_str: 今天的日期字符串，默认使用当前日期

        Returns:
            remain_hr: 剩余小时数
        """
        bizday = datetime.strptime(bizday_str, "%Y-%m-%d")

        if today_str is None:
            today = datetime.now().replace(hour=0, minute=0, second=0, microsecond=0)
        else:
            today = datetime.strptime(today_str, "%Y-%m-%d")

        # bizday 与 today 的天数差
        days_diff = (bizday - today).days

        # remain_hr = 天数差 * 24 + (24 - hour)
        remain_hr = days_diff * 24 + (24 - hour)

        return remain_hr

    def select_model(self, remain_hr):
        """
        根据 remain_hr 选择合适的模型

        Args:
            remain_hr: 剩余小时数

        Returns:
            模型目录路径或None
        """
        for min_hr, max_hr, model_subdir in self.model_ranges:
            if min_hr < remain_hr <= max_hr:
                model_path = os.path.join(self.chronos_model_dir, model_subdir, 'finetuned-ckpt')
                if os.path.exists(model_path):
                    return model_path, model_subdir
                else:
                    # 尝试不带finetuned-ckpt子目录
                    model_path_alt = os.path.join(self.chronos_model_dir, model_subdir)
                    if os.path.exists(model_path_alt):
                        return model_path_alt, model_subdir
        return None, None

    def load_all_models(self):
        """
        加载所有 Chronos2 微调模型
        默认使用 CPU，可通过 use_gpu 参数切换到 GPU
        """
        device = "cuda" if self.use_gpu else "cpu"
        logging.info(f"Loading Chronos2 models from {self.chronos_model_dir} with device={device}...")

        try:
            from chronos import Chronos2Pipeline

            loaded_count = 0
            for min_hr, max_hr, model_subdir in self.model_ranges:
                model_path = os.path.join(self.chronos_model_dir, model_subdir, 'finetuned-ckpt')
                finetuned_path = os.path.join(self.chronos_model_dir, model_subdir)

                try:
                    if os.path.exists(model_path):
                        pipeline = Chronos2Pipeline.from_pretrained(model_path, device_map=device)
                        self.pipelines[model_subdir] = pipeline
                        logging.info(f"Loaded model: {model_subdir} (remain_hr: [{min_hr}, {max_hr}), device={device})")
                        loaded_count += 1
                    elif os.path.exists(finetuned_path):
                        pipeline = Chronos2Pipeline.from_pretrained(finetuned_path, device_map=device)
                        self.pipelines[model_subdir] = pipeline
                        logging.info(f"Loaded model: {model_subdir} (remain_hr: [{min_hr}, {max_hr}), device={device})")
                        loaded_count += 1
                    else:
                        logging.warning(f"Model not found: {model_subdir}")
                except Exception as e:
                    logging.error(f"Failed to load model {model_subdir}: {e}")

            if loaded_count == 0:
                raise FileNotFoundError(f"No models found in {self.chronos_model_dir}")

            logging.info(f"Successfully loaded {loaded_count} models")

        except ImportError as e:
            logging.error(f"Failed to import Chronos2Pipeline: {e}")
            raise
        except Exception as e:
            logging.error(f"Failed to load models: {e}")
            raise

        ### 加载xgboost模型
        logging.info("Loading XGBoost models...")
        xgb_loaded = self.load_xgboost_model()
        if xgb_loaded:
            logging.info(f"✓ XGBoost models loaded successfully: {list(self.xgb_models.keys())}")
        else:
            logging.warning("⚠ XGBoost models load failed, will use fallback logic")



    def parse_sequence(self, seq_str, expected_length=None):
        """
        解析分号分隔的序列字符串

        Args:
            seq_str: 分号分隔的字符串
            expected_length: 期望的长度

        Returns:
            numpy array of float values
        """
        if seq_str in self.invalid_list or seq_str is None:
            return np.array([])

        try:
            if isinstance(seq_str, str):
                values = [float(v) for v in seq_str.split(';') if v.strip()]
            elif isinstance(seq_str, list):
                values = [float(v) for v in seq_str if v is not None]
            else:
                return np.array([])

            arr = np.array(values, dtype=np.float32)

            if expected_length and len(arr) < expected_length:
                if len(arr) > 0:
                    arr = np.pad(arr, (expected_length - len(arr), 0), mode='edge')
                else:
                    arr = np.zeros(expected_length, dtype=np.float32)

            return arr
        except (ValueError, TypeError):
            return np.array([])

    def _prepare_xgboost_features(self, data_input, ctx):
        """
        准备 XGBoost 模型所需的特征（使用默认的第一个模型）

        Args:
            data_input: 服务输入字典
            ctx: 上下文

        Returns:
            DataFrame: 包含所有必需特征的DataFrame
        """
        # 获取第一个可用的模型
        if not self.xgb_models:
            logging.warning("No XGBoost models loaded, skipping prediction")
            return None

        # 使用第一个模型作为默认
        first_key = list(self.xgb_models.keys())[0]
        xgb_encoders = self.xgb_encoders_dict[first_key]
        xgb_metadata = self.xgb_metadata_dict[first_key]
        xgb_feature_columns = self.xgb_feature_columns_dict[first_key]

        return self._prepare_xgboost_features_with_model(data_input, ctx, xgb_encoders, xgb_metadata, xgb_feature_columns)

    def _prepare_xgboost_features_with_model(self, data_input, ctx, xgb_encoders, xgb_metadata, xgb_feature_columns, result_df=None):
        """
        准备 XGBoost 模型所需的特征（使用指定的模型）

        Args:
            data_input: 服务输入字典
            ctx: 上下文
            xgb_encoders: 编码器字典
            xgb_metadata: 元数据
            xgb_feature_columns: 特征列列表
            result_df: Chronos预测结果DataFrame（可选），用于提取pred_pickup等特征

        Returns:
            DataFrame: 包含所有必需特征的DataFrame
        """

        feature_names = data_input.get("featureNames", [])
        requests = data_input.get("requests", {})

        # 从 featureValues 提取 hotel_id 和 bizday
        rows = []
        for item_id, values in data_input.get("featureValues", {}).items():
            hotel_id = item_id.split('@')[0]
            row = {'hotel_id': hotel_id}
            row['bizday'] = requests.get('bizday', '')

            # 添加其他特征值
            for i, value in enumerate(values):
                if i < len(feature_names):
                    row[feature_names[i]] = value
            rows.append(row)

        df = pd.DataFrame(rows)

        # 如果提供了 result_df，从中提取 Chronos 预测结果作为特征
        if result_df is not None and len(result_df) > 0:
            # 提取需要的 Chronos 预测字段
            chronos_features = ['pred_pickup', 'pred_pickup10', 'pred_pickup90']

            # 确保 result_df 中有 hotel_id 列用于合并
            if 'hotel_id' in result_df.columns:
                # 只保留需要的列
                chronos_df = result_df[['hotel_id'] + [col for col in chronos_features if col in result_df.columns]].copy()

                # 处理缺失值：将 NaN 替换为 0
                for col in chronos_features:
                    if col in chronos_df.columns:
                        chronos_df[col] = chronos_df[col].fillna(0)
                    else:
                        chronos_df[col] = 0

                # 合并到 df
                df = df.merge(chronos_df, on='hotel_id', how='left')

                # 填充合并后可能产生的 NaN
                for col in chronos_features:
                    if col in df.columns:
                        df[col] = df[col].fillna(0)

                logging.info(f"Added Chronos features to XGBoost input: {chronos_features}")
            else:
                logging.warning("result_df does not contain hotel_id column, skipping Chronos features")

            ## 处理bug
            df.rename(columns={'pred_pickup10': 'pred_pickup_01','pred_pickup90': 'pred_pickup_09'}, inplace=True)

        # 处理 bizday: 转换为星期几编码
        df['weekday'] = pd.to_datetime(df['bizday']).dt.dayofweek
        HOLIDAYS_SET = self.HOLIDAYS_SET
        df["target_is_holiday"] = pd.to_datetime(df["bizday"]).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")

        # 入住当天
        #complete_df["target_is_holiday"] = complete_df["bizday"].dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")

        # 入住【前】1天、前2天、前3天
        df["target_holiday_before_1d"] = (pd.to_datetime(df["bizday"]) - pd.Timedelta(days=1)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")
        df["target_holiday_before_2d"] = (pd.to_datetime(df["bizday"]) - pd.Timedelta(days=2)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")
        df["target_holiday_before_3d"] = (pd.to_datetime(df["bizday"]) - pd.Timedelta(days=3)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")

        # 入住【后】1天、后2天、后3天
        df["target_holiday_after_1d"]  = (pd.to_datetime(df["bizday"]) + pd.Timedelta(days=1)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")
        df["target_holiday_after_2d"]  = (pd.to_datetime(df["bizday"]) + pd.Timedelta(days=2)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")
        df["target_holiday_after_3d"]  = (pd.to_datetime(df["bizday"]) + pd.Timedelta(days=3)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")

        # 处理数值特征类型

        numeric_features = xgb_metadata.get('numeric_features', [])
        for col in numeric_features:
            if col in df.columns:
                df[col] = pd.to_numeric(df[col], errors='coerce').astype(np.float32)

        # print("\n将分类特征转为 categorical 类型...")
        xgb_category_fea = xgb_metadata.get('category_features', [])
        for col in xgb_category_fea:
            if col in df.columns:
                # 直接转为 categorical，不做 Label Encoding
                df[col] = df[col].astype('category')
                # print(f"✓ 转换分类特征: {col} 为 categorical")

        # # 对分类特征进行编码（包括 hotel_id）
        # category_features = ['hotel_id', 'areano', 'cityno', 'hotel_inner_grade_id']
        # for col in category_features:
        #     if col in df.columns and col in xgb_encoders:
        #         encoder = xgb_encoders[col]
        #         df[col] = df[col].astype(str)
        #         unseen_labels = set(df[col]) - set(encoder.classes_)
        #         if unseen_labels:
        #             def safe_transform(x):
        #                 if x in encoder.classes_:
        #                     return encoder.transform([x])[0]
        #                 else:
        #                     return -1
        #             df[col] = df[col].apply(safe_transform)
        #         else:
        #             df[col] = encoder.transform(df[col])

        # 确保所有必需特征都存在
        if xgb_feature_columns:
            missing_features = [col for col in xgb_feature_columns if col not in df.columns]
            for col in missing_features:
                df[col] = 0

            # 按训练时的顺序排列特征
            df = df[xgb_feature_columns]

        return df

    def input2df(self, data_input, ctx):
        """
        将服务输入转换为模型所需的 DataFrame 格式

        Args:
            data_input: 服务输入字典
            ctx: 上下文字典，用于存储中间结果

        Returns:
            DataFrame 格式的数据
        """
        feature_names = data_input.get("featureNames", [])
        bizday_str = data_input["requests"]["bizday"]
        today_str = data_input["requests"]["today"]
        hour = data_input["requests"]["hour"]
        ctx['hour'] = hour
        ctx['bizday'] = bizday_str
        ctx['today_str'] = today_str

        # 计算 remain_hr
        remain_hr = self.calculate_remain_hr(bizday_str, hour, today_str)
        ctx['remain_hr'] = remain_hr

        # 解析 bizday 日期
        bizday = datetime.strptime(bizday_str, "%Y-%m-%d")
        today_date = datetime.strptime(today_str, "%Y-%m-%d")
        ctx['day_gap'] = (bizday - today_date).days
        ctx['prediction_length'] = 1+ctx['day_gap']
        # occ_cur_htl_seq 、occ_htl_seq 的日期是不对齐的，需要根据 day_gap 去做偏移
        # 如 today ='2026-05-07', bizday ='2026-05-08'
        # occ_cur_htl_seq 是直到bizday的前一天，
        # occ_htl_seq 是直到today的前一天


        # 创建从 bizday-1 到 bizday-context_length 的历史日期（正序）
        history_days = self.context_length
        date_range = [(bizday - timedelta(days=i)).strftime("%Y-%m-%d")
                      for i in range(history_days, 0, -1)]  # bizday-1, bizday-2, ..., bizday-context_length

        result_rows = []

        for item_id, values in data_input.get("featureValues", {}).items():
            hotel_id = item_id.split('@')[0]
            # 将特征名与特征值对应
            feature_dict = {name: val for name, val in zip(feature_names, values)}

            # 解析当前入住率（bizday当天的值）
            occ_cur_htl = self._parse_single_value(feature_dict.get("occ_cur_htl", -199999))
            occ_cur_htl_real = self._parse_single_value(feature_dict.get("occ_cur_htl_real", -199999))
            otb_cur_htl_real = self._parse_single_value(feature_dict.get("otb_cur_htl_real", -199999))
            room_count = self._parse_single_value(feature_dict.get("room_count", -199999))

            # 解析序列特征（从3天前到昨天的历史数据）
            # 序列顺序：最早 -> 最近，即 index 0 是最老的
            occ_cur_htl_seq = self.parse_sequence(feature_dict.get("occ_cur_htl_seq", ""), history_days)
            occ_htl_seq = self.parse_sequence(feature_dict.get("occ_htl_seq", ""), history_days)

            # 解析96小时OCC序列（从近到远，remain_hour 0-96）
            occ_dow_htl_96h_seq = self.parse_sequence(feature_dict.get("occ_dow_htl_96h_seq", ""), 97)

            # 填充历史数据行（bizday-1 到 bizday-context_length）
            for i, date in enumerate(date_range):
                # occ_seq 索引：i 对应第 i 天的历史数据
                seq_idx = i

                row = {
                    'hotel_id': hotel_id,
                    'bizday': date,
                    'remain_hr': remain_hr,
                    'occ_final': occ_htl_seq[seq_idx+ctx['day_gap']] if seq_idx+ctx['day_gap'] < len(occ_htl_seq) else None,
                    'occ_cur_htl': occ_cur_htl_seq[seq_idx] if seq_idx < len(occ_cur_htl_seq) else None,
                    'occ_cur_htl_real': None,
                    'otb_cur_htl_real': None,
                    'room_count': None,

                }
                result_rows.append(row)

            # 添加 bizday 当天的行
            # 将 occ_dow_htl_96h_seq 转换为字符串保存，避免 merge 时丢失
            occ_dow_seq_str = ';'.join([str(v) for v in occ_dow_htl_96h_seq]) if len(occ_dow_htl_96h_seq) > 0 else ''

            today_row = {
                'hotel_id': hotel_id,
                'bizday': bizday_str,
                'remain_hr': remain_hr,
                'occ_final':None,
                'occ_cur_htl': occ_cur_htl,
                'occ_cur_htl_real': occ_cur_htl_real,
                'otb_cur_htl_real': otb_cur_htl_real,
                'room_count': room_count,
                'occ_dow_htl_96h_seq': occ_dow_seq_str,  # 保存为字符串格式

            }
            result_rows.append(today_row)

        df = pd.DataFrame(result_rows)

        df['bizday'] = pd.to_datetime(df['bizday'])
        ## 增加假期特征
        # 入住当天 = bizday
        HOLIDAYS_SET = self.HOLIDAYS_SET
        df["target_is_holiday"] = df["bizday"].dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")

        # 入住当天
        #complete_df["target_is_holiday"] = complete_df["bizday"].dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")

        # 入住【前】1天、前2天、前3天
        df["target_holiday_before_1d"] = (df["bizday"] - pd.Timedelta(days=1)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")
        df["target_holiday_before_2d"] = (df["bizday"] - pd.Timedelta(days=2)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")
        df["target_holiday_before_3d"] = (df["bizday"] - pd.Timedelta(days=3)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")

        # 入住【后】1天、后2天、后3天
        df["target_holiday_after_1d"]  = (df["bizday"] + pd.Timedelta(days=1)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")
        df["target_holiday_after_2d"]  = (df["bizday"] + pd.Timedelta(days=2)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")
        df["target_holiday_after_3d"]  = (df["bizday"] + pd.Timedelta(days=3)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")


        df[self.target] = df['occ_final'] - df['occ_cur_htl']
        df.rename(columns=self.fea_name_map, inplace=True)


        # df = df.sort_values(['hotel_id', 'bizday']).reset_index(drop=True)

        return df

    def _parse_single_value(self, value):
        """解析单个数值"""
        if value in self.invalid_list or value is None:
            return 0.0
        try:
            return float(value)
        except (ValueError, TypeError):
            return 0.0

    def prepare_historical_data(self, df, hotel_id, ctx):
        """
        准备单个酒店的历史数据用于预测

        Args:
            df: 完整数据框
            hotel_id: 酒店ID
            ctx: 上下文

        Returns:
            historical_data: 历史数据 DataFrame
        """
        bizday = ctx['bizday']
        today = ctx['today_str']

        hotel_data = df[(df['hotel_id'] == hotel_id) & (df['bizday'] < today)].copy()
        hotel_data = hotel_data.sort_values('bizday')

        hotel_data['hotel_hr_key'] = hotel_data['hotel_id'].astype(str) + f'_hr{ctx["remain_hr"]}'

        if len(hotel_data) == 0:
            return None

        hist_df = hotel_data[['bizday', 'hotel_hr_key', 'occ_pickup_target'] +
                             self.past_covariates + self.known_covariates].copy()

        return hist_df

    def prepare_future_data(self, df, hotel_id, ctx):
        """
        准备单个酒店的当天数据作为未来协变量

        Args:
            df: 完整数据框
            hotel_id: 酒店ID
            ctx: 上下文

        Returns:
            future_data: 当天数据 DataFrame
        """
        bizday = ctx['bizday']
        today = ctx['today_str']

        hotel_data = df[(df['hotel_id'] == hotel_id) & (df['bizday'] >= today)].copy()
        hotel_data['hotel_hr_key'] = hotel_data['hotel_id'].astype(str) + f'_hr{ctx["remain_hr"]}'

        if len(hotel_data) == 0:
            return None

        fut_df = hotel_data[['bizday', 'hotel_hr_key'] + self.known_covariates].copy()

        return fut_df

    def chronos_predict(self, df, ctx):
        """
        使用 Chronos2 模型进行预测

        Args:
            df: 输入数据框
            ctx: 上下文

        Returns:
            pred_df: 预测结果数据框
        """
        pipeline = ctx.get('pipeline')
        if pipeline is None:
            logging.error("No pipeline available in context")
            return pd.DataFrame()

        hotel_ids = df['hotel_id'].unique()
        predictions = []

        for hotel_id in hotel_ids:
            try:
                hist_df = self.prepare_historical_data(df, hotel_id, ctx)
                if hist_df is None or len(hist_df) < self.context_length // 2:
                    logging.warning(f"Hotel {hotel_id} has insufficient history, skipping")
                    continue

                fut_df = self.prepare_future_data(df, hotel_id, ctx)
                if fut_df is None or fut_df[self.known_covariates].isnull().any().any():
                    logging.warning(f"Hotel {hotel_id} missing future covariates, skipping")
                    continue

                # print("hist_df",hist_df)
                # print("fut_df",fut_df)

                # hist_df = hist_df.fillna(0)
                # fut_df = fut_df.fillna(0)

                # fut_dict = {col: fut_df[col].tolist() for col in sorted(fut_df.columns)}
                # hist_dict = {col: hist_df[col].tolist() for col in sorted(hist_df.columns)}
                # ctx['fut_dict'] = fut_dict
                # ctx['hist_dict'] = hist_dict

                hist_df = hist_df.sort_values(['bizday']).reset_index(drop=True)
                fut_df = fut_df.sort_values(['bizday']).reset_index(drop=True)

                pred = pipeline.predict_df(
                    hist_df,
                    future_df=fut_df,
                    prediction_length=ctx['prediction_length'],
                    quantile_levels=self.quantile_levels,
                    id_column='hotel_hr_key',
                    timestamp_column="bizday",
                    target='occ_pickup_target',
                )

                pred = pred[pred['bizday']==ctx['bizday']]

                if len(pred) > 0:
                    pred['hotel_id'] = hotel_id
                    predictions.append(pred)

            except Exception as e:
                logging.error(f"Prediction failed for hotel {hotel_id}: {e}")
                continue

        if not predictions:
            return pd.DataFrame()

        pred_df = pd.concat(predictions, ignore_index=True)
        return pred_df

    def calculate_final_occupancy(self, df, pred_df, ctx):
        """
        计算最终入住率 = 当前入住率 + pickup预测值

        Args:
            df: 输入数据框
            pred_df: pickup预测结果
            ctx: 上下文

        Returns:
            结果数据框
        """
        if len(pred_df) == 0:
            return pd.DataFrame()

        current_occ = df[df['bizday'] == ctx['bizday']][['hotel_id',"otb_cur_htl_real",'occ_cur_htl_real','room_count', 'occ_dow_htl_96h_seq']+self.futr_cols].copy()
        current_occ = current_occ.drop_duplicates('hotel_id')

        result_df = pred_df.merge(current_occ, on='hotel_id', how='left')

        result_df['occ_pickup_pred'] = result_df['predictions']
        result_df['occ_final_pred'] = result_df['occ_cur'] + result_df['occ_pickup_pred']
        result_df['occ_final_pred'] = result_df['occ_final_pred'].clip(0, 1)

        result_df['occ_lower'] = (result_df['occ_cur'] +result_df['0.1']).clip(0, 1)
        result_df['occ_upper'] = (result_df['occ_cur'] + result_df['0.9']).clip(0, 1)

        result_df['remain_hr'] = ctx['remain_hr']

        result_df.rename(columns={'predictions': 'pred_pickup','0.1': 'pred_pickup10','0.9': 'pred_pickup90'}, inplace=True)

        # 确保 occ_dow_htl_96h_seq 列存在，如果不存在则填充空数组
        if 'occ_dow_htl_96h_seq' not in result_df.columns:
            result_df['occ_dow_htl_96h_seq'] = None
        else:
            # 将 NaN 值替换为 None
            result_df['occ_dow_htl_96h_seq'] = result_df['occ_dow_htl_96h_seq'].where(
                result_df['occ_dow_htl_96h_seq'].notna(), None
            )

        result_df = result_df[["hotel_id","bizday","remain_hr","room_count","otb_cur_htl_real","occ_cur_htl_real","occ_final_pred", "occ_lower", "occ_upper","pred_pickup","pred_pickup10","pred_pickup90", "occ_dow_htl_96h_seq"]+self.futr_cols]

        return result_df

    def xgboost_predict(self, result_df, ctx, data_input=None):
        """
        使用 XGBoost 模型进行预测

        Args:
            result_df: chronos出参
            ctx: 上下文
            data_input: 原始输入数据（用于提取XGBoost特征）

        Returns:
            pred_df: 预测结果数据框
        """
        remain_hr = ctx.get('remain_hr')

        # 根据 remain_hr 选择合适的 XGBoost 模型
        model_key, xgb_model, xgb_encoders, xgb_metadata, xgb_feature_columns = self.select_xgboost_model(remain_hr)

        # print(xgb_model.feature_names)
        # 如果 XGBoost 模型未加载，使用原来的 hack 逻辑
        if xgb_model is None or data_input is None:
            logging.warning("XGBoost model not available, using fallback logic")
            return self._xgboost_fallback(result_df, ctx)

        try:
            import xgboost as xgb

            feature_names = data_input.get("featureNames", [])

            # 准备 XGBoost 特征（使用选中的模型对应的元数据）
            # 传入 result_df 以提取 Chronos 预测结果作为特征
            xgb_df = self._prepare_xgboost_features_with_model(data_input, ctx, xgb_encoders, xgb_metadata, xgb_feature_columns, result_df)
            if xgb_df is None or len(xgb_df) == 0:
                logging.warning("Failed to prepare XGBoost features, using fallback")
                return self._xgboost_fallback(result_df, ctx)

            # 创建 DMatrix 并进行预测（指定 feature_names）
            _feature_names=xgb_df.columns.tolist()
            dmatrix = xgb.DMatrix(xgb_df, feature_names=_feature_names,enable_categorical=True)
            predictions = xgb_model.predict(dmatrix)
            # print("*"*100)
            # print("*"*100)
            # # print(xgb_df)
            # xgb_dict = {col: xgb_df[col].tolist() for col in sorted(xgb_df.columns)}
            # print(xgb_dict)
            # print(predictions)
            # print("*"*100)
            # print("*"*100)
            # 将预测值添加到 result_df
            # ctx['xgb_model'] = xgb_model.get_dump()
            # ctx['xgb_dict'] = xgb_dict
            # ctx['xgb_dict'] = xgb_df
            # ctx['feature_names'] = _feature_names
            ctx['xgb_version'] = xgb.__version__


            if len(predictions) > 0 and len(result_df) > 0:
                if len(predictions) == len(result_df):
                    # 保留 Chronos 的原始输出
                    # result_df 中已有: occ_final_pred (Chronos), pred_pickup (Chronos), occ_lower (Chronos), occ_upper (Chronos)

                    # 添加 XGBoost 的预测结果到新列
                    result_df['occ_final_pred_xgb'] = result_df['occ_cur'] + predictions
                    result_df['occ_final_pred_xgb'] = result_df['occ_final_pred_xgb'].clip(0, 1)

                    # XGBoost 的 pickup 预测值
                    result_df['pred_pickup_xgb'] = predictions

                    # XGBoost 的置信区间
                    result_df['occ_lower_xgb'] = (result_df['occ_cur'] + predictions * 0.9).clip(0, 1)
                    result_df['occ_upper_xgb'] = (result_df['occ_cur'] + predictions * 1.1).clip(0, 1)

                    logging.info(f"✓ XGBoost prediction completed for {len(predictions)} samples (model: {model_key})")
                    logging.info(f"  Chronos occ_final_pred: {result_df['occ_final_pred'].values}")
                    logging.info(f"  XGBoost occ_final_pred_xgb: {result_df['occ_final_pred_xgb'].values}")
                else:
                    logging.warning(f"Prediction length mismatch: {len(predictions)} vs {len(result_df)}, using fallback")
                    return self._xgboost_fallback(result_df, ctx)
            elif len(predictions) > 0 and len(result_df) == 0:
                # result_df 为空，创建一个新的 DataFrame
                logging.warning("result_df is empty, creating new DataFrame from XGBoost predictions")
                # 从 data_input 中提取基本信息
                item_ids = list(data_input.get("featureValues", {}).keys())
                # print(item_ids)
                # print(item_ids[:len(predictions)])
                if item_ids:
                    hotel_ids = item_ids
                    result_df = pd.DataFrame({
                        'hotel_id': hotel_ids[:len(predictions)],
                        'occ_cur': [data_input['featureValues'][hid][feature_names.index('occ_cur_htl')] if 'occ_cur_htl' in feature_names else 0 for hid in hotel_ids[:len(predictions)]],
                        'room_count': [data_input['featureValues'][hid][feature_names.index('room_count')] if 'room_count' in feature_names else 0 for hid in hotel_ids[:len(predictions)]],
                        'otb_cur_htl_real': [data_input['featureValues'][hid][feature_names.index('otb_cur_htl_real')] if 'otb_cur_htl_real' in feature_names else 0 for hid in hotel_ids[:len(predictions)]],
                        'occ_cur_htl_real': [data_input['featureValues'][hid][feature_names.index('occ_cur_htl_real')] if 'occ_cur_htl_real' in feature_names else 0 for hid in hotel_ids[:len(predictions)]],
                    })
                    # XGBoost 预测结果
                    result_df['occ_final_pred_xgb'] = predictions
                    result_df['pred_pickup_xgb'] = predictions
                    result_df['occ_lower_xgb'] = (result_df['occ_cur'] + predictions * 0.9).clip(0, 1)
                    result_df['occ_upper_xgb'] = (result_df['occ_cur'] + predictions * 1.1).clip(0, 1)

                    # Chronos 相关字段设为 NaN（因为没有 Chronos 预测）
                    result_df['occ_final_pred'] = None
                    result_df['pred_pickup'] = None
                    result_df['occ_lower'] = None
                    result_df['occ_upper'] = None

                    logging.info(f"✓ XGBoost prediction created {len(predictions)} new rows")
            else:
                logging.warning("No predictions or empty result_df, using fallback")
                return self._xgboost_fallback(result_df, ctx)

        except Exception as e:
            logging.error(f"XGBoost prediction failed: {e}, using fallback")
            return self._xgboost_fallback(result_df, ctx)

        # 创建新的列，从 occ_pred_rm72 到 occ_pred_rm0
        remain_hr = ctx.get('remain_hr')

        # 添加所有 occ_pred_rm 列，初始值为 -1.0 (float)
        for hr in range(72, -1, -1):
            col_name = f'occ_pred_rm{hr}'
            result_df[col_name] = -1.0

        # 使用历史序列、当前OCC和预测值计算每个小时的OCC预测值
        # 计算公式: pred_h = (dow_h_occ - dow_cur_occ) / (dow_final_occ - dow_cur_occ) * (pred_final_occ - cur_occ)
        pred_col = 'occ_final_pred_xgb' if 'occ_final_pred_xgb' in result_df.columns else 'occ_final_pred'  # 优先使用xgboost预测结果作为规则的base依据
        # pred_col = 'occ_final_pred'  # 优先使用xgboost预测结果作为规则的base依据

        # 逐行处理每个酒店的预测
        for idx, row in result_df.iterrows():
            hotel_id = row.get('hotel_id')
            item_id = '@'.join([hotel_id,ctx['bizday'],str(ctx['remain_hr'])])
            # 直接从 data_input 中获取 occ_dow_htl_96h_seq，避免 merge 丢失
            occ_dow_seq = None
            if data_input and 'featureValues' in data_input and item_id in data_input['featureValues']:
                feature_values = data_input['featureValues'][item_id]
                if 'occ_dow_htl_96h_seq' in feature_names:
                    seq_idx = feature_names.index('occ_dow_htl_96h_seq')
                    occ_dow_seq_str = feature_values[seq_idx] if seq_idx < len(feature_values) else ''
                    if isinstance(occ_dow_seq_str, str) and occ_dow_seq_str:
                        occ_dow_seq = self.parse_sequence(occ_dow_seq_str, 97)

            if occ_dow_seq is None or (hasattr(occ_dow_seq, '__len__') and len(occ_dow_seq) == 0):
                # 如果没有历史序列，使用 fallback逻辑
                logging.warning(f"Hotel {item_id}: No occ_dow_seq available, using fallback")
                for hr in range(remain_hr, -1, -1):
                    col_name = f'occ_pred_rm{hr}'
                    result_df.at[idx, col_name] = row[pred_col]
                continue

            # 获取当前OCC和预测的final OCC
            cur_occ = row.get('occ_cur', 0)
            pred_final_occ = row.get(pred_col, cur_occ)

            # dow_cur_occ: remain_hour=ctx["remain_hr"]时的历史OCC值（当前时刻对应的历史值）
            # 序列索引：0对应remain_hour=0, 1对应remain_hour=1, ..., 96对应remain_hour=96
            if remain_hr < len(occ_dow_seq):
                dow_cur_occ = occ_dow_seq[remain_hr]
            else:
                # 如果remain_hr超出序列范围，使用最后一个值
                dow_cur_occ = occ_dow_seq[-1]

            # dow_final_occ: remain_hour=0时的历史OCC值（序列第一个值，营业结束时）
            dow_final_occ = occ_dow_seq[0] if len(occ_dow_seq) > 0 else cur_occ

            # 计算分母，避免除零
            denominator = dow_final_occ - dow_cur_occ

            if abs(denominator) < 1e-8:
                # 如果分母接近0，说明历史曲线平缓，直接使用线性插值
                for hr in range(min(remain_hr, 72), -1, -1):
                    col_name = f'occ_pred_rm{hr}'
                    # 线性插值：从cur_occ到pred_final_occ
                    ratio = hr / max(remain_hr, 1) if remain_hr > 0 else 0
                    pred_h = cur_occ + ratio * (pred_final_occ - cur_occ)
                    result_df.at[idx, col_name] = round(pred_h, 6)
            else:
                # 正常情况：使用公式计算
                for hr in range(min(remain_hr, 72), -1, -1):
                    col_name = f'occ_pred_rm{hr}'
                    # 获取历史序列中对应remain_hour的OCC值
                    # 序列索引：0对应remain_hour=0, 96对应remain_hour=96
                    if hr < len(occ_dow_seq):
                        dow_h_occ = occ_dow_seq[hr]
                    else:
                        # 如果hr超出序列范围，使用最后一个值
                        dow_h_occ = occ_dow_seq[-1]

                    # 应用公式: pred_h = (dow_h_occ - dow_cur_occ) / (dow_final_occ - dow_cur_occ) * (pred_final_occ - cur_occ)
                    ratio = (dow_h_occ - dow_cur_occ) / denominator
                    pred_h = cur_occ + ratio * (pred_final_occ - cur_occ)

                    # 确保预测值在合理范围内 [0, 1]
                    pred_h = max(0, min(1, pred_h))
                    result_df.at[idx, col_name] = round(pred_h, 6)

        # 创建 occ_pred_seq 列，将 occ_pred_rm72 到 occ_pred_rm0 按顺序用分号连接
        occ_pred_cols = [f'occ_pred_rm{hr}' for hr in range(72, -1, -1)]
        result_df['occ_pred_seq'] = result_df[occ_pred_cols].apply(
            lambda row: ';'.join([str(round(row[col],6)) for col in occ_pred_cols]), axis=1
        )

        return result_df

    def _xgboost_fallback(self, result_df, ctx):
        """
        XGBoost 预测失败时的降级逻辑（原 hack 逻辑）
        """
        # 确保 occ_final_pred 存在，如果不存在则使用 occ_cur
        if 'occ_final_pred' not in result_df.columns:
            logging.warning("occ_final_pred not found, using occ_cur as fallback")
            result_df['occ_final_pred'] = result_df.get('occ_cur', 0)

        remain_hr = ctx.get('remain_hr')

        # 添加所有 occ_pred_rm 列，初始值为 -1.0 (float)
        for hr in range(72, -1, -1):
            col_name = f'occ_pred_rm{hr}'
            result_df[col_name] = -1.0

        # 使用历史序列、当前OCC和预测值计算每个小时的OCC预测值
        pred_col = 'occ_final_pred'

        # 逐行处理每个酒店的预测
        for idx, row in result_df.iterrows():
            # 获取该酒店的96小时序列
            occ_dow_seq = row.get('occ_dow_htl_96h_seq', None)

            # 类型检查：如果是 float（NaN），说明 merge 时丢失了数据
            if isinstance(occ_dow_seq, float) and pd.isna(occ_dow_seq):
                occ_dow_seq = None

            # 如果 occ_dow_seq 是字符串，需要解析
            if isinstance(occ_dow_seq, str):
                occ_dow_seq = self.parse_sequence(occ_dow_seq, 97)

            if occ_dow_seq is None or (hasattr(occ_dow_seq, '__len__') and len(occ_dow_seq) == 0):
                # 如果没有历史序列，使用简单fallback逻辑
                for hr in range(remain_hr, -1, -1):
                    col_name = f'occ_pred_rm{hr}'
                    result_df.at[idx, col_name] = row[pred_col]
                continue

            # 获取当前OCC和预测的final OCC
            cur_occ = row.get('occ_cur', 0)
            pred_final_occ = row.get(pred_col, cur_occ)

            # dow_cur_occ: remain_hour=ctx["remain_hr"]时的历史OCC值（当前时刻对应的历史值）
            # 序列索引：0对应remain_hour=0, 1对应remain_hour=1, ..., 96对应remain_hour=96
            if remain_hr < len(occ_dow_seq):
                dow_cur_occ = occ_dow_seq[remain_hr]
            else:
                # 如果remain_hr超出序列范围，使用最后一个值
                dow_cur_occ = occ_dow_seq[-1]

            # dow_final_occ: remain_hour=0时的历史OCC值（序列第一个值，营业结束时）
            dow_final_occ = occ_dow_seq[0] if len(occ_dow_seq) > 0 else cur_occ

            # 计算分母，避免除零
            denominator = dow_final_occ - dow_cur_occ

            if abs(denominator) < 1e-8:
                # 如果分母接近0，说明历史曲线平缓，直接使用线性插值
                for hr in range(min(remain_hr, 72), -1, -1):
                    col_name = f'occ_pred_rm{hr}'
                    ratio = hr / max(remain_hr, 1) if remain_hr > 0 else 0
                    pred_h = cur_occ + ratio * (pred_final_occ - cur_occ)
                    result_df.at[idx, col_name] = round(pred_h, 6)
            else:
                # 正常情况：使用公式计算
                for hr in range(min(remain_hr, 72), -1, -1):
                    col_name = f'occ_pred_rm{hr}'
                    if hr < len(occ_dow_seq):
                        dow_h_occ = occ_dow_seq[hr]
                    else:
                        dow_h_occ = occ_dow_seq[-1]

                    ratio = (dow_h_occ - dow_cur_occ) / denominator
                    pred_h = cur_occ + ratio * (pred_final_occ - cur_occ)
                    pred_h = max(0, min(1, pred_h))
                    result_df.at[idx, col_name] = round(pred_h, 6)

        # 创建 occ_pred_seq 列
        occ_pred_cols = [f'occ_pred_rm{hr}' for hr in range(72, -1, -1)]
        result_df['occ_pred_seq'] = result_df[occ_pred_cols].apply(
            lambda row: ';'.join([str(round(row[col],6)) for col in occ_pred_cols]), axis=1
        )

        return result_df



    def df2output(self, result_df, ctx):
        """
        将结果 DataFrame 转换为服务输出格式

        Args:
            result_df: 预测结果数据框
            ctx: 上下文

        Returns:
            输出字典
        """
        requests = {
            "bizday": ctx['bizday'],
            "hour": ctx['hour'],
            "remain_hr": ctx.get('remain_hr'),
            "model_used": ctx.get('model_used'),
            "model_version": os.environ.get('MODEL_VERSION', 'chronos2_v1'),
            "no_result_hotel": [],
            # "xgb_model":ctx.get('xgb_model',None),
            # "xgb_dict":ctx.get('xgb_dict',None),
            # "fut_dict":ctx.get('fut_dict',None),
            # "hist_dict":ctx.get('hist_dict',None),
            # "feature_names":ctx.get('feature_names',None)
            "xgb_version": ctx.get('xgb_version', None)
        }

        output = {
            "resultNames": [
                "room_count",
                "otb_cur_htl_real",
                "occ_cur",
                "occ_cur_htl_real",
                # Chronos 预测结果
                "occ_final_pred",
                "occ_lower",
                "occ_upper",
                "pred_pickup",
                "pred_pickup10",
                "pred_pickup90",
                # XGBoost 预测结果
                "occ_final_pred_xgb",
                "occ_lower_xgb",
                "occ_upper_xgb",
                "pred_pickup_xgb",
                # 时间序列预测
                "occ_pred_rm72",
                "occ_pred_rm71",
                "occ_pred_rm70",
                "occ_pred_rm69",
                "occ_pred_rm68",
                "occ_pred_rm67",
                "occ_pred_rm66",
                "occ_pred_rm65",
                "occ_pred_rm64",
                "occ_pred_rm63",
                "occ_pred_rm62",
                "occ_pred_rm61",
                "occ_pred_rm60",
                "occ_pred_rm59",
                "occ_pred_rm58",
                "occ_pred_rm57",
                "occ_pred_rm56",
                "occ_pred_rm55",
                "occ_pred_rm54",
                "occ_pred_rm53",
                "occ_pred_rm52",
                "occ_pred_rm51",
                "occ_pred_rm50",
                "occ_pred_rm49",
                "occ_pred_rm48",
                "occ_pred_rm47",
                "occ_pred_rm46",
                "occ_pred_rm45",
                "occ_pred_rm44",
                "occ_pred_rm43",
                "occ_pred_rm42",
                "occ_pred_rm41",
                "occ_pred_rm40",
                "occ_pred_rm39",
                "occ_pred_rm38",
                "occ_pred_rm37",
                "occ_pred_rm36",
                "occ_pred_rm35",
                "occ_pred_rm34",
                "occ_pred_rm33",
                "occ_pred_rm32",
                "occ_pred_rm31",
                "occ_pred_rm30",
                "occ_pred_rm29",
                "occ_pred_rm28",
                "occ_pred_rm27",
                "occ_pred_rm26",
                "occ_pred_rm25",
                "occ_pred_rm24",
                "occ_pred_rm23",
                "occ_pred_rm22",
                "occ_pred_rm21",
                "occ_pred_rm20",
                "occ_pred_rm19",
                "occ_pred_rm18",
                "occ_pred_rm17",
                "occ_pred_rm16",
                "occ_pred_rm15",
                "occ_pred_rm14",
                "occ_pred_rm13",
                "occ_pred_rm12",
                "occ_pred_rm11",
                "occ_pred_rm10",
                "occ_pred_rm9",
                "occ_pred_rm8",
                "occ_pred_rm7",
                "occ_pred_rm6",
                "occ_pred_rm5",
                "occ_pred_rm4",
                "occ_pred_rm3",
                "occ_pred_rm2",
                "occ_pred_rm1",
                "occ_pred_rm0",
                "occ_pred_seq",
            ],
            "resultValues": {},
            "requests": requests
        }

        if len(result_df) == 0:
            return output

        for _, row in result_df.iterrows():
            hotel_id = row['hotel_id']
            item_id = '@'.join([hotel_id,ctx['bizday'],str(ctx['remain_hr'])])
            values = [
                round(row.get('room_count', 0), 0),
                round(row.get('otb_cur_htl_real', 0), 0),
                round(row.get('occ_cur', 0), 6),
                round(row.get('occ_cur_htl_real', 0), 6),
                # Chronos 预测结果（可能为 None）
                round(row.get('occ_final_pred') or 0, 6),
                round(row.get('occ_lower') or 0, 6),
                round(row.get('occ_upper') or 0, 6),
                round(row.get('pred_pickup') or 0, 6),
                round(row.get('pred_pickup10') or 0, 6),
                round(row.get('pred_pickup90') or 0, 6),
                # XGBoost 预测结果
                round(row.get('occ_final_pred_xgb') or 0, 6),
                round(row.get('occ_lower_xgb') or 0, 6),
                round(row.get('occ_upper_xgb') or 0, 6),
                round(row.get('pred_pickup_xgb') or 0, 6),
                # 时间序列预测
                round(row.get('occ_pred_rm72', 0), 6),
                round(row.get('occ_pred_rm71', 0), 6),
                round(row.get('occ_pred_rm70', 0), 6),
                round(row.get('occ_pred_rm69', 0), 6),
                round(row.get('occ_pred_rm68', 0), 6),
                round(row.get('occ_pred_rm67', 0), 6),
                round(row.get('occ_pred_rm66', 0), 6),
                round(row.get('occ_pred_rm65', 0), 6),
                round(row.get('occ_pred_rm64', 0), 6),
                round(row.get('occ_pred_rm63', 0), 6),
                round(row.get('occ_pred_rm62', 0), 6),
                round(row.get('occ_pred_rm61', 0), 6),
                round(row.get('occ_pred_rm60', 0), 6),
                round(row.get('occ_pred_rm59', 0), 6),
                round(row.get('occ_pred_rm58', 0), 6),
                round(row.get('occ_pred_rm57', 0), 6),
                round(row.get('occ_pred_rm56', 0), 6),
                round(row.get('occ_pred_rm55', 0), 6),
                round(row.get('occ_pred_rm54', 0), 6),
                round(row.get('occ_pred_rm53', 0), 6),
                round(row.get('occ_pred_rm52', 0), 6),
                round(row.get('occ_pred_rm51', 0), 6),
                round(row.get('occ_pred_rm50', 0), 6),
                round(row.get('occ_pred_rm49', 0), 6),
                round(row.get('occ_pred_rm48', 0), 6),
                round(row.get('occ_pred_rm47', 0), 6),
                round(row.get('occ_pred_rm46', 0), 6),
                round(row.get('occ_pred_rm45', 0), 6),
                round(row.get('occ_pred_rm44', 0), 6),
                round(row.get('occ_pred_rm43', 0), 6),
                round(row.get('occ_pred_rm42', 0), 6),
                round(row.get('occ_pred_rm41', 0), 6),
                round(row.get('occ_pred_rm40', 0), 6),
                round(row.get('occ_pred_rm39', 0), 6),
                round(row.get('occ_pred_rm38', 0), 6),
                round(row.get('occ_pred_rm37', 0), 6),
                round(row.get('occ_pred_rm36', 0), 6),
                round(row.get('occ_pred_rm35', 0), 6),
                round(row.get('occ_pred_rm34', 0), 6),
                round(row.get('occ_pred_rm33', 0), 6),
                round(row.get('occ_pred_rm32', 0), 6),
                round(row.get('occ_pred_rm31', 0), 6),
                round(row.get('occ_pred_rm30', 0), 6),
                round(row.get('occ_pred_rm29', 0), 6),
                round(row.get('occ_pred_rm28', 0), 6),
                round(row.get('occ_pred_rm27', 0), 6),
                round(row.get('occ_pred_rm26', 0), 6),
                round(row.get('occ_pred_rm25', 0), 6),
                round(row.get('occ_pred_rm24', 0), 6),
                round(row.get('occ_pred_rm23', 0), 6),
                round(row.get('occ_pred_rm22', 0), 6),
                round(row.get('occ_pred_rm21', 0), 6),
                round(row.get('occ_pred_rm20', 0), 6),
                round(row.get('occ_pred_rm19', 0), 6),
                round(row.get('occ_pred_rm18', 0), 6),
                round(row.get('occ_pred_rm17', 0), 6),
                round(row.get('occ_pred_rm16', 0), 6),
                round(row.get('occ_pred_rm15', 0), 6),
                round(row.get('occ_pred_rm14', 0), 6),
                round(row.get('occ_pred_rm13', 0), 6),
                round(row.get('occ_pred_rm12', 0), 6),
                round(row.get('occ_pred_rm11', 0), 6),
                round(row.get('occ_pred_rm10', 0), 6),
                round(row.get('occ_pred_rm9', 0), 6),
                round(row.get('occ_pred_rm8', 0), 6),
                round(row.get('occ_pred_rm7', 0), 6),
                round(row.get('occ_pred_rm6', 0), 6),
                round(row.get('occ_pred_rm5', 0), 6),
                round(row.get('occ_pred_rm4', 0), 6),
                round(row.get('occ_pred_rm3', 0), 6),
                round(row.get('occ_pred_rm2', 0), 6),
                round(row.get('occ_pred_rm1', 0), 6),
                round(row.get('occ_pred_rm0', 0), 6),
                row.get('occ_pred_seq', "")
            ]

            output["resultValues"][item_id] = values

        return output

    def predict(self, data_input):
        """
        主预测接口 - 模型选择在函数内部完成

        Args:
            data_input: 服务输入字典

        Returns:
            输出字典
        """
        ctx = {}

        try:
            logging.info("Parsing input data...")
            df = self.input2df(data_input, ctx)
            # print(df)
            # df[df['bizday']==ctx['bizday']]

            if len(df) == 0:
                logging.warning("No valid data in input")
                return self.df2output(pd.DataFrame(), ctx)


            # 在 predict 内部选择模型
            remain_hr = ctx.get('remain_hr')
            if not self.debug:
                model_path, model_subdir = self.select_model(remain_hr)

                if model_subdir and model_subdir in self.pipelines:
                    ctx['model_used'] = model_subdir
                    ctx['pipeline'] = self.pipelines[model_subdir]
                else:
                    ctx['model_used'] = None
                    ctx['pipeline'] = None
                    logging.error(f"No model available for remain_hr={remain_hr}")
                    return self.df2output(pd.DataFrame(), ctx)

            logging.info(f"Running model prediction with model: {ctx.get('model_used')}, remain_hr={remain_hr}")
            pred_df = self.chronos_predict(df, ctx)
            # print(pred_df)

            logging.info("Calculating final occupancy...")
            result_df = self.calculate_final_occupancy(df, pred_df, ctx)
            # print(result_df)

            logging.info("Xgboost predicting...")
            result_df = self.xgboost_predict(result_df, ctx, data_input)
            # print(result_df)

            logging.info("Formatting output...")
            output = self.df2output(result_df, ctx)
            # print(output)

            return output

        except Exception as e:
            logging.error(f"Prediction failed: {e}", exc_info=True)
            ctx['error'] = str(e)
            return {
                "resultNames": [],
                "resultValues": {},
                "requests": {
                    "bizday": ctx.get('bizday', ''),
                    "hour": ctx.get('hour', 0),
                    "error": str(e)
                }
            }


if __name__ == '__main__':
    import json
    from pprint import pprint

    # 模型目录
    chronos_model_dir = '/Users/jjonboat/Documents/normal/price/3docc/service/models/chronos/chronos_finetune'
    xgboost_model_dir = '/Users/jjonboat/Documents/normal/price/3docc/service/models/xgboost'
    debug = 0 # debug模式不加载模型
    dev = 1 # dev模式加载指定目录模型
    if dev:
        pd.set_option('display.max_columns', None)

    # 初始化服务
    service = PredictionService(chronos_model_dir=chronos_model_dir, xgboost_model_dir=xgboost_model_dir, dev=dev, debug=debug)

    # 加载chronos和xgboost模型
    if not debug:
        service.load_all_models()



    # 读取测试输入
    with open('/Users/jjonboat/Documents/normal/price/3docc/service/data/data9_formatted.json', 'r', encoding='utf-8') as f:
        test_input = json.load(f)
    # print(test_input)

    # 执行预测（模型选择在内部自动完成）
    output = service.predict(test_input)

    # 打印结果
    pprint(output)




    import os
    import json
    # pprint(response.json())
    response_data = output
    output_dir = "/Users/jjonboat/Documents/normal/price/3docc/service/test"
    os.makedirs(output_dir, exist_ok=True)
    filename = os.path.join(output_dir, "offline_response.json")
    # 保存

    # 自定义 JSON 编码器，处理 pandas Timestamp 等类型
    class CustomJSONEncoder(json.JSONEncoder):
        def default(self, obj):
            if isinstance(obj, pd.Timestamp):
                return obj.isoformat()
            elif isinstance(obj, (np.integer,)):
                return int(obj)
            elif isinstance(obj, (np.floating,)):
                return float(obj)
            elif isinstance(obj, np.ndarray):
                return obj.tolist()
            elif isinstance(obj, datetime):
                return obj.isoformat()
            return super().default(obj)

    with open(filename, 'w', encoding='utf-8') as f:
        json.dump(response_data, f, ensure_ascii=False, indent=2, cls=CustomJSONEncoder)
