# 从 GitHub-Pages 根目录运行 Rscript R/build_chapter08.R（阅读第九章，对应分析）。
library(dplyr)
library(ggplot2)
load("data/chapter08.rda")
output <- "../Book/generated/chapter08"
dir.create(output, recursive = TRUE, showWarnings = FALSE)

write_table <- function(stem, headers, body, alignment, sep = 5, group_header = NULL) {
  tex_row <- function(x) paste(paste(x, collapse = " & "), "\\\\")
  lines <- c(
    "{", "\\small", sprintf("\\setlength{\\tabcolsep}{%spt}", sep),
    sprintf("\\begin{tabular}{@{}%s@{}}", alignment),
    "\\toprule", group_header, tex_row(headers), "\\midrule", apply(body, 1, tex_row),
    "\\bottomrule", "\\end{tabular}", "}"
  )
  writeLines(enc2utf8(lines), file.path(output, paste0(stem, ".tex")), useBytes = TRUE)
}

decimal <- function(x, digits = 2) formatC(x, digits = digits, format = "f", decimal.mark = ".")

with_margins <- function(x) {
  rbind(cbind(x, rowSums(x)), c(colSums(x), sum(x)))
}

write_coordinates <- function(stem, fit, row_labels, col_labels) {
  # 两组坐标并排排版，各有独立的类别标签。
  n <- max(length(row_labels), length(col_labels))
  block <- function(labels, coords) {
    body <- matrix("", nrow = n, ncol = 3)
    body[seq_along(labels), ] <- cbind(labels, decimal(coords[, 1:2], 3))
    body
  }
  write_table(
    paste0(stem, "-coordinates"), rep(c("类别", "轴 1", "轴 2"), 2),
    cbind(block(row_labels, fit$rows), block(col_labels, fit$cols)),
    "lrr@{\\hspace{1.6em}}lrr",
    group_header = c("\\multicolumn{3}{c}{行主坐标} & \\multicolumn{3}{c}{列主坐标}\\\\",
                     "\\cmidrule(lr){1-3}\\cmidrule(lr){4-6}")
  )
}

ca <- function(x) {
  stopifnot(all(is.finite(x)), all(x >= 0), all(rowSums(x) > 0), all(colSums(x) > 0))
  p <- x / sum(x)
  r <- rowSums(p)
  c <- colSums(p)
  baseline <- outer(r, c)
  z <- (p - baseline) / sqrt(baseline)
  fit <- svd(z)
  # 删除浮点运算造成的零奇异值，行列共享同一轴的方向。
  keep <- fit$d > 1e-12  # 与章内R/Python一致，删除中心化造成的零轴
  singular <- fit$d[keep]
  u <- fit$u[, keep, drop = FALSE]
  v <- fit$v[, keep, drop = FALSE]
  row_standard <- sweep(u, 1, sqrt(r), "/")
  anchor <- apply(abs(row_standard), 2, function(axis) which(axis >= max(axis) - 1e-12)[1])
  direction <- sign(row_standard[cbind(anchor, seq_along(singular))])
  u <- sweep(u, 2, direction, "*")
  v <- sweep(v, 2, direction, "*")
  rows <- sweep(u / sqrt(r), 2, singular, "*")
  cols <- sweep(v / sqrt(c), 2, singular, "*")
  inertia <- singular^2
  expected <- sum(x) * baseline
  # 用单元格偏离、轮廓距离和轴惯量分别核查 SVD 的计算口径。
  row_profiles <- sweep(p, 1, r, "/")
  col_profiles <- sweep(t(p), 1, c, "/")
  stopifnot(
    abs(sum(inertia) - sum((x - expected)^2 / expected) / sum(x)) < 1e-12,
    max(abs(rows %*% t(v / sqrt(c)) - (p / baseline - 1))) < 1e-12,
    max(abs(dist(rows) - dist(sweep(row_profiles, 2, sqrt(c), "/")))) < 1e-12,
    max(abs(dist(cols) - dist(sweep(col_profiles, 2, sqrt(r), "/")))) < 1e-12
  )
  list(inertia = inertia, rows = rows, cols = cols, expected = expected, z = z,
       P = p, r = r, c = c)
}

