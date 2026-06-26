import os
import pandas as pd
import numpy as np
import re
import argparse
import oss2
from io import BytesIO

from odps import ODPS
from odps.models import Schema, Column, TableSchema

def list_files_in_directory(directory_path):
    """
    读取指定目录下的所有文件路径

    Args:
        directory_path (str): 目录路径

    Returns:
        list: 包含所有文件路径的列表
    """
    file_paths = []

    # 检查目录是否存在
    if not os.path.exists(directory_path):
        print(f"目录不存在: {directory_path}")
        return file_paths

    # 遍历目录及其子目录
    for root, dirs, files in os.walk(directory_path):
        for file in files:
            file_path = os.path.join(root, file)
            file_paths.append(file_path)

    return file_paths


def merge_csv_files_for_date_from_oss(bucket, file_list):
    """
    从OSS读取并合并指定日期的CSV文件

    Args:
        bucket: OSS Bucket对象
        file_list (list): OSS文件路径列表

    Returns:
        pandas.DataFrame: 合并后的DataFrame
    """
    dataframes = []

    for file_path in file_list:
        try:
            # 从OSS读取文件
            obj = bucket.get_object(file_path)
            df = pd.read_csv(BytesIO(obj.read()), dtype={"hotel_id": str})

            # 将指定的列转换为float32格式
            columns_to_convert = ["occ_cur", "occ_0", "pred", "occ_pickup_target", "pred_01", "pred_09"]
            for col in columns_to_convert:
                if col in df.columns:
                    df[col] = df[col].astype(np.float32).round(6)
            dataframes.append(df)
            print(f"已读取文件: {file_path}")
        except Exception as e:
            print(f"读取文件失败 {file_path}: {e}")

    # 合并所有DataFrame
    if dataframes:
        merged_df = pd.concat(dataframes, ignore_index=True)
        return merged_df
    else:
        return pd.DataFrame()  # 返回空DataFrame


def list_oss_files_by_date(bucket, oss_prefix):
    """
    读取指定OSS目录下的所有CSV文件路径，并按日期分组

    Args:
        bucket: OSS Bucket对象
        oss_prefix (str): OSS目录前缀

    Returns:
        dict: 以日期为键，OSS文件路径列表为值的字典
    """
    # 获取目录下所有CSV文件
    csv_files = []
    for obj in oss2.ObjectIterator(bucket, prefix=oss_prefix):
        if obj.key.lower().endswith('.csv'):
            csv_files.append(obj.key)

    # 按日期提取和分组文件
    date_file_groups = {}

    for file_path in csv_files:
        filename = os.path.basename(file_path)

        # 使用正则表达式从文件名中提取日期
        # 支持多种日期格式，如YYYY-MM-DD, YYYYMMDD等
        date_match = re.search(r'(\d{4}-\d{2}-\d{2})|(\d{4}\d{2}\d{2})', filename)

        if date_match:
            # 提取匹配的日期部分
            date_str = date_match.group(0)
            # 统一格式为YYYY-MM-DD
            if '-' not in date_str and len(date_str) == 8:
                date_str = f"{date_str[:4]}-{date_str[4:6]}-{date_str[6:8]}"

            if date_str not in date_file_groups:
                date_file_groups[date_str] = []
            date_file_groups[date_str].append(file_path)

    return date_file_groups


def process_dataframe(df):
    """
    处理DataFrame：分割hotel_hr_key列并重命名列

    Args:
        df (pandas.DataFrame): 输入的DataFrame

    Returns:
        pandas.DataFrame: 处理后的DataFrame
    """
    # 复制DataFrame避免修改原数据
    df_processed = df.copy()

    # 1. 处理hotel_hr_key列，按'_'分割并取index=0的值
    if 'hotel_hr_key' in df_processed.columns:
        df_processed['hotel_hr_key'] = df_processed['hotel_hr_key'].str.split('_').str[0]

    # 2. 重命名列
    rename_mapping = {
        "hotel_hr_key": "hotel_id",
        "occ_cur": "occ_cur_htl",
        "occ_0": "occ_l0d_htl",
        "occ_pickup_target": "occ_rtd_pickup_htl",
        "pred": "occ_rtd_htl_pickup_pred",
        "pred_01": "occ_rtd_htl_pickup_pred_pctile_10",
        "pred_09": "occ_rtd_htl_pickup_pred_pctile_90"
    }

    # 只重命名存在的列
    existing_renames = {k: v for k, v in rename_mapping.items() if k in df_processed.columns}
    df_processed = df_processed.rename(columns=existing_renames)

    # 3. 添加pt字段
    df_processed['pt'] = df_processed['bizday']
    df_processed = df_processed[['hotel_id',
                                 'remain_hr',
                                 'bizday',
                                 'occ_cur_htl',
                                 'occ_l0d_htl',
                                 'occ_rtd_pickup_htl',
                                 'occ_rtd_htl_pickup_pred',
                                 'occ_rtd_htl_pickup_pred_pctile_10',
                                 'occ_rtd_htl_pickup_pred_pctile_90',
                                 'pt']]
    return df_processed


