# 在讲义项目根目录运行；原始算例CSV保留，不从历史Excel覆盖新版数据。
library(dplyr)
students <- read.csv("data/chapter05_students.csv")
enterprise <- read.csv("data/chapter05_enterprise.csv")
agriculture_inputs <- read.csv("data/chapter05_agriculture_inputs.csv")
# 原表金额为亿元、人口为万人，乘10000得到元/人。
# 播种面积千公顷/乡村万人，乘1.5得到亩/人。
agriculture <- agriculture_inputs |>
  transmute(region,
    x1 = 10000 * farming_100m_yuan / total_population_10k,
    x2 = farming_100m_yuan / agriculture_total_100m_yuan,
    x3 = 100 * crop_area_thousand_ha / 173000,
    x4 = 1000 * grain_output_10k_t / rural_population_10k,
    x5 = 1.5 * crop_area_thousand_ha / rural_population_10k,
    x6 = machinery_power_10k_kw / 115888.4,
    label_value = 10000 * primary_value_added_100m_yuan / total_population_10k) |>
  arrange(desc(label_value), region) |>
  mutate(group = case_when(row_number() <= 10 ~ 1,
                          row_number() >= 22 ~ 2, TRUE ~ NA_real_))
label_audit <- agriculture |> select(region, label_value, group)
agriculture <- agriculture |> select(-label_value)
stopifnot(nrow(agriculture)==31, !anyNA(agriculture[1:7]),
          identical(as.integer(table(agriculture$group)), c(10L,10L)),
          sum(is.na(agriculture$group))==11)
write.csv(agriculture,"data/chapter05_agriculture.csv",row.names=FALSE,na="")
write.csv(label_audit,"data/chapter05_label_audit.csv",row.names=FALSE,na="")
save(students,enterprise,agriculture,agriculture_inputs,label_audit,file="data/chapter05.rda")
