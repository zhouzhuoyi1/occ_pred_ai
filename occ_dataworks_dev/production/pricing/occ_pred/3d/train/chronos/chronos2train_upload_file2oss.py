'''PyODPS 3
请确保不要使用从 MaxCompute下载数据来处理。下载数据操作常包括Table/Instance的open_reader以及 DataFrame的to_pandas方法。
推荐使用 PyODPS DataFrame（从 MaxCompute 表创建）和MaxCompute SQL来处理数据。
更详细的内容可以参考：https://help.aliyun.com/document_detail/90481.html
'''
##@resource_reference{"config.json"}
##@resource_reference{"model.safetensors"}
##@resource_reference{"chronos2_finetune_v3.py"}

today = args['today']

import oss2
from odps import ODPS


FILE_CONFIGS = [
    {
        "local_file": "config.json",
        "oss_path": "price_occ/3docc/3docc_chronos2_train/{today}/chronos2_org/config.json"
    },
    {
        "local_file": "model.safetensors",
        "oss_path": "price_occ/3docc/3docc_chronos2_train/{today}/chronos2_org/model.safetensors"
    },
    {
        "local_file": "chronos2_finetune_v3.py",
        "oss_path": "price_occ/3docc/3docc_chronos2_train/{today}/chronos2_finetune_v3.py"
    }
]


# if '${workspace.algo_space_name}' == 'algo_workspace_dev':
#     FILE_CONFIGS = [
#         {
#             "local_file": "config.json",
#             "oss_path": "price_occ/3docc/3docc_chronos2_train/{today}/chronos2_org/config.json"
#         },
#         {
#             "local_file": "model.safetensors",
#             "oss_path": "price_occ/3docc/3docc_chronos2_train/{today}/chronos2_org/model.safetensors"
#         },
#         {
#             "local_file": "chronos2_finetune_v3.py",
#             "oss_path": "price_occ/3docc/3docc_chronos2_train/{today}/chronos2_finetune_v3.py"
#         }
#     ]
# elif '${workspace.algo_space_name}' == 'algo_workspace_stand':
#     FILE_CONFIGS = [
#         {
#             "local_file": "config.json",
#             "oss_path": "price_occ/3docc/3docc_chronos2_train/{today}/chronos2_org/config.json"
#         },
#         {
#             "local_file": "model.safetensors",
#             "oss_path": "price_occ/3docc/3docc_chronos2_train/{today}/chronos2_org/model.safetensors"
#         },
#         {
#             "local_file": "chronos2_finetune_v3.py",
#             "oss_path": "price_occ/3docc/3docc_chronos2_train/{today}/chronos2_finetune_v3.py"
#         }
#     ]

auth = oss2.Auth('${workspace.oss_access_id}', '${workspace.oss_access_key}')
bucket = oss2.Bucket(auth, 'http://oss-cn-shanghai-internal.aliyuncs.com', '${workspace.algo_bucket}')

for config in FILE_CONFIGS:
    # 1. 读取 DataWorks 资源（如 model.pkl）
    with open(config["local_file"], 'rb') as f:
        upload_file = f.read()

    # print(upload_file)
    
    # 2. 直接上传到 OSS
    oss_path = config["oss_path"].format(today=today)
    bucket.put_object(oss_path, upload_file)