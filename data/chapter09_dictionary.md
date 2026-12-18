# 第十章典型相关分析数据字典

本章文件保留历史编号chapter09。详细官方原表、原始组件、单位换算和核对边界见[来源说明](chapter09-sources.md)。旧2010/2022数据保存在统一数据审核包，不再作为现状数据输入。

|对象|年份/地区|X组|Y组|
|---|---|---|---|
|industry / chapter09_industry.csv|2024，31地区|x1资产、x2用工、x3营业成本、x4销售费、x5管理费、x6财务费|y1利润、y2营业收入|
|agriculture / chapter09_agriculture.csv|2024，31地区|x1总播种亩/乡村居民，x2化肥吨/播种公顷，x3机械千瓦/播种公顷|y1农业总产值亿元，y2农村人均经营净收入元，y3谷物单产千克/公顷|
|investment / chapter09_investment.csv|2024，26完整地区|建筑、批零、金融、房地产投资同比增速%|同序行业增加值占GDP%|

工业金额均亿元，用工万人；region始终是省级地区标签。农业x1不是旧经营耕地，y2不是旧纯收入。第三案是投资增长与当期结构的新问题，不是原绝对额模型的直接换年。北京、河北、河南、海南、宁夏建筑投资增速空白，未填0。每案x/y列名均为本案内顺序，不跨案例同义。

RDA保存industry、agriculture、investment、agriculture_inputs、investment_inputs、sector_values。原始农业组件另存`chapter09_agriculture_inputs.csv`；投资原值和缺失表存`sources/chapter09/`。
