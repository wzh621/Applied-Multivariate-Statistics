# 在配套讲义项目根目录运行 Rscript R/prepare_chapter02.R。
# 年鉴原表已按地区核对，CSV 为本章权威输入；不要再由历史 Excel 覆盖。
# 取数年份、字段与单位见 data/chapter02-sources.md。
income <- read.csv("data/chapter02_income.csv", fileEncoding = "UTF-8")
# 总量只作构造相对指标的分子/分母，不直接进入分析矩阵。
agriculture_inputs <- read.csv("data/chapter02_agriculture_inputs.csv", fileEncoding = "UTF-8")
stopifnot(all(agriculture_inputs$rural_population_10k > 0))
agriculture <- agriculture_inputs |>
  dplyr::transmute(
    region,
    grain_per_rural_resident = 1000 * grain_output_10k_t / rural_population_10k,
    small_tractors_per_100_rural = 100 * small_tractor_10k / rural_population_10k,
    irrigated_ha_per_rural_resident = 0.1 * irrigated_area_thousand_ha / rural_population_10k,
    grain_yield
  )
write.csv(agriculture, "data/chapter02_agriculture.csv", row.names = FALSE,
          fileEncoding = "UTF-8")
matrix_data <- read.csv("data/chapter02_matrix.csv", fileEncoding = "UTF-8")
stopifnot(
  nrow(income) == 20L, nrow(agriculture) == 31L, nrow(matrix_data) == 10L,
  identical(names(matrix_data), c("X1", "X2", "X3", "Y")),
  !anyNA(income), !anyNA(agriculture), !anyNA(matrix_data),
  !anyDuplicated(income$region), !anyDuplicated(agriculture$region),
  all(vapply(income[-1], is.numeric, logical(1))),
  all(vapply(agriculture[-1], is.numeric, logical(1))),
  all(vapply(matrix_data, is.numeric, logical(1)))
)
save(income, agriculture, agriculture_inputs, matrix_data, file = "data/chapter02.rda")
