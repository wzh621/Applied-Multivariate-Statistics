# 从 GitHub-Pages 根目录运行 Rscript R/build_chapter04.R。
source("R/chapter04.R")
load("data/chapter04.rda")
output <- "../Book/generated/chapter04"
dir.create(output, recursive = TRUE, showWarnings = FALSE)

number <- function(x, digits) {
  formatC(x, digits = digits, format = "f", decimal.mark = ".")
}

write_table <- function(stem, headers, data, alignment, sep = 4L) {
  tex_row <- function(x) paste(paste(x, collapse = " & "), "\\\\")
  contents <- c(
    "{", "\\small", sprintf("\\setlength{\\tabcolsep}{%dpt}", sep),
    sprintf("\\begin{tabular}{@{}%s@{}}", alignment),
    "\\toprule", tex_row(headers), "\\midrule", apply(data, 1, tex_row),
    "\\bottomrule", "\\end{tabular}", "}"
  )
  writeLines(enc2utf8(contents), file.path(output, paste0(stem, ".tex")), useBytes = TRUE)
}

save_plot <- function(stem, plot, width = 5.7, height = 3.0) {
  ggsave(paste0(stem, ".pdf"), path = output, plot = plot,
         device = grDevices::cairo_pdf, width = width, height = height)
}

# 从原图读取的教学示意高度。无原始样本，仅重画原图的合并次序。
toy_tree <- list(
  merge = matrix(c(-1, -5, -2, -4, 1, -3, 3, 2), ncol = 2, byrow = TRUE),
  height = c(0.60, 0.81, 1.04, 1.07),
  order = c(1, 5, 3, 2, 4), labels = LETTERS[1:5]
)
save_plot("toy-tree", plot_tree(toy_tree, "合并高度（示意）", k = 2), width = 5.0, height = 2.6)

# 四地区，Z 分数后用类平均法比较两种不相似度。
x_consumption <- cluster_matrix(consumption, names(consumption)[3:10])
z_consumption <- scale(x_consumption)
d_manhattan <- dist(z_consumption, method = "manhattan")
correlation <- cor(t(z_consumption))
d_correlation <- as.dist(sqrt(pmax(1 - correlation, 0)))
h_manhattan <- hclust(d_manhattan, method = "average")
h_correlation <- hclust(d_correlation, method = "average")
consumption_headers <- c("地区", sprintf("$X_{%d}$", 1:8))
write_table("consumption-data", consumption_headers,
            cbind(consumption$region, sapply(consumption[3:10], number, digits = 2)),
            paste0("l", strrep("r", 8)), sep = 3L)
d_values <- as.matrix(d_manhattan)
pairs <- which(lower.tri(d_values), arr.ind = TRUE)
pair_labels <- paste(consumption$region[pairs[, 2]], consumption$region[pairs[, 1]], sep = "--")
write_table(
  "consumption-distances",
  c("地区配对", "曼哈顿距离", "相关不相似度"),
  cbind(pair_labels, number(d_values[pairs], 5), number(as.matrix(d_correlation)[pairs], 5)), "lrr"
)
save_plot("consumption-manhattan-tree", plot_tree(h_manhattan, "曼哈顿距离的类平均合并高度", k = 2))
save_plot("consumption-correlation-tree", plot_tree(h_correlation, "相关不相似度的类平均合并高度", k = 2))

# 产业结构与人均 GDP：同一数据同时比较标准化及初始点的影响。
x_industry <- cluster_matrix(industry, names(industry)[2:5])
z_industry <- scale(x_industry)
seed_regions <- c("浙江", "河南", "新疆")
industry_models <- list(
  lloyd(x_industry, 4), lloyd(z_industry, 4),
  lloyd(x_industry, x_industry[seed_regions, ]), lloyd(z_industry, z_industry[seed_regions, ])
)
industry_ids <- lapply(industry_models, function(model) label_by_mean(model$cluster, industry$gdp))
industry_rows <- lapply(industry_ids, function(id) cluster_summary(industry[-1], id))
industry_summary <- bind_rows(industry_rows, .id = "方案")
write_table(
  "industry-summary", c("方案", "簇", "地区数", "$X_1$ 均值", "$X_2$ 均值", "$X_3$ 均值", "$X_4$ 均值"),
  cbind(LETTERS[as.integer(industry_summary$方案)], industry_summary$cluster, industry_summary$n,
        sapply(industry_summary[4:7], number, digits = 2)), "lrrrrrr", sep = 3L
)
# 农林牧渔：统一用样本标准差缩放，两种方法均取三个簇。
x_agriculture <- cluster_matrix(agriculture, names(agriculture)[2:5])
z_agriculture <- scale(x_agriculture)
ward <- hclust(dist(z_agriculture), method = "ward.D2")
ward_id <- label_by_mean(cutree(ward, 3), agriculture$fishery)
k3 <- lloyd(z_agriculture, 3)
k3_id <- label_by_mean(k3$cluster, agriculture$fishery)
ward_summary <- cluster_summary(agriculture[-1], ward_id)
k3_summary <- cluster_summary(agriculture[-1], k3_id)

agriculture_summary <- bind_rows(list(Ward = ward_summary, "$K$-means" = k3_summary), .id = "method")
write_table(
  "agriculture-summary",
  c("方法", "簇", "地区数", "$X_1$ 均值", "$X_2$ 均值", "$X_3$ 均值", "$X_4$ 均值"),
  cbind(agriculture_summary$method, agriculture_summary$cluster, agriculture_summary$n,
        sapply(agriculture_summary[4:7], number, digits = 2)), "lrrrrrr", sep = 3L
)
write_table("agriculture-overlap", c("Ward 簇", "$K$-means 1", "$K$-means 2", "$K$-means 3"),
            cbind(seq_len(3), table(ward_id, k3_id)), "crrr")

save_plot("agriculture-ward-tree",
          plot_tree(ward, expression(sqrt(2 * Delta)), k = 3),
          width = 5.7, height = 7.0)

ward_sizes <- ward_summary |>
  mutate(label = sprintf("%d（%.1f%%）", n, 100 * n / sum(n)))
ward_plot <- ggplot(ward_sizes, aes(n, factor(cluster))) +
  geom_col(fill = "#24577B", width = 0.54) +
  geom_text(aes(label = label), hjust = -0.13, size = 3.7, colour = "#263746") +
  scale_x_continuous(expand = expansion(mult = c(0, 0.34)), breaks = seq(0, 16, 4)) +
  scale_y_discrete(limits = rev) +
  labs(x = "地区数", y = "Ward 簇") +
  chapter04_theme()
save_plot("agriculture-ward-size", ward_plot, width = 5.4, height = 2.4)

# 31地区完整输入表分左右两栏，保留原顺序，显示值不回写分析数据。
write_paired_data <- function(stem, data, digits) {
  numeric_columns <- Map(function(x, d) number(x, d), data[-1], digits)
  values <- as.matrix(data.frame(region = data$region, numeric_columns, check.names = FALSE))
  half <- ceiling(nrow(values)/2)
  left <- values[seq_len(half), , drop=FALSE]
  right <- values[seq.int(half+1L,nrow(values)), , drop=FALSE]
  if (nrow(right)<half) right <- rbind(right, rep("",ncol(values)))
  headers <- rep(c("地区",sprintf("$X_%d$",seq_along(digits))),2)
  write_table(stem, headers, cbind(left,right),
              paste0("l",strrep("r",length(digits)),"l",strrep("r",length(digits))),sep=2L)
}
write_paired_data("industry-data", industry, c(1,1,1,0))
write_paired_data("agriculture-data", agriculture, c(2,2,2,2))
