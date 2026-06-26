import pandas as pd
import numpy as np
import xgboost as xgb
from sklearn.model_selection import train_test_split
from sklearn.metrics import mean_squared_error, mean_absolute_error, r2_score
import joblib
import os
import gc
from datetime import datetime
import argparse
import sys
import pandas as pd
from datetime import datetime, timedelta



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


def date_range_partition_paths(base_path: str, start_date, end_date, partition_col: str = "pt") -> list:
    """
    生成 [start_date, end_date] 范围内所有分区目录的完整路径。

    Args:
        base_path: OSS 上分区根目录，如 "oss://bucket/data/"
        start_date: 起始日期（str 或 datetime）
        end_date: 结束日期（str 或 datetime）
        partition_col: 分区列名，默认 "pt"

    Returns:
        List of full partition paths like ["oss://.../pt=2024-01-01", ...]
    """
    # 统一转为 datetime.date
    if isinstance(start_date, str):
        start_date = pd.to_datetime(start_date).date()
    elif isinstance(start_date, datetime):
        start_date = start_date.date()
    elif hasattr(start_date, 'date'):  # pd.Timestamp
        start_date = start_date.date()

    if isinstance(end_date, str):
        end_date = pd.to_datetime(end_date).date()
    elif isinstance(end_date, datetime):
        end_date = end_date.date()
    elif hasattr(end_date, 'date'):
        end_date = end_date.date()

    # 生成每日分区路径
    current = start_date
    paths = []
    while current <= end_date:
        # 强制格式为 YYYY-MM-DD
        partition_dir = f"{partition_col}={current.strftime('%Y-%m-%d')}"
        full_path = f"{base_path.rstrip('/')}/{partition_dir}"
        paths.append(full_path)
        current += timedelta(days=1)

    return paths

# ==================== 配置区 ====================
def parse_args():
    """解析命令行参数（兼容 Python & Jupyter）"""
    parser = argparse.ArgumentParser(description='XGBoost模型训练脚本')

    # 数据路径配置
    parser.add_argument('--data_root', type=str,
                        default='/mnt/workspace/wujiong/oss/data/ads_pricing_hotel_seq_feat_96h_d_train_sample_fg_oss_v2')
    # 训练集日期范围
    parser.add_argument('--train_start_date', type=str, default='2026-03-01')
    parser.add_argument('--train_end_date', type=str, default='2026-03-23')

    # 验证集日期
    parser.add_argument('--val_date', type=str, default='2026-03-15')

    # cur_remain_hour 范围
    parser.add_argument('--cur_remain_hour_min', type=int, default=49)
    parser.add_argument('--cur_remain_hour_max', type=int, default=72)

    # 输出目录
    parser.add_argument('--output_dir', type=str, default='models')

    # 是否保存预测结果
    parser.add_argument('--if_save_pred', type=int, default=0, help='是否保存预测结果 (0=不保存, 1=保存)')

    # ✅ 关键兼容点
    if 'ipykernel' in sys.modules:
        # Jupyter 环境：不使用 sys.argv
        args = parser.parse_args([])
    else:
        # Python 脚本：正常使用命令行参数
        args = parser.parse_args()

    return args

# 调用参数解析函数
args = parse_args()

# 使用命令行参数或默认值
data_root = args.data_root
train_start_date = args.train_start_date
train_end_date = args.train_end_date
val_date = args.val_date
cur_remain_hour_min = args.cur_remain_hour_min
cur_remain_hour_max = args.cur_remain_hour_max
output_dir = args.output_dir
if_save_pred = args.if_save_pred

# 打印配置信息
print("="*70)
print("训练配置信息")
print("="*70)
print(f"数据路径: {data_root}")
print(f"训练集日期范围: [{train_start_date}, {train_end_date}]")
print(f"验证集日期: {val_date}")
print(f"cur_remain_hour 范围: [{cur_remain_hour_min}, {cur_remain_hour_max}]")
print(f"输出目录: {output_dir}")
print(f"是否保存预测结果: {if_save_pred} (0=不保存, 1=保存)")
print("="*70)

category_features = [

    'areano',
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
    'rt_mktprice_dow_htl_vs_city_ratio',

    'occ_cur_area',
    'occ_cur_htl_vs_area_ratio'

]

labels = ['occ_pickup_label_htl']

other_cols = ['hotel_id','bizday']

