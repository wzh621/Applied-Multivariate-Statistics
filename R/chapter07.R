# 第七章的两种提取方法。由 build_chapter07.R 调用。
factorability <- function(r, n) {
  p <- ncol(r)
  partial <- -cov2cor(solve(r))
  zero_diagonal <- r
  diag(partial) <- diag(zero_diagonal) <- 0
  r2 <- colSums(zero_diagonal^2)
  partial2 <- colSums(partial^2)
  df <- p * (p - 1) / 2
  logdet <- as.numeric(determinant(r, logarithm = TRUE)$modulus)
  chi_square <- -(n - 1 - (2 * p + 5) / 6) * logdet
  list(
    kmo = sum(r2) / sum(r2 + partial2), msa = r2 / (r2 + partial2),
    chi_square = chi_square, df = df,
    p = pchisq(chi_square, df, lower.tail = FALSE)
  )
}

orient_columns <- function(v) {
  signs <- apply(v, 2, function(x) sign(x[which.max(abs(x))]))
  sweep(v, 2, signs, "*")
}

varimax_loadings <- function(l) {
  rotated <- unclass(varimax(l, normalize = TRUE, eps = 1e-10)$loadings)
  order_by_ss <- order(colSums(rotated^2), decreasing = TRUE)
  orient_columns(rotated[, order_by_ss, drop = FALSE])
}

component_loadings <- function(r, k) {
  e <- eigen(r, symmetric = TRUE)
  keep <- seq_len(k)
  vectors <- orient_columns(e$vectors[, keep, drop = FALSE])
  loadings <- sweep(vectors, 2, sqrt(e$values[keep]), "*")
  list(values = e$values, vectors = vectors, unrotated = loadings,
       rotated = varimax_loadings(loadings))
}

principal_axis <- function(r, k, tolerance = 1e-8, max_iter = 1000L) {
  h2 <- 1 - 1 / diag(solve(r))
  keep <- seq_len(k)

  for (iteration in seq_len(max_iter)) {
    reduced <- r
    diag(reduced) <- h2
    e <- eigen(reduced, symmetric = TRUE)
    if (min(e$values[keep]) <= 0) stop("保留的主轴中有非正特征值")
    unrotated <- sweep(e$vectors[, keep, drop = FALSE], 2, sqrt(e$values[keep]), "*")
    h2_new <- rowSums(unrotated^2)

    if (max(abs(h2_new - h2)) < tolerance) {
      if (any(h2_new > 1)) stop("共同度超过一，主轴解不适定")
      return(list(rotated = varimax_loadings(unrotated), h2 = h2_new, iterations = iteration))
    }
    h2 <- h2_new
  }
  stop("主轴法在迭代限额内未收敛")
}

off_diagonal_fit <- function(r, loadings) {
  residual <- r - tcrossprod(loadings)
  pairs <- which(upper.tri(residual), arr.ind = TRUE)
  values <- residual[pairs]
  i <- which.max(abs(values))
  list(rms = sqrt(mean(values^2)), largest = abs(values[i]), pair = unname(pairs[i, ]))
}
