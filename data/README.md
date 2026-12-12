# 第 1 章数据

在 R 项目根目录运行 `Rscript R/prepare_chapter01.R`，从学生工作簿重建 `students.csv`，再与国内年鉴转录表 `regions.csv`、国际数据库整理表 `countries.csv` 一起保存为 `chapter01.rda`。Excel 读取需要 R 包 `readxl`。R 和 Python 使用同一套观测。

| 文件 | 原始数据 | 字段 |
| --- | --- | --- |
| `students.csv` | `raw/ch1_01.xlsx` 的 `Sheet1`，30 名学生 | `id` 学号，`height` 身高（cm），`weight` 体重（kg），`sex` 性别编码（1 男，2 女） |
| `regions.csv` | 《中国统计年鉴2025》按地区名称合并的 2024 年 31 个省级地区数据 | `region` 地区，`computers` 城镇居民年末平均每百户计算机拥有量（台/百户），`consumption` 城镇居民人均消费支出（元/人），`gdp` 全地区人均地区生产总值（元/人） |
| `countries.csv` | 联合国和世界银行数据库提取并换算的 2024 年数据，用于国家数据表的行列结构示例 | `country` 国家，`country_en` 英文名称，`gdp_100m_usd` GDP（现价美元，亿美元），`capital_formation_rate` 资本形成率（%），`population_10k` 年中人口（万人），`energy_per_output` 单位产出能耗（吨标准油/万美元，2021 年购买力平价） |

新版学生工作簿中的 30 条记录逐项匹配讲义。对照该表，旧工作簿 `D1_0` 缺少 D016 的记录，后续记录前移一个编号，旧表第 30 条另列身高 181 cm、体重 75 kg 的观测。旧表的体重均值为 55.73 kg，按新版工作簿重算的体重均值为 55.57 kg，与讲义一致。地区原表去除地区名中的排版空白，剔除全国汇总后按同名地区配对。计算机拥有量保留年鉴的一位小数，两个金额指标均为整数。旧光盘 `raw/CH1.xls` 的 `D2_0` 属于历史版本。

`countries.csv` 的 GDP、资本形成率和人口根据联合国国民经济核算数据库（NAMA）的基础序列整理，单位产出能耗由世界银行世界发展指标（WDI）换算。《国际统计年鉴》的相应主题用于选取指标。按美元原数除以一亿，印度和日本的 2024 年 GDP 分别约为 39 522 亿美元和 40 262 亿美元。交接副本这两项多一位，已按官方数据库校正。三张学习表的原始出处、选列、单位换算与核对示例见[第一章数据来源说明](chapter01-sources.md)。

## 第 2 章数据

在讲义项目根目录运行 `Rscript R/prepare_chapter02.R`，由以下已核对CSV重建 `chapter02.rda`（包含 `income`、`agriculture`、`agriculture_inputs`、`matrix_data`）。本次更新采用《中国统计年鉴2025》所载2024年数据，核对日期为2026年12月11日。原表证据、替代指标口径与核验值见[第二章数据来源说明](chapter02-sources.md)。

| 文件 | 原始来源与观测 | 字段 |
| --- | --- | --- |
| chapter02_income.csv | 年鉴表3-9、6-24、6-30，保留原20地区 | region 地区，gdp 人均地区生产总值，urban_income 城镇居民人均可支配收入，rural_income 农村居民人均可支配收入；单位均为元 |
| chapter02_agriculture.csv | 由同年原表组件构造，31地区 | grain_per_rural_resident 粮食千克/乡村居民，small_tractors_per_100_rural 小型拖拉机台/百名乡村居民，irrigated_ha_per_rural_resident 灌溉公顷/乡村居民，grain_yield 谷物单产（千克/公顷）；region为地区 |
| chapter02_agriculture_inputs.csv | 2025版年鉴表2-7、12-4、12-5、12-10、12-11的2024值，只作相对量构造输入 | rural_population_10k 乡村人口万人，grain_output_10k_t 粮食万吨，small_tractor_10k 小型拖拉机万台，irrigated_area_thousand_ha 灌溉千公顷，grain_yield 谷物单产千克/公顷 |
| chapter02_matrix.csv | 旧CH2.xls的D1_0，10行4列，不作更新 | X1、X2、X3、Y，用于基础矩阵转换示范 |

农业四项均为相对指标，前三项按乡村常住人口折算，尽量保留原例生产、装备和生产条件存量的主题，但不能视为与历史住户指标等价；三个比值共享分母的影响须结合正文解释。所有年鉴值保留原公布精度，不为凑齐全国汇总调整省级数。

## 第 3 章数据

从讲义根目录运行 `Rscript R/prepare_chapter03.R` 重建RDA，再运行 `Rscript R/build_chapter03.R` 生成主书结果。输入为已核对CSV与土地原始组件，不再由旧Excel覆盖。完整来源和口径见[第三章来源说明](chapter03-sources.md)。