def print_memory_usage(stage):
    """打印当前内存使用情况"""
    import psutil
    process = psutil.Process(os.getpid())
    memory_mb = process.memory_info().rss / 1024 / 1024
    print(f"[{stage}] 当前内存使用: {memory_mb:.2f} MB")


# ==================== 数据读取（优化：只读取需要的列）====================
print("="*50)
print("开始数据读取...")
print("="*50)
print_memory_usage("读取前")

all_columns = category_features + numeric_features + labels + other_cols
# 1. 确保 'pt' 列显式包含在读取列中（避免隐式加载）
# 需要包含 occ_cur_htl 用于后续计算差值比值特征
read_columns = list(set(all_columns) | {'pt', 'occ_cur_htl'})

# 2. 直接读取这些路径（跳过 filters，完全控制）
import pandas as pd
import os
from datetime import datetime, timedelta

# 假设你已有 train_start_date 和 train_end_date（str 或 datetime）
print("Reading from", train_start_date, "to", train_end_date)

# 统一转为 date 对象
def to_date(d):
    if isinstance(d, str):
        return pd.to_datetime(d).date()
    elif hasattr(d, 'date'):
        return d.date()
    else:
        return d  # 已是 date

start_date = to_date(train_start_date)
end_date = to_date(train_end_date)

# 存储每天的 DataFrame
df = pd.DataFrame()

current_date = start_date
while current_date <= end_date:
    # 构造当天的分区目录路径
    partition_dir = os.path.join(data_root.rstrip('/'), f"pt={current_date.strftime('%Y-%m-%d')}")

    # 检查目录是否存在（可选，避免报错）
    if not os.path.exists(partition_dir):
        print(f"Warning: Partition {partition_dir} does not exist, skipping.")
        current_date += timedelta(days=1)
        continue
    parquet_files = []
    # 列出该目录下所有 .parquet 文件
    for f in os.listdir(partition_dir):
        parquet_files.append(
            os.path.join(partition_dir, f))

    if not parquet_files:
        print(f"Warning: No .parquet files in {partition_dir}, skipping.")
        current_date += timedelta(days=1)
        continue

    # 读取当天数据
    try:
        df_day = pd.read_parquet(parquet_files, columns=read_columns)
        df_day = df_day[
            (df_day['cur_remain_hour'].isin(list(range(cur_remain_hour_min, cur_remain_hour_max + 1)))) &
            (df_day['predict_remain_hour'] == 0)
            ].reset_index(drop=True)
        print(f"筛选后数据形状 (cur_remain_hour in [{cur_remain_hour_min}, {cur_remain_hour_max}] AND predict_remain_hour=0): {df_day.shape}")
        print(f"成功读取数据，形状: {df_day.shape}")
        print(f"Loaded {len(df_day)} rows from pt={current_date}")
        # 流式 concat：只保留 df + 当天数据

        df_day[numeric_features] = df_day[numeric_features].astype('float32')
        # 对 occ_cur_htl 也做类型转换（用于后续计算差值比值）
        if 'occ_cur_htl' in df_day.columns:
            df_day['occ_cur_htl'] = df_day['occ_cur_htl'].astype('float32')
        if df.empty:
            df = df_day
        else:
            df = pd.concat([df, df_day], ignore_index=True)
    except Exception as e:
        print(f"Error reading {partition_dir}: {e}")
    current_date += timedelta(days=1)
print(f"Total rows loaded: {len(df)}")
del df_day
gc.collect()


# ==================== 1. 数据预处理（优化：原地操作，减少副本）====================
print("\n" + "="*50)
print("开始数据预处理...")
print("="*50)

# 检查数据是否为空
if df.empty:
    raise ValueError("读取的数据为空，请检查数据源")

# 检查缺失值
print(f"\n原始数据形状: {df.shape}")
missing_mask = df[numeric_features + labels].isnull().any(axis=1)
missing_count = missing_mask.sum()
print(f"缺失值记录数: {missing_count}")

if missing_count > 0:
    # 直接过滤，不创建完整副本
    df = df[~missing_mask].reset_index(drop=True)
    print(f"清理后数据形状: {df.shape}")
    print(f"删除了 {missing_count} 条包含缺失值的记录")

    # 释放掩码
    del missing_mask
    gc.collect()

