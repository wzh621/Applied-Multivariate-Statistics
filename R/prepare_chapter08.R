# 从 R-project 根目录运行 Rscript R/prepare_chapter08.R。
# 五个 UTF-8 CSV 按讲义8.docx 的正文表转录。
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
year_goods <- read_case("year_goods", "year",
                        c("grain", "vegetables", "oil", "meat", "poultry", "eggs",
                          "milk", "fruit", "coal"), 6L)

stopifnot(identical(anonymous$category, LETTERS[1:6]),
          identical(unique(income$block), c("sex", "age", "education")),
          identical(as.integer(table(factor(income$block, levels = c("sex", "age", "education")))),
                    c(2L, 4L, 3L)),
          all(rowSums(industry[-1]) == 2000))

save(movies, anonymous, industry, income, year_goods, file = "data/chapter08.rda")
