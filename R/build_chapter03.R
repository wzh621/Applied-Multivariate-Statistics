# 在 R 项目根目录运行 Rscript R/build_chapter03.R。
source("R/chapter03.R")
load("data/chapter03.rda")
output <- "../Book/generated/chapter03"
dir.create(output, recursive = TRUE, showWarnings = FALSE)

write_tex <- function(stem, lines) {
  writeLines(enc2utf8(lines), file.path(output, paste0(stem, ".tex")), useBytes = TRUE)
}

number <- function(x, digits) {
  formatC(x, digits = digits, format = "f", decimal.mark = ".")
}

write_table <- function(stem, headers, data, alignment, sep = 4L) {
  tex_row <- function(x) paste(paste(x, collapse = " & "), "\\\\")
  write_tex(stem, c(
    "{", "\\small", sprintf("\\setlength{\\tabcolsep}{%dpt}", sep),
    sprintf("\\begin{tabular}{@{}%s@{}}", alignment),
    "\\toprule", tex_row(headers), "\\midrule", apply(data, 1, tex_row),
    "\\bottomrule", "\\end{tabular}", "}"
  ))
}

write_matrix <- function(stem, matrix_data, digits, prefix = NULL) {
  matrix_data <- as.matrix(matrix_data)
  cells <- matrix(number(matrix_data, digits), nrow = nrow(matrix_data))
  rows <- apply(cells, 1, paste, collapse = " & ")
  write_tex(stem, c(prefix, "\\begin{pmatrix}",
                    paste0("  ", paste(rows, collapse = " \\\\\n  ")), "\\end{pmatrix}"))
}

reshape_two_blocks <- function(data) {
  data <- as.matrix(data)
  half <- ceiling(nrow(data) / 2)
  left <- data[seq_len(half), , drop = FALSE]
  right <- data[seq.int(half + 1L, nrow(data)), , drop = FALSE]
  if (nrow(right) < half) right <- rbind(right, rep("", ncol(right)))
  cbind(left, right)
}

pair_table <- function(labels, matrices, digits) {
  rows <- which(lower.tri(matrices[[1]]), arr.ind = TRUE)
  pairs <- paste(labels[rows[, 2]], labels[rows[, 1]], sep = "--")
  columns <- Map(function(m, d) number(m[rows], d), matrices, digits)
  cbind(pairs, do.call(cbind, columns))
}

write_test <- function(stem, result) {
  write_table(
    stem, c("统计量", "数值"),
    cbind(c("$T^2$", "$F$", "分子自由度", "分母自由度", "$p$ 值"),
          c(number(result["t2"], 4), number(result["f"], 4), result[c("df1", "df2")],
            number(result["p_value"], 6))),
    "lr"
  )
}

# 直辖市：距离对应样本行，余弦、协方差、相关对应指标列。
write_table("municipal-data", c("直辖市", "第一产业", "第二产业", "第三产业"),
            municipal, "lrrr")
mx <- as.matrix(municipal[-1])
municipal_d <- list(
  as.matrix(dist(mx)), as.matrix(dist(mx, method = "manhattan")),
  as.matrix(dist(mx, method = "maximum")), as.matrix(dist(mx, method = "minkowski", p = 3))
)
write_table("municipal-distances", c("城市配对", "$d_2$", "$d_1$", "$d_\\infty$", "$d_3$"),
            pair_table(municipal$city, municipal_d, c(3, 1, 1, 3)), "lrrrr")
write_matrix("municipal-cosine", cosine_columns(mx), 4)
write_matrix("municipal-cor", cor(mx), 4)
write_matrix("municipal-cov", cov(mx) / 1e6, 6, "10^{6}\\,")

# 五国：两种尺度分别用于欧氏距离与曼哈顿距离。
country_x <- as.matrix(countries[3:5])
country_std <- scale(country_x)
country_mad <- scale(country_x, center = apply(country_x, 2, median),
                     scale = apply(country_x, 2, mad, constant = 1))
