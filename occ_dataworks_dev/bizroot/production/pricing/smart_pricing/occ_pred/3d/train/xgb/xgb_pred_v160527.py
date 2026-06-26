"""
XGBoost 预测与验证脚本
基于 xgb_train_v0527.py 训练的模型进行预测
与 xgb_pred_v160423.py 的主要区别:
  - 分类特征使用 pandas categorical 类型(原生支持),不再使用 LabelEncoder
  - 新增节假日特征(target_is_holiday, target_holiday_before/after_1d/2d/3d, weekday)
  - 新增数值特征(occ_cur_area, occ_cur_htl_vs_area_ratio)
  - hotel_id 和 bizday 不再作为模型输入特征(bizday 仅用于派生 weekday 和节假日特征)
  - DMatrix 创建时需要 enable_categorical=True
"""

import pandas as pd
import numpy as np
import xgboost as xgb
import joblib
import os
import glob
import logging
import argparse
from datetime import datetime

# 配置日志
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler("xgb_predict_v160527.log"),
        logging.StreamHandler()
    ]
)

# ==================== 节假日集合（与 xgb_train_v0527.py 保持一致）====================
HOLIDAYS_SET = {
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

# ==================== 特征定义（与 xgb_train_v0527.py 保持一致）====================
CATEGORY_FEATURES = [
    'areano',
    'cityno',
    'hotel_inner_grade_id',
    # 以下为训练时动态添加的节假日特征
    'target_is_holiday', 'target_holiday_before_1d', 'target_holiday_before_2d', 'target_holiday_before_3d',
    'target_holiday_after_1d', 'target_holiday_after_2d', 'target_holiday_after_3d',
    'weekday',
]

NUMERIC_FEATURES = [
    'clk_uv_dow_area',
    'clk_uv_dow_area_brandlevel',
    'clk_uv_dow_city',
    'clk_uv_dow_city_brandlevel',
    'clk_uv_dow_htl',
    'clk_uv_dow_htl_vs_area_brandlevel_ratio',
    'clk_uv_dow_htl_vs_area_ratio',
    'clk_uv_dow_htl_vs_city_brandlevel_ratio',
    'clk_uv_dow_htl_vs_city_ratio',
    'clk_uv_ord_prob_dow_htl',

    'cur_remain_hour',

    'exp_uv_dow_area',
    'exp_uv_dow_area_brandlevel',
    'exp_uv_dow_city',
    'exp_uv_dow_city_brandlevel',
    'exp_uv_dow_htl',
    'exp_uv_dow_htl_vs_area_brandlevel_ratio',
    'exp_uv_dow_htl_vs_area_ratio',
    'exp_uv_dow_htl_vs_city_brandlevel_ratio',
    'exp_uv_dow_htl_vs_city_ratio',
    'exp_uv_ord_prob_dow_htl',

    'mktprice_change_htl_l12h',
    'mktprice_change_htl_l24h',
    'mktprice_change_htl_l4h',
    'mktprice_change_htl_l8h',
    'occ_cur_htl',
    'occ_cur_htl_l12h',
    'occ_cur_htl_l24h',
    'occ_cur_htl_l4h',
    'occ_cur_htl_l8h',
    'occ_cur_vs_dow_htl_diff',
    'occ_cur_vs_dow_htl_ratio',
    'occ_dow_area',
    'occ_dow_area_brandlevel',
    'occ_dow_city',
    'occ_dow_city_brandlevel',
    'occ_dow_cur_htl',
    'occ_dow_htl',
    'occ_dow_htl_l12h',
    'occ_dow_htl_l24h',
    'occ_dow_htl_l4h',
    'occ_dow_htl_l8h',
    'occ_dow_htl_vs_area_brandlevel_ratio',
    'occ_dow_htl_vs_area_ratio',
    'occ_dow_htl_vs_city_brandlevel_ratio',
    'occ_dow_htl_vs_city_ratio',
    'occ_dow_pickup_cur2pred_htl',
    'occ_dow_pickup_htl_l12h',
    'occ_dow_pickup_htl_l24h',
    'occ_dow_pickup_htl_l4h',
    'occ_dow_pickup_htl_l8h',
    'occ_dow_pred_htl',

    'occ_pickup_htl_l12h',
    'occ_pickup_htl_l24h',
    'occ_pickup_htl_l4h',
    'occ_pickup_htl_l8h',
    'otb_cur_htl',
    'otb_cur_htl_l12h',
    'otb_cur_htl_l24h',
    'otb_cur_htl_l4h',
    'otb_cur_htl_l8h',
    'pred_pickup',
    'pred_pickup_01',
    'pred_pickup_09',
    'predict_remain_hour',

    'roomcount_cur_htl',
    'rt_mktprice_cur_htl',
    'rt_mktprice_cur_htl_l12h',
    'rt_mktprice_cur_htl_l24h',
    'rt_mktprice_cur_htl_l4h',
    'rt_mktprice_cur_htl_l8h',
    'rt_mktprice_cur_vs_dow_htl_diff',
    'rt_mktprice_cur_vs_dow_htl_ratio',
    'rt_mktprice_dow_area',
    'rt_mktprice_dow_city',
    'rt_mktprice_dow_htl',
    'rt_mktprice_dow_htl_vs_area_ratio',
    'rt_mktprice_dow_htl_vs_city_ratio',

    'occ_cur_area',
    'occ_cur_htl_vs_area_ratio',
]


def add_holiday_features(df):
    """
    添加节假日特征（与 xgb_train_v0527.py 的逻辑一致）

    Args:
        df: 包含 bizday 列的 DataFrame

    Returns:
        DataFrame: 添加了节假日特征列的 DataFrame
    """
    bizday_dt = pd.to_datetime(df['bizday'])

    # 入住当天
    df["target_is_holiday"] = bizday_dt.dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")
    # 入住前1/2/3天
    df["target_holiday_before_1d"] = (bizday_dt - pd.Timedelta(days=1)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")
    df["target_holiday_before_2d"] = (bizday_dt - pd.Timedelta(days=2)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")
    df["target_holiday_before_3d"] = (bizday_dt - pd.Timedelta(days=3)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")
    # 入住后1/2/3天
    df["target_holiday_after_1d"] = (bizday_dt + pd.Timedelta(days=1)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")
    df["target_holiday_after_2d"] = (bizday_dt + pd.Timedelta(days=2)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")
    df["target_holiday_after_3d"] = (bizday_dt + pd.Timedelta(days=3)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")
    # 星期几
    # 不转int8，保持int64与训练时一致，否则category index type会不匹配
    df["weekday"] = bizday_dt.dt.dayofweek

    return df


class XGBoostPredictor:
    def __init__(self, model_dir=None):
        """
        初始化 XGBoost 预测器（适配 xgb_train_v0527.py 训练的模型）

        Args:
            model_dir: 模型目录路径，默认 'models'
        """
        self.model_dir = model_dir or '/Users/jjonboat/Documents/normal/price/3docc/xgboost/models'

        # XGBoost 模型相关（支持多模型）
        self.xgb_models = {}  # {model_key: model}
        self.xgb_metadata_dict = {}  # {model_key: metadata}
        self.xgb_feature_columns_dict = {}  # {model_key: feature_columns}

        # XGBoost 模型范围配置 (min_remain_hr, max_remain_hr) -> 模型标识
        self.xgb_model_ranges = [
            (1, 24, '1_24h'),
            (25, 48, '25_48h'),
            (49, 72, '49_72h')
        ]

        # 加载所有模型
        self._load_all_models()

    def _load_all_models(self):
        """
        加载所有 XGBoost 模型和元数据
        注意：v0527 版本不再保存 label_encoders，分类特征使用 pandas categorical 原生支持
        """
        try:
            if not os.path.exists(self.model_dir):
                logging.warning(f"Model directory not found: {self.model_dir}")
                return False

            loaded_count = 0

            for min_hr, max_hr, model_key in self.xgb_model_ranges:
                try:
                    # 查找对应范围的模型文件
                    model_pattern = f'xgb_model_*{model_key}*.json'
                    metadata_pattern = f'model_metadata_*{model_key}*.pkl'

                    model_files = sorted(glob.glob(os.path.join(self.model_dir, model_pattern)))
                    metadata_files = sorted(glob.glob(os.path.join(self.model_dir, metadata_pattern)))

                    if not model_files:
                        logging.warning(f"No model files found for range {model_key} ({min_hr}-{max_hr}h)")
                        continue

                    # 使用最新的文件
                    latest_model = model_files[-1]
                    latest_metadata = metadata_files[-1] if metadata_files else None

                    # 加载模型
                    model = xgb.Booster()
                    model.load_model(latest_model)

                    # 加载元数据
                    metadata = None
                    feature_columns = []
                    if latest_metadata:
                        metadata = joblib.load(latest_metadata)
                        feature_columns = metadata.get('feature_columns', [])

                    # 存储到字典中
                    self.xgb_models[model_key] = model
                    self.xgb_metadata_dict[model_key] = metadata
                    self.xgb_feature_columns_dict[model_key] = feature_columns

                    logging.info(f"✓ XGBoost model loaded: {model_key} (remain_hr: [{min_hr}, {max_hr}])")
                    logging.info(f"  Model file: {latest_model}")
                    loaded_count += 1

                except Exception as e:
                    logging.error(f"Failed to load XGBoost model for range {model_key}: {e}")
                    continue

            if loaded_count == 0:
                logging.warning("No XGBoost models loaded successfully")
                return False

            logging.info(f"✓ Successfully loaded {loaded_count} XGBoost models")
            return True

        except Exception as e:
            logging.error(f"Failed to load XGBoost models: {e}")
            return False

    def select_xgboost_model(self, remain_hr):
        """
        根据 remain_hr 选择合适的 XGBoost 模型

        Args:
            remain_hr: 剩余小时数

        Returns:
            tuple: (model_key, model, metadata, feature_columns) 或 (None, None, None, None)
        """
        for min_hr, max_hr, model_key in self.xgb_model_ranges:
            if min_hr <= remain_hr <= max_hr:
                if model_key in self.xgb_models:
                    return (
                        model_key,
                        self.xgb_models[model_key],
                        self.xgb_metadata_dict[model_key],
                        self.xgb_feature_columns_dict[model_key]
                    )
                else:
                    logging.warning(f"XGBoost model for range {model_key} not loaded")
                    return None, None, None, None

        logging.warning(f"No XGBoost model found for remain_hr={remain_hr}")
        return None, None, None, None

    def prepare_features(self, df, model_key):
        """
        准备 XGBoost 模型所需的特征（适配 v0527 版本）
        - 添加节假日特征
        - 分类特征转为 pandas categorical 类型（不再使用 LabelEncoder）
        - 数值特征转为 float32

        Args:
            df: 输入 DataFrame（需包含 bizday 列用于派生节假日特征）
            model_key: 模型标识

        Returns:
            DataFrame: 处理后的特征 DataFrame
        """
        xgb_metadata = self.xgb_metadata_dict[model_key]
        xgb_feature_columns = self.xgb_feature_columns_dict[model_key]

        # 避免不必要的 copy，直接操作
        df_processed = df.copy()

        # 添加节假日特征（需要 bizday 列）
        if 'bizday' in df_processed.columns:
            df_processed = add_holiday_features(df_processed)

        # 对分类特征转为 categorical 类型（与训练时一致）
        category_features = xgb_metadata.get('category_features', CATEGORY_FEATURES) if xgb_metadata else CATEGORY_FEATURES
        for col in category_features:
            if col in df_processed.columns:
                df_processed[col] = df_processed[col].astype('category')

        # 处理数值特征类型（批量转换 float32）
        numeric_features = xgb_metadata.get('numeric_features', NUMERIC_FEATURES) if xgb_metadata else NUMERIC_FEATURES
        existing_numeric = [col for col in numeric_features if col in df_processed.columns]
        if existing_numeric:
            df_processed[existing_numeric] = df_processed[existing_numeric].apply(
                pd.to_numeric, errors='coerce'
            ).astype(np.float32)

        # 确保所有必需特征都存在
        if xgb_feature_columns:
            missing_features = [col for col in xgb_feature_columns if col not in df_processed.columns]
            if missing_features:
                for col in missing_features:
                    # 分类特征缺失用 0 填充后转 categorical，数值特征缺失用 0.0 填充
                    if col in category_features:
                        df_processed[col] = 0
                        df_processed[col] = df_processed[col].astype('category')
                    else:
                        df_processed[col] = 0.0

            # 按训练时的顺序排列特征
            df_processed = df_processed[xgb_feature_columns]

        return df_processed

    def predict(self, df):
        """
        对输入数据进行预测（按 cur_remain_hour 分组批量预测）

        Args:
            df: 输入 DataFrame（包含原始特征，需包含 bizday 列）

        Returns:
            DataFrame: 包含预测结果的 DataFrame
        """
        logging.info(f"Starting prediction for {len(df)} samples...")

        # 为每行数据分配模型标识
        df_with_model = df.copy()
        df_with_model['model_key'] = None

        # 根据 cur_remain_hour 分配模型
        for min_hr, max_hr, model_key in self.xgb_model_ranges:
            mask = (df_with_model['cur_remain_hour'] >= min_hr) & \
                   (df_with_model['cur_remain_hour'] <= max_hr)
            df_with_model.loc[mask, 'model_key'] = model_key
            logging.info(f"  Assigned {mask.sum()} samples to model {model_key} (range: [{min_hr}, {max_hr}])")

        # 检查未分配模型的样本
        unassigned_mask = df_with_model['model_key'].isna()
        unassigned_count = unassigned_mask.sum()
        if unassigned_count > 0:
            logging.warning(f"{unassigned_count} samples have no matching model, will be skipped")
            df_with_model = df_with_model[~unassigned_mask]

        if len(df_with_model) == 0:
            logging.warning("No valid samples for prediction")
            return pd.DataFrame()

        all_results = []

        # 按模型分组批量预测
        for model_key in df_with_model['model_key'].unique():
            if model_key not in self.xgb_models:
                logging.warning(f"Model {model_key} not loaded, skipping")
                continue

            # 获取该模型对应的所有样本
            model_mask = df_with_model['model_key'] == model_key
            model_df = df_with_model[model_mask].copy()

            logging.info(f"Predicting with model {model_key}: {len(model_df)} samples")

            try:
                # 准备特征（批量处理）
                features_df = self.prepare_features(model_df, model_key)

                # 创建 DMatrix 并批量预测（enable_categorical=True）
                dmatrix = xgb.DMatrix(features_df, feature_names=features_df.columns.tolist(), enable_categorical=True)
                predictions = self.xgb_models[model_key].predict(dmatrix)

                # 添加预测结果
                model_df = model_df.copy()
                model_df['pred_pickup_xgb'] = predictions
                model_df['occ_final_pred_xgb'] = model_df['occ_cur_htl'] + predictions

                all_results.append(model_df)
                logging.info(f"  ✓ Model {model_key} completed: {len(predictions)} predictions")

            except Exception as e:
                logging.error(f"Prediction failed for model {model_key}: {e}")
                continue

        if not all_results:
            logging.warning("No predictions generated")
            return pd.DataFrame()

        # 合并所有结果
        result_df = pd.concat(all_results, ignore_index=True)
        logging.info(f"Total predictions generated: {len(result_df)}")

        return result_df

    def calculate_occ_pred_seq(self, result_df):
        """
        计算 occ_pred_rm0 到 occ_pred_rm72 序列（向量化计算）

        Args:
            result_df: 预测结果 DataFrame

        Returns:
            DataFrame: 添加了 occ_pred_rm* 列和 occ_pred_seq 列的 DataFrame
        """
        logging.info("Calculating occ_pred_seq (vectorized)...")
        n_samples = len(result_df)

        # 预分配数组，避免逐行赋值
        occ_pred_array = np.full((n_samples, 73), -1.0, dtype=np.float64)

        # 提取常用列
        remain_hrs = result_df['cur_remain_hour'].values.astype(int)
        pred_final_occs = result_df['occ_final_pred_xgb'].values
        cur_occs = result_df['occ_cur_htl'].values
        occ_dow_seqs = result_df['occ_dow_htl_96h_seq'].values

        # 解析历史序列（向量化预处理）
        parsed_seqs = []
        for seq_str in occ_dow_seqs:
            if isinstance(seq_str, str) and seq_str:
                try:
                    arr = np.array([float(v) for v in seq_str.split(';') if v.strip()], dtype=np.float32)
                    parsed_seqs.append(arr)
                except:
                    parsed_seqs.append(np.array([], dtype=np.float32))
            else:
                parsed_seqs.append(np.array([], dtype=np.float32))

        # 逐样本计算
        for i in range(n_samples):
            remain_hr = remain_hrs[i]
            pred_final_occ = pred_final_occs[i]
            cur_occ = cur_occs[i]
            occ_dow_seq = parsed_seqs[i]

            max_hr = min(remain_hr, 72)

            if len(occ_dow_seq) == 0:
                for hr in range(max_hr, -1, -1):
                    col_idx = 72 - hr
                    occ_pred_array[i, col_idx] = pred_final_occ
                continue

            dow_cur_occ = occ_dow_seq[remain_hr] if remain_hr < len(occ_dow_seq) else occ_dow_seq[-1]
            dow_final_occ = occ_dow_seq[0] if len(occ_dow_seq) > 0 else cur_occ

            denominator = dow_final_occ - dow_cur_occ

            if abs(denominator) < 1e-8:
                for hr in range(max_hr, -1, -1):
                    col_idx = 72 - hr
                    ratio = hr / max(remain_hr, 1) if remain_hr > 0 else 0
                    pred_h = cur_occ + ratio * (pred_final_occ - cur_occ)
                    occ_pred_array[i, col_idx] = pred_h
            else:
                for hr in range(max_hr, -1, -1):
                    col_idx = 72 - hr
                    if hr < len(occ_dow_seq):
                        dow_h_occ = occ_dow_seq[int(hr)]
                    else:
                        dow_h_occ = occ_dow_seq[-1]

                    ratio = (dow_h_occ - dow_cur_occ) / denominator
                    pred_h = cur_occ + ratio * (pred_final_occ - cur_occ)
                    occ_pred_array[i, col_idx] = np.clip(pred_h, 0, 1)

        # 四舍五入
        occ_pred_array = np.round(occ_pred_array, 6)

        # 将结果赋值回 DataFrame
        for hr in range(72, -1, -1):
            col_idx = 72 - hr
            result_df[f'occ_pred_rm{hr}'] = occ_pred_array[:, col_idx]

        # 创建 occ_pred_seq 列
        result_df['occ_pred_seq'] = [
            ';'.join([f'{row[col]:.6f}' for col in range(73)])
            for row in occ_pred_array
        ]

        logging.info("✓ occ_pred_seq calculation completed")
        return result_df

    def verify_predictions(self, result_df):
        """
        验证预测结果（如果有真实标签）

        Args:
            result_df: 预测结果 DataFrame
        """
        if 'occ_pickup_label_htl' not in result_df.columns:
            logging.info("No ground truth labels available for verification")
            return

        from sklearn.metrics import mean_squared_error, mean_absolute_error, r2_score

        y_true = result_df['occ_pickup_label_htl'].values
        y_pred = result_df['pred_pickup_xgb'].values

        mse = mean_squared_error(y_true, y_pred)
        rmse = np.sqrt(mse)
        mae = mean_absolute_error(y_true, y_pred)
        r2 = r2_score(y_true, y_pred)

        mask_nonzero = y_true != 0
        if mask_nonzero.sum() > 0:
            mape = np.mean(np.abs((y_true[mask_nonzero] - y_pred[mask_nonzero]) / y_true[mask_nonzero])) * 100
        else:
            mape = np.nan

        print("\n" + "="*70)
        print("【XGBoost 预测验证结果 - 整体】")
        print("="*70)
        print(f"样本数量: {len(y_true)}")
        print(f"平均绝对误差 (MAE): {mae:.6f}")
        print(f"平均绝对百分比误差 (MAPE): {mape:.2f}%")
        print(f"均方误差 (MSE): {mse:.6f}")
        print(f"均方根误差 (RMSE): {rmse:.6f}")
        print(f"R² 分数: {r2:.6f}")
        print(f"真实值均值: {y_true.mean():.6f}")
        print(f"预测值均值: {y_pred.mean():.6f}")
        print("="*70)

        # 按 bizday 和 cur_remain_hour 分组统计 MAE
        if 'bizday' in result_df.columns and 'cur_remain_hour' in result_df.columns:
            print("\n" + "="*90)
            print("【细分评估】按 bizday + cur_remain_hour 分组的 MAE")
            print("="*90)

            eval_df = result_df[['bizday', 'cur_remain_hour', 'occ_pickup_label_htl', 'pred_pickup_xgb', 'pred_pickup']].copy()
            eval_df = eval_df.dropna()

            grouped = eval_df.groupby(['bizday', 'cur_remain_hour']).apply(
                lambda x: pd.Series({
                    'mae_xgb': mean_absolute_error(x['occ_pickup_label_htl'], x['pred_pickup_xgb']),
                    'mae_chronos': mean_absolute_error(x['occ_pickup_label_htl'], x['pred_pickup']) if 'pred_pickup' in x.columns and x['pred_pickup'].notna().any() else np.nan,
                    'mean_xgb': x['pred_pickup_xgb'].mean(),
                    'mean_chronos': x['pred_pickup'].mean() if 'pred_pickup' in x.columns else np.nan,
                    'mean_label': x['occ_pickup_label_htl'].mean(),
                    'sample_count': len(x)
                })
            ).reset_index()

            print(f"\n{'bizday':<12} {'remain_hr':>10} {'样本数':>8} {'MAE_XGB':>12} {'MAE_Chronos':>14} {'Mean_XGB':>12} {'Mean_Chronos':>14} {'Mean_Label':>12}")
            print("-" * 96)

            for _, row in grouped.iterrows():
                mae_chronos_str = f"{row['mae_chronos']:>14.6f}" if not np.isnan(row['mae_chronos']) else f"{'N/A':>14}"
                mean_chronos_str = f"{row['mean_chronos']:>14.6f}" if not np.isnan(row['mean_chronos']) else f"{'N/A':>14}"
                print(f"{str(row['bizday']):<12} {int(row['cur_remain_hour']):>10} {int(row['sample_count']):>8} {row['mae_xgb']:>12.6f} {mae_chronos_str} {row['mean_xgb']:>12.6f} {mean_chronos_str} {row['mean_label']:>12.6f}")

            print("="*90)

            # 按 bizday 汇总
            print("\n" + "="*110)
            print("【按 bizday 汇总的指标对比】")
            print("="*110)

            bizday_grouped = eval_df.groupby('bizday').apply(
                lambda x: pd.Series({
                    'mae_xgb': mean_absolute_error(x['occ_pickup_label_htl'], x['pred_pickup_xgb']),
                    'mae_chronos': mean_absolute_error(x['occ_pickup_label_htl'], x['pred_pickup']) if 'pred_pickup' in x.columns and x['pred_pickup'].notna().any() else np.nan,
                    'mean_xgb': x['pred_pickup_xgb'].mean(),
                    'mean_chronos': x['pred_pickup'].mean() if 'pred_pickup' in x.columns else np.nan,
                    'mean_label': x['occ_pickup_label_htl'].mean(),
                    'sample_count': len(x)
                })
            ).reset_index()

            print(f"\n{'bizday':<12} {'样本数':>10} {'MAE_XGB':>12} {'MAE_Chronos':>14} {'Mean_XGB':>12} {'Mean_Chronos':>14} {'Mean_Label':>12}")
            print("-" * 88)

            for _, row in bizday_grouped.iterrows():
                mae_chronos_str = f"{row['mae_chronos']:>14.6f}" if not np.isnan(row['mae_chronos']) else f"{'N/A':>14}"
                mean_chronos_str = f"{row['mean_chronos']:>14.6f}" if not np.isnan(row['mean_chronos']) else f"{'N/A':>14}"
                print(f"{str(row['bizday']):<12} {int(row['sample_count']):>10} {row['mae_xgb']:>12.6f} {mae_chronos_str} {row['mean_xgb']:>12.6f} {mean_chronos_str} {row['mean_label']:>12.6f}")

            print("="*110)

            # 按 cur_remain_hour 汇总
            print("\n" + "="*110)
            print("【按 cur_remain_hour 汇总的指标对比】")
            print("="*110)

            hour_grouped = eval_df.groupby('cur_remain_hour').apply(
                lambda x: pd.Series({
                    'mae_xgb': mean_absolute_error(x['occ_pickup_label_htl'], x['pred_pickup_xgb']),
                    'mae_chronos': mean_absolute_error(x['occ_pickup_label_htl'], x['pred_pickup']) if 'pred_pickup' in x.columns and x['pred_pickup'].notna().any() else np.nan,
                    'mean_xgb': x['pred_pickup_xgb'].mean(),
                    'mean_chronos': x['pred_pickup'].mean() if 'pred_pickup' in x.columns else np.nan,
                    'mean_label': x['occ_pickup_label_htl'].mean(),
                    'sample_count': len(x)
                })
            ).reset_index()

            print(f"\n{'cur_remain_hour':>15} {'样本数':>10} {'MAE_XGB':>12} {'MAE_Chronos':>14} {'Mean_XGB':>12} {'Mean_Chronos':>14} {'Mean_Label':>12}")
            print("-" * 89)

            for _, row in hour_grouped.iterrows():
                mae_chronos_str = f"{row['mae_chronos']:>14.6f}" if not np.isnan(row['mae_chronos']) else f"{'N/A':>14}"
                mean_chronos_str = f"{row['mean_chronos']:>14.6f}" if not np.isnan(row['mean_chronos']) else f"{'N/A':>14}"
                print(f"{int(row['cur_remain_hour']):>15} {int(row['sample_count']):>10} {row['mae_xgb']:>12.6f} {mae_chronos_str} {row['mean_xgb']:>12.6f} {mean_chronos_str} {row['mean_label']:>12.6f}")

            print("="*110)


def parse_args():
    """解析命令行参数"""
    parser = argparse.ArgumentParser(description='XGBoost 预测与验证脚本 (v0527)')

    parser.add_argument(
        '--data_root',
        type=str,
        default=None,
        help='数据根目录路径'
    )

    parser.add_argument(
        '--model_dir',
        type=str,
        default=None,
        help='模型目录路径'
    )

    parser.add_argument(
        '--train_start_date',
        type=str,
        default=None,
        help='预测数据开始日期，格式: YYYY-MM-DD'
    )

    parser.add_argument(
        '--train_end_date',
        type=str,
        default=None,
        help='预测数据结束日期，格式: YYYY-MM-DD'
    )

    parser.add_argument(
        '--output_dir',
        type=str,
        default=None,
        help='输出目录路径'
    )

    return parser.parse_args()


def main():
    """主函数：执行预测与验证"""
    args = parse_args()
    print(args)

    # 配置参数
    data_root = args.data_root
    model_dir = args.model_dir
    train_start_date = args.train_start_date
    train_end_date = args.train_end_date
    output_dir = args.output_dir

    # 初始化预测器
    logging.info("Initializing XGBoost Predictor (v0527)...")
    predictor = XGBoostPredictor(model_dir=model_dir)

    # 需要读取的列（与 xgb_train_v0527.py 保持一致）
    # hotel_id / bizday 不作为模型特征，但需要保留用于输出和派生节假日特征
    category_features_read = [
        'areano',
        'cityno',
        'hotel_inner_grade_id'
    ]

    numeric_features_read = [
        'clk_uv_dow_area',
        'clk_uv_dow_area_brandlevel',
        'clk_uv_dow_city',
        'clk_uv_dow_city_brandlevel',
        'clk_uv_dow_htl',
        'clk_uv_dow_htl_vs_area_brandlevel_ratio',
        'clk_uv_dow_htl_vs_area_ratio',
        'clk_uv_dow_htl_vs_city_brandlevel_ratio',
        'clk_uv_dow_htl_vs_city_ratio',
        'clk_uv_ord_prob_dow_htl',

        'cur_remain_hour',

        'exp_uv_dow_area',
        'exp_uv_dow_area_brandlevel',
        'exp_uv_dow_city',
        'exp_uv_dow_city_brandlevel',
        'exp_uv_dow_htl',
        'exp_uv_dow_htl_vs_area_brandlevel_ratio',
        'exp_uv_dow_htl_vs_area_ratio',
        'exp_uv_dow_htl_vs_city_brandlevel_ratio',
        'exp_uv_dow_htl_vs_city_ratio',
        'exp_uv_ord_prob_dow_htl',

        'mktprice_change_htl_l12h',
        'mktprice_change_htl_l24h',
        'mktprice_change_htl_l4h',
        'mktprice_change_htl_l8h',
        'occ_cur_htl',
        'occ_cur_htl_l12h',
        'occ_cur_htl_l24h',
        'occ_cur_htl_l4h',
        'occ_cur_htl_l8h',
        'occ_cur_vs_dow_htl_diff',
        'occ_cur_vs_dow_htl_ratio',
        'occ_dow_area',
        'occ_dow_area_brandlevel',
        'occ_dow_city',
        'occ_dow_city_brandlevel',
        'occ_dow_cur_htl',
        'occ_dow_htl',
        'occ_dow_htl_l12h',
        'occ_dow_htl_l24h',
        'occ_dow_htl_l4h',
        'occ_dow_htl_l8h',
        'occ_dow_htl_vs_area_brandlevel_ratio',
        'occ_dow_htl_vs_area_ratio',
        'occ_dow_htl_vs_city_brandlevel_ratio',
        'occ_dow_htl_vs_city_ratio',
        'occ_dow_pickup_cur2pred_htl',
        'occ_dow_pickup_htl_l12h',
        'occ_dow_pickup_htl_l24h',
        'occ_dow_pickup_htl_l4h',
        'occ_dow_pickup_htl_l8h',
        'occ_dow_pred_htl',

        'occ_pickup_htl_l12h',
        'occ_pickup_htl_l24h',
        'occ_pickup_htl_l4h',
        'occ_pickup_htl_l8h',
        'otb_cur_htl',
        'otb_cur_htl_l12h',
        'otb_cur_htl_l24h',
        'otb_cur_htl_l4h',
        'otb_cur_htl_l8h',
        'pred_pickup',
        'pred_pickup_01',
        'pred_pickup_09',
        'predict_remain_hour',

        'roomcount_cur_htl',
        'rt_mktprice_cur_htl',
        'rt_mktprice_cur_htl_l12h',
        'rt_mktprice_cur_htl_l24h',
        'rt_mktprice_cur_htl_l4h',
        'rt_mktprice_cur_htl_l8h',
        'rt_mktprice_cur_vs_dow_htl_diff',
        'rt_mktprice_cur_vs_dow_htl_ratio',
        'rt_mktprice_dow_area',
        'rt_mktprice_dow_city',
        'rt_mktprice_dow_htl',
        'rt_mktprice_dow_htl_vs_area_ratio',
        'rt_mktprice_dow_htl_vs_city_ratio',

        'occ_cur_area',
        'occ_cur_htl_vs_area_ratio',
    ]

    # 附加需要读取但不作为模型特征的列
    other_cols = ['hotel_id', 'bizday', 'occ_dow_htl_96h_seq']
    labels = ['occ_pickup_label_htl']

    # ==================== 数据读取 ====================
    all_columns = category_features_read + numeric_features_read + labels + other_cols
    # 去重
    all_columns = list(set(all_columns))

    df = pd.read_parquet(
        data_root,
        filters=[('pt', '>=', train_start_date), ('pt', '<=', train_end_date)],
        columns=all_columns
    )

    logging.info(f"Loaded {len(df)} samples")

    # 打印基本信息
    print("\n" + "="*70)
    print("输入数据概览")
    print("="*70)
    print(f"数据形状: {df.shape}")
    print(f"列名: {df.columns.tolist()}")
    print(f"\ncur_remain_hour 分布:")
    print(df['cur_remain_hour'].describe())
    print("="*70)

    # 执行预测
    logging.info("Running predictions...")
    result_df = predictor.predict(df)

    if len(result_df) == 0:
        logging.error("No predictions generated")
        return

    logging.info(f"Generated {len(result_df)} predictions")

    # 计算 occ_pred_seq
    logging.info("Calculating occ_pred_seq...")
    result_df = predictor.calculate_occ_pred_seq(result_df)

    # 验证预测结果
    logging.info("Verifying predictions...")
    predictor.verify_predictions(result_df)

    # 只保留需要的字段
    output_columns = [
        'hotel_id',
        'bizday',
        'cur_remain_hour',
        'roomcount_cur_htl',
        'otb_cur_htl',
        'occ_cur_htl',
        'occ_pickup_label_htl',
        'pred_pickup',
        'pred_pickup_xgb',
    ] + [f'occ_pred_rm{hr}' for hr in range(72, -1, -1)]

    available_columns = [col for col in output_columns if col in result_df.columns]
    result_df_filtered = result_df[available_columns].copy()

    rename_map = {
        'hotel_id': 'hotel_id',
        'bizday': 'bizday',
        'cur_remain_hour': 'remain_hr',
        'roomcount_cur_htl': 'roomcount',
        'otb_cur_htl': 'otb_cur_htl',
        'occ_cur_htl': 'occ_cur_htl',
        'occ_pickup_label_htl': 'occ_rtd_pickup_htl',
        'pred_pickup': 'occ_rtd_pickup_pred_chronos_htl',
        'pred_pickup_xgb': 'occ_rtd_pickup_pred_xgb_htl',
    }
    # 添加 occ_pred_rm* 列的重命名
    for hr in range(72, -1, -1):
        rename_map[f'occ_pred_rm{hr}'] = f'occ_l0d_pred_xgb_l{hr}h_htl'

    result_df_filtered.rename(columns=rename_map, inplace=True)
    result_df_filtered = result_df_filtered[[col for col in rename_map.values() if col in result_df_filtered.columns]]

    # 保存结果为 CSV
    os.makedirs(output_dir, exist_ok=True)

    result_csv = os.path.join(output_dir, f'xgb_prediction_result.csv')
    result_df_filtered.to_csv(result_csv, index=False, header=False)
    logging.info(f"Prediction results saved to: {result_csv}")
    logging.info(f"Output columns: {len(result_df_filtered.columns)} fields")

    # 打印部分结果示例
    print("\n" + "="*70)
    print("预测结果示例（前3条）")
    print("="*70)
    for idx, row in result_df_filtered.head(3).iterrows():
        print(f"\n酒店 {row.get('hotel_id')}:")
        print(f"  roomcount: {row.get('roomcount', 0):.0f}")
        print(f"  occ_cur_htl: {row.get('occ_cur_htl', 0):.6f}")
        print(f"  occ_rtd_pickup_pred_xgb_htl: {row.get('occ_rtd_pickup_pred_xgb_htl', 0):.6f}")
        print(f"  occ_l0d_pred_xgb_l72h_htl: {row.get('occ_l0d_pred_xgb_l72h_htl', 0):.6f}")
        print(f"  occ_l0d_pred_xgb_l71h_htl: {row.get('occ_l0d_pred_xgb_l71h_htl', 0):.6f}")
        print(f"  occ_l0d_pred_xgb_l24h_htl: {row.get('occ_l0d_pred_xgb_l24h_htl', 0):.6f}")
        print(f"  occ_l0d_pred_xgb_l1h_htl: {row.get('occ_l0d_pred_xgb_l1h_htl', 0):.6f}")
        print(f"  occ_l0d_pred_xgb_l0h_htl: {row.get('occ_l0d_pred_xgb_l0h_htl', 0):.6f}")

    print("\n" + "="*70)
    print("✅ 预测与验证完成！")
    print("="*70)


if __name__ == '__main__':
    main()

    """
pred_date="2026-04-22"
pred_date_dt="20260422"
python xgb_pred_v160527.py \
    --data_root /mnt/sample/ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_oss_v2 \
    --model_dir /mnt/workspace/wujiong/oss/3docc_xgb_train/${pred_date_dt}/models \
    --train_start_date ${pred_date} \
    --train_end_date ${pred_date} \
    --output_dir /mnt/workspace/wujiong/oss/3docc_xgb_train/${pred_date_dt}/outputs
    """
