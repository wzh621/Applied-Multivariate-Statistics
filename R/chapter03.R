# 第三章案例计算。由 build_chapter03.R 从项目根目录调用。
one_sample_hotelling <- function(x, mu0) {
  n <- nrow(x)
  p <- ncol(x)
  delta <- colMeans(x) - mu0
  t2 <- n * as.numeric(crossprod(delta, solve(cov(x), delta)))
  f <- (n - p) * t2 / (p * (n - 1))
  c(t2 = t2, f = f, df1 = p, df2 = n - p, p_value = pf(f, p, n - p, lower.tail = FALSE))
}

two_sample_hotelling <- function(x, y) {
  n <- nrow(x)
  m <- nrow(y)
  p <- ncol(x)
  pooled <- ((n - 1) * cov(x) + (m - 1) * cov(y)) / (n + m - 2)
  delta <- colMeans(x) - colMeans(y)
  t2 <- n * m / (n + m) * as.numeric(crossprod(delta, solve(pooled, delta)))
  df2 <- n + m - p - 1
  f <- df2 * t2 / (p * (n + m - 2))
  c(t2 = t2, f = f, df1 = p, df2 = df2, p_value = pf(f, p, df2, lower.tail = FALSE))
}

cosine_columns <- function(x) {
  x <- as.matrix(x)
  unit <- sweep(x, 2, sqrt(colSums(x^2)), "/")
  crossprod(unit)
}

partial_cor <- function(data) {
  r <- cor(data)
  partial <- (r["x", "y"] - r["x", "z"] * r["y", "z"]) /
    sqrt((1 - r["x", "z"]^2) * (1 - r["y", "z"]^2))
  c(marginal = r["x", "y"], partial = partial)
}
