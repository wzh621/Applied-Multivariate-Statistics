# 第 1 章数据

在 R 项目根目录运行 `Rscript R/prepare_chapter01.R`，从学生工作簿重建 `students.csv`，再与年鉴转录表 `regions.csv`、`countries.csv` 一起保存为 `chapter01.rda`。Excel 读取需要 R 包 `readxl`。R 和 Python 使用同一套观测。

| 文件 | 原始数据 | 字段 |
| --- | --- | --- |
| `students.csv` | `raw/ch1_01.xlsx` 的 `Sheet1`，30 名学生 | `id` 学号，`height` 身高（cm），`weight` 体重（kg），`sex` 性别编码（1 男，2 女） |
| `regions.csv` | 《中国统计年鉴2025》按地区名称合并的 2024 年 31 个省级地区数据 | `region` 地区，`computers` 城镇居民年末平均每百户计算机拥有量（台/百户），`consumption` 城镇居民人均消费支出（元/人），`gdp` 全地区人均地区生产总值（元/人） |
| `countries.csv` | 《国际统计年鉴2025》口径的 2024 年数据，用于主书表 1-2 的行列结构示例 | `country` 国家，`country_en` 英文名称，`gdp_100m_usd` GDP（现价美元，亿美元），`capital_formation_rate` 资本形成率（%），`population_10k` 年中人口（万人），`energy_per_output` 单位产出能耗（吨标准油/万美元，2021 年购买力平价） |

新版学生工作簿中的 30 条记录逐项匹配讲义。对照该表，旧工作簿 `D1_0` 缺少 D016 的记录，后续记录前移一个编号，旧表第 30 条另列身高 181 cm、体重 75 kg 的观测。旧表的体重均值为 55.73 kg，按新版工作簿重算的体重均值为 55.57 kg，与讲义一致。地区原表去除地区名中的排版空白，剔除全国汇总后按同名地区配对。电脑拥有量保留年鉴的一位小数，两个金额指标均为整数。旧光盘 `raw/CH1.xls` 的 `D2_0` 属于历史版本。

`countries.csv` 由联合国国民经济核算数据库（NAMA）、联合国《世界人口展望 2024》与世界银行世界发展指标（WDI）转录，取数口径与《国际统计年鉴2025》表 3-1、3-7、4-1、7-3 一致。原讲义该表取自《国际统计年鉴2012》的 2009 年数据：GDP 与人口可与联合国同口径数据库回验（哈萨克斯坦 2009 年 GDP 为 1 153.1 亿美元，与讲义一致），资本形成率因数据库修订与讲义存在小幅差异。指标代码、接口地址与逐年核对结果见 [第一章数据来源与核验说明](chapter01-sources.md)。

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

在讲义根目录运行 `Rscript R/prepare_chapter05.R`，由已核验的2025版年鉴2024原始组件构造六项相对量、新标签审核表和 `chapter05.rda`。旧Excel保留，不覆盖新输入；企业和学生为原教学数据，不按年度改数。详细来源及限制见[第五章来源说明](chapter05-sources.md)。

| 数据对象/CSV | 范围与字段 |
| --- | --- |
| students / chapter05_students.csv | 15名学生；id、humanities、science、group；14/15号为待判 |
| enterprise / chapter05_enterprise.csv | 原三类重心和待判企业，四项财务指标 |
| agriculture_inputs / chapter05_agriculture_inputs.csv | 31地区2024年农业及农林牧渔总产值、人口、粮食产量、农作物总播种面积、农机动力、第一产业增加值，均保留官方原表单位 |
| agriculture / chapter05_agriculture.csv | x1农业人均总产值（元/人）、x2农业总产值占比（小数比）、x3全国总播种面积份额（%）、x4粮食千克/乡村居民、x5总播种亩/乡村居民、x6全国农机动力份额（小数比）；group为新定义两端组 |
| label_audit / chapter05_label_audit.csv | 第一产业人均增加值降序前10/后10为1/2，中间11待判，保存原值、排序及组号 |

x5与第六章相同代理使用同一公式。播种不等于耕地存量、生产不等于出售、装备实物份额不等于货币资产比重。标签与特征关联较强，固定特征留一不代表完整筛选流程评估。新筛选只纳入x1，不能继续声称旧四项是本轮筛选结果。



## 第 6 章数据

采用《中国统计年鉴2025》所载2024年31地区资料。按原书框架，九指标案例恢复农业总产值、粮食总产量、化肥和机械总量，其余保留明确标注的相对代理及谷物单产。生产条件/产出规模例恢复真实第一产业就业、机械及原三项产出；投资金额未取得完整地区列，仅以灌溉设施实物规模替代，存量不是投资流量。见[第六章来源与版本对照](chapter06-sources.md)。

教学输入为`chapter06_production.csv`、`chapter06_input_output.csv`及`chapter06.rda`；原始组件为`chapter06_inputs.csv`，就业原图/完整转录保存在`sources/chapter06/`。前三轴累计90.1648%；两组规模首轴Pearson相关0.9429656。相关高不等于效率或因果，85%准则下第二例各需两轴。上轮全相对方案留在统一数据审核档案，不作为现行推荐输入。

## 第 7 章数据