make_plot <- function(fit, row_labels, col_labels, stem, width = 6.1, height = 3.75) {
  points <- bind_rows(
    tibble(axis1 = fit$rows[, 1], axis2 = fit$rows[, 2], label = as.character(row_labels), group = "行类别"),
    tibble(axis1 = fit$cols[, 1], axis2 = fit$cols[, 2], label = as.character(col_labels), group = "列类别")
  )
  percent <- 100 * fit$inertia / sum(fit$inertia)
  chart <- ggplot(points, aes(axis1, axis2, colour = group)) +
    geom_hline(yintercept = 0, linetype = "dashed", colour = "#96A3AD", linewidth = 0.4) +
    geom_vline(xintercept = 0, linetype = "dashed", colour = "#96A3AD", linewidth = 0.4) +
    geom_point(aes(shape = group), size = 2.6) +
    ggrepel::geom_text_repel(aes(label = label), seed = 8, max.overlaps = Inf,
                            min.segment.length = 0, segment.alpha = 0.60,
                            size = 3.05, box.padding = 0.36, point.padding = 0.26) +
    scale_colour_manual(values = c("行类别" = "#244F7B", "列类别" = "#067464")) +
    scale_shape_manual(values = c("行类别" = 16, "列类别" = 17)) +
    scale_x_continuous(expand = expansion(mult = .16)) +
    scale_y_continuous(expand = expansion(mult = .22)) +
    coord_equal() +
    labs(x = sprintf("轴 1（%.2f%%）", percent[1]), y = sprintf("轴 2（%.2f%%）", percent[2])) +
    theme_minimal(base_size = 11) +
    theme(panel.grid.minor = element_blank(), panel.grid.major = element_line(colour = "#E6ECF1"),
          legend.position = "none", axis.title = element_text(colour = "#263746"))
  ggsave(paste0(stem, ".pdf"), chart, path = output, device = grDevices::cairo_pdf,
         width = width, height = height)
}

movie_matrix <- as.matrix(movies[-1])
movie_fit <- ca(movie_matrix)
movie_rows <- sub("-", "--", movies$age, fixed = TRUE)
movie_cols <- c("动作", "喜剧", "爱情", "恐怖", "悬疑", "科幻")
write_table("movies", c("年龄段", movie_cols, "合计"),
            cbind(c(movie_rows, "合计"), with_margins(movie_matrix)), "lrrrrrrr")
write_table("movies-residuals", c("年龄段", movie_cols),
            cbind(movie_rows, decimal(movie_fit$z, 4)), "lrrrrrr")
write_coordinates("movies", movie_fit, movie_rows, movie_cols)

anonymous_matrix <- as.matrix(anonymous[-1])
anonymous_fit <- ca(anonymous_matrix)
anonymous_rows <- paste("类别", anonymous$category)
anonymous_cols <- paste("组", seq_len(ncol(anonymous_matrix)))
write_table("anonymous-data", c("类别", seq_len(ncol(anonymous_matrix)), "合计"),
            cbind(c(anonymous$category, "合计"), with_margins(anonymous_matrix)),
            "lrrrrrrrrrrr", sep = 2.6)
write_coordinates("anonymous", anonymous_fit, anonymous_rows, anonymous_cols)
make_plot(anonymous_fit, anonymous_rows, anonymous_cols, "anonymous")

industry_matrix <- as.matrix(industry[-1])
industry_fit <- ca(industry_matrix)
industry_cols <- c("未上过学", "小学", "初中", "高中或中专", "大专", "本科及以上")
write_table("industry-data", c("行业", industry_cols, "合计"),
            cbind(c(industry$industry, "合计"), with_margins(industry_matrix)),
            "lrrrrrrr", sep = 3.1)
write_coordinates("industry", industry_fit, industry$industry, industry_cols)
make_plot(industry_fit, industry$industry, industry_cols, "industry")

