# 第六章主成分分析。由 build_chapter06.R 调用。
pca_chapter06 <- function(x, standardize = TRUE) {
  fit <- prcomp(x, center = TRUE, scale. = standardize)
  # 各轴最大绝对系数为正。若并列，which.max 取变量原顺序的第一项。
  signs <- apply(fit$rotation, 2, function(v) sign(v[which.max(abs(v))]))
  fit$rotation <- sweep(fit$rotation, 2, signs, "*")
  fit$x <- sweep(fit$x, 2, signs, "*")
  fit
}

pca_spectrum <- function(pca) {
  eigenvalue <- pca$sdev^2
  proportion <- eigenvalue / sum(eigenvalue)
  data.frame(pc = seq_along(eigenvalue), eigenvalue, proportion, cumulative = cumsum(proportion))
}

pca_correlation_loadings <- function(pca, components) {
  sweep(pca$rotation[, components, drop = FALSE], 2, pca$sdev[components], "*")
}
