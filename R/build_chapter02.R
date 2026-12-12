# 在配套讲义项目根目录运行 Rscript R/build_chapter02.R。
load("data/chapter02.rda")
output <- "../Book/generated/chapter02"
dir.create(output, recursive = TRUE, showWarnings = FALSE)

write_tex <- function(stem, lines) {
  writeLines(enc2utf8(lines), file.path(output, paste0(stem, ".tex")), useBytes = TRUE)
}

number <- function(x, digits) {
  formatC(x, digits = digits, format = "f", decimal.mark = ".")
}

matrix_tex <- function(x, digits) {
  x <- as.matrix(x)
  rows <- matrix(number(x, digits), nrow = nrow(x))
  lines <- apply(rows, 1, paste, collapse = " & ")
  c("\\begin{pmatrix}", paste0("  ", paste(lines, collapse = " \\\\\n  ")), "\\end{pmatrix}")
}

write_data_table <- function(name, data, digits) {
  # 左半表先列，右半表接续。按年鉴精度显示，去除小数末尾补齐的零。
  columns <- Map(function(x, d) {
    if (d == 0L) return(number(x, d))
    sub("\\.$", "", sub("0+$", "", number(x, d)))
  }, data[-1], digits)
  values <- as.matrix(data.frame(region = data$region, columns, check.names = FALSE))
  half <- ceiling(nrow(values) / 2)
  left <- values[seq_len(half), , drop = FALSE]
  right <- values[seq.int(half + 1L, nrow(values)), , drop = FALSE]
  if (nrow(right) < half) right <- rbind(right, rep("", ncol(values)))

  header <- rep(c("地区", sprintf("$X_%d$", seq_along(digits))), 2L)
  block_columns <- paste0("l", strrep("r", length(digits)))
  row_lines <- apply(cbind(left, right), 1, paste, collapse = " & ")
  write_tex(paste0(name, "-data"), c(
    "{", "\\small", "\\setlength{\\tabcolsep}{3pt}",
    sprintf("\\begin{tabular}{@{}%s@{\\qquad}%s@{}}", block_columns, block_columns),
    "\\toprule", paste(paste(header, collapse = " & "), "\\\\"),
    "\\midrule", paste(row_lines, "\\\\"), "\\bottomrule", "\\end{tabular}", "}"
  ))
}

write_statistics <- function(name, data, cov_scale = 1, cov_digits = 2, mean_digits = 2) {
  x <- as.matrix(data[-1])
  s <- cov(x)
  r <- cor(x)
  spectrum <- eigen(r, symmetric = TRUE)
  # 每列最大绝对成分为正，消除不同软件的整体符号差。
  signs <- apply(spectrum$vectors, 2, function(v) sign(v[which.max(abs(v))]))
  q <- sweep(spectrum$vectors, 2, signs, FUN = "*")

  r_rebuilt <- q %*% diag(spectrum$values) %*% t(q)
  stopifnot(
    max(abs(cov2cor(s) - r)) < 1e-12,
    max(abs(crossprod(q) - diag(ncol(q)))) < 1e-12,
    max(abs(r - r_rebuilt)) < 1e-12
  )

  write_tex(paste0(name, "-mean"), matrix_tex(colMeans(x), mean_digits))
  cov_prefix <- if (cov_scale != 1) sprintf("10^{%d}\\,", log10(cov_scale))
  write_tex(paste0(name, "-cov"), c(cov_prefix, matrix_tex(s / cov_scale, cov_digits)))
  write_tex(paste0(name, "-cor"), matrix_tex(r, 4))
  write_tex(paste0(name, "-eigenvalues"), matrix_tex(spectrum$values, 4))
  write_tex(paste0(name, "-eigenvectors"), matrix_tex(q, 4))

  cat(name, "相关矩阵谱分解重构最大逐项误差：",
      sprintf("%.3g", max(abs(r - r_rebuilt))), "\n")
}

write_data_table("income", income, c(0, 0, 0))
write_data_table("agriculture", agriculture, c(2, 3, 4, 0))
write_statistics("income", income, cov_scale = 1e8, cov_digits = 6)
write_statistics("agriculture", agriculture, cov_digits = 4, mean_digits = 4)

# 地区收入案例的谱分解与奇异值分解都作用于相关矩阵。
income_cor <- cor(as.matrix(income[-1]))
singular_values <- svd(income_cor, nu = 0, nv = 0)$d
stopifnot(max(abs(singular_values - eigen(income_cor, symmetric = TRUE)$values)) < 1e-12)
