# 在 R-project 根目录运行。估计和绘图代码直接提取自可见的课堂讲义。
out <- "../Book/generated/chapter11"
dir.create(out, recursive = TRUE, showWarnings = FALSE)
script <- tempfile(fileext = ".R")
knitr::purl("chapter11.Rmd", output = script, documentation = 0, quiet = TRUE)
source(script)
unlink(script)
write.csv(history, file.path(out, "learning-curve.csv"), row.names = FALSE)
ggsave(file.path(out, "learning-curve.pdf"), plot = iris_loss_plot, width = 6, height = 3.2)
save(flowers, file = "data/chapter11.rda")