def write_to_odps_table(df,space_name, table_name):
    """
    使用ODPS将DataFrame写入指定表（自动创建表结构）

    Args:
        df (pandas.DataFrame): 要写入的DataFrame
        table_name (str): 目标表名

    Returns:
        bool: 写入成功返回True，否则返回False
    """


    # 连接到ODPS
    o = ODPS(
        os.getenv('access_id'),
        os.getenv('access_key'),
        project=space_name,
        endpoint='https://service.cn-shanghai-vpc.maxcompute.aliyun-inc.com/api',
    )

    # 检查表是否已存在
    table_name_simple = table_name
    if o.exist_table(table_name_simple):
        print(f"表 {table_name} 已存在，将覆盖数据")
        table = o.get_table(table_name_simple)
    else:
        raise Exception(f"表 {table_name} 不存在")
        # # 自动创建表结构
        # print(f"正在创建表 {table_name}")
        #
        # # 根据DataFrame的列和数据类型构建表schema
        # columns = []
        # for col_name in df.columns :
        #     if col_name=='pt':
        #         continue
        #     dtype = df[col_name].dtype
        #     if 'int' in str(dtype):
        #         odps_type = 'int'  # 使用bigint作为整数类型
        #     elif 'float32' in str(dtype) or 'float64' in str(dtype):
        #         odps_type = 'double'  # 使用double作为浮点类型
        #     elif 'datetime' in str(dtype) or 'date' in col_name.lower():
        #         odps_type = 'datetime'
        #     else:
        #         odps_type = 'string'  # 默认使用string类型
        #     columns.append(Column(name=col_name, type=odps_type))
        #
        # schema = TableSchema.from_lists([col.name for col in columns], [col.type for col in columns], ['pt'],['string'])
        # table = o.create_table(table_name_simple, schema, if_not_exists=True)
        # print(f"表 {table_name} 创建成功")

    # 按 pt 分组
    for pt_value, group_df in df.groupby('pt'):
        # 移除 pt 列（写入分区表时不需要分区字段）
        data_to_write = group_df.drop(columns=['pt'])
        print(pt_value)
        # 写入对应分区
        table = o.get_table(table_name_simple)
        table.delete_partition(f'pt={pt_value}', if_exists=True)
        table.create_partition(f'pt={pt_value}', if_not_exists=True)
        o.write_table(table_name, data_to_write, partition=f'pt={pt_value}')
        print(f"已写入分区 pt={pt_value}，共 {len(data_to_write)} 条记录")

    print(f"成功将 {len(df)} 行数据写入表 {table_name}")
    return True


p1d_dt = args['p1d_dt']
oss_prefix = f"price_occ/3docc/3docc_chronos2_train_v0527/{p1d_dt}/outputs_holiday_dev/pred/"
print(oss_prefix)
table_name = "${workspace.algo_space_name}.ads_pricing_hotel_feat_chronos_pred_result_d_v2"
print(table_name)
auth = oss2.Auth('${workspace.oss_access_id}', '${workspace.oss_access_key}')
bucket = oss2.Bucket(auth, 'http://oss-cn-shanghai-internal.aliyuncs.com', '${workspace.algo_bucket}')

# 从OSS读取文件并按日期分组
files_map = list_oss_files_by_date(bucket, oss_prefix)
print(files_map)
for pred_date, files in files_map.items():
    print(f"处理日期: {pred_date}, 文件数: {len(files)}")
    print(files)
    df_temp = merge_csv_files_for_date_from_oss(bucket, files)
    df_processed = process_dataframe(df_temp)
    write_to_odps_table(df_processed, '${workspace.algo_space_name}', table_name)


