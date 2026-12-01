# 第一章配套数据

R 从 chapter01.rda 读取 students 和 regions 两张表。Python 从同源的 UTF-8 CSV 读取。

| 文件 | 案例与来源 | 字段 |
| --- | --- | --- |
| students.csv | 教材配套工作簿 ch1_01.xlsx 的 Sheet1，30 条记录 | 案例编号 id、身高 height（厘米）、体重 weight（千克）、性别编码 sex（1 男、2 女） |
| regions.csv | 教材配套工作簿 CH1.xls 的 D2_0，31 条记录。原稿标注来源为《中国统计年鉴2011》 | 地区 region、每百户家用电脑台数 computers、城镇人均消费支出 consumption（元）、人均地区生产总值 gdp（元） |

工作簿中的地区名称空白已清理，其余数值沿用案例底稿。四分位数采用 R 的 type = 2。

## 第二章配套数据

chapter02.rda 包含 income、agriculture 和 matrix_data，Python 读取对应的 chapter02_*.csv。收入表为第二章手稿例 2.1 的 20 条地区记录。农业表为配套工作簿 CH2.xls 的 D2_0，共 31 个地区，原稿标注来源为《中国统计年鉴2011》。数值矩阵取自同一工作簿的 D1_0，对应原稿例 2-2。各列的用法见第二章代码讲义。

## 第三章配套数据

chapter03.rda 与六份 chapter03_*.csv 同源。直辖市产业产值与东、西部地区指标取自第三章手稿内嵌表。五国指标、五行偏相关数据、土地经营面积、收入与食品消费均来自配套工作簿 CH3.xls 的对应工作表。土地经营例按手稿表保留 27 个地区。字段与计算口径见第三章代码讲义。

## 第四章配套数据

`chapter04.rda` 包含 consumption、industry、agriculture、toy_points，Python 读取对应的四份 `chapter04_*.csv`。前三组分别取自 CH4.xls 的 D1_0、D2_0、D3_0，依次为四地区八种商品购买量、31 地区产业比重和人均 GDP、31 地区农林牧渔产值比重。六点算例取自第四章手稿。字段、预处理和分组口径见第四章代码讲义。

## 第五章配套数据

`chapter05.rda` 包含 enterprise、students、agriculture 三个数据框，Python 读取对应的三份 `chapter05_*.csv`。企业案例取自手稿例 5.1 的重心表，学生和农业案例分别取自 CH5.xls 的 D1_0 与 D2_0。学生第 14、15 号和待判的 11 个地区保留空白组号。列口径和模型限制见第五章实验。

## 第六章配套数据

`chapter06.rda` 包含 production 与 input_output，Python 读取对应的两份 `chapter06_*.csv`。数据分别转录自 L6.docx 原例 6-1 和原表 6-2，各 31 个地区，保留原表精度。化肥施用量采用万吨，谷物单产采用千克/公顷，单位核对与完整字段见第六章实验。

## 第七章配套数据

`chapter07.rda` 包含 consumption、economy、extension2022，Python 读取三份同源 `chapter07_*.csv`。前两份取自 L7.docx 的两张历史案例原表。2022 年拓展用《讲义7.docx》和 ch7-R1.csv 核对过的 31 地区表。列字典和分析口径见第七章实验。

## 第 8 章数据

第八章 R 实验读取 `chapter08.rda`，Python 实验使用同源 CSV。各表来源、字段和数据重建方法见 [第八章数据字典](chapter08_dictionary.md)。

## 第 9 章数据

`chapter09.rda` 包含规上工业、农业投入产出、行业投资与产值三个数据框，各有 31 个地区。Python 读取三份同源 CSV。各组字段、单位、年鉴来源和数据重建方法见[第九章数据字典](chapter09_dictionary.md)。
