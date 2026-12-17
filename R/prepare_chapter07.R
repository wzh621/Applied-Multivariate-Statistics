# 在讲义根目录运行。年鉴案例使用人均量；经典测验主例单独保留原始分数。
library(dplyr)
inputs <- read.csv("data/chapter07_inputs.csv", fileEncoding = "UTF-8")
stopifnot(nrow(inputs) == 31L, !anyNA(inputs), !anyDuplicated(inputs$region),
          all(inputs$total_population_10k > 0))
consumption <- inputs |>
  transmute(region, x1=urban_c1, x2=urban_c2, x3=urban_c3, x4=urban_c4,
            x5=urban_c5, x6=urban_c6, x7=urban_c7)
# 亿元/万人乘10000 -> 元/人；建筑业原单位万元，除万人数即元/人。
# x1是官方人均GDP（年平均人口口径），其余自构人均量用公布年末常住人口。
economy <- inputs |>
  transmute(region, x1=gdp_per_capita,
    x2=construction_10k_yuan/total_population_10k,
    x3=urban_income, x4=urban_total, x5=rural_income, x6=rural_total,
    x7=10000*agriculture_total_100m_yuan/total_population_10k,
    x8=10000*industry_value_added_100m_yuan/total_population_10k,
    x9=10000*retail_100m_yuan/total_population_10k)
extension2024 <- inputs |>
  transmute(region, x1=resident_c1, x2=resident_c2, x3=resident_c3, x4=resident_c4,
    x5=resident_c5, x6=resident_c6, x7=resident_c7,
    x8=wage, x9=business_net, x10=property_net)
for (id in c("consumption","economy","extension2024")) {
  write.csv(get(id),paste0("data/chapter07_",id,".csv"),row.names=FALSE,fileEncoding="UTF-8")
}
# 原2022补充表保留在历史快照，不以新值伪写旧年文件。
# 经典教学主例不与2024地区数据拼接，也不把测验分数称为人均指标。
cognitive <- read.csv("data/chapter07_cognitive.csv", fileEncoding = "UTF-8")
stopifnot(nrow(cognitive) == 301L, !anyNA(cognitive),
          !anyDuplicated(cognitive$student_id),
          identical(names(cognitive), c("student_id", paste0("x", 1:9))))
save(cognitive, file = "data/chapter07_cognitive.rda")
save(consumption,economy,extension2024,inputs,cognitive,file="data/chapter07.rda")
