"""
XGBoost 预测与验证脚本
基于 xgb_train_v160421.py 训练的模型进行预测
输出格式参考 service_occ_3d_v4.py 的 df2output 方法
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
        logging.FileHandler("xgb_predict_verify.log"),
        logging.StreamHandler()
    ]
)


class XGBoostPredictor:
    def __init__(self, model_dir=None):
        """
        初始化 XGBoost 预测器

        Args:
            model_dir: 模型目录路径，默认 'models'
        """
        self.model_dir = model_dir or '/Users/jjonboat/Documents/normal/price/3docc/xgboost/models'

        # XGBoost 模型相关（支持多模型）
        self.xgb_models = {}  # {model_key: model}
        self.xgb_encoders_dict = {}  # {model_key: encoders}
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
        加载所有 XGBoost 模型和编码器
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
                    encoder_pattern = f'label_encoders_*{model_key}*.pkl'
                    metadata_pattern = f'model_metadata_*{model_key}*.pkl'

                    model_files = sorted(glob.glob(os.path.join(self.model_dir, model_pattern)))
                    encoder_files = sorted(glob.glob(os.path.join(self.model_dir, encoder_pattern)))
                    metadata_files = sorted(glob.glob(os.path.join(self.model_dir, metadata_pattern)))

                    if not model_files or not encoder_files:
                        logging.warning(f"No model files found for range {model_key} ({min_hr}-{max_hr}h)")
                        continue

                    # 使用最新的文件
                    latest_model = model_files[-1]
                    latest_encoder = encoder_files[-1]
                    latest_metadata = metadata_files[-1] if metadata_files else None

                    # 加载模型
                    model = xgb.Booster()
                    model.load_model(latest_model)

                    # 加载编码器
                    encoders = joblib.load(latest_encoder)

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
                    logging.info(f"  Encoder file: {latest_encoder}")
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

    def prepare_features(self, df, model_key):
        """
        准备 XGBoost 模型所需的特征（优化版）

        Args:
            df: 输入 DataFrame
            model_key: 模型标识

        Returns:
            DataFrame: 处理后的特征 DataFrame
        """
        if model_key not in self.xgb_encoders_dict:
            raise ValueError(f"Model {model_key} not loaded")

        xgb_encoders = self.xgb_encoders_dict[model_key]
        xgb_metadata = self.xgb_metadata_dict[model_key]
        xgb_feature_columns = self.xgb_feature_columns_dict[model_key]

        # 避免不必要的 copy，直接操作
        df_processed = df.copy()

        # 处理 bizday: 转换为星期几编码（向量化操作）
        if 'bizday' in df_processed.columns:
            df_processed['bizday'] = pd.to_datetime(df_processed['bizday']).dt.dayofweek.astype(np.int32)

        # 处理数值特征类型（批量转换）
        if xgb_metadata:
            numeric_features = xgb_metadata.get('numeric_features', [])
            # 只转换存在的列
            existing_numeric = [col for col in numeric_features if col in df_processed.columns]
            if existing_numeric:
                df_processed[existing_numeric] = df_processed[existing_numeric].apply(
                    pd.to_numeric, errors='coerce'
                ).astype(np.float32)

        # 对分类特征进行编码（向量化操作）
        category_features = ['hotel_id', 'areano', 'cityno', 'hotel_inner_grade_id']
        for col in category_features:
            if col in df_processed.columns and col in xgb_encoders:
                encoder = xgb_encoders[col]
                # 使用 map 替代 apply，速度更快
                label_map = {label: idx for idx, label in enumerate(encoder.classes_)}
                df_processed[col] = df_processed[col].astype(str).map(label_map).fillna(-1).astype(np.int32)

        # 确保所有必需特征都存在
        if xgb_feature_columns:
            missing_features = [col for col in xgb_feature_columns if col not in df_processed.columns]
            if missing_features:
                for col in missing_features:
                    df_processed[col] = 0

            # 按训练时的顺序排列特征
            df_processed = df_processed[xgb_feature_columns]

        return df_processed

    def predict(self, df):
        """
        对输入数据进行预测（优化：按 cur_remain_hour 分组批量预测）

        Args:
            df: 输入 DataFrame（包含原始特征）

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

                # 创建 DMatrix 并批量预测
                dmatrix = xgb.DMatrix(features_df, feature_names=features_df.columns.tolist())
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
        计算 occ_pred_rm0 到 occ_pred_rm72 序列（优化版：向量化计算）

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
        # pred_final_occs = result_df['occ_final_pred_xgb'].values
        pred_final_occs = (result_df['occ_cur_htl']+result_df['pred_pickup']).values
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

        # 逐样本计算（但内部使用向量化）
        for i in range(n_samples):
            remain_hr = remain_hrs[i]
            pred_final_occ = pred_final_occs[i]
            cur_occ = cur_occs[i]
            occ_dow_seq = parsed_seqs[i]

            max_hr = min(remain_hr, 72)

            if len(occ_dow_seq) == 0:
                # 没有历史序列，使用 fallback
                # 填充到对应的列：hr=72在第0列，hr=0在第72列
                for hr in range(max_hr, -1, -1):
                    col_idx = 72 - hr
                    occ_pred_array[i, col_idx] = pred_final_occ
                continue

            # dow_cur_occ
            dow_cur_occ = occ_dow_seq[remain_hr] if remain_hr < len(occ_dow_seq) else occ_dow_seq[-1]
            # dow_final_occ
            dow_final_occ = occ_dow_seq[0] if len(occ_dow_seq) > 0 else cur_occ

            denominator = dow_final_occ - dow_cur_occ

            if abs(denominator) < 1e-8:
                # 线性插值
                for hr in range(max_hr, -1, -1):
                    col_idx = 72 - hr
                    ratio = hr / max(remain_hr, 1) if remain_hr > 0 else 0
                    pred_h = cur_occ + ratio * (pred_final_occ - cur_occ)
                    occ_pred_array[i, col_idx] = pred_h
            else:
                # 正常计算
                for hr in range(max_hr, -1, -1):
                    col_idx = 72 - hr
                    # 获取对应的历史 OCC 值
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
        # occ_pred_array 的列顺序：第0列是hr=72, 第1列是hr=71, ..., 第72列是hr=0
        for hr in range(72, -1, -1):
            col_idx = 72 - hr  # hr=72 -> col_idx=0, hr=0 -> col_idx=72
            result_df[f'occ_pred_rm{hr}'] = occ_pred_array[:, col_idx]

        # 创建 occ_pred_seq 列（按 occ_pred_rm72 到 occ_pred_rm0 的顺序拼接）
        # occ_pred_array 已经是正确的顺序：第0列=rm72, 第1列=rm71, ..., 第72列=rm0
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

        # 计算 MAPE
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

            # 创建临时 DataFrame 用于分组
            eval_df = result_df[['bizday', 'cur_remain_hour', 'occ_pickup_label_htl', 'pred_pickup_xgb', 'pred_pickup']].copy()
            eval_df = eval_df.dropna()

            # 按 bizday + cur_remain_hour 分组计算 MAE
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

            # 打印结果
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
    """
    解析命令行参数
    """
    parser = argparse.ArgumentParser(description='XGBoost 预测与验证脚本')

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
        help='训练开始日期，格式: YYYY-MM-DD'
    )

    parser.add_argument(
        '--train_end_date',
        type=str,
        default=None,
        help='训练结束日期，格式: YYYY-MM-DD '
    )

    parser.add_argument(
        '--output_dir',
        type=str,
        default=None,
        help='输出目录路径'
    )

    return parser.parse_args()


