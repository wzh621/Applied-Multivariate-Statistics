args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) <= 1)
output_dir <- if (length(args)) args[[1]] else "_book"

bookdown::render_book("index.Rmd", output_dir = output_dir)
# 同步第二章下载数据和来源证据，使本地/发布网页的相对链接均可打开。
data_out <- file.path(output_dir, "data")
dir.create(file.path(data_out, "sources"), recursive = TRUE, showWarnings = FALSE)
chapter02_files <- c("chapter02.rda", "chapter02_income.csv", "chapter02_agriculture.csv",
                     "chapter02_matrix.csv", "chapter02_agriculture_inputs.csv", "chapter02-sources.md")
stopifnot(all(file.copy(file.path("data", chapter02_files), data_out, overwrite = TRUE)))
stopifnot(file.copy("data/sources/chapter02", file.path(data_out, "sources"),
                   recursive = TRUE, overwrite = TRUE))
if (identical(output_dir, "docs")) {
  stopifnot(file.create(file.path(output_dir, ".nojekyll")))
}