education <- income |> filter(block == "education")
education_matrix <- as.matrix(education[3:5])
education_fit <- ca(education_matrix)
income_labels <- c("低收入", "一般收入", "高收入")
make_plot(education_fit, education$category, income_labels, "income", width = 5.8)
income_totals <- with_margins(education_matrix)
income_profiles <- sweep(income_totals[, 1:3], 1, income_totals[, 4], "/")
format_cell <- function(freq, prop) sprintf("%d（%s\\%%）", freq, decimal(100 * prop))
write_table(
  "income", c("学历层次", income_labels, "合计"),
  cbind(c(education$category, "合计"),
        matrix(format_cell(income_totals[, 1:3], income_profiles), ncol = 3),
        income_totals[, 4]),
  "lrrrr"
)
write_table("income-expected", c("学历层次", income_labels),
            cbind(education$category, decimal(education_fit$expected)), "lrrr")
write_coordinates("income", education_fit, education$category, income_labels)

purchases <- as.matrix(year_goods[-1])
purchases_fit <- ca(purchases)
foods_fit <- ca(purchases[, colnames(purchases) != "sugar"])
purchases_cols <- c("粮食", "鲜菜", "食用植物油", "肉", "禽类", "蛋类", "奶类", "鲜瓜果", "食糖")
write_table("purchases-data",
            c("年份", "粮食", "鲜菜", "植物油", "肉", "禽类", "蛋类", "奶类", "鲜瓜果", "食糖", "合计"),
            cbind(c(year_goods$year, "合计"), decimal(with_margins(purchases))),
            "lrrrrrrrrrr", sep = 2.3)
write_coordinates("purchases", purchases_fit, year_goods$year, purchases_cols)
make_plot(purchases_fit, year_goods$year, purchases_cols,
          "purchases", height = 3.7)

# 食品是人均实物量：轮廓、相对独立基准、轴贡献与表示质量分开报告。
food_profiles <- sweep(purchases, 1, rowSums(purchases), "/")
endpoint <- match(c(2019, 2024), year_goods$year)
write_table("purchases-change", c("食品", "2019数量", "2024数量", "2019份额（\\%）", "2024份额（\\%）", "差（百分点）"),
 cbind(purchases_cols, decimal(purchases[endpoint[1],],1),decimal(purchases[endpoint[2],],1),
       decimal(100*food_profiles[endpoint[1],],2),decimal(100*food_profiles[endpoint[2],],2),
       decimal(100*(food_profiles[endpoint[2],]-food_profiles[endpoint[1],]),2)),
 "lrrrrr",sep=3L)
food_ctr <- sweep(sweep(purchases_fit$cols[,1:2,drop=FALSE]^2,1,purchases_fit$c,"*"),
                  2,purchases_fit$inertia[1:2],"/")
food_cos2 <- rowSums(purchases_fit$cols[,1:2,drop=FALSE]^2)/rowSums(purchases_fit$cols^2)
write_table("purchases-quality",c("食品","列质量（\\%）","轴1贡献（\\%）","轴2贡献（\\%）","二维表示（\\%）"),
 cbind(purchases_cols,decimal(100*purchases_fit$c,3),decimal(100*food_ctr,2),decimal(100*food_cos2,2)),
 "lrrrr",sep=3L)

fits <- list(movie_fit, anonymous_fit, industry_fit, education_fit, purchases_fit, foods_fit)
inertia_row <- function(fit) {
  total <- sum(fit$inertia)
  first_two <- fit$inertia[1:2]
  c(decimal(total, 5), decimal(first_two, 5), decimal(100 * sum(first_two) / total))
}
write_table("inertia-summary",
            c("数据表", "总惯量", "轴 1 惯量", "轴 2 惯量", "前两轴（\\%）"),
            cbind(c("电影类型", "匿名分组", "行业与学历", "学历与收入", "九类食品", "不含食糖八类食品"),
                  t(vapply(fits, inertia_row, character(4)))),
            "lrrrr")

for (fit in fits) {
  cat("惯量", sum(fit$inertia), "轴占比", 100 * fit$inertia / sum(fit$inertia), "\n")
}
cat("学历表最小期望频数", min(education_fit$expected), "\n")
