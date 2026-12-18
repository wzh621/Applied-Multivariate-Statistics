# 在配套讲义项目根目录运行 Rscript R/build_chapter09.R。
library(ggplot2)
load("data/chapter09.rda")
output <- "../Book/generated/chapter09"
dir.create(output, recursive = TRUE, showWarnings = FALSE)

decimal <- function(x, digits = 3) formatC(x, digits = digits, format = "f", decimal.mark = ".")

write_table <- function(stem, headers, body, alignment, sep = 4) {
  row <- function(x) paste(paste(x, collapse = " & "), "\\\\")
  lines <- c(
    "{", "\\small", sprintf("\\setlength{\\tabcolsep}{%spt}", sep),
    sprintf("\\begin{tabular}{@{}%s@{}}", alignment),
    "\\toprule", row(headers), "\\midrule", apply(body, 1, row),
    "\\bottomrule", "\\end{tabular}", "}"
  )
  writeLines(enc2utf8(lines), file.path(output, paste0(stem, ".tex")), useBytes = TRUE)
}

inverse_root <- function(r) {
  spectral <- eigen(r, symmetric = TRUE)
  stopifnot(min(spectral$values) > max(spectral$values) * 1e-12)
  sweep(spectral$vectors, 2, sqrt(spectral$values), "/") %*% t(spectral$vectors)
}

fit_cca <- function(x, y) {
  # 两个标准化矩阵都以 n-1 为分母，保持相关、得分和载荷的口径一致。
  zx <- scale(x)
  zy <- scale(y)
  n <- nrow(zx)
  p <- ncol(zx)
  q <- ncol(zy)
  roots <- seq_len(min(p, q))
  rxx <- crossprod(zx) / (n - 1)
  ryy <- crossprod(zy) / (n - 1)
  rxy <- crossprod(zx, zy) / (n - 1)
  ix <- inverse_root(rxx)
  iy <- inverse_root(ryy)
  decomp <- svd(ix %*% rxy %*% iy)
  rho <- decomp$d
  a <- ix %*% decomp$u
  b <- iy %*% decomp$v
  # 每对得分同步翻转，令绝对值最大的 X 组组内载荷取正。
  load_x <- rxx %*% a
  anchors <- max.col(t(abs(load_x)), ties.method = "first")
  signs <- sign(load_x[cbind(anchors, roots)])
  a <- sweep(a, 2, signs, "*")
  b <- sweep(b, 2, signs, "*")
  u <- zx %*% a
  v <- zy %*% b
  lx <- cor(zx, u)
  ly <- cor(zy, v)
  cx <- cor(zx, v)
  cy <- cor(zy, u)
  stopifnot(
    max(abs(cov(u) - diag(length(roots)))) < 1e-9,
    max(abs(cov(v) - diag(length(roots)))) < 1e-9,
    max(abs(cor(u, v) - diag(rho, length(roots)))) < 1e-9,
    max(abs(rho - cancor(zx, zy)$cor)) < 1e-9,
    max(abs(cx - sweep(lx, 2, rho, "*"))) < 1e-9,
    max(abs(cy - sweep(ly, 2, rho, "*"))) < 1e-9
  )

  # Wilks 检验按由大到小的根，依次考察第 k 根及其后的根。
  lambda <- vapply(roots, function(k) prod(1 - rho[k:length(rho)]^2), numeric(1))
  statistic <- -(n - 1 - (p + q + 1) / 2) * log(lambda)
  df <- (p - roots + 1) * (q - roots + 1)
  list(rho = rho, a = a, b = b, u = u, v = v, lx = lx, ly = ly, cx = cx, cy = cy,
       rxy = rxy, zx = zx, zy = zy, lambda = lambda, statistic = statistic, df = df,
       p_value = pchisq(statistic, df, lower.tail = FALSE),
       red_x = colMeans(cx^2), red_y = colMeans(cy^2))
}

axis_label <- function(prefix, n) sprintf("$%s_{%d}$", prefix, seq_len(n))
p_label <- function(p) ifelse(p < .001, "$<0.001$", decimal(p))