| 对象 | 年份与来源 | 变量与范围 |
| --- | --- | --- |
| municipal | 2024，2025年鉴3-9 | 4直辖市三产业增加值，亿元；原例为规模比较，保留总量 |
| countries | 2025参考年，UNDP HDR2026与世界银行 | 原五国；寿命、成人平均受教育年限、人均GDP现价美元。教育含最近可用年份和更新值，不全是2025实测 |
| partial_data | 原教学算例 | 5行x,y,z，不按现状年更新 |
| land | 2023土地面积与同年乡村人口 | 原27地区（不含北京、天津、上海、西藏）；cropland、forestland、orchard为亩/乡村居民，非住户经营量 |
| land_reference | 全国2023同口径比值 | 固定教学参照(4.0443019,8.9212484,0.6166950)；不等同地区等权平均 |
| east_west | 2024，2025年鉴3-9 | 原7东部/5西部，人均GDP与三产占比；检验只取GDP及前两占比 |
| food | 2024，2025年鉴6-30、6-34 | 原28地区及20/8分组，农村可支配收入和9种人均食品；x10奶类替旧酒类，x5猪牛羊肉三项之和 |

## 第 4 章数据

在讲义项目根目录运行 `Rscript R/prepare_chapter04.R`，从已核验的2025版年鉴2024年资料构造相对指标，保存 `chapter04.rda`。历史工作簿不再作为新版输入。详细原表、单位、区域权重及解释边界见[第四章来源说明](chapter04-sources.md)。

| 数据框/CSV | 来源与观察范围 | 字段与单位 |
| --- | --- | --- |
| consumption / chapter04_consumption.csv | 表6-28省级城镇食品人均量按表2-7城镇人口加权，构造东、中、西、东北四区域教学近似值 | region、region_en为标签；vegetables、vegetable_oil、pork、beef_mutton、eggs、milk、fruit、grain依次为蔬菜及食用菌、植物油、猪肉、牛羊肉、蛋类、奶类、鲜瓜果、粮食（原粮），均千克/人 |
| consumption_inputs / chapter04_consumption_inputs.csv | 31地区表6-28原表食品值及同年城镇人口 | macro_region为大区；urban_population_10k为城镇万人数；牛肉beef与羊肉mutton保留原列，合并后参与分析 |
| industry / chapter04_industry.csv | 表3-9，31地区 | region地区；primary、secondary、tertiary为三产构成（%），gdp为人均地区GDP（元，当年价格、初步核算数） |
| agriculture / chapter04_agriculture.csv | 表12-3四项产值除含专业及辅助性活动的总产值 | farming、forestry、livestock、fishery为四项百分比，四项之和不强制100% |
| agriculture_inputs / chapter04_agriculture_inputs.csv | 表12-3原表当年价格亿元数，仅作相对量分子分母 | total、farming、forestry、livestock、fishery、services为总产值及五个组成 |
| toy_points / chapter04_toy_points.csv | 原L4.docx六点手算例，未更新 | point点名，x、y坐标 |

四区域食品值是教学加权重构，非官方住户调查直接发布的大区均值；旧煤炭项改为粮食后只讨论食品组合，购买与消费口径也不等价。农业四个比重共用含专业及辅助性活动的总产值分母，不把总量放入聚类，也不为凑齐100%改动比例。完整官方图片保存在 `sources/chapter04/`。

## 第 5 章数据

在项目根目录运行 `Rscript R/prepare_chapter05.R`。脚本依赖 readxl 和 dplyr，从 `raw/CH5.xls` 和经核对的企业转录表重建 `chapter05.rda`。Python 使用同源的 UTF-8 CSV。

| 数据框 | 来源 | 字段与单位 |
| --- | --- | --- |
| enterprise | L5.docx 例 5.1 的表格截图 | 3 类中心及 1 个待判企业。profile 表示记录类型；x1 资产负债率（%），x2 流动比率，x3 净资产收益率（%），x4 净利润增长率（%）。 |
| students | CH5.xls 的 D1_0 | 15 名学生。id 序号，humanities、science 为文、理科平均成绩（分）。group 中 1、2 为偏文科、偏理科，14、15 号为空。 |
| agriculture | CH5.xls 的 D2_0 | 31 个地区。region 地区名；x1 人均农业产值（元/人），x2 农业比重（小数），x3 耕地面积比重（%），x4 人均粮食出售量（千克/人），x5 人均经营耕地面积（亩/人），x6 农业固资比重（小数）。group 中 1、2 为原稿较高、较低组，各 10 地；另 11 地为空。 |

地区名称去除空白，数值和组标签保留。农业稿注明来源为《中国统计年鉴 2011》，年鉴原页未单独核验。x5 与第三章同名指标的 27 个重叠地区逐项不一致，列配对与口径待核。

## 第 6 章数据

在项目根目录运行 `Rscript R/prepare_chapter06.R`，用两份 UTF-8 CSV 生成 `chapter06.rda`。两份 CSV 均按 L6.docx 内嵌原数据表逐项转录，各 31 个地区，保留原表精度。CH6.xls 的两张表均为其他分析设计。手稿注明《中国统计年鉴 2011》，年鉴原页与观测年份未单独核验。

