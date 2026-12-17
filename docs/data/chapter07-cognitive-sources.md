# 第七章九项认知测验：来源、变量和命名依据

核对日期：2026-12-14。**本例是1939年研究的真实经典教学数据，不是2024年地区年鉴数据**，两类样本不拼接。它专门用来学习“共同因子怎样根据多个测量的共同内容获得名称”。现期地区三案另外承担交叉载荷、不适定与单指标主导的诊断任务。

## 数据从何而来

直接读取本地`lavaan` 0.7-2包中的`HolzingerSwineford1939`对象，原对象301行、15列，包含Pasteur和Grant-White两所学校七、八年级学生的测验资料。原研究有26测验，包内为文献常用的九测验子集。本例使用两校全部301人，不误写成只取单校时的145人；九测验无缺失，不删学生、学校或指标来改善分组。

包项目：[lavaan](https://lavaan.ugent.be/)，[包文档](https://search.r-project.org/CRAN/refmans/lavaan/html/HolzingerSwineford1939.html)。其官网CFA教程也使用这份数据，本例只使用原始数据，**没有预先把载荷固定为零，也没有复制CFA模型进行“探索”**。

原始文献：Holzinger, K., & Swineford, F. (1939). *A study in factor analysis: The stability of a bifactor solution*. Supplementary Educational Monograph, No. 48. Chicago: University of Chicago Press.

包帮助注明，早期数据由现已失效的Missouri大学Stata链接转成R对象；本轮核对的是包内对象，没有声称重取原始1939年调查档案或访问失效链接。包许可元数据为GPL (>= 2)，未见数据单列许可，附包DESCRIPTION和GPL-2文本保留来源，不推定原著扫描件的使用权。

## 文件与原件

- [教学CSV](chapter07_cognitive.csv)、[教学RDA](chapter07_cognitive.rda)：301×10，首列`student_id`后为`x1`至`x9`；id值保持包内原值，仅列名改为student_id，不要求编号连续。
- `chapter07.rda`中也包含`cognitive`对象；地区数据对象不改变。
- [完整15列对象快照](sources/chapter07/cognitive/HolzingerSwineford1939-original.csv)：保留id、sex、ageyr、agemo、school、grade及九测验，背景列不参与模型。
- [原Rd帮助](sources/chapter07/cognitive/HolzingerSwineford1939.Rd)、[UTF-8可读帮助](sources/chapter07/cognitive/HolzingerSwineford1939-doc.txt)、[包版本元数据](sources/chapter07/cognitive/lavaan-DESCRIPTION)、[许可文本](sources/chapter07/cognitive/GPL-2.txt)。可读帮助仅清除了终端加粗/下划线退格字符，未改变内容。
- [逐变量载荷证据](sources/chapter07/cognitive/cognitive-naming-evidence.csv)、[二/三因子对照](sources/chapter07/cognitive/two-three-factor-comparison.csv)。这些是本书复算表，不是新的调查数据。

## 变量字典

各列为原量尺测验分数，不冒称统一满分、百分比、智商或现代常模；原小数保持不变。分析前按样本标准差n−1逐列标准化。

|字段|包帮助原名|中文说明|
|---|---|---|
|x1|Visual perception|视觉知觉|
|x2|Cubes|立方体测验|
|x3|Lozenges|菱形图形测验|
|x4|Paragraph comprehension|段落理解|
|x5|Sentence completion|句子补全|
|x6|Word meaning|词义理解|
|x7|Speeded addition|限时加法|
|x8|Speeded counting of dots|限时数点|
|x9|Speeded discrimination straight and curved capitals|限时辨别直线型和曲线型大写字母|

## 分析与数值核验

全九项均允许对所有因子载荷非零。SMC共同度初值、主轴迭代、容差1e-8、最多1000轮；Kaiser行归一化Varimax后按列平方和降序排列，最大绝对载荷取正。三列顺序为言语、视觉、速度，是输出与任务内容对应后的名称，不是算法事先知道的标签。

n=301、p=9；KMO=0.7522446，最低MSA为x7的0.5930468；Bartlett参考统计量904.0971、df=36、p约1.9121e-166。学生来自两校，这不是当前全国随机抽样，参考p值也不验证名称。

相关矩阵前三特征值3.2163442、1.6387132、1.3651593；前三**主成分**保留69.1135%总方差。三因子PAF81轮合法收敛，h²范围0.2552271—0.7537319，特殊方差0.2462681—0.7447729，RMS=0.01905318，最大绝对非对角残差0.03915617（x4/x7）。PAF共同度合计4.857643，占九项标准化总方差53.9738%；它与PCA的69.1135%不是同一口径。

同数据二因子PAF也合法，35轮，但RMS=0.08432022、最大残差0.22559114（x7/x8），不充分描述两项速度任务的相关；三因子提供更有解释性的结构。比较维数不改变变量或样本。

## 三个名称如何成立

1. **言语理解**：x4/x5/x6主载荷0.83190/0.85899/0.79885，其他列绝对载荷最高0.214。三项共同要求理解语言意义，不宜外推为全面智力或一般学习能力。
2. **视觉空间**：x1/x2/x3载荷0.61290/0.49385/0.65977。x2虽未达0.5，主次载荷差0.39163，指向仍较明确；但其h²仅0.255，表示该模型对立方体测验覆盖有限。保留此例外，不抬高数字或删题营造整齐结构。
3. **限时加工速度**：x7/x8为0.70940/0.69883，是清楚的锚；x9速度载荷0.52137，同时视觉载荷0.41464，差仅0.10673。限时字母辨别同时依赖快速反应和视觉辨别，应保留交叉解释，不能将九项写成三个互斥分组。

绝对载荷0.5、主次差0.2仅辅助读表，不是显著性阈值。名称基于多指标内容、载荷结构、共同度和拟合证据共同判断。正交Varimax用于简洁演示，不表示认知能力在心理学上必定独立；回归因子得分也未必样本正交或方差为1。此历史样本的得分不用于现代能力诊断、学校排名或综合智力排名。

## 复现

从讲义项目根目录执行`Rscript R/prepare_chapter07.R`后，`Rscript R/build_chapter07.R`生成主书表图。章内R/Python均从同一CSV独立计算及绘制结果，原始数据保持相对路径可用。编者于2026-12-17授权同步本章代码讲义，使用上述已核验的经典教学数据及命名解释。
