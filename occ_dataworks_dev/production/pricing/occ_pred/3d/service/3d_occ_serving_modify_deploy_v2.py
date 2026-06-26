# -*- coding: utf-8 -*-
# This file is auto-generated, don't edit it. Thanks.
# 在 PyODPS 节点开头添加
import sys
import subprocess
# 安装指定的包
subprocess.check_call([sys.executable, "-m", "pip", "install", "alibabacloud_eas20210701"])
import os
import json
import ast
from typing import List
from pprint import pprint
from odps.accounts import StsAccount
from alibabacloud_eas20210701.client import Client as eas20210701Client
from alibabacloud_credentials.client import Client as CredentialClient
from alibabacloud_tea_openapi import models as open_api_models
from alibabacloud_tea_util import models as util_models
from alibabacloud_tea_util.client import Client as UtilClient
import time
import oss2



# print("*"*100)
# print(o.account.access_id)
# print(o.account.secret_access_key)
# print(o.account.sts_token)
# print("*"*100)

class getServiceConfig:
    def __init__(self):
        pass

    @staticmethod
    def create_client() -> eas20210701Client:
        """
        使用凭据初始化账号Client
        @return: Client
        @throws Exception
        """
        # 工程代码建议使用更安全的无AK方式，凭据配置方式请参见：https://help.aliyun.com/document_detail/378659.html。
        credential = CredentialClient()
        config = open_api_models.Config(
            credential=credential,
            access_key_id=o.account.access_id,
            access_key_secret=o.account.secret_access_key
        )
        # Endpoint 请参考 https://api.aliyun.com/product/eas
        # config.endpoint = 'pai-eas.cn-shanghai.aliyuncs.com'
        config.endpoint = 'pai-eas-manage-vpc.cn-shanghai.aliyuncs.com'
        return eas20210701Client(config)

    @staticmethod
    def main(service_name):
        client = getServiceConfig.create_client()
        runtime = util_models.RuntimeOptions()
        headers = {
            "x-acs-security-token":o.account.sts_token
            }
        resp = client.describe_service_with_options('cn-shanghai', service_name , headers, runtime)
        response_body = json.dumps(resp, default=str, indent=2)
        response_body_json=ast.literal_eval(response_body.strip('"'))
        # print(response_body_json['body']['ServiceConfig'])
        service_config_str = response_body_json['body']['ServiceConfig'].replace('\\n',"").strip()
        # .replace("true","True").replace("flase","False")
        # print(service_config_str)
        # print(type(service_config_str))
        service_config = json.loads(service_config_str)

        return service_config


if __name__ == '__main__':
    bucket = '${workspace.algo_bucket}' # 'hz-algo-bucket' 'hz-algo-bucket-dev'
    
    if '${workspace.algo_space_name}' == 'algo_workspace_dev':
        service_name = f'{args['service_name']}_prepub' # 'occ_serving_3d_prepub'  ## 定值
    elif '${workspace.algo_space_name}' == 'algo_workspace_stand':
        service_name = args['service_name'] # 'occ_serving_3d'  ## 定值

    bucket='hz-algo-bucket'
    service_name = f'{args['service_name']}'  ## 定值

    service_date = f'{args['service_date_dt']}'  # 不每天动变，通常为定值

    print("#"*50)
    print("service_name",service_name)
    print("service_date",service_date)
    print("bucket",bucket)
    print("#"*50)

    # 从文件读取模型最新可更新日期
    auth = oss2.Auth('${workspace.oss_access_id}', '${workspace.oss_access_key}')
    bucket_class = oss2.Bucket(auth, 'http://oss-cn-shanghai-internal.aliyuncs.com', bucket)
    obj = bucket_class.get_object(f'price_occ/3docc/3docc_xgb_train/online_dt.txt')
    # 读取整个对象内容
    content = obj.read().decode('utf-8')

    # 获取最后一行
    lines = content.splitlines()
    if lines:
        last_line = lines[-1]
        print(f"最后一行: {last_line}")
    else:
        print("文件为空")
        raise ValueError("模型日期为空")

    # chronos_date = last_line
    # xgboost_date = last_line

    chronos_date = "20260511"
    xgboost_date = "20260511"

    sts_token = None
    if isinstance(o.account, StsAccount):
        sts_token = o.account.sts_token

    config = getServiceConfig.main(service_name)
    print("更新前:\n")
    pprint(config)
    
    config["model_path"]= f"{int(time.time())}"

    # 修改模型日期
    for storage_item in config["storage"]:
        if storage_item["mount_path"] == "/mnt/data/services/":
            storage_item["oss"]["path"] = f"oss://{bucket}/price_v2/occ/service/{service_date}/"
        if storage_item["mount_path"] == "/mnt/data/chronos/":
            storage_item["oss"]["path"] = f"oss://{bucket}/price_v2/occ/model/chronos/{chronos_date}/chronos_finetune/"
        if storage_item["mount_path"] == "/mnt/data/xgboost/":
            storage_item["oss"]["path"] = f"oss://{bucket}/price_v2/occ/model/xgboost/{xgboost_date}/"
    print("更新后:")
    pprint(config)

    with open('echo.json', 'w') as output_file:
        json.dump(config, output_file)


    sh_command = f'/home/admin/usertools/tools/eascmd64 -i {o.account.access_id} -k {o.account.secret_access_key} -t {sts_token} -e pai-eas-manage-vpc.cn-shanghai.aliyuncs.com modify {service_name} -s echo.json'
    try:
        subprocess.check_call(sh_command, shell=True)
    except subprocess.CalledProcessError as e:
        raise RuntimeError(
            f"命令失败，返回码: {e.returncode}"
        ) from e