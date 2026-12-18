# 在讲义根目录运行；保留官方原表与输入组件，不覆盖历史工作簿。
industry <- read.csv("data/chapter09_industry.csv", fileEncoding = "UTF-8")
# 同年2024农业组件复用已核对的第六章输入；原始值在审核包中保留。
agriculture_inputs <- read.csv("data/chapter06_inputs.csv", fileEncoding = "UTF-8")
income <- read.csv("data/sources/chapter09/rural-operating-income-2024.csv")
agriculture_inputs <- merge(agriculture_inputs, income, by = "region", sort = FALSE)
agriculture_inputs <- agriculture_inputs[match(industry$region, agriculture_inputs$region), ]
# 万吨/千公顷乘10 -> 吨/公顷；万千瓦/千公顷乘10 -> 千瓦/公顷。
agriculture <- with(agriculture_inputs, data.frame(
  region, x1 = 1.5 * sown_area_thousand_ha / rural_population_10k,
  x2 = 10 * fertilizer_10k_t / sown_area_thousand_ha,
  x3 = 10 * machinery_power_10k_kw / sown_area_thousand_ha,
  y1 = farming_output_100m_yuan, y2 = operating_income, y3 = grain_yield))

investment_inputs <- read.csv("data/sources/chapter09/sector-investment-growth-2024.csv")
sector_values <- read.csv("data/sources/chapter09/sector-value-added-2024.csv")
stopifnot(identical(investment_inputs$region, sector_values$region))
# 官方空白保留缺失；完整案例筛选不将空白填0。
complete <- complete.cases(investment_inputs)
investment <- data.frame(region = investment_inputs$region[complete])
for (j in 1:4) {
  investment[[paste0("x",j)]] <- investment_inputs[complete,j+1]
  investment[[paste0("y",j)]] <- 100 * sector_values[complete,j+2] / sector_values$gdp[complete]
}
investment <- investment[c("region",paste0("x",1:4),paste0("y",1:4))]
stopifnot(nrow(industry)==31L,nrow(agriculture)==31L,nrow(investment)==26L,
          !anyNA(industry),!anyNA(agriculture),!anyNA(investment),
          !anyDuplicated(industry$region),!anyDuplicated(investment$region))
for (name in c("agriculture","investment"))
  write.csv(get(name),paste0("data/chapter09_",name,".csv"),row.names=FALSE,fileEncoding="UTF-8")
write.csv(agriculture_inputs,"data/chapter09_agriculture_inputs.csv",row.names=FALSE,fileEncoding="UTF-8")
save(industry,agriculture,investment,agriculture_inputs,investment_inputs,sector_values,
     file="data/chapter09.rda")
