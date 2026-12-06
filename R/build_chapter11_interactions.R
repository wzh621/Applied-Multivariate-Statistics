# 从项目根目录运行 Rscript R/build_chapter11_interactions.R。
# 直接执行电子教材的可见算法，确保正文与讲义使用相同拟合对象。
source_text <- readLines("chapter11.Rmd", warn = FALSE)
# 抽取本案例的 R 代码块，章节顺序调整后仍按语义标签定位。
starts <- grep("^```\\{r ch11-int-", source_text)
if (!length(starts)) stop("未找到双协变量实验代码")
section <- unlist(lapply(starts, function(i) {
  end <- which(source_text[(i+1):length(source_text)] == "```")[1] + i
  source_text[i:end]
}), use.names = FALSE)
fragment <- tempfile(fileext = ".Rmd")
script <- tempfile(fileext = ".R")
writeLines(section, fragment)
knitr::purl(fragment, output = script, documentation = 0, quiet = TRUE)
source(script)
unlink(c(fragment, script))
output <- "../Book/generated/chapter11"
dir.create(output, recursive = TRUE, showWarnings = FALSE)
write.csv(int_results, file.path(output, "interaction-results.csv"), row.names = FALSE)
write.csv(importance_int, file.path(output, "permutation-importance.csv"), row.names = FALSE)
# 每幅图使用相同角度、竖轴和色阶，便于纸书中直接比较。
paper_surfaces <- function(surfaces, file, zlabel, limits) {
  pdf(file, width = 8, height = 7.1, useDingbats = FALSE)
  old <- par(mfrow = c(2, 2), mar = c(1.8, 1.7, 2.0, 1.1), cex = 1.1)
  for (j in seq_along(surfaces)) {
    z <- surfaces[[j]]
    colors <- hcl.colors(100, "Viridis")
    mid <- (z[-1, -1] + z[-nrow(z), -1] + z[-1, -ncol(z)] + z[-nrow(z), -ncol(z)]) / 4
    index <- 1 + floor(99 * (mid - limits[1]) / diff(limits))
    persp(axis_int, axis_int, z, theta = 40, phi = 25, expand = 0.75,
      zlim = limits, col = colors[index], border = NA, shade = 0.1,
      ticktype = "detailed", nticks = 3, xlab = "x1", ylab = "x2", zlab = zlabel,
      main = names(surfaces)[j], cex.main = 1.05)
  }
  par(old)
  dev.off()
}
paper_reg <- setNames(reg_surfaces,
  c("Truth", "Linear main effects", "Stump boosting", "Two-split boosting"))
paper_cls <- setNames(cls_surfaces,
  c("Truth", "Logistic main effects", "Stump boosting", "Two-split boosting"))
paper_surfaces(paper_reg, file.path(output, "regression-surfaces.pdf"), "Mean response", range(unlist(paper_reg)))
paper_surfaces(paper_cls, file.path(output, "classification-surfaces.pdf"), "Probability", c(0, 1))