write_case <- function(stem, data, digits, regions) {
  x <- as.matrix(data[startsWith(names(data), "x")])
  y <- as.matrix(data[startsWith(names(data), "y")])
  p <- ncol(x)
  q <- ncol(y)
  fit <- fit_cca(x, y)
  rows <- seq_len(nrow(data))
  stopifnot(!anyNA(rows))
  x_label <- axis_label("X", p)
  y_label <- axis_label("Y", q)
  raw <- Map(decimal, as.data.frame(cbind(x, y)[rows, , drop = FALSE]), digits)
  write_table(paste0(stem, "-data"), c("地区", x_label, y_label),
              cbind(data$region[rows], do.call(cbind, raw)), paste0("l", strrep("r", p + q)), sep = 2.7)
  write_table(
    paste0(stem, "-roots"),
    c("起始轴", "$\\rho_k$", "$\\rho_k^2$", "$\\Lambda_k$", "$\\chi^2$", "自由度", "$p$"),
    cbind(seq_along(fit$rho), decimal(fit$rho, 6), decimal(fit$rho^2, 5),
          decimal(fit$lambda, 6), decimal(fit$statistic, 2), fit$df, p_label(fit$p_value)),
    "rrrrrrr"
  )
  write_table(
    paste0(stem, "-loads"),
    c("指标", "系数 1", "组内 1", "跨组 1", "系数 2", "组内 2", "跨组 2"),
    cbind(c(x_label, y_label),
          decimal(cbind(c(fit$a[, 1], fit$b[, 1]), c(fit$lx[, 1], fit$ly[, 1]),
                        c(fit$cx[, 1], fit$cy[, 1]), c(fit$a[, 2], fit$b[, 2]),
                        c(fit$lx[, 2], fit$ly[, 2]), c(fit$cx[, 2], fit$cy[, 2])))),
    "crrrrrr"
  )
  write_table(
    paste0(stem, "-scores"), c("地区", "$u_{i1}$", "$v_{i1}$", "$u_{i2}$", "$v_{i2}$"),
    cbind(data$region[rows], decimal(cbind(fit$u[rows, 1], fit$v[rows, 1], fit$u[rows, 2], fit$v[rows, 2]))),
    "lrrrr"
  )

  plot_data <- data.frame(
    region = rep(data$region, 2), x = c(fit$u[, 1:2]), y = c(fit$v[, 1:2]),
    pair = rep(sprintf("第 %d 对（r = %.4f）", 1:2, fit$rho[1:2]), each = nrow(data))
  )
  label_regions <- if (stem == "investment") c("西藏", "陕西", "上海") else regions[c(1, 3, 5)]
  labelled <- subset(plot_data, region %in% label_regions)
  fig <- ggplot(plot_data, aes(x, y)) +
    geom_hline(yintercept = 0, linewidth = .35, colour = "#A6B3BE") +
    geom_vline(xintercept = 0, linewidth = .35, colour = "#A6B3BE") +
    geom_point(colour = "#23577C", alpha = .82, size = 2.25) +
    ggrepel::geom_text_repel(data = labelled, aes(label = region), seed = 9, size = 2.8,
                            colour = "#146E61", max.overlaps = Inf, min.segment.length = 0) +
    facet_wrap(vars(pair), nrow = 1, scales = "free") +
    labs(x = "X 组典型得分", y = "Y 组典型得分") +
    theme_minimal(base_size = 11) +
    theme(panel.grid.minor = element_blank(), panel.grid.major = element_line(colour = "#E3EAF0"),
          strip.text = element_text(colour = "#19384E", face = "bold"),
          panel.spacing = grid::unit(1.15, "lines"))
  ggsave(file.path(output, paste0(stem, "-scores.pdf")), fig, width = 6.2, height = 2.8,
         device = grDevices::cairo_pdf)
  cat(stem, "\n")
  print(round(cbind(rho = fit$rho, p = fit$p_value, x = fit$red_x, y = fit$red_y), 6))
  fit
}

selected <- c("北京", "上海", "江苏", "山东", "广东")
industry_fit <- write_case("industry", industry, rep(1, 8), selected)
agriculture_fit <- write_case("agriculture", agriculture, c(4, 4, 4, 1, 2, 1), selected)
investment_fit <- write_case("investment", investment, rep(2, 8), c("上海", "江苏", "山东", "广东", "四川"))
industry_reduced <- fit_cca(industry[c("x1", "x2", "x4", "x5", "x6")], industry[c("y1", "y2")])
cat("工业营业成本与营业收入相关", cor(industry$x3, industry$y2),
    "去掉成本后", industry_reduced$rho, "\n")
write_table("agriculture-cross", c("投入", axis_label("Y", 3)),
            cbind(axis_label("X", 3), decimal(agriculture_fit$rxy, 4)), "crrr")
cat("农业北京 X 组标准化", agriculture_fit$zx[1, ],
    "系数", agriculture_fit$a[, 1], "\n")
