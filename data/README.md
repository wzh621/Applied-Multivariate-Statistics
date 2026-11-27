# 第一章配套数据

R 从 chapter01.rda 读取 students 和 regions 两张表。Python 从同源的 UTF-8 CSV 读取。

| 文件 | 案例与来源 | 字段 |
| --- | --- | --- |
| students.csv | 教材配套工作簿 ch1_01.xlsx 的 Sheet1，30 条记录 | 案例编号 id、身高 height（厘米）、体重 weight（千克）、性别编码 sex（1 男、2 女） |
| regions.csv | 教材配套工作簿 CH1.xls 的 D2_0，31 条记录。原稿标注来源为《中国统计年鉴2011》 | 地区 region、每百户家用电脑台数 computers、城镇人均消费支出 consumption（元）、人均地区生产总值 gdp（元） |

工作簿中的地区名称空白已清理，其余数值沿用案例底稿。四分位数采用 R 的 type = 2。
