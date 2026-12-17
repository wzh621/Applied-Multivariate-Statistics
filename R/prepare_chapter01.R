# 学生和地区保留已核对CSV；国家数据从官方原值重新换算，不手工改数量级。
students <- read.csv("data/students.csv", fileEncoding = "UTF-8")
regions <- read.csv("data/regions.csv", fileEncoding = "UTF-8")
country_inputs <- read.csv("data/chapter01_country_inputs.csv", fileEncoding = "UTF-8-BOM")
countries <- data.frame(
  country = c("印度", "日本", "哈萨克斯坦"), country_en = country_inputs$country,
  gdp_100m_usd = country_inputs$gdp_usd / 1e8,
  capital_formation_rate = country_inputs$capital_formation_percent,
  population_10k = country_inputs$population_person / 1e4,
  energy_per_output = country_inputs$energy_kg_per_1000_ppp / 100)
stopifnot(nrow(students) == 30L, nrow(regions) == 31L, nrow(countries) == 3L,
          !anyNA(countries), all(countries$gdp_100m_usd < 1e5))
write.csv(countries, "data/countries.csv", row.names = FALSE, fileEncoding = "UTF-8")
save(students, regions, countries, country_inputs, file = "data/chapter01.rda")
