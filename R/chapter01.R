library(dplyr)
library(ggplot2)

## ---- read-data ----
read_chapter01 <- function() {
  data <- new.env()
  load("data/chapter01.rda", envir = data)
  as.list(data)
}

read_students <- function() {
  read_chapter01()$students
}

read_regions <- function() {
  read_chapter01()$regions
}

read_countries <- function() {
  read_chapter01()$countries
}

## ---- describe ----
describe <- function(x) {
  q <- quantile(x, c(0.25, 0.75), type = 2, names = FALSE)
  ci <- t.test(x)$conf.int
  sw <- shapiro.test(x)
  tibble(
    n = length(x), mean = mean(x), median = median(x),
    sd = sd(x), cv = 100 * sd(x) / mean(x),
    min = min(x), q1 = q[1], q3 = q[2], max = max(x),
    lcl = ci[1], ucl = ci[2],
    shapiro_w = unname(sw$statistic), shapiro_p = sw$p.value
  )
}

## ---- transform ----
z_score <- function(x) {
  (x - mean(x)) / sd(x)
}

transform_students <- function(students) {
  students |>
    mutate(
      log_height = log(height),
      log_weight = log(weight),
      bmi = weight / (height / 100)^2,
      z_height = z_score(height),
      z_weight = z_score(weight)
    )
}

## ---- group-summary ----
group_summary <- function(students) {
  students |>
    group_by(sex) |>
    summarise(
      n = n(),
      mean_height = mean(height),
      cv_height = 100 * sd(height) / mean_height,
      mean_weight = mean(weight),
      cv_weight = 100 * sd(weight) / mean_weight,
      .groups = "drop"
    )
}

## ---- region-outliers ----
find_region_outliers <- function(regions, threshold = 2.5) {
  regions |>
    mutate(z = z_score(computers)) |>
    filter(abs(z) > threshold)
}

## ---- robust ----
height_robust <- function(students) {
  x <- sort(students$height)
  n <- length(x)
  k <- ceiling(0.05 * n)
  test <- shapiro.test(x)
  c(trim_n = k, trim_mean = mean(x[(k + 1):(n - k)]),
    iqr = IQR(x, type = 2), mad = mad(x, constant = 1),
    shapiro_w = unname(test$statistic), shapiro_p = test$p.value)
}

height_stem <- function(students) {
  h <- students$height
  bins <- seq(floor(max(h) / 5), floor(min(h) / 5), by = -1)
  leaves <- vapply(bins, function(bin) {
    paste(sort(h[h %/% 5 == bin] %% 10), collapse = " ")
  }, character(1))
  tibble(stem = bins %/% 2, leaves = leaves, n = lengths(strsplit(leaves, " ")))
}

## ---- plots ----
plot_blue <- "#24577B"
plot_rust <- "#A34B32"
plot_ink <- "#263746"
plot_fill <- "#C7DEEB"

chapter01_theme <- function() {
  theme_minimal(base_size = 11) +
    theme(
      panel.grid.major.x = element_blank(),
      panel.grid.major.y = element_line(colour = "#E1E9EF", linewidth = 0.35),
      panel.grid.minor = element_blank(),
      axis.line = element_line(colour = "#647684", linewidth = 0.35),
      axis.ticks = element_line(colour = "#647684", linewidth = 0.35),
      axis.text = element_text(colour = plot_ink),
      axis.title = element_text(colour = plot_ink),
      legend.position = "top"
    )
}

normal_hist <- function(x, breaks, xlab) {
  ggplot(tibble(x), aes(x)) +
    geom_histogram(
      aes(y = after_stat(density)), breaks = breaks, closed = "left",
      fill = plot_fill, colour = "white", linewidth = 0.45
    ) +
    stat_function(
      fun = dnorm, args = list(mean = mean(x), sd = sd(x)),
      xlim = range(breaks), n = 250, colour = plot_blue, linewidth = 0.8
    ) +
    scale_y_continuous(expand = expansion(mult = c(0, 0.08))) +
    labs(x = xlab, y = "Density") +
    chapter01_theme()
}

student_hist <- function(students) {
  normal_hist(students$height, seq(147.5, 187.5, 5), "H (cm)")
}

student_qq <- function(students) {
  # 参考线通过标准正态分位数与样本 type 2 四分位数的对应点。
  p <- c(0.25, 0.75)
  z <- qnorm(p)
  q <- quantile(students$height, p, type = 2, names = FALSE)
  slope <- diff(q) / diff(z)

  ggplot(students, aes(sample = height)) +
    geom_abline(intercept = q[1] - slope * z[1], slope = slope,
                colour = plot_rust, linewidth = 0.65) +
    stat_qq(colour = plot_blue, size = 2) +
    labs(x = "Theoretical quantiles", y = "Observed H (cm)") +
    chapter01_theme()
}

plot_sex <- function(sex) {
  factor(sex, levels = c(1, 2), labels = c("Male", "Female"))
}

student_scatter <- function(students) {
  students |>
    mutate(group = plot_sex(sex)) |>
    ggplot(aes(height, weight, colour = group, shape = group)) +
    geom_point(size = 2.45, alpha = 0.9) +
    scale_colour_manual(values = c(Male = plot_blue, Female = plot_rust), name = NULL) +
    scale_shape_manual(values = c(Male = 16, Female = 17), name = NULL) +
    labs(x = "H (cm)", y = "W (kg)") +
    chapter01_theme()
}

student_box <- function(students) {
  students |>
    mutate(group = plot_sex(sex)) |>
    ggplot(aes(group, height, fill = group)) +
    geom_boxplot(quantile.type = 2, width = 0.48, colour = plot_ink) +
    scale_fill_manual(values = c(Male = plot_fill, Female = "#F1D4C6"), guide = "none") +
    labs(x = NULL, y = "H (cm)") +
    chapter01_theme()
}

student_box_all <- function(students) {
  ggplot(students, aes("All students", height)) +
    geom_boxplot(quantile.type = 2, width = 0.32, colour = plot_ink, fill = plot_fill) +
    labs(x = NULL, y = "H (cm)") +
    chapter01_theme()
}

region_hist <- function(regions) {
  breaks <- seq(floor(min(regions$computers) / 10) * 10,
                (floor(max(regions$computers) / 10) + 1) * 10, by = 10)
  normal_hist(regions$computers, breaks, "Y (computers per 100 households)")
}

region_scatter <- function(regions, x = c("consumption", "gdp")) {
  x <- match.arg(x)
  xlab <- if (x == "consumption") expression(X[1]~"(yuan)") else expression(X[2]~"(yuan)")

  regions |>
    mutate(flagged = abs(z_score(computers)) > 2.5) |>
    ggplot(aes(.data[[x]], computers, colour = flagged, shape = flagged)) +
    geom_point(size = 2.35) +
    scale_colour_manual(values = c(plot_blue, plot_rust), guide = "none") +
    scale_shape_manual(values = c(16, 17), guide = "none") +
    labs(x = xlab, y = "Y (per 100 households)") +
    chapter01_theme()
}
