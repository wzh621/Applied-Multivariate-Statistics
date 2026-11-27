args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) <= 1)
output_dir <- if (length(args)) args[[1]] else "_book"

bookdown::render_book("index.Rmd", output_dir = output_dir)
if (identical(output_dir, "docs")) {
  stopifnot(file.create(file.path(output_dir, ".nojekyll")))
}