| 数据框 | 来源与字段 |
| --- | --- |
| production | L6.docx 原例 6-1 的农业生产水平指标。region 地区；x1 农业总产值（亿元），x2 人均粮食出售量（千克/人），x3 小型和手扶式拖拉机拥有量（台/百户），x4 户均生产性固定资产原值（元/户），x5 粮食总产量（万吨），x6 化肥施用量（万吨），x7 农用机械总动力（万千瓦），x8 单位面积谷物产量（千克/公顷），x9 人均经营耕地面积（亩/人）。 |
| input_output | L6.docx 原表 6-2。region 地区；y1 粮食产量（万吨），y2 农业总产值（亿元），y3 第一产业生产总值（亿元），x1 农林牧渔业固定资产投资（亿元），x2 农用机械总动力（万千瓦），x3 第一产业就业人数（万人）。 |

x6 的单位据 CH6.xls D2_0 对应列改为万吨，同地区 31 个值仅有刊印舍入差。x8 据 CH2.xls D2_0 同地区完全相同的 31 个值采用千克/公顷。两案例同名列编号仅在各自数据框内有效。

## 第 7 章数据

`chapter07.rda` 含以下三个数据框。Python 使用同源 UTF-8 CSV，每案 31 个地区。前两张表逐项转录自 L7.docx，亦同《讲义7.docx》对应表。CH7.xls 的两张表属于其他农业分析设计。历史案例按原讲义标注《中国统计年鉴 2011》，未单独核验原页。

| 数据框 | 字段及来源 |
| --- | --- |
| consumption | 2010 年城镇居民家庭人均全年消费支出。region 为地区，x1 至 x7 依次为肉禽及制品、水产品、服装、鞋类、住房、交通和通信（元/人）。 |
| economy | 地区经济和居民收支。region 为地区；x1 地区生产总值、x2 全社会固定资产投资、x7 农林牧渔业总产值、x8 工业增加值、x9 社会消费品零售总额（亿元）；x3 城镇居民人均可支配收入、x4 城镇居民人均消费性支出、x5 农民人均纯收入、x6 农民人均生活消费支出（元/人）。 |
| extension2022 | 《讲义7.docx》2022 年补充案例，与 O_book/ch7-R1.csv 的 GB18030 文件核对。region 为地区，x1 至 x7 为人均食品、衣着、居住、生活用品及服务、交通通信、教育文化娱乐、医疗保健支出，x8 至 x10 为人均工资性、经营净、财产净收入。单位为元/人。 |

## 第 8 章数据 · 偏最小二乘路径建模

`pls_data.rda` 保存银行客户（`satisfaction`）和西甲球队（`spainfoot`）的案例指标，分别取自 R 包 `plspm` 的同名数据集。Python 使用同源的 `pls_bank.csv` 和 `pls_football.csv`。银行数据中，250 行代表客户，imag、sat、loy 三组各含三个题项。球队数据中，20 行代表球队，GCH、GCA 为主客场失球数，在实验中取相反数。八人例题的六列评分直接列在章内。

## 第 9 章数据

`chapter08.rda` 包含电影、匿名分组、行业学历、人口特征收入及年份商品购买量五个数据框。Python 读取同源 CSV。原稿表与旧输出的差异、编码、字段及重建方法见[对应分析数据字典](chapter08_dictionary.md)。

## 第 10 章数据

`chapter09.rda` 包含规上工业、农业投入产出、行业投资与产值三个数据框，各有 31 个地区。Python 读取三份同源 CSV。各组字段、单位、年鉴来源和数据重建方法见[典型相关分析数据字典](chapter09_dictionary.md)。

## 第 11 章数据

手算例的数据在章内完整列出。鸢尾花实验采用 R 随附的 `datasets::iris`，共 150 朵、3 个品种，每个品种 50 朵。四个测量变量依次是萼片长、萼片宽、花瓣长、花瓣宽（厘米），`Species` 是品种。R 使用的 `chapter11.rda` 保存数据框 `flowers`，可用 `flowers <- datasets::iris; save(flowers, file = "data/chapter11.rda")` 重建。供 Python 读取的 `chapter11_iris.csv` 可在项目根目录用 `write.csv(datasets::iris, "data/chapter11_iris.csv", row.names = FALSE)` 重建。两种语言保留原表行序，按章内给定的品种内序号划分训练、验证和测试集。[R 数据说明](https://stat.ethz.ch/R-manual/R-devel/library/datasets/html/iris.html)

### 第 11 章双协变量交互实验

`chapter11_interactions.rda` 保存 `interaction_data`，同源 CSV 为 `chapter11_interactions.csv`。这是为展示交互设计的 1000 行模拟数据，随机种子 20261206，前600行训练、中间200行验证、最后200行测试。x1、x2 和 noise 是独立的 U(-1,1) 变量。mean_y 为 1.5*x1+2*x1*x2+sin(pi*x2)，y 加上标准差0.25的正态误差。true_p 是 plogis(x1+4*x1*x2)，class_y 按该概率生成。noise 只用于额外的变量重要性实验。章内给出完整重建代码。
