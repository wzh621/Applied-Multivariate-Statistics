# 从 GitHub-Pages 根目录运行 Rscript R/build_chapter06.R。
library(dplyr)
library(ggplot2)
source("R/chapter06.R")
load("data/chapter06.rda")

output <- "../Book/generated/chapter06"
dir.create(output, recursive = TRUE, showWarnings = FALSE)

number <- function(x, digits) {
  formatC(x, digits = digits, format = "f", decimal.mark = ".")
}

write_table <- function(stem, headers, data, alignment, sep = 4L) {
  tex_row <- function(x) paste(paste(x, collapse = " & "), "\\\\")
  contents <- c(
    "{", "\\small", sprintf("\\setlength{\\tabcolsep}{%dpt}", sep),
    sprintf("\\begin{tabular}{@{}%s@{}}", alignment), "\\toprule",
    tex_row(headers), "\\midrule", apply(data, 1, tex_row),
    "\\bottomrule", "\\end{tabular}", "}"
  )
  writeLines(enc2utf8(contents), file.path(output, paste0(stem, ".tex")), useBytes = TRUE)
}

two_blocks <- function(data) {
  data <- as.matrix(data)
  half <- ceiling(nrow(data) / 2)
  left <- data[seq_len(half), , drop = FALSE]
  right <- data[seq.int(half + 1L, nrow(data)), , drop = FALSE]
  if (nrow(right) < half) right <- rbind(right, rep("", ncol(data)))
  cbind(left, right)
}

spectrum_cells <- function(spectrum) {
  cbind(spectrum$pc, number(spectrum$eigenvalue, 8), number(100 * spectrum$proportion, 2),
        number(100 * spectrum$cumulative, 2))
}

spectrum_header <- c("主成分", "特征值", "解释率（\\%）", "累计解释率（\\%）")
symbol <- function(name, to) sprintf("$%s_{%d}$", name, seq_len(to))

theme_chapter06 <- function() {
  theme_minimal(base_size = 11) +
    theme(
      panel.grid.minor = element_blank(),
      panel.grid.major = element_line(colour = "#E1E9EF", linewidth = 0.35),
      axis.text = element_text(colour = "#263746"),
      axis.title = element_text(colour = "#263746"),
      legend.position = "top"
    )
}

save_plot <- function(stem, plot, width, height) {
  ggsave(paste0(stem, ".pdf"), plot = plot, path = output, device = grDevices::cairo_pdf,
         width = width, height = height)
}

# 主书按观测行完整列出输入（九变量表由longtable提供外框）。
write_table("input-output-data", c("地区", "$Y_1$", "$Y_2$", "$Y_3$", "$X_1$", "$X_2$", "$X_3$"),
 cbind(input_output$region,
       number(as.matrix(input_output[c("y1", "y2", "y3", "x1", "x2")]), 1),
       number(input_output$x3, 0)), "lrrrrrr", sep = 3L)
# 直接摘录的总量保留原表精度，人口比值才额外显示三位小数。
production_cells <- cbind(production$region,
  number(production$x1, 1), number(production$x2, 3), number(production$x3, 3),
  number(production$x4, 3), number(production$x5, 1), number(production$x6, 1),
  number(production$x7, 1), number(production$x8, 0), number(production$x9, 3))
writeLines(paste(apply(production_cells, 1, paste, collapse = " & "), "\\\\"),
 file.path(output, "production-data.tex"), useBytes = TRUE)
# 案例 1：九指标相关矩阵 PCA。
x <- production[-1]
fit <- pca_chapter06(x)
spec <- pca_spectrum(fit)
write_table("production-spectrum", spectrum_header, spectrum_cells(spec), "crrr")
rank_grid <- c(1L, 2L, 3L, 4L, 5L, 9L)
truncation <- vapply(rank_grid, function(k) {
  discarded <- spec$eigenvalue[-seq_len(k)]
  c(retained = spec$cumulative[k],
    relative_f = sqrt(sum(discarded^2) / sum(spec$eigenvalue^2)),
    spectral = max(c(discarded, 0)))
}, numeric(3))
write_table(
  "production-truncation",
  c("保留阶数 $k$", "总方差保留（\\%）", "相对 Frobenius 误差（\\%）", "谱范数绝对误差"),
  cbind(rank_grid, number(100 * truncation["retained", ], 2),
        number(100 * truncation["relative_f", ], 2), number(truncation["spectral", ], 6)),
  "crrr"
)
write_table(
  "production-coefficients", c("原变量", "PC1", "PC2", "PC3"),
  cbind(symbol("X", to = 9), number(fit$rotation[, 1:3], 6)), "crrr"
)
loadings <- pca_correlation_loadings(fit, 1:3)
write_table(
  "production-loadings", c("原变量", "PC1 相关", "PC2 相关", "PC3 相关", "前三轴解释率（\\%）"),
  cbind(symbol("X", to = 9), number(loadings, 4), number(100 * rowSums(loadings^2), 2)), "crrrr"
)

score <- cbind(production["region"], as.data.frame(fit$x[, 1:3])) |>
  arrange(desc(PC1))
score_cells <- cbind(seq_len(nrow(score)), score$region, number(as.matrix(score[-1]), 4))
write_table(
  "production-scores", c("PC1 位次", "地区", "PC1", "PC2", "PC3"),
  score_cells, "rlrrr", sep = 3L
)