第七章三组地区案例统一更新为《中国统计年鉴2025》所载2024年31地区资料。城镇消费七项、人均经济九项、全体居民收支十项均为相对指标。人均建筑业总产值是建设生产活动代理，不能称固定资产投资；官方人均GDP与其他自构人均量的人口口径差别均已说明。完整原始组件、单位换算、年鉴原图及复用底表见[data/chapter07-sources.md](chapter07-sources.md)。数据为`chapter07_consumption.csv`、`chapter07_economy.csv`、`chapter07_extension2024.csv`及同源`chapter07.rda`，历史2022原表仅保留审核。

2024年消费与经济两案的两因子主轴解均出现共同度大于1，教材如实报告Heywood诊断，仅用合法旋转成分坐标作地区对照；不得把它当作共同因子已被验证。经济权重改用新版旋转平方和比例，并报告等权敏感性，排序不等于发展质量。十项居民收支拓展给出合法主轴法的载荷、特殊方差和独立回归因子得分，R/Python均从同源输入逐步计算。

新增因子命名主例采用lavaan包HolzingerSwineford1939九测验子集的301名学生，真实历史教学数据，不是2024年鉴。`chapter07_cognitive.csv`、`chapter07_cognitive.rda`及总RDA中的`cognitive`同源；原始15列快照、帮助与许可保存在`sources/chapter07/cognitive/`。三因子主轴解用于学习言语理解、视觉空间、限时加工速度的多指标命名，明确x2较低共同度与x9交叉载荷；见[独立来源说明](chapter07-cognitive-sources.md)。原地区三案保留为命名与模型诊断边界，不将不适定解或单指标方向包装为清晰潜因子。

## 第 8 章数据 · 偏最小二乘路径建模

`pls_data.rda` 保存银行客户（`satisfaction`）和西甲球队（`spainfoot`）的案例指标，分别取自 R 包 `plspm` 的同名数据集。Python 使用同源的 `pls_bank.csv` 和 `pls_football.csv`。银行数据中，250 行代表客户，imag、sat、loy 三组各含三个题项。球队数据中，20 行代表球队，GCH、GCA 为主客场失球数，在实验中取相反数。八人例题的六列评分直接列在章内。

## 第 9 章数据

对应分析保留历史文件编号chapter08。食品采用《中国统计年鉴2025》表6-9的2019—2024城镇人均九类消费量，2018—2024原始组件完整保留；2026-12-16复读63格一致，重新读取官方图SHA也相同。其余电影/匿名/行业学历/收入表保留固定教学或历史轮廓身份，不冒称最新调查。见[来源与复核](chapter08-sources.md)及[字段字典](chapter08_dictionary.md)。

主书和R/Python讲义同步展示输入、轮廓、2019/2024数量与质量份额、轴贡献和二维cos²。食品总惯量0.002580975，二维93.4247%；整体比例高不代表每点充分，也不意味着结构变化很大。质量合计不是样本人数。CSV/RDA从同一组件生成，编者于2026-12-17授权同步代码讲义。

## 第 10 章数据

`chapter09.rda`和三份CSV为第十章现行输入（文件沿用旧编号）。[完整数据字典](chapter09_dictionary.md)及[原表和转换说明](chapter09-sources.md)均提供。工业为2024年31地区，6项经营规模/成本与利润收入；农业为2024年31地区，相对生产条件与农业产值、农村经营净收入、谷物单产。原经营耕地改为每乡村居民总播种面积，肥/机仍按播种公顷折算。

第三案改为2024年四行业投资同比增速与行业增加值占GDP构成的关联，不能视为旧2010绝对投资额的等价更新。北京、河北、河南、海南、宁夏建筑投资增速留空，完整案例26地区，不将空白填0。所有原始组件/截图保存在sources/chapter09，旧数据保存在审核包。

在讲义根目录运行`Rscript R/prepare_chapter09.R`重建CSV/RDA，再运行`Rscript R/build_chapter09.R`生成主书表图。R/Python都显示相对量构造、数字结果及典型得分图。


## 第 11 章数据

手算例的数据在章内完整列出。鸢尾花实验采用 R 随附的 `datasets::iris`，共 150 朵、3 个品种，每个品种 50 朵。四个测量变量依次是萼片长、萼片宽、花瓣长、花瓣宽（厘米），`Species` 是品种。R 使用的 `chapter11.rda` 保存数据框 `flowers`，可用 `flowers <- datasets::iris; save(flowers, file = "data/chapter11.rda")` 重建。供 Python 读取的 `chapter11_iris.csv` 可在项目根目录用 `write.csv(datasets::iris, "data/chapter11_iris.csv", row.names = FALSE)` 重建。两种语言保留原表行序，按章内给定的品种内序号划分训练、验证和测试集。[R 数据说明](https://stat.ethz.ch/R-manual/R-devel/library/datasets/html/iris.html)

### 第 11 章双协变量交互实验

`chapter11_interactions.rda` 保存 `interaction_data`，同源 CSV 为 `chapter11_interactions.csv`。这是为展示交互设计的 1000 行模拟数据，随机种子 20261206，前600行训练、中间200行验证、最后200行测试。x1、x2 和 noise 是独立的 U(-1,1) 变量。mean_y 为 1.5*x1+2*x1*x2+sin(pi*x2)，y 加上标准差0.25的正态误差。true_p 是 plogis(x1+4*x1*x2)，class_y 按该概率生成。noise 只用于额外的变量重要性实验。章内给出完整重建代码。
