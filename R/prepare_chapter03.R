# 从已核对的同源CSV重建学习数据，不由历史Excel覆盖新数据。
for (name in c("municipal", "east_west", "countries", "partial_data", "land", "food")) {
  dat <- read.csv(paste0("data/chapter03_", name, ".csv"), fileEncoding = "UTF-8")
  stopifnot(!anyNA(dat))
  assign(name, dat)
}
# 土地相对量按同年官方组件构造，不将新资源量当作旧住户经营面积。
land_inputs <- read.csv("data/sources/chapter03/land-components-2023.csv")
land <- land_inputs |>
  dplyr::filter(region %in% land$region) |>
  dplyr::transmute(region,
    cropland = 1.5 * cropland_thousand_ha / rural_population_10k,
    forestland = 1.5 * forestland_thousand_ha / rural_population_10k,
    orchard = 1.5 * orchard_thousand_ha / rural_population_10k)
write.csv(land, "data/chapter03_land.csv", row.names = FALSE, fileEncoding = "UTF-8")
# 土地参考值及来源单独保存；不是旧年份的住户经营面积基准。
land_reference <- read.csv("data/chapter03_land_reference.csv", fileEncoding = "UTF-8")
save(municipal, east_west, countries, partial_data, land, food, land_reference, land_inputs,
     file = "data/chapter03.rda")
