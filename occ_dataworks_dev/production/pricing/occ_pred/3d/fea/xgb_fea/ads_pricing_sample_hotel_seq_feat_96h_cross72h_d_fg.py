'''PyODPS 3
请确保不要使用从 MaxCompute下载数据来处理。下载数据操作常包括Table/Instance的open_reader以及 DataFrame的to_pandas方法。
推荐使用 PyODPS DataFrame（从 MaxCompute 表创建）和MaxCompute SQL来处理数据。
更详细的内容可以参考：https://help.aliyun.com/document_detail/90481.html
'''

from pyfg101 import run_on_odps
fg_task = run_on_odps.FgTask(
  'ads_pricing_sample_hotel_seq_feat_96h_cross72h_d',
  'ads_pricing_sample_hotel_seq_feat_96h_cross72h_d_fg',
  'price_pred_occ_3d_xgb_train.json',
  args['bizday'],
  force_delete_output_table=False,
  force_update_resource=False,
  output_merged_str=False,
)
#fg_task.add_sql_setting('odps.stage.mapper.split.size', 64)
fg_task.run(o)
