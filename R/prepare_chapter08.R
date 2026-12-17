# 从 GitHub-Pages 根目录运行 Rscript R/prepare_chapter08.R（阅读第九章，对应分析）。
# 四张固定教学表保留原稿；食品组件为2025版年鉴所载2018—2024年原值。
read_case <- function(id, labels, data_columns, n) {
  x <- read.csv(paste0("data/chapter08_", id, ".csv"), fileEncoding = "UTF-8")
  stopifnot(nrow(x) == n, identical(names(x), c(labels, data_columns)), !anyNA(x),
            all(vapply(x[data_columns], is.numeric, logical(1))), all(x[data_columns] >= 0),
            all(colSums(x[data_columns]) > 0), all(rowSums(x[data_columns]) > 0))
  x
}

movies <- read_case("movies", "age",
                    c("action", "comedy", "romance", "horror", "mystery", "scifi"), 4L)
anonymous <- read_case("anonymous", "category", paste0("group", 1:10), 6L)
industry <- read_case("industry", "industry",
                      c("no_school", "primary", "middle", "high_vocational", "college",
                        "bachelor_plus"), 6L)
income <- read_case("income", c("block", "category"), c("low", "middle", "high"), 9L)
year_goods_inputs <- read_case("year_goods_inputs", "year",
                        c("grain", "vegetables", "oil", "meat", "poultry", "eggs",
                          "milk", "fruit", "sugar"), 7L)
year_goods <- year_goods_inputs[year_goods_inputs$year >= 2019, ]
rownames(year_goods) <- NULL  # 与CSV读回后的行编号一致，年份仍保留在year列。
write.csv(year_goods, "data/chapter08_year_goods.csv", row.names = FALSE, fileEncoding = "UTF-8")

stopifnot(identical(anonymous$category, LETTERS[1:6]),
          identical(unique(income$block), c("sex", "age", "education")),
          identical(as.integer(table(factor(income$block, levels = c("sex", "age", "education")))),
                    c(2L, 4L, 3L)),
          all(rowSums(industry[-1]) == 2000))

save(movies, anonymous, industry, income, year_goods, year_goods_inputs, file = "data/chapter08.rda")