# 检查清理后是否还有数据
if df.empty:
    raise ValueError("删除缺失值后数据为空，请检查数据质量")


print_memory_usage("预处理后")

# ==================== 2. 特征工程（优化：数据类型优化 + 减少副本）====================
print("\n" + "="*50)
print("开始特征工程...")
print("="*50)

# 在编码之前，先保存原始的bizday用于日期划分
bizday_original = df['bizday'].copy()

# 转换 bizday 为 datetime 类型（供节假日特征计算使用）
df['bizday'] = pd.to_datetime(df['bizday'])

# ==================== 节假日特征 方法B：日历直算 完全移除shift ====================
# 入住当天 = bizday
df["target_is_holiday"] = df["bizday"].dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")
# 入住【前】1天、前2天、前3天
df["target_holiday_before_1d"] = (df["bizday"] - pd.Timedelta(days=1)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")
df["target_holiday_before_2d"] = (df["bizday"] - pd.Timedelta(days=2)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")
df["target_holiday_before_3d"] = (df["bizday"] - pd.Timedelta(days=3)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")

# 入住【后】1天、后2天、后3天
df["target_holiday_after_1d"]  = (df["bizday"] + pd.Timedelta(days=1)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")
df["target_holiday_after_2d"]  = (df["bizday"] + pd.Timedelta(days=2)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")
df["target_holiday_after_3d"]  = (df["bizday"] + pd.Timedelta(days=3)).dt.strftime("%Y-%m-%d").isin(HOLIDAYS_SET).astype("int8")
df["weekday"] = pd.to_datetime(df['bizday']).dt.dayofweek


category_features.extend(['target_is_holiday', 'target_holiday_before_1d', 'target_holiday_before_2d', 'target_holiday_before_3d',
                          'target_holiday_after_1d', 'target_holiday_after_2d', 'target_holiday_after_3d','weekday'])

# 对分类特征进行特殊处理：转为 pandas categorical 类型，支持 XGBoost 原生类别特征
print("\n将分类特征转为 categorical 类型...")
for col in category_features:
    if col in df.columns:
        # 直接转为 categorical，不做 Label Encoding
        df[col] = df[col].astype('category')
        print(f"✓ 转换分类特征: {col} 为 categorical")

# 优化数值特征的数据类型（float64 -> float32，节省50%内存）
print("\n优化数值特征数据类型 (float64 -> float32)...")
for col in numeric_features:
    if col in df.columns:
        original_dtype = df[col].dtype
        df[col] = pd.to_numeric(df[col], errors='coerce').astype(np.float32)

print(f"✓ 数值特征已转换为 float32")

# 删除编码后可能产生的缺失值
final_missing = df[category_features + numeric_features + labels].isnull().any(axis=1)
if final_missing.any():
    df = df[~final_missing].reset_index(drop=True)
    print(f"删除编码后产生的 {final_missing.sum()} 条缺失记录")
    del final_missing
    gc.collect()

print(f"\n编码后数据形状: {df.shape}")

# 准备特征矩阵和目标变量（优化：使用视图而非副本）
feature_columns = category_features + numeric_features
X = df[feature_columns]
y = df[labels[0]]

# 保留用于分组统计的字段
predict_remain_hour = df['predict_remain_hour'].copy()
cur_remain_hour = df['cur_remain_hour'].copy()
occ_cur_htl_series = df['occ_cur_htl'].copy()
bizday_dates = bizday_original.copy()
hotel_id_series = df['hotel_id'].copy()  # 保存hotel_id用于后续分析

print(f"\n特征矩阵形状: {X.shape}")
print(f"目标变量形状: {y.shape}")
print(f"\n特征数据类型分布:")
print(X.dtypes.value_counts())

# 释放原始DataFrame（已经不需要了）
del df, bizday_original
gc.collect()
print_memory_usage("特征工程后")


# ==================== 3. 模型训练（优化：及时释放大对象）====================
print("\n" + "="*50)
print("开始模型训练...")
print("="*50)

# 按bizday日期划分训练集和验证集
print("\n按bizday日期划分训练集和验证集...")
print(f"训练集日期: bizday < {val_date}")
print(f"验证集日期: bizday >= {val_date}")

# 创建日期掩码（bizday是字符串类型，直接比较）
train_mask = bizday_dates < val_date
val_mask = bizday_dates >= val_date

print(f"训练集样本数: {train_mask.sum()}")
print(f"验证集样本数: {val_mask.sum()}")

# 按日期划分数据
X_train = X[train_mask]
X_test = X[val_mask]
y_train = y[train_mask]
y_test = y[val_mask]

# 同时划分用于分组统计的字段
predict_remain_hour_test = predict_remain_hour[val_mask]
cur_remain_hour_test = cur_remain_hour[val_mask]
occ_cur_htl_test = occ_cur_htl_series[val_mask]
bizday_test = bizday_dates[val_mask]  # 保留测试集的bizday用于分组统计
hotel_id_test = hotel_id_series[val_mask]  # 保留测试集的hotel_id用于后续分析

print(f"\n最终训练集大小: {X_train.shape[0]}")
print(f"最终验证集大小: {X_test.shape[0]}")

# 检查数据量
if len(X_train) < 10:
    raise ValueError(f"训练集数据量太少 ({len(X_train)} 条)，无法进行训练")
if len(X_test) < 1:
    raise ValueError(f"验证集数据量太少 ({len(X_test)} 条)，无法进行评估")

# 释放不需要的变量
del X, y, predict_remain_hour, cur_remain_hour, occ_cur_htl_series, hotel_id_series, train_mask, val_mask
# 注意：bizday_dates 已部分保留为 bizday_test，不需要再释放
gc.collect()

# 创建DMatrix（XGBoost的高效数据格式）
print("\n创建DMatrix...")
train_dmatrix = xgb.DMatrix(X_train, label=y_train, feature_names=feature_columns, enable_categorical=True)
test_dmatrix = xgb.DMatrix(X_test, label=y_test, feature_names=feature_columns, enable_categorical=True)

# 释放特征矩阵，但保留y_test用于评估
del X_train, X_test, y_train
# 注意：y_test 需要保留到评估完成后
gc.collect()
print_memory_usage("DMatrix创建后")

# 设置XGBoost参数
params = {
    'objective': 'reg:absoluteerror',
    'eval_metric': ['mae','rmse'],
    'max_depth': 5,
    'learning_rate': 0.1,
    'min_child_weight': 2,
    'subsample': 0.8,
    'colsample_bytree': 0.8,
    'gamma': 0.1,
    'reg_alpha': 0,
    'reg_lambda': 1,
    'random_state': 42,
    'n_jobs': -1,
    'max_bin': 256,
    'tree_method': 'hist',
    'enable_categorical': True
}

# 输出训练参数
print("\n" + "="*70)
print("【XGBoost训练参数】")
print("="*70)
for key, value in params.items():
    print(f"  {key}: {value}")
print(f"  num_boost_round: 1500")
print(f"  early_stopping_rounds: 150")
print("="*70 + "\n")

# 训练模型
print("开始训练...")
evals = [(train_dmatrix, 'train'), (test_dmatrix, 'test')]
model = xgb.train(
    params,
    train_dmatrix,
    num_boost_round=1500,
    evals=evals,
    early_stopping_rounds=150,
    verbose_eval=10
)

# 释放训练DMatrix（保留测试DMatrix用于评估）
del train_dmatrix
gc.collect()
print_memory_usage("训练完成后")


# ==================== 4. 模型评估 ====================
print("\n" + "="*50)
print("模型评估结果:")
print("="*50)
# Access the best_iteration attribute
best_iteration = model.best_iteration
# 在测试集上进行预测
y_pred = model.predict(test_dmatrix, iteration_range=(0, best_iteration))

# 根据if_save_pred参数决定是否保存预测结果
if if_save_pred == 1:
    print("\n保存预测结果到CSV文件...")

    # 创建包含预测结果和关键字段的DataFrame
    results_df = pd.DataFrame({
        "y_true": y_test.values,  # 实际值
        "y_pred": y_pred,         # 预测值
        "bizday": bizday_test.values if hasattr(bizday_test, 'values') else bizday_test,
        "cur_remain_hour": cur_remain_hour_test.values if hasattr(cur_remain_hour_test, 'values') else cur_remain_hour_test,
        "hotel_id": hotel_id_test.values if hasattr(hotel_id_test, 'values') else hotel_id_test,  # 测试集的hotel_id
        "occ_cur_htl": occ_cur_htl_test.values if hasattr(occ_cur_htl_test, 'values') else occ_cur_htl_test  # 当前占用率
    })

    # 生成带时间戳的结果文件名
    results_timestamp = datetime.now().strftime('%Y%m%d_%H%M%S')
    range_tag = f"{cur_remain_hour_min}_{cur_remain_hour_max}h"
    results_path = os.path.join(output_dir, f'prediction_results_{range_tag}_{results_timestamp}.csv')

    results_df.to_csv(results_path, index=False)
    print(f"预测结果已保存到: {results_path}")
else:
    print("if_save_pred=0，跳过保存预测结果")

# 计算整体评估指标
mse = mean_squared_error(y_test, y_pred)
rmse = np.sqrt(mse)
mae = mean_absolute_error(y_test, y_pred)
r2 = r2_score(y_test, y_pred)
# 计算MAPE（避免除零错误）
mask_nonzero = y_test != 0
if mask_nonzero.sum() > 0:
    mape = np.mean(np.abs((y_test[mask_nonzero] - y_pred[mask_nonzero]) / y_test[mask_nonzero])) * 100
else:
    mape = np.nan

print(f"\n【整体评估指标】")
print(f"平均绝对误差 (MAE): {mae:.6f}")
print(f"平均绝对百分比误差 (MAPE): {mape:.2f}%")
print(f"均方误差 (MSE): {mse:.6f}")
print(f"均方根误差 (RMSE): {rmse:.6f}")
print(f"R² 分数: {r2:.6f}")

# ==================== 4.0 OCC >= 0.95 的召回率与准确率 ====================
print("\n" + "="*70)
print("【OCC高负载评估】真实OCC >= 0.95 的召回率与准确率")
print("="*70)

# 计算真实OCC = occ_cur_htl + occ_pickup_label_htl
occ_true = occ_cur_htl_test.values + y_test.values
occ_pred_total = occ_cur_htl_test.values + y_pred

# 真实高负载样本（OCC >= 0.95）
mask_high_occ_true = occ_true >= 0.95
# 预测高负载样本（OCC >= 0.95）
mask_high_occ_pred = occ_pred_total >= 0.95

if mask_high_occ_true.sum() > 0:
    # 召回率：真实高负载中，被正确预测为高负载的比例
    true_positives = (mask_high_occ_true & mask_high_occ_pred).sum()
    recall = true_positives / mask_high_occ_true.sum()

    # 准确率：预测为高负载的样本中，真实也是高负载的比例
    if mask_high_occ_pred.sum() > 0:
        precision = true_positives / mask_high_occ_pred.sum()
    else:
        precision = 0.0

    print(f"\n真实OCC >= 0.95 的样本数: {mask_high_occ_true.sum()}")
    print(f"预测OCC >= 0.95 的样本数: {mask_high_occ_pred.sum()}")
    print(f"正确预测高负载的样本数: {true_positives}")
    print(f"\n召回率 (Recall): {recall:.4f} ({recall*100:.2f}%)")
    print(f"准确率 (Precision): {precision:.4f} ({precision*100:.2f}%)")

    # F1 Score
    if recall + precision > 0:
        f1_score = 2 * (precision * recall) / (precision + recall)
        print(f"F1 Score: {f1_score:.4f}")
else:
    print("\n⚠️  测试集中没有真实OCC >= 0.95 的样本")

# ==================== 4.1 按 predict_remain_hour=0 单独统计 ====================
print("\n" + "="*70)
print("【细分评估】predict_remain_hour = 0 的样本")
print("="*70)

# 筛选 predict_remain_hour = 0 的样本
mask_zero_pred = (predict_remain_hour_test == 0)
if mask_zero_pred.sum() > 0:
    y_test_zero = y_test[mask_zero_pred]
    y_pred_zero = y_pred[mask_zero_pred]
    cur_remain_zero = cur_remain_hour_test[mask_zero_pred]

    mse_zero = mean_squared_error(y_test_zero, y_pred_zero)
    rmse_zero = np.sqrt(mse_zero)
    mae_zero = mean_absolute_error(y_test_zero, y_pred_zero)
    r2_zero = r2_score(y_test_zero, y_pred_zero)
    # 计算MAPE
    mask_nonzero_zero = y_test_zero != 0
    if mask_nonzero_zero.sum() > 0:
        mape_zero = np.mean(np.abs((y_test_zero[mask_nonzero_zero] - y_pred_zero[mask_nonzero_zero]) / y_test_zero[mask_nonzero_zero])) * 100
    else:
        mape_zero = np.nan

    print(f"\n样本数量: {mask_zero_pred.sum()}")
    print(f"平均绝对误差 (MAE): {mae_zero:.6f}")
    print(f"平均绝对百分比误差 (MAPE): {mape_zero:.2f}%")
    print(f"真实值均值: {y_test_zero.mean():.6f}")
    print(f"预测值均值: {y_pred_zero.mean():.6f}")
    print(f"均方误差 (MSE): {mse_zero:.6f}")
    print(f"均方根误差 (RMSE): {rmse_zero:.6f}")
    print(f"R² 分数: {r2_zero:.6f}")


    # 按 bizday + cur_remain_hour 分组统计
    print("\n" + "-"*70)
    print("按 bizday + cur_remain_hour 分组统计 (predict_remain_hour = 0):")
    print("-"*70)

    # 创建临时DataFrame用于分组
    df_zero_pred = pd.DataFrame({
        'y_test': y_test_zero.values if hasattr(y_test_zero, 'values') else y_test_zero,
        'y_pred': y_pred_zero,
        'cur_remain_hour': cur_remain_zero.values if hasattr(cur_remain_zero, 'values') else cur_remain_zero,
        'bizday': bizday_test[mask_zero_pred].values if hasattr(bizday_test[mask_zero_pred], 'values') else bizday_test[mask_zero_pred]
    })

    # 对 cur_remain_hour 进行分箱（每24小时一组）
    df_zero_pred['cur_remain_bin'] = df_zero_pred['cur_remain_hour']

    # 按 bizday + cur_remain_bin 分组统计
    grouped = df_zero_pred.groupby(['cur_remain_bin','bizday']).agg(
        sample_count=('y_test', 'count'),
        mae=('y_test', lambda x: mean_absolute_error(x, df_zero_pred.loc[x.index, 'y_pred'])),
        y_test_mean=('y_test', 'mean'),
        y_pred_mean=('y_pred', 'mean'),
        mse=('y_test', lambda x: mean_squared_error(x, df_zero_pred.loc[x.index, 'y_pred'])),
        rmse=('y_test', lambda x: np.sqrt(mean_squared_error(x, df_zero_pred.loc[x.index, 'y_pred']))),
        r2=('y_test', lambda x: r2_score(x, df_zero_pred.loc[x.index, 'y_pred']) if len(x) > 1 else np.nan)
    ).reset_index()

    # 重命名列
    grouped.rename(columns={'cur_remain_bin': 'cur_remain_hour_range'}, inplace=True)

    # 打印结果
    print(f"\n{'bizday':<12} {'cur_remain_hour':<18} {'样本数':>8} {'MAE':>12} {'真实均值':>10} {'预测均值':>10} {'MSE':>12} {'RMSE':>12}  {'R²':>10}")
    print("-" * 104)

    for _, row in grouped.iterrows():
        range_str = f"{int(row['cur_remain_hour_range']):>4}h"
        print(f"{str(row['bizday']):<12} {range_str:<18} {int(row['sample_count']):>8} {row['mae']:>12.6f} {row['y_test_mean']:>10.4f} {row['y_pred_mean']:>10.4f} {row['mse']:>12.6f} {row['rmse']:>12.6f} {row['r2']:>10.4f}")
else:
    print("\n⚠️  测试集中没有 predict_remain_hour = 0 的样本")

# ==================== 4.2 按 predict_remain_hour != 0 统计 ====================
print("\n" + "="*70)
print("【细分评估】predict_remain_hour != 0 的样本")
print("="*70)

mask_nonzero_pred = (predict_remain_hour_test != 0)
if mask_nonzero_pred.sum() > 0:
    y_test_nonzero = y_test[mask_nonzero_pred]
    y_pred_nonzero = y_pred[mask_nonzero_pred]

    mse_nonzero = mean_squared_error(y_test_nonzero, y_pred_nonzero)
    rmse_nonzero = np.sqrt(mse_nonzero)
    mae_nonzero = mean_absolute_error(y_test_nonzero, y_pred_nonzero)
    r2_nonzero = r2_score(y_test_nonzero, y_pred_nonzero)
    # 计算MAPE
    mask_nonzero_test = y_test_nonzero != 0
    if mask_nonzero_test.sum() > 0:
        mape_nonzero = np.mean(np.abs((y_test_nonzero[mask_nonzero_test] - y_pred_nonzero[mask_nonzero_test]) / y_test_nonzero[mask_nonzero_test])) * 100
    else:
        mape_nonzero = np.nan

    print(f"\n样本数量: {mask_nonzero_pred.sum()}")
    print(f"平均绝对误差 (MAE): {mae_nonzero:.6f}")
    print(f"平均绝对百分比误差 (MAPE): {mape_nonzero:.2f}%")
    print(f"均方误差 (MSE): {mse_nonzero:.6f}")
    print(f"均方根误差 (RMSE): {rmse_nonzero:.6f}")
    print(f"R² 分数: {r2_nonzero:.6f}")
    print(f"真实值均值: {y_test_nonzero.mean():.6f}")
    print(f"预测值均值: {y_pred_nonzero.mean():.6f}")
else:
    print("\n⚠️  测试集中没有 predict_remain_hour != 0 的样本")

# 特征重要性
print("\n" + "="*50)
print("特征重要性 (Top 100):")
print("="*50)
importance = model.get_score(importance_type='gain')
sorted_importance = sorted(importance.items(), key=lambda x: x[1], reverse=True)
for i, (feat, imp) in enumerate(sorted_importance[:100]):
    print(f"{i+1}. {feat}: {imp:.4f}")

# 现在可以安全地释放测试数据
import gc
del test_dmatrix, y_pred, y_test, importance, sorted_importance
gc.collect()


# ==================== 5. 模型保存 ====================
print("\n" + "="*50)
print("保存模型...")
print("="*50)

# 创建输出目录
os.makedirs(output_dir, exist_ok=True)

# 生成带时间戳和范围信息的文件名
timestamp = datetime.now().strftime('%Y%m%d_%H%M%S')
range_tag = f"{cur_remain_hour_min}_{cur_remain_hour_max}h"
model_path = os.path.join(output_dir, f'xgb_model_{range_tag}_{timestamp}.json')
metadata_path = os.path.join(output_dir, f'model_metadata_{range_tag}_{timestamp}.pkl')
encoders_path = os.path.join(output_dir, f'label_encoders_{range_tag}_{timestamp}.pkl')

# 保存模型(JSON格式),并在模型配置中添加 cur_remain_hour 范围信息
# 通过设置模型的 custom_param 来嵌入范围信息
model.set_attr(cur_remain_hour_min=str(cur_remain_hour_min),
               cur_remain_hour_max=str(cur_remain_hour_max),
               best_iteration=str(model.best_iteration))
model.save_model(model_path)
print(f"✓ 模型已保存到: {model_path}")
print(f"  - cur_remain_hour 范围: [{cur_remain_hour_min}, {cur_remain_hour_max}] (已嵌入模型文件)")

# 单独保存标签编码器（用于预测时的特征转换）
# joblib.dump(label_encoders, encoders_path)
# print(f"✓ 标签编码器已保存到: {encoders_path}")

# 保存元数据（优化：不保存完整的编码器对象，只保存必要信息）
metadata = {
    'feature_columns': feature_columns,
    'category_features': category_features,
    'numeric_features': numeric_features,
    'labels': labels,
    'model_params': params,
    'metrics': {
        'mse': float(mse),
        'rmse': float(rmse),
        'mae': float(mae),
        'r2': float(r2)
    },
    'train_date': timestamp,
    'cur_remain_hour_range': {
        'min': cur_remain_hour_min,
        'max': cur_remain_hour_max
    }
}
joblib.dump(metadata, metadata_path)
print(f"✓ 元数据已保存到: {metadata_path}")
print(f"  - cur_remain_hour 范围: [{cur_remain_hour_min}, {cur_remain_hour_max}]")

# 释放模型和编码器（可选，如果后续不需要使用）
# del model, label_encoders
# gc.collect()

print_memory_usage("保存完成后")

print("\n" + "="*50)
print("✅ 训练完成！")
print("="*50)
print(f"\n内存优化总结:")
print(f"  - 数值特征从 float64 优化为 float32（节省约50%内存）")
print(f"  - 及时释放不再使用的中间变量")
print(f"  - 避免不必要的数据副本")
print(f"  - 使用 DMatrix 高效格式进行训练")
