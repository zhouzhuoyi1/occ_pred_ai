"""
酒店入住率预测模型 - 结构化版本
基于 Chronos2Pipeline 的酒店小时序列预测
"""


# fit参数
# 分不同的酒店（如经常满房的酒店，单独训练）

import pandas as pd
import numpy as np
import gc
from datetime import timedelta, datetime
import os
from chronos import Chronos2Pipeline
from sklearn.metrics import mean_absolute_error, precision_score, recall_score
import argparse


# ==================== 2024-2026 节假日集合 ====================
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

# ==================== GPU 配置 ====================
def configure_gpu_memory_growth():
    """
    配置 GPU 内存按需增长，避免一次性占满所有显存
    """
    try:
        # PyTorch 配置
        import torch
        if torch.cuda.is_available():
            # 设置 PyTorch 的 GPU 内存分配策略为按需分配
            torch.cuda.set_per_process_memory_fraction(0.5)  # 初始限制为 50%
            print(f"GPU Memory configured: {torch.cuda.get_device_name(0)}")
            print(f"Total GPU Memory: {torch.cuda.get_device_properties(0).total_memory / 1e9:.2f} GB")
    except ImportError:
        print("PyTorch not available, skipping GPU configuration")

    try:
        # TensorFlow 配置 (如果 Chronos 使用 TF 后端)
        import tensorflow as tf
        gpus = tf.config.list_physical_devices('GPU')
        if gpus:
            for gpu in gpus:
                # 启用内存增长
                tf.config.experimental.set_memory_growth(gpu, True)
            print("TensorFlow GPU memory growth enabled")
    except (ImportError, RuntimeError):
        print("tensorflow not available, skipping GPU configuration")

# ==================== 数据加载与预处理 ====================
def load_and_optimize_data(data_root, min_days, train_start_date, train_end_date, remain_hr_start, hr_num):
    """
    加载数据并优化数据类型

    Args:
        data_root: 数据根路径
        min_days: 最小天数要求
        train_start_date: 训练开始日期
        remain_hr_start: 起始剩余小时
        hr_num: 小时数量

    Returns:
        df_filtered: 过滤后的数据框
    """
    print("Loading and optimizing data...")

    # 选择需要的列
    needed_cols = ['hotel_id', 'bizday', 'remain_hr', 'otb_cur_htl', 'roomcount_cur_htl']
    df = pd.read_parquet(data_root, filters=[('pt', '>=', train_start_date),('pt', '<=', train_end_date)], columns=needed_cols)

    # 优化数据类型
    df = df.astype({
        'hotel_id': 'category',
        'remain_hr': 'int16',
        'otb_cur_htl': 'float32',
        'roomcount_cur_htl': 'int32'
    })

    # 筛选特定 remain_hr 的数据
    df = df[((df['remain_hr'] <= remain_hr_start) & (df['remain_hr'] > remain_hr_start-hr_num)) | (df['remain_hr'] == 0)]

    #df = df[df['hotel_id']=='0100006']


    # 数据预处理
    df = df[df['hotel_id'].notna() & (df['hotel_id'] != '')]
    df['occ'] = df['otb_cur_htl'] / df['roomcount_cur_htl']
    df['remain_hr'] = df['remain_hr'].astype(int)
    df['bizday'] = pd.to_datetime(df['bizday'])
    print (df.shape)
    print(f"Original date range: {df['bizday'].min()} to {df['bizday'].max()}")

    # 创建酒店 - 小时复合键
    # ###### hotel_id+remain_hr 作为 unique_id ######
    # ###### 这个设计可以再思考一下，有没有更好的

    df['hotel_hr_key'] = df['hotel_id'].astype(str) + '_hr' + df['remain_hr'].astype(str)
    print (df.shape)
    # 过滤有足够历史的酒店
    hotel_hr_counts = df.groupby('hotel_hr_key').agg(
        unique_dates=('bizday', 'nunique')
    ).query('unique_dates >= @min_days')

    valid_combinations = hotel_hr_counts.index
    df_filtered = df[df['hotel_hr_key'].isin(valid_combinations)]

    print(f"Filtered to {len(valid_combinations)} hotel-hour combinations with sufficient history")

    # 清理内存
    del df, hotel_hr_counts
    gc.collect()

    return df_filtered