def main():
    """
    主函数：执行预测与验证
    """
    # 解析命令行参数
    args = parse_args()
    print(args)
    # 配置参数
    data_root = args.data_root
    model_dir = args.model_dir
    train_start_date = args.train_start_date
    train_end_date = args.train_end_date
    output_dir = args.output_dir

    # 初始化预测器
    logging.info("Initializing XGBoost Predictor...")
    predictor = XGBoostPredictor(model_dir=model_dir)

    # 读取输入数据
    category_features = [
        'hotel_id',
        'areano',
        'bizday',
        'cityno',
        'hotel_inner_grade_id'
    ]


    numeric_features = [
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
        'rt_mktprice_dow_htl_vs_city_ratio'
    ]

    numeric_features.append('occ_dow_htl_96h_seq')
    labels = ['occ_pickup_label_htl']

    # ==================== 数据读取（优化：只读取需要的列）====================
    all_columns = category_features + numeric_features + labels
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

    # 只保留需要的字段（与 df2output 的 resultNames 对应）
    output_columns = [
                         'hotel_id',
                         'bizday',  # 入住日期
                         'cur_remain_hour',  # 剩余小时数
                         'roomcount_cur_htl',  # room_count
                         'otb_cur_htl',  # otb_cur_htl_real
                         'occ_cur_htl',  # occ_cur, occ_cur_htl_real
                         'occ_pickup_label_htl',  # target 字段，必须保留
                         'pred_pickup',  # Chronos 预测的 pickup
                         'pred_pickup_xgb',
                     ] + [f'occ_pred_rm{hr}' for hr in range(72, -1, -1)]

    # 过滤存在的列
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
        'occ_pred_rm72': 'occ_l0d_pred_xgb_l72h_htl',
        'occ_pred_rm71': 'occ_l0d_pred_xgb_l71h_htl',
        'occ_pred_rm70': 'occ_l0d_pred_xgb_l70h_htl',
        'occ_pred_rm69': 'occ_l0d_pred_xgb_l69h_htl',
        'occ_pred_rm68': 'occ_l0d_pred_xgb_l68h_htl',
        'occ_pred_rm67': 'occ_l0d_pred_xgb_l67h_htl',
        'occ_pred_rm66': 'occ_l0d_pred_xgb_l66h_htl',
        'occ_pred_rm65': 'occ_l0d_pred_xgb_l65h_htl',
        'occ_pred_rm64': 'occ_l0d_pred_xgb_l64h_htl',
        'occ_pred_rm63': 'occ_l0d_pred_xgb_l63h_htl',
        'occ_pred_rm62': 'occ_l0d_pred_xgb_l62h_htl',
        'occ_pred_rm61': 'occ_l0d_pred_xgb_l61h_htl',
        'occ_pred_rm60': 'occ_l0d_pred_xgb_l60h_htl',
        'occ_pred_rm59': 'occ_l0d_pred_xgb_l59h_htl',
        'occ_pred_rm58': 'occ_l0d_pred_xgb_l58h_htl',
        'occ_pred_rm57': 'occ_l0d_pred_xgb_l57h_htl',
        'occ_pred_rm56': 'occ_l0d_pred_xgb_l56h_htl',
        'occ_pred_rm55': 'occ_l0d_pred_xgb_l55h_htl',
        'occ_pred_rm54': 'occ_l0d_pred_xgb_l54h_htl',
        'occ_pred_rm53': 'occ_l0d_pred_xgb_l53h_htl',
        'occ_pred_rm52': 'occ_l0d_pred_xgb_l52h_htl',
        'occ_pred_rm51': 'occ_l0d_pred_xgb_l51h_htl',
        'occ_pred_rm50': 'occ_l0d_pred_xgb_l50h_htl',
        'occ_pred_rm49': 'occ_l0d_pred_xgb_l49h_htl',
        'occ_pred_rm48': 'occ_l0d_pred_xgb_l48h_htl',
        'occ_pred_rm47': 'occ_l0d_pred_xgb_l47h_htl',
        'occ_pred_rm46': 'occ_l0d_pred_xgb_l46h_htl',
        'occ_pred_rm45': 'occ_l0d_pred_xgb_l45h_htl',
        'occ_pred_rm44': 'occ_l0d_pred_xgb_l44h_htl',
        'occ_pred_rm43': 'occ_l0d_pred_xgb_l43h_htl',
        'occ_pred_rm42': 'occ_l0d_pred_xgb_l42h_htl',
        'occ_pred_rm41': 'occ_l0d_pred_xgb_l41h_htl',
        'occ_pred_rm40': 'occ_l0d_pred_xgb_l40h_htl',
        'occ_pred_rm39': 'occ_l0d_pred_xgb_l39h_htl',
        'occ_pred_rm38': 'occ_l0d_pred_xgb_l38h_htl',
        'occ_pred_rm37': 'occ_l0d_pred_xgb_l37h_htl',
        'occ_pred_rm36': 'occ_l0d_pred_xgb_l36h_htl',
        'occ_pred_rm35': 'occ_l0d_pred_xgb_l35h_htl',
        'occ_pred_rm34': 'occ_l0d_pred_xgb_l34h_htl',
        'occ_pred_rm33': 'occ_l0d_pred_xgb_l33h_htl',
        'occ_pred_rm32': 'occ_l0d_pred_xgb_l32h_htl',
        'occ_pred_rm31': 'occ_l0d_pred_xgb_l31h_htl',
        'occ_pred_rm30': 'occ_l0d_pred_xgb_l30h_htl',
        'occ_pred_rm29': 'occ_l0d_pred_xgb_l29h_htl',
        'occ_pred_rm28': 'occ_l0d_pred_xgb_l28h_htl',
        'occ_pred_rm27': 'occ_l0d_pred_xgb_l27h_htl',
        'occ_pred_rm26': 'occ_l0d_pred_xgb_l26h_htl',
        'occ_pred_rm25': 'occ_l0d_pred_xgb_l25h_htl',
        'occ_pred_rm24': 'occ_l0d_pred_xgb_l24h_htl',
        'occ_pred_rm23': 'occ_l0d_pred_xgb_l23h_htl',
        'occ_pred_rm22': 'occ_l0d_pred_xgb_l22h_htl',
        'occ_pred_rm21': 'occ_l0d_pred_xgb_l21h_htl',
        'occ_pred_rm20': 'occ_l0d_pred_xgb_l20h_htl',
        'occ_pred_rm19': 'occ_l0d_pred_xgb_l19h_htl',
        'occ_pred_rm18': 'occ_l0d_pred_xgb_l18h_htl',
        'occ_pred_rm17': 'occ_l0d_pred_xgb_l17h_htl',
        'occ_pred_rm16': 'occ_l0d_pred_xgb_l16h_htl',
        'occ_pred_rm15': 'occ_l0d_pred_xgb_l15h_htl',
        'occ_pred_rm14': 'occ_l0d_pred_xgb_l14h_htl',
        'occ_pred_rm13': 'occ_l0d_pred_xgb_l13h_htl',
        'occ_pred_rm12': 'occ_l0d_pred_xgb_l12h_htl',
        'occ_pred_rm11': 'occ_l0d_pred_xgb_l11h_htl',
        'occ_pred_rm10': 'occ_l0d_pred_xgb_l10h_htl',
        'occ_pred_rm9': 'occ_l0d_pred_xgb_l9h_htl',
        'occ_pred_rm8': 'occ_l0d_pred_xgb_l8h_htl',
        'occ_pred_rm7': 'occ_l0d_pred_xgb_l7h_htl',
        'occ_pred_rm6': 'occ_l0d_pred_xgb_l6h_htl',
        'occ_pred_rm5':'occ_l0d_pred_xgb_l5h_htl',
        'occ_pred_rm4':'occ_l0d_pred_xgb_l4h_htl',
        'occ_pred_rm3':'occ_l0d_pred_xgb_l3h_htl',
        'occ_pred_rm2':'occ_l0d_pred_xgb_l2h_htl',
        'occ_pred_rm1':'occ_l0d_pred_xgb_l1h_htl',
        'occ_pred_rm0':'occ_l0d_pred_xgb_l0h_htl'
    }
    result_df_filtered.rename(columns=rename_map, inplace=True)
    result_df_filtered = result_df_filtered[[col for col in rename_map.values() if col in result_df_filtered.columns]]

    # 保存结果为 CSV
    output_subdir = os.path.join(output_dir, train_start_date)
    os.makedirs(output_subdir, exist_ok=True)

    timestamp = datetime.now().strftime('%Y%m%d_%H%M%S')
    result_csv = os.path.join(output_subdir, f'xgb_prediction_result_{train_start_date}.csv')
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
python xgb_pred_v2.py \
    --data_root /mnt/sample/ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg_oss \
    --model_dir /mnt/workspace/wujiong/oss/3docc_xgb_train/${pred_date_dt}/models \
    --train_start_date ${pred_date} \
    --train_end_date ${pred_date} \
    --output_dir /mnt/workspace/wujiong/oss/3docc_xgb_train/${pred_date_dt}/outputs
    """
