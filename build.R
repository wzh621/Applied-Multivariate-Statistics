args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) <= 1)
output_dir <- if (length(args)) args[[1]] else "_book"

bookdown::render_book("index.Rmd", output_dir = output_dir)
# 数学资产放在独立mathjax目录，避免bookdown清理临时libs目录时删去源码。
math_files <- list.files("mathjax", recursive = TRUE, full.names = TRUE)
stopifnot(length(math_files) > 0L)
math_targets <- file.path(output_dir, math_files)
for (folder in unique(dirname(math_targets))) {
  dir.create(folder, recursive = TRUE, showWarnings = FALSE)
}
stopifnot(all(file.copy(math_files, math_targets, overwrite = TRUE)))

# 从同一data目录复制学习数据和来源，避免非chapter命名的countries/PLS等漏发。
data_out <- file.path(output_dir, "data")
dir.create(file.path(data_out, "sources"), recursive = TRUE, showWarnings = FALSE)
files <- list.files("data", full.names = TRUE)
files <- files[!dir.exists(files) & grepl("\\.(csv|rda|md)$", files, ignore.case = TRUE)]
stopifnot(all(file.copy(files, data_out, overwrite = TRUE)))
for (evidence in list.dirs("data/sources", recursive = FALSE, full.names = TRUE)) {
  stopifnot(file.copy(evidence, file.path(data_out, "sources"), recursive = TRUE, overwrite = TRUE))
}
if (identical(output_dir, "docs")) {
  stopifnot(file.create(file.path(output_dir, ".nojekyll")))
}