def create_dataset(df_filtered, remain_hr_start, hr_num):
    """
    创建酒店小时序列数据集

    Args:
        df_filtered: 过滤后的数据框
        remain_hr_start: 起始剩余小时
        hr_num: 小时数量

    Returns:
        complete_df: 完整的数据框（包含填充的日期）
    """
    print("Creating dataset organized by hotel-hour sequences...")

    # 获取 0 小时的基础数据（最终入住率）
    df_base = df_filtered[df_filtered['remain_hr'] == 0][
        ['hotel_id', 'bizday', 'occ']
    ].rename(columns={'occ': 'occ_0'})

    # 创建数据集
    dataset_df = df_filtered[
        ['hotel_id', 'hotel_hr_key', 'bizday', 'remain_hr', 'occ',
         'roomcount_cur_htl', 'otb_cur_htl']
    ].copy()

    # 只保留 remain_hr >= 1 的数据
    dataset_df = dataset_df[dataset_df['remain_hr'] >= 1]

    # 合并基础入住率数据
    dataset_df = pd.merge(dataset_df, df_base, on=['hotel_id', 'bizday'], suffixes=('', '_base'))
    dataset_df = dataset_df.rename(columns={'occ': 'occ_cur'})

    # 计算 pickup 目标
    dataset_df['occ_pickup_target'] = dataset_df['occ_0'] - dataset_df['occ_cur']

    # 重命名列
    column_mapping = {
        'roomcount_cur_htl': 'roomcount',
        'otb_cur_htl': 'otb'
    }
    dataset_df = dataset_df.rename(columns=column_mapping)

    print(f"Created dataset with {len(dataset_df)} samples across "
          f"{dataset_df['hotel_hr_key'].nunique()} hotel-hour sequences")
    print(f"Date range: {dataset_df['bizday'].min()} to {dataset_df['bizday'].max()}")

    # 清理内存
    del df_base, df_filtered
    gc.collect()

    # 填充缺失日期
    complete_df = fill_missing_dates(dataset_df, remain_hr_start, hr_num)

    return complete_df



def fill_missing_dates(dataset_df, remain_hr_start, hr_num):
    """
    为每个酒店小时序列填充缺失的日期

    Args:
        dataset_df: 数据集数据框
        remain_hr_start: 起始剩余小时
        hr_num: 小时数量

    Returns:
        complete_df: 完整的数据框
    """
    print("Filling missing dates for each hotel-hour sequence...")

    # 创建完整日期范围
    date_min = dataset_df['bizday'].min()
    date_max = dataset_df['bizday'].max()
    all_dates = pd.date_range(start=date_min, end=date_max, freq='D')

    print(f"Creating complete date range from {date_min} to {date_max}")
    print(f"Total dates in range: {len(all_dates)}")

    # 创建完整的索引
    complete_index = pd.MultiIndex.from_product(
        [dataset_df['hotel_hr_key'].unique(), all_dates],
        names=['hotel_hr_key', 'bizday']
    )

    # 重新索引以填充缺失日期
    complete_df = (
        dataset_df.set_index(['hotel_hr_key', 'bizday'])
        .reindex(complete_index)
        .reset_index()
    )

    # 清理内存
    del dataset_df
    gc.collect()

    print(f"Shape after reindexing: {complete_df.shape}")

    # 排序
    complete_df = complete_df.sort_values(['hotel_hr_key', 'bizday'])

    # 填充缺失值
    complete_df = fill_missing_values(complete_df, remain_hr_start, hr_num)

    return complete_df


