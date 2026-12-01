# 从 R-project 根目录运行 Rscript R/prepare_chapter09.R。
# 三份 CSV 保留正文表的数值精度，地区名已去除排版空白。
read_case <- function(case, p, q) {
  x <- read.csv(paste0("data/chapter09_", case, ".csv"), fileEncoding = "UTF-8")
  fields <- c("region", paste0("x", seq_len(p)), paste0("y", seq_len(q)))
  stopifnot(identical(names(x), fields), nrow(x) == 31L, !anyNA(x),
            !anyDuplicated(x$region), all(nzchar(x$region)),
            all(vapply(x[-1], is.numeric, logical(1))),
            all(is.finite(as.matrix(x[-1]))))
  x
}

industry <- read_case("industry", 6L, 2L)
agriculture <- read_case("agriculture", 3L, 3L)
investment <- read_case("investment", 4L, 4L)
stopifnot(identical(industry$region, agriculture$region),
          identical(industry$region, investment$region))
save(industry, agriculture, investment, file = "data/chapter09.rda")
