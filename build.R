args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) <= 1)
output_dir <- if (length(args)) args[[1]] else "_book"

bookdown::render_book("index.Rmd", output_dir = output_dir)
# 随网站复制已更新章节的数据、来源说明和原表证据。
data_out <- file.path(output_dir, "data")
dir.create(file.path(data_out, "sources"), recursive = TRUE, showWarnings = FALSE)
for (chapter in c("02", "03", "04")) {
  files <- list.files("data", pattern = paste0("^chapter", chapter, "([_.-])"), full.names = TRUE)
  stopifnot(all(file.copy(files, data_out, overwrite = TRUE)))
  evidence <- file.path("data", "sources", paste0("chapter", chapter))
  if (dir.exists(evidence)) {
    stopifnot(file.copy(evidence, file.path(data_out, "sources"), recursive = TRUE, overwrite = TRUE))
  }
}
if (identical(output_dir, "docs")) {
  stopifnot(file.create(file.path(output_dir, ".nojekyll")))
}
