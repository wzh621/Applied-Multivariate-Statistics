# 在 GitHub-Pages 根目录运行；原表输入保留，不由历史Excel覆盖。
library(dplyr)
consumption_inputs <- read.csv("data/chapter04_consumption_inputs.csv", fileEncoding = "UTF-8")
industry <- read.csv("data/chapter04_industry.csv", fileEncoding = "UTF-8")
agriculture_inputs <- read.csv("data/chapter04_agriculture_inputs.csv", fileEncoding = "UTF-8")
toy_points <- read.csv("data/chapter04_toy_points.csv", fileEncoding = "UTF-8")

# 地区食品均值按同年城镇常住人口加权，作为四大区教学重构值。
# 不是住户调查按原始权数直接估计的大区统计量。
consumption <- consumption_inputs |>
  mutate(beef_mutton = beef + mutton) |>
  group_by(macro_region) |>
  summarise(across(c(vegetables, vegetable_oil, pork, beef_mutton, eggs, milk, fruit, grain),
                   ~ weighted.mean(.x, urban_population_10k)), .groups = "drop") |>
  rename(region = macro_region) |>
  mutate(region_en = c("EAST", "CENTRAL", "WEST", "NORTHEAST")[match(region, c("东部", "中部", "西部", "东北"))]) |>
  arrange(match(region, c("东部", "中部", "西部", "东北"))) |>
  select(region, region_en, everything()) |>
  as.data.frame()

# 分母包含农林牧渔专业及辅助性活动；保留四项的原定义，不重归一到100%。
agriculture <- agriculture_inputs |>
  transmute(region, across(c(farming, forestry, livestock, fishery), ~ 100 * .x / total))
stopifnot(nrow(consumption) == 4L, nrow(industry) == 31L, nrow(agriculture) == 31L,
          !anyNA(consumption), !anyNA(industry), !anyNA(agriculture),
          !anyDuplicated(consumption_inputs$region), !anyDuplicated(industry$region),
          all(consumption_inputs$urban_population_10k > 0),
          all(abs(rowSums(industry[2:4])-100) <= 0.11),
          all(abs(rowSums(agriculture_inputs[3:7])-agriculture_inputs$total)<0.21))
write.csv(consumption, "data/chapter04_consumption.csv", row.names = FALSE, fileEncoding = "UTF-8")
write.csv(agriculture, "data/chapter04_agriculture.csv", row.names = FALSE, fileEncoding = "UTF-8")
save(consumption, consumption_inputs, industry, agriculture, agriculture_inputs, toy_points,
     file = "data/chapter04.rda")