def fill_missing_values(complete_df, remain_hr_start, hr_num):
    """
    填充缺失值

    Args:
        complete_df: 完整的数据框
        remain_hr_start: 起始剩余小时
        hr_num: 小时数量

    Returns:
        complete_df: 填充后的数据框
    """
    print("Filling missing values efficiently...")

    numeric_columns = ['occ_pickup_target', 'occ_cur', 'occ_0']

    for col in numeric_columns:
        if col in complete_df.columns:
            print(f"  Processing column: {col}")

            # Step 1: 分组滚动填充
            filled_series = (
                complete_df.groupby('hotel_hr_key')[col]
                .transform(lambda x: x.fillna(x.rolling(window=28, min_periods=1).mean()))
            )

            # Step 2: 全局中位数填充剩余 NaN
            global_median = filled_series.median()
            complete_df[col] = filled_series.fillna(global_median).astype('float32')

            # 清理临时变量
            del filled_series

    print("Missing value filling completed")

    # 添加时间特征
    complete_df['day_of_week'] = complete_df['bizday'].dt.dayofweek
    complete_df['day_of_year'] = complete_df['bizday'].dt.dayofyear
    complete_df['month'] = complete_df['bizday'].dt.month

    # ==================== 节假日特征 方法B：日历直算 完全移除shift ====================
    # 入住当天 = bizday
    complete_df["target_is_holiday"] = complete_df["bizday"].dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")

    # 入住当天
    #complete_df["target_is_holiday"] = complete_df["bizday"].dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")

    # 入住【前】1天、前2天、前3天
    complete_df["target_holiday_before_1d"] = (complete_df["bizday"] - pd.Timedelta(days=1)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")
    complete_df["target_holiday_before_2d"] = (complete_df["bizday"] - pd.Timedelta(days=2)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")
    complete_df["target_holiday_before_3d"] = (complete_df["bizday"] - pd.Timedelta(days=3)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")

    # 入住【后】1天、后2天、后3天
    complete_df["target_holiday_after_1d"]  = (complete_df["bizday"] + pd.Timedelta(days=1)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")
    complete_df["target_holiday_after_2d"]  = (complete_df["bizday"] + pd.Timedelta(days=2)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")
    complete_df["target_holiday_after_3d"]  = (complete_df["bizday"] + pd.Timedelta(days=3)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")


    # 提取原始 hotel_id
    complete_df['hotel_id'] = complete_df['hotel_hr_key'].str.extract(r'^(.*)_hr\d+$')[0]

    # 移除目标变量为 NaN 的行
    initial_count = len(complete_df)
    complete_df = complete_df.dropna(subset=['occ_pickup_target'])
    final_count = len(complete_df)
    print(f"After removing NaN targets: {initial_count} -> {final_count} samples")

    return complete_df


# ==================== 训练数据准备 ====================
def prepare_training_data(complete_df, target_col, train_end_date, min_sequence_length):
    """
    准备训练数据

    Args:
        complete_df: 完整的数据框
        target_col: 目标列名
        train_end_date: 训练结束日期
        min_sequence_length: 最小序列长度

    Returns:
        train_inputs: 训练输入列表
        known_covariates: 已知协变量列表
        past_covariates: 历史协变量列表
    """
    print("Preparing training data by hotel-hour sequences...")

    # 分割数据
    train_df = complete_df[complete_df['bizday'] <= train_end_date].copy()

    # 定义协变量
    futr_cols = ['occ_cur',
                 'target_is_holiday',
                 "target_holiday_before_1d",
                 "target_holiday_before_2d",
                 "target_holiday_before_3d",
                 "target_holiday_after_1d",
                 "target_holiday_after_2d",
                 "target_holiday_after_3d"]
    stat_feas1 = []
    hist_cols = []

    known_covariates = futr_cols + stat_feas1
    past_covariates = hist_cols

    # 准备训练序列
    train_inputs = []
    grouped = train_df.groupby('hotel_hr_key')

    successful_sequences = 0

    for hotel_hr_key, group in grouped:
        if len(group) < min_sequence_length:
            continue

        group_sorted = group.sort_values('bizday')

        # 检查是否有有效数据
        if group_sorted[target_col].isnull().any():
            continue

        train_inputs.append({
            "target": group_sorted[target_col].values,
            "past_covariates": {col: group[col].values for col in past_covariates + known_covariates},
            "future_covariates": {col: None for col in known_covariates},
        })
        successful_sequences += 1

    print(f"Prepared {successful_sequences} training sequences")

    # 清理内存
    del train_df, grouped
    gc.collect()

    return train_inputs, known_covariates, past_covariates


# ==================== 模型训练 ====================
def train_model(train_inputs, org_model, model_output_dir, prediction_length, min_sequence_length,remain_hr_start,his_length):
    """
    训练模型

    Args:
        train_inputs: 训练输入列表
        model_output_dir: 模型输出目录
        prediction_length: 预测长度
        min_sequence_length: 最小序列长度
        remain_hr_start:预测小时72/48/24

    Returns:
        finetuned_pipeline: 微调后的模型管道
    """
    # 配置 GPU 内存按需增长
    configure_gpu_memory_growth()

    # 创建输出目录（如果不存在）
    os.makedirs(model_output_dir, exist_ok=True)
    print(f"Model output directory: {model_output_dir}")

    print("Loading Chronos pipeline...")
    pipeline = Chronos2Pipeline.from_pretrained(org_model, device_map="cuda")
    gc.collect()

    print("Fine-tuning model...")
    finetuned_pipeline = pipeline.fit(
        output_dir = model_output_dir,
        inputs=train_inputs,
        prediction_length=prediction_length*(remain_hr_start // 24),
        num_steps=1000,
        learning_rate=2e-5,
        finetune_mode='full',
        batch_size=512,
        min_past=min_sequence_length,
        context_length = his_length - (remain_hr_start // 24),
        logging_steps=50
    )
    # num_steps 理解这个东西的含义
    # min_past

    # 清理内存
    del train_inputs, pipeline
    gc.collect()

    return finetuned_pipeline


# ==================== 预测与评估 ====================
def generate_predictions(complete_df, finetuned_pipeline,
                         known_covariates, past_covariates,
                         target_col, val_start_date, val_end_date,
                         pred_output_file,remain_hr_start,his_length):
    """
    批量生成预测

    Args:
        complete_df: 完整的数据框
        finetuned_pipeline: 微调后的模型
        known_covariates: 已知协变量
        past_covariates: 历史协变量
        target_col: 目标列
        val_start_date: 验证开始日期
        val_end_date: 验证结束日期
        pred_output_file: 预测输出文件路径
        remain_hr_start:remain hr初始值用来去除穿越变量
        his_length:pre 预测长度

    Returns:
        val_date_df: 验证结果数据框
    """
    print("Starting batch evaluation by hotel-hour sequences...")
    configure_gpu_memory_growth()
    # 创建预测输出目录（如果不存在）
    pred_output_dir = os.path.dirname(pred_output_file)
    os.makedirs(pred_output_dir, exist_ok=True)
    print(f"Predictions will be saved to: {pred_output_file}")

    # 生成验证日期列表
    dates = pd.date_range(start=val_start_date, end=val_end_date, freq='D')
    max_dates = dates.strftime('%Y-%m-%d').tolist()


    future_end = remain_hr_start // 24 - 1
    val_date_list = []

    for max_date in max_dates:
        print('Processing date:', max_date)

        # 获取当前日期的数据
        # pre - 1
        future_start = (datetime.strptime(max_date, '%Y-%m-%d') - timedelta(days= future_end)).strftime('%Y-%m-%d')

        # 获取历史上下文数据
        history_start = (datetime.strptime(max_date, '%Y-%m-%d') - timedelta(days=his_length)).strftime('%Y-%m-%d')

        current_data = complete_df[(complete_df['bizday'] <= max_date) & (complete_df['bizday'] >= future_start) ].copy()


        if len(current_data) == 0:
            continue


        historical_data = complete_df[(complete_df['bizday'] >= history_start) & (complete_df['bizday'] < future_start)][
            ['bizday', 'hotel_hr_key', target_col] + past_covariates + known_covariates
            ].copy().sort_values(['hotel_hr_key', 'bizday'])

        # cropped_target = historical_data[target_col].iloc[:-remove]
        # # 重建历史数据：协变量全保留，target 只保留前半段
        # historical_data = historical_data.copy()
        # historical_data[target_col] = np.nan
        # historical_data.loc[cropped_target.index, target_col] = cropped_target
        #print("start",historical_data.shape)
        print("start historical data",historical_data.shape,historical_data)
        # 准备未来特征数据
        future_features = current_data[
            ['bizday', 'hotel_hr_key'] + known_covariates
            ].sort_values(['hotel_hr_key', 'bizday']).reset_index(drop=True)
        print (future_features)
        print("start",future_features.shape)
        # 批量生成预测
        pred_df = finetuned_pipeline.predict_df(
            historical_data,
            future_df=future_features,
            prediction_length=remain_hr_start//24,  # 使用默认值或通过参数传递
            quantile_levels=[0.1, 0.5, 0.9],
            id_column='hotel_hr_key',
            timestamp_column="bizday",
            target=target_col,
        )

        # 合并预测结果
        current_data = current_data.sort_values('hotel_hr_key')
        current_data = current_data[current_data['bizday'] == max_date]
        # 提取当天的预测结果
        date_predictions = pred_df[pred_df['bizday'] == max_date].copy()
        print("*"*100)
        print(date_predictions)
        print(pred_df)

        if len(date_predictions) > 0:
            # 映射预测结果回原始数据
            current_data['pred'] = date_predictions.set_index('hotel_hr_key')['predictions'].reindex(
                current_data['hotel_hr_key']).values
            current_data['pred_01'] = date_predictions.set_index('hotel_hr_key')['0.1'].reindex(
                current_data['hotel_hr_key']).values
            current_data['pred_09'] = date_predictions.set_index('hotel_hr_key')['0.9'].reindex(
                current_data['hotel_hr_key']).values

            val_date_list.append(current_data[[
                'hotel_hr_key', 'remain_hr', 'bizday', 'occ_cur', 'occ_0',
                'pred', target_col, 'pred_01', 'pred_09',
            ]])
        print("*"*100)
        print(current_data)


    val_date_df = pd.concat(val_date_list, ignore_index=True)
    val_date_df.to_csv(pred_output_file, index=False)

    return val_date_df


def calculate_metrics(val_date_df, target_col):
    """
    计算评估指标

    Args:
        val_date_df: 验证结果数据框
        target_col: 目标列

    Returns:
        metrics_summary: 指标汇总数据框
    """
    if len(val_date_df) == 0:
        print("No predictions to evaluate")
        return None

    print("\n" + "="*60)
    print("COMPREHENSIVE EVALUATION RESULTS")
    print("="*60)

    # 1. 整体指标
    mae_pickup = mean_absolute_error(val_date_df['occ_pickup_target'], val_date_df['pred'])
    val_date_df['predicted_occ_0'] = val_date_df['occ_cur'] + val_date_df['pred']
    mae_final_occ = mean_absolute_error(val_date_df['occ_0'], val_date_df['predicted_occ_0'])

    print(f"Overall Metrics:")
    print(f"  Pickup Prediction MAE: {mae_pickup:.6f}")
    print(f"  Final Occupancy MAE: {mae_final_occ:.6f}")

    # 2. 按剩余小时统计指标
    print(f"\nMetrics by Remaining Hour:")
    hour_metrics = val_date_df.groupby('remain_hr').apply(
        lambda x: pd.Series({
            'pickup_mae': mean_absolute_error(x['occ_pickup_target'], x['pred']),
            'final_occ_mae': mean_absolute_error(x['occ_0'], x['predicted_occ_0']),
            'samples': len(x),
            'avg_pickup': x['occ_pickup_target'].mean(),
            'avg_pred_pickup': x['pred'].mean()
        })
    )
    print(hour_metrics.round(6))

    # 3. 高入住率分类指标

    for threshold in [0.95,1]:
        y_true = val_date_df['occ_0'] >= threshold
        y_pred = val_date_df['predicted_occ_0'] >= threshold

        precision = 0
        recall = 0
        if y_true.sum() > 0:
            precision = precision_score(y_true, y_pred, zero_division=0)
            recall = recall_score(y_true, y_pred, zero_division=0)

            print(f"\nHigh Occupancy Classification (threshold={threshold}):")
            print(f"  Precision: {precision:.4f}")
            print(f"  Recall: {recall:.4f}")
            print(f"  F1-Score: {2*precision*recall/(precision+recall) if (precision+recall) > 0 else 0:.4f}")
            print(f"  Positive samples: {y_true.sum()}/{len(y_true)} ({y_true.sum()/len(y_true)*100:.1f}%)")

    # 4. 方向准确率
    correct_direction = ((val_date_df['pred'] > 0) == (val_date_df['occ_pickup_target'] > 0)).mean()
    print(f"\nDirectional Accuracy: {correct_direction:.4f}")

    # 5. 摘要统计
    print(f"\nDataset Summary:")
    print(f"  Total predictions: {len(val_date_df)}")
    print(f"  Date range: {val_date_df['bizday'].min().date()} to {val_date_df['bizday'].max().date()}")
    print(f"  Unique hotel-hour combinations: {val_date_df['hotel_hr_key'].nunique()}")
    print(f"  Hours covered: {val_date_df['remain_hr'].nunique()}/24")

    # 创建指标汇总
    metrics_summary = pd.DataFrame([{
        'metric': 'overall_pickup_mae',
        'value': mae_pickup
    }, {
        'metric': 'overall_final_occ_mae',
        'value': mae_final_occ
    }, {
        'metric': 'high_occ_precision',
        'value': precision if y_true.sum() > 0 else 0
    }, {
        'metric': 'high_occ_recall',
        'value': recall if y_true.sum() > 0 else 0
    }])

    return metrics_summary, val_date_df


def save_results(args, val_date_df, metrics_summary):
    """
    保存结果

    Args:
        val_date_df: 验证结果数据框
        metrics_summary: 指标汇总数据框
    """
    # 保存详细预测结果
    val_date_df.to_csv(f'batch_hotel_hour_predictions_{args.val_start_date}_{args.val_end_date}_{args.remain_hr_start}_{args.remain_hr_start-args.hr_num}.csv', index=False)
    print(f"\nDetailed results saved to 'batch_hotel_hour_predictions.csv'")

    # 保存摘要指标
    metrics_summary.to_csv(f'batch_metrics_summary_{args.val_start_date}_{args.val_end_date}_{args.remain_hr_start}_{args.remain_hr_start-args.hr_num}.csv', index=False)
    print(f"Summary metrics saved to 'batch_metrics_summary.csv'")


# ==================== 主流程 ====================
def main(args):
    """
    主执行流程
    """
    # 如果未指定训练开始日期，则根据训练结束日期计算
    if args.train_start_date is None:
        #train_start_date = (datetime.strptime(args.train_end_date, '%Y-%m-%d') - timedelta(days=HIS_LENGTH + MIN_PAST + PRED_LENGTH)).strftime('%Y-%m-%d')
        train_start_date = (datetime.strptime(args.train_end_date, '%Y-%m-%d') - timedelta(days=args.HIS_LENGTH + args.MIN_PAST + args.remain_hr_start//24)).strftime('%Y-%m-%d')
    else:
        train_start_date = args.train_start_date

    # 如果未指定模型输出目录，则构建默认路径
    if args.model_output_dir is None:
        model_output_dir = f"outputs_holiday_dev/chronos_finetune/{args.train_end_date}_remain_hr_{args.remain_hr_start}_{args.remain_hr_start-args.hr_num}"
    else:
        model_output_dir = args.model_output_dir

    # 如果未指定预测输出文件路径，则构建默认路径
    if args.pred_output_file is None:
        pred_output_file = f"outputs_holiday_dev/pred/pred_{args.val_start_date}_{args.val_end_date}_remain_hr_{args.remain_hr_start}_{args.remain_hr_start-args.hr_num}.csv"
    else:
        pred_output_file = args.pred_output_file

    try:
        # 根据only_pred和only_train参数决定执行路径
        if args.only_pred:
            # 仅预测模式：跳过训练，直接加载已有模型进行预测
            print("Running in prediction-only mode...")

            # 加载模型
            print(f"Loading model from {model_output_dir}")
            finetuned_pipeline = Chronos2Pipeline.from_pretrained(model_output_dir+'/finetuned-ckpt', device_map="cuda")

            # 预测阶段：读取预测日期前60天的数据
            print("Loading data for prediction...")
            # 计算预测所需的开始日期（取验证期最晚日期往前推60天）
            val_end_dt = datetime.strptime(args.val_end_date, '%Y-%m-%d')
            #pred_data_start_date = (val_end_dt - timedelta(days=HIS_LENGTH + PRED_LENGTH -1 )).strftime('%Y-%m-%d')
            pred_data_start_date = (val_end_dt - timedelta(days=args.HIS_LENGTH + args.remain_hr_start//24 -1 )).strftime('%Y-%m-%d')

            # 加载预测所需数据
            df_filtered = load_and_optimize_data(args.data_root, args.min_days, pred_data_start_date, args.val_end_date, args.remain_hr_start, args.hr_num)

            # 创建数据集
            complete_df = create_dataset(df_filtered, args.remain_hr_start, args.hr_num)


            # 准备协变量信息
            _, known_covariates, past_covariates = prepare_training_data(
                complete_df, args.target_col, args.train_end_date, args.min_sequence_length
            )

            # 生成预测
            val_date_df = generate_predictions(
                complete_df, finetuned_pipeline,
                known_covariates, past_covariates, args.target_col,
                args.val_start_date, args.val_end_date,
                pred_output_file,args.remain_hr_start,args.HIS_LENGTH
            )

            # 计算指标
            metrics_summary, val_date_df = calculate_metrics(val_date_df, args.target_col)

            # 保存结果
            save_results(args, val_date_df, metrics_summary)

            print("\nPrediction-only mode completed!")

        elif args.only_train:
            # 仅训练模式：只训练模型
            print("Running in training-only mode...")

            # 训练阶段：读取训练数据
            df_filtered = load_and_optimize_data(args.data_root, args.min_days, train_start_date, args.train_end_date, args.remain_hr_start, args.hr_num)

            # 创建数据集
            complete_df = create_dataset(df_filtered, args.remain_hr_start, args.hr_num)

            # 准备训练数据
            train_inputs, _, _ = prepare_training_data(
                complete_df, args.target_col, args.train_end_date, args.min_sequence_length
            )

            # 训练模型
            finetuned_pipeline = train_model(train_inputs, args.org_model, model_output_dir, args.prediction_length, args.min_sequence_length, args.remain_hr_start,args.HIS_LENGTH)

            print("\nTraining completed. Exiting as only_train=1.")
            return
        else:
            # 正常模式：训练+预测
            print("Running in full mode (training + prediction)...")

            # 训练阶段：读取训练数据
            df_filtered = load_and_optimize_data(args.data_root, args.min_days, train_start_date, args.train_end_date, args.remain_hr_start, args.hr_num)

            # 创建数据集
            complete_df = create_dataset(df_filtered, args.remain_hr_start, args.hr_num)

            # 准备训练数据
            train_inputs, known_covariates, past_covariates = prepare_training_data(
                complete_df, args.target_col, args.train_end_date, args.min_sequence_length
            )

            # 训练模型
            finetuned_pipeline = train_model(train_inputs, args.org_model, model_output_dir, args.prediction_length, args.min_sequence_length, args.remain_hr_start ,args.HIS_LENGTH)

            # 预测阶段：读取预测日期前60天的数据
            print("Loading data for prediction...")
            # 计算预测所需的开始日期（取验证期最晚日期往前推60天）
            val_start_date = datetime.strptime(args.val_start_date, '%Y-%m-%d')

            #pred_data_start_date = (val_start_date - timedelta(days=HIS_LENGTH + PRED_LENGTH -1 )).strftime('%Y-%m-%d')

            pred_data_start_date = (val_start_date - timedelta(days=args.HIS_LENGTH + args.remain_hr_start//24 -1 )).strftime('%Y-%m-%d')


            # 重新加载预测所需数据
            df_filtered_pred = load_and_optimize_data(args.data_root, args.min_days, pred_data_start_date, args.val_end_date, args.remain_hr_start, args.hr_num)

            # 创建预测数据集
            # 1-24  预测 n = 1 （1个remain = 0）
            # 25-48 预测 n = 2  (2个remain = 0)
            # 49-72 预测 n = 3 （3个remain = 0）

            complete_df_pred = create_dataset(df_filtered_pred, args.remain_hr_start, args.hr_num)

            # 生成预测
            val_date_df = generate_predictions(
                complete_df_pred, finetuned_pipeline,
                known_covariates, past_covariates, args.target_col,
                args.val_start_date, args.val_end_date, pred_output_file,args.remain_hr_start,args.HIS_LENGTH
            )

            # 计算指标
            metrics_summary, val_date_df = calculate_metrics(val_date_df, args.target_col)

            # 保存结果
            save_results(args, val_date_df, metrics_summary)

            print("\nFull mode (training + prediction) completed!")

    finally:
        # 最终清理
        gc.collect()
        print("\nMemory cleanup completed")


if __name__ == "__main__":
    # 解析命令行参数
    """
python chronos2_finetune_v3.py  \
--train_end_date 2026-01-15 \
--remain_hr_start 72 \
--hr_num 24 \
--only_train 1 \ 
--data_root /mnt/data/price_occ/dws_trd_pricing_otb_occ_1h_d_oss \

python chronos2_finetune_v3.py  \
--train_end_date ${p2d} \
--val_start_date ${yesterday} \
--val_end_date ${yesterday} \
--org_model chronos2_org \
--remain_hr_start 48 \
--hr_num 24 \
--only_pred 1 \
--data_root "/mnt/data/price_occ/dws_trd_pricing_otb_occ_1h_d_oss" &
    """

    parser = argparse.ArgumentParser(description='酒店入住率预测模型')
    parser.add_argument('--data_root', type=str, default="/mnt/sample/dws_trd_pricing_otb_occ_1h_d_oss",
                        help='数据根路径')
    parser.add_argument('--org_model', type=str, default="/mnt/workspace/wujiong/oss/3docc_chronos2_train/20260331/chronos2_org",
                        help='原始根路径')
    parser.add_argument('--min_days', type=int, default=30,
                        help='最小天数要求')
    parser.add_argument('--train_end_date', type=str, default='2026-04-17',
                        help='训练结束日期')
    parser.add_argument('--train_start_date', type=str, default=None,
                        help='训练开始日期，默认为训练结束日期前90天')
    parser.add_argument('--val_start_date', type=str, default='2026-04-18',
                        help='验证开始日期')
    parser.add_argument('--val_end_date', type=str, default='2026-04-24',
                        help='验证结束日期')
    parser.add_argument('--prediction_length', type=int, default=1,
                        help='预测长度')
    parser.add_argument('--min_sequence_length', type=int, default=30,
                        help='最小序列长度')
    parser.add_argument('--target_col', type=str, default='occ_pickup_target',
                        help='目标列名')
    parser.add_argument('--remain_hr_start', type=int, default=72,
                        help='起始剩余小时')
    parser.add_argument('--hr_num', type=int, default=12,
                        help='小时数量')
    parser.add_argument('--model_output_dir', type=str,
                        default=None,
                        help='模型输出目录')
    parser.add_argument('--pred_output_file', type=str,
                        default=None,
                        help='预测输出文件路径')
    parser.add_argument('--only_train', type=int, default=0,
                        help='仅训练模式，1表示只训练模型，0表示继续后续任务')
    parser.add_argument('--only_pred', type=int, default=0,
                        help='仅预测模式，1表示跳过训练直接进行预测，0表示执行常规流程')
    parser.add_argument('--HIS_LENGTH', type=int, default=150, help="预测阶段历史数据长度需要")
    parser.add_argument('--MIN_PAST', type=int, default=30, help="")

    args = parser.parse_args()
    assert args.min_days == args.MIN_PAST == args.min_sequence_length, \
        f"[参数错误] min_days、MIN_PAST、min_sequence_length 必须相同！\n" \
        f"当前值：min_days={args.min_days}, MIN_PAST={args.MIN_PAST}, min_sequence_length={args.min_sequence_length}"

    main(args)