write_table("countries-data",
            c("国家", "预期寿命（岁）", "平均受教育年限（年）", "人均 GDP（美元）"),
            cbind(countries$country, number(country_x[, 1], 1), number(country_x[, 2], 1), number(country_x[, 3], 2)),
            "lrrr")
country_d <- list(
  as.matrix(dist(country_std)), as.matrix(dist(country_std, method = "manhattan")),
  as.matrix(dist(country_mad)), as.matrix(dist(country_mad, method = "manhattan"))
)
write_table("countries-distances",
            c("国家配对", "$d_{2,\\mathrm{SD}}$", "$d_{1,\\mathrm{SD}}$",
              "$d_{2,\\mathrm{MAD}}$", "$d_{1,\\mathrm{MAD}}$"),
            pair_table(countries$country, country_d, rep(4, 4)), "lrrrr")

# 偏相关：边缘相关自由度 n-2，控制一个变量的偏相关自由度 n-3。
write_table("partial-data", c("$X$", "$Y$", "$Z$"), partial_data, "rrr")
coefficients <- partial_cor(partial_data)
df <- nrow(partial_data) - c(2, 3)
t_value <- coefficients * sqrt(df / (1 - coefficients^2))
write_table("partial-result", c("量", "估计值", "自由度", "双侧 $p$ 值"),
            cbind(c("$r_{XY}$", "$r_{XY\\cdot Z}$"), number(coefficients, 4), df,
                  number(2 * pt(-abs(t_value), df), 4)), "lrrr")

# 27 地区的土地经营面积。
write_table("land-data", rep(c("地区", "$X_1$", "$X_2$", "$X_3$"), 2),
            reshape_two_blocks(cbind(land$region, number(land$cropland, 4),
                                     number(land$forestland, 4), number(land$orchard, 4))),
            "lrrr@{\\qquad}lrrr", sep = 3L)
land_x <- as.matrix(land[-1])
write_matrix("land-mean", colMeans(land_x), 4)
write_test("land-test", one_sample_hotelling(land_x, as.numeric(land_reference[1, ])))

# 东、西部示例：完整展示三项比重，用人均 GDP 和前两项比重做检验。
east_west_print <- cbind(east_west$province, ifelse(east_west$region == "east", "东部", "西部"),
                         east_west$gdp, number(east_west$primary, 1),
                         number(east_west$secondary, 1), number(east_west$tertiary, 1))
write_table("east-west-data", c("地区", "分组", "人均 GDP（元）", "第一产业（\\%）",
                                "第二产业（\\%）", "第三产业（\\%）"),
            east_west_print, "llrrrr", sep = 3L)
east_west_numeric <- as.matrix(east_west[3:6])
east <- east_west_numeric[east_west$region == "east", , drop = FALSE]
west <- east_west_numeric[east_west$region == "west", , drop = FALSE]
write_table("east-west-means", c("指标", "东部均值", "西部均值"),
            cbind(c("人均 GDP（元）", "第一产业（\\%）", "第二产业（\\%）", "第三产业（\\%）"),
                  number(colMeans(east), 2), number(colMeans(west), 2)), "lrr")
write_test("east-west-test", two_sample_hotelling(east[, 1:3], west[, 1:3]))

# 28 地区收入和食品消费量，分组保留工作簿的 0/1 编码。
food_labels <- sprintf("$X_{%d}$", seq_len(10))
food_print <- cbind(food[1:2], lapply(food[3:12], number, digits = 2))
# 完整数据表由主书 longtable 提供标题、续页表头与来源。
food_rows <- apply(food_print, 1, paste, collapse = " & ")
write_tex("food-data", paste(food_rows, "\\\\"))
food_x <- as.matrix(food[3:12])
food_zero <- food_x[food$group == 0, , drop = FALSE]
food_one <- food_x[food$group == 1, , drop = FALSE]
food_means <- cbind(food_labels, number(colMeans(food_zero), 2), number(colMeans(food_one), 2))
write_table("food-means", rep(c("指标", "第 0 组", "第 1 组"), 2),
            reshape_two_blocks(food_means), "lrr@{\\qquad}lrr", sep = 3L)
write_test("food-test", two_sample_hotelling(food_zero, food_one))
