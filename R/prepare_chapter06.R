# 在讲义根目录运行；原始组件为2025版年鉴所载2024年资料。
# 沿用原书的测量框架：总量与相对量并存，不能因标准化而改换研究问题。
library(dplyr)
production_inputs <- read.csv("data/chapter06_inputs.csv", fileEncoding = "UTF-8")
stopifnot(nrow(production_inputs) == 31L, !anyNA(production_inputs),
          !anyDuplicated(production_inputs$region),
          all(production_inputs$rural_population_10k > 0),
          all(production_inputs$total_population_10k > 0),
          all(production_inputs$sown_area_thousand_ha > 0),
          all(production_inputs$grain_sown_area_thousand_ha > 0))
production <- production_inputs |>
  transmute(region,
    x1 = farming_output_100m_yuan,
    x2 = 1000 * grain_output_10k_t / rural_population_10k,
    x3 = 100 * small_tractor_10k / rural_population_10k,
    x4 = 0.1 * irrigated_area_thousand_ha / rural_population_10k,
    x5 = grain_output_10k_t,
    x6 = fertilizer_10k_t,
    x7 = machinery_power_10k_kw,
    x8 = grain_yield,
    x9 = 1.5 * sown_area_thousand_ha / rural_population_10k)
# 投资地区绝对额未取得，X1用灌溉设施实物规模代理；不称固定资产投资额。
# X3直接使用2024年第一产业就业人数，不以乡村人口替代劳动人数。
input_output <- production_inputs |>
  transmute(region,
    y1 = grain_output_10k_t,
    y2 = farming_output_100m_yuan,
    y3 = primary_value_added_100m_yuan,
    x1 = irrigated_area_thousand_ha,
    x2 = machinery_power_10k_kw,
    x3 = primary_employment_10k)
stopifnot(max(abs(cor(production[-1])[upper.tri(cor(production[-1]))])) < 1 - 1e-12)
write.csv(production, "data/chapter06_production.csv", row.names = FALSE, fileEncoding = "UTF-8")
write.csv(input_output, "data/chapter06_input_output.csv", row.names = FALSE, fileEncoding = "UTF-8")
save(production, input_output, production_inputs, file = "data/chapter06.rda")