# 教学敏感性：只改 X1 的计量单位，保持原始观测含义不变。
x_new_unit <- mutate(x, x1 = x1 * 10000)
fit_raw <- pca_chapter06(x, standardize = FALSE)
fit_unit <- pca_chapter06(x_new_unit, standardize = FALSE)
fit_standardized_unit <- pca_chapter06(x_new_unit)
stopifnot(
  max(abs(fit_standardized_unit$x - fit$x)) < 1e-10,
  max(abs(cor(x, fit$x[, 1:3]) - loadings)) < 1e-12
)
unit_row <- function(model, label) {
  j <- which.max(abs(model$rotation[, 1]))
  leading <- head(order(model$x[, 1], decreasing = TRUE), 3)
  c(label, number(100 * pca_spectrum(model)$proportion[1], 2),
    sprintf("$X_%d$", j), number(model$rotation[j, 1], 4),
    paste(production$region[leading], collapse = "、"))
}
write_table(
  "production-units",
  c("首轴口径", "解释率（\\%）", "首要指标", "最大绝对系数", "PC1 前三"),
  rbind(unit_row(fit, "相关 PCA（两种单位）"),
        unit_row(fit_raw, "协方差 PCA（亿元）"),
        unit_row(fit_unit, "协方差 PCA（万元）")),
  "lrcrl", sep = 3L
)

scree <- ggplot(spec, aes(pc, eigenvalue)) +
  geom_hline(yintercept = 1, linetype = "dashed", linewidth = 0.5, colour = "#A34B32") +
  geom_line(colour = "#24577B", linewidth = 0.6) +
  geom_point(colour = "#24577B", size = 2.5) +
  scale_x_continuous(breaks = spec$pc) +
  scale_y_continuous(limits = c(0, max(spec$eigenvalue) * 1.08), expand = expansion(mult = c(0.01, 0.03))) +
  labs(x = "主成分序号", y = "相关矩阵的特征值") +
  theme_chapter06()
save_plot("production-scree", scree, 5.4, 3.15)

# 案例 2：生产条件与产出规模分别作相关矩阵 PCA。
input <- pca_chapter06(input_output[paste0("x", 1:3)])
outcome <- pca_chapter06(input_output[paste0("y", 1:3)])
write_table(
  "input-output-spectrum", c("指标组", spectrum_header),
  rbind(cbind("条件", spectrum_cells(pca_spectrum(input))),
        cbind("产出", spectrum_cells(pca_spectrum(outcome)))),
  "lcrrr"
)
parameter_cells <- function(fit, block, variable) {
  cbind(block, symbol(variable, to = 3), number(fit$rotation[, 1], 6),
        number(pca_correlation_loadings(fit, 1), 4))
}
write_table(
  "input-output-coefficients", c("指标组", "原变量", "PC1 系数", "与 PC1 相关"),
  rbind(parameter_cells(input, "条件", "X"), parameter_cells(outcome, "产出", "Y")), "lcrr"
)

io_scores <- tibble(
  region = input_output$region, input = input$x[, 1], outcome = outcome$x[, 1],
  input_rank = rank(-input), outcome_rank = rank(-outcome),
  input_z = as.numeric(scale(input)), outcome_z = as.numeric(scale(outcome))
) |>
  mutate(score_gap = outcome_z - input_z, rank_gap = input_rank - outcome_rank)
input_order <- arrange(io_scores, input_rank)
outcome_order <- arrange(io_scores, outcome_rank)
write_table(
  "input-output-scores", c("条件位次", "地区", "条件 PC1", "产出位次", "地区", "产出 PC1"),
  cbind(input_order$input_rank, input_order$region, number(input_order$input, 5),
        outcome_order$outcome_rank, outcome_order$region, number(outcome_order$outcome, 5)),
  "rlr@{\\qquad}rlr"
)
largest <- io_scores |> arrange(desc(abs(score_gap))) |> slice_head(n = 6)
write_table(
  "input-output-deviations", c("地区", "条件位次", "产出位次", "条件位次减产出位次", "标准化得分差"),
  cbind(largest$region, largest$input_rank, largest$outcome_rank, largest$rank_gap,
        number(largest$score_gap, 4)), "lrrrr"
)

highlight <- io_scores |> slice_max(abs(score_gap), n = 4, with_ties = FALSE)
other_regions <- filter(io_scores, !region %in% highlight$region)
common_limits <- range(c(io_scores$input_z, io_scores$outcome_z))
common_limits <- common_limits + c(-1, 1) * diff(common_limits) * 0.12
scatter <- ggplot(io_scores, aes(input_z, outcome_z)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed",
              colour = "#647684", linewidth = 0.5) +
  geom_point(data = other_regions, colour = "#24577B", size = 2.35, alpha = 0.9) +
  geom_point(data = highlight, colour = "#A34B32", shape = 17, size = 2.6) +
  ggrepel::geom_text_repel(data = highlight, aes(label = region), seed = 6,
                         min.segment.length = 0, colour = "#263746", size = 3.35) +
  scale_x_continuous(limits = common_limits) +
  scale_y_continuous(limits = common_limits) +
  coord_equal() +
  labs(x = "生产条件规模 PC1 标准化得分", y = "产出规模 PC1 标准化得分") +
  theme_chapter06()
save_plot("input-output-scatter", scatter, 5.25, 4.55)
