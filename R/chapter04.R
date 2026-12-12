# 第四章主书所用聚类和绘图。由 build_chapter04.R 调用。
library(dplyr)
library(ggplot2)

cluster_matrix <- function(data, columns) {
  x <- as.matrix(data[columns])
  rownames(x) <- data$region
  x
}

lloyd <- function(x, centers) {
  set.seed(42)
  kmeans(x, centers, algorithm = "Lloyd", nstart = 100, iter.max = 100)
}

label_by_mean <- function(cluster, variable) {
  group_means <- tapply(variable, cluster, mean)
  order <- names(sort(group_means, decreasing = TRUE))
  match(as.character(cluster), order)
}

cluster_summary <- function(data, cluster) {
  data |>
    mutate(cluster = cluster) |>
    group_by(cluster) |>
    summarise(n = n(), across(where(is.numeric), mean), .groups = "drop")
}

# hclust 中负数指向叶节点，正数指向已合并节点。
tree_segments <- function(tree) {
  n <- length(tree$order)
  y <- c(match(seq_len(n), tree$order), rep(NA_real_, n - 1L))
  heights <- c(rep(0, n), tree$height)
  segments <- vector("list", n - 1L)

  for (i in seq_len(n - 1L)) {
    children <- tree$merge[i, ]
    pos <- ifelse(children < 0, -children, n + children)
    y[n + i] <- mean(y[pos])
    height <- tree$height[i]
    segments[[i]] <- data.frame(
      x = c(heights[pos], height),
      xend = height,
      y = c(y[pos], y[pos[1]]),
      yend = c(y[pos], y[pos[2]])
    )
  }
  bind_rows(segments)
}

chapter04_theme <- function() {
  theme_minimal(base_size = 11) +
    theme(
      panel.grid.major.y = element_blank(),
      panel.grid.major.x = element_line(colour = "#E1E9EF", linewidth = 0.35),
      panel.grid.minor = element_blank(),
      axis.line.x = element_line(colour = "#647684", linewidth = 0.35),
      axis.ticks.x = element_line(colour = "#647684", linewidth = 0.35),
      axis.text = element_text(colour = "#263746"),
      axis.title = element_text(colour = "#263746")
    )
}

plot_tree <- function(tree, x_label, k = NULL) {
  graph <- ggplot(tree_segments(tree)) +
    geom_segment(aes(x, y, xend = xend, yend = yend),
                 colour = "#24577B", linewidth = 0.55) +
    scale_y_reverse(breaks = seq_along(tree$order), labels = tree$labels[tree$order]) +
    scale_x_continuous(expand = expansion(mult = c(0.015, 0.05))) +
    labs(x = x_label, y = NULL) +
    chapter04_theme()
  if (!is.null(k)) {
    n <- length(tree$order)
    cut_height <- mean(tree$height[c(n - k, n - k + 1L)])
    graph <- graph +
      geom_vline(xintercept = cut_height, colour = "#A34B32",
                 linetype = "dashed", linewidth = 0.55)
  }
  graph
}
