# 从讲义项目根目录运行 Rscript R/build_chapter05.R。
library(dplyr)
library(ggplot2)
load("data/chapter05.rda")
output <- "../Book/generated/chapter05"
dir.create(output, recursive = TRUE, showWarnings = FALSE)

# 两组线性判别模型。仅使用训练样本估计参数。
fit_discriminant <- function(x, group, prior = c(0.5, 0.5)) {
  x <- as.matrix(x)
  groups <- split(seq_len(nrow(x)), group)
  n <- lengths(groups)
  means <- do.call(rbind, lapply(groups, function(rows) colMeans(x[rows, , drop = FALSE])))
  within <- lapply(groups, function(rows) cov(x[rows, , drop = FALSE]))
  pooled <- Reduce("+", Map(function(s, size) (size - 1) * s, within, n)) / (sum(n) - length(n))
  coefficient <- solve(pooled, t(means))
  intercept <- log(prior) - 0.5 * colSums(t(means) * coefficient)
  list(means = means, covariance = within, pooled = pooled, coefficient = coefficient,
       intercept = intercept, labels = as.integer(names(groups)))
}

classify <- function(fit, new_data) {
  score <- sweep(as.matrix(new_data) %*% fit$coefficient, 2, fit$intercept, "+")
  difference <- score[, 1] - score[, 2]
  data.frame(group = fit$labels[max.col(score, ties.method = "first")],
             p1 = plogis(difference), p2 = plogis(-difference))
}

number <- function(x, digits) {
  formatC(x, digits = digits, format = "f", decimal.mark = ".")
}

write_tex <- function(stem, lines) {
  writeLines(enc2utf8(lines), file.path(output, paste0(stem, ".tex")), useBytes = TRUE)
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

write_matrix <- function(stem, x, digits) {
  x <- as.matrix(x)
  cells <- matrix(number(x, digits), nrow = nrow(x))
  rows <- apply(cells, 1, paste, collapse = " & ")
  write_tex(stem, c("\\begin{pmatrix}", paste0("  ", paste(rows, collapse = " \\\\\n  ")),
                    "\\end{pmatrix}"))
}

show_group <- function(x) ifelse(is.na(x), "待判", as.character(x))
theme_chapter05 <- function() {
  theme_minimal(base_size = 11) +
    theme(
      panel.grid.minor = element_blank(),
      panel.grid.major = element_line(colour = "#E1E9EF", linewidth = 0.35),
      axis.text = element_text(colour = "#263746"),
      axis.title = element_text(colour = "#263746"),
      strip.text = element_text(colour = "#263746", face = "bold"),
      legend.position = "top"
    )
}

save_plot <- function(stem, plot, width, height) {
  ggsave(paste0(stem, ".pdf"), plot = plot, path = output, device = grDevices::cairo_pdf,
         width = width, height = height)
}

# 企业示例使用原始刻度，与手稿的公式对应。
enterprise_x <- as.matrix(enterprise[2:5])
squared <- rowSums(sweep(enterprise_x[1:3, ], 2, enterprise_x[4, ], "-")^2)
write_table(
  "enterprise-distances", c("类别或样本", "$x_1$", "$x_2$", "$x_3$", "$x_4$", "平方距离"),
  cbind(c("健康组重心", "亚健康组重心", "不健康组重心", "待判企业"), enterprise_x,
        c(number(squared, 2), "—")), "lrrrrr"
)

# 学生成绩：训练样本估计类均值和协方差，序号 14、15 只参与预测。
student_train <- !is.na(students$group)
student_x <- as.matrix(students[2:3])
student_fit <- fit_discriminant(student_x[student_train, ], students$group[student_train])
student_new <- student_x[!student_train, ]
student_pred <- classify(student_fit, student_new)
student_w <- student_fit$coefficient[, 1] - student_fit$coefficient[, 2]
student_threshold <- -diff(rev(student_fit$intercept))
student_distance <- sapply(1:2, function(i) {
  mahalanobis(student_new, student_fit$means[i, ], student_fit$covariance[[i]])
})
write_table("students-data", c("序号", "文科平均成绩", "理科平均成绩", "组别"),
            cbind(students[1:3], group = show_group(students$group)), "crrc")
for (i in 1:2) {
  write_matrix(paste0("students-mean", i), student_fit$means[i, ], 4)
  write_matrix(paste0("students-cov", i), student_fit$covariance[[i]], 4)
}
write_matrix("students-pooled", student_fit$pooled, 4)
write_matrix("students-fisher", student_w, 6)
write_table(
  "students-predictions",
  c("序号", "$d_1^2$（分组协方差）", "$d_2^2$（分组协方差）", "Fisher 投影", "判别组"),
  cbind(students$id[!student_train], number(student_distance, 4),
        number(drop(student_new %*% student_w), 4), student_pred$group), "crrrc", sep = 3L
)
student_labels <- c("第 1 组（偏文科）", "第 2 组（偏理科）", "待判")
student_plot_data <- students |>
  mutate(label = factor(if_else(is.na(group), 3, group), levels = 1:3, labels = student_labels))
student_plot <- ggplot(student_plot_data, aes(humanities, science, colour = label, shape = label)) +
  geom_abline(intercept = student_threshold / student_w[2], slope = -student_w[1] / student_w[2],
              linetype = "dashed", colour = "#647684", linewidth = 0.6) +
  geom_point(size = 2.7, stroke = 1.1) +
  geom_text(data = filter(student_plot_data, is.na(group)), aes(label = id),
            nudge_y = 2.8, colour = "#263746", size = 3.4, show.legend = FALSE) +
  scale_colour_manual(values = c("#24577B", "#A34B32", "#263746"), name = NULL) +
  scale_shape_manual(values = c(16, 17, 5), name = NULL) +
  labs(x = "文科平均成绩", y = "理科平均成绩") +
  theme_chapter05()
save_plot("students-lda", student_plot, 5.5, 3.5)

# 农业：2024年重新分组，原四变量组合仅为预设对照。
ag_train <- filter(agriculture, !is.na(group))
ag_test <- filter(agriculture, is.na(group))
ag_variables <- c("x1", "x2", "x3", "x5")
ag_sensitivity <- setdiff(ag_variables, "x1")
ag_fit <- fit_discriminant(ag_train[ag_variables], ag_train$group)
ag_sensitivity_fit <- fit_discriminant(ag_train[ag_sensitivity], ag_train$group)
ag_predict <- classify(ag_fit, ag_test[ag_variables])
ag_sensitivity_predict <- classify(ag_sensitivity_fit, ag_test[ag_sensitivity])
# 两组情形用 0/1 等价编码下的嵌套回归偏 F，复现训练样本逐步纳入/剔除轨迹。
partial_f <- function(data, reduced, full) {
  fit <- function(vars) {
    formula <- if (length(vars)) reformulate(vars, response = "group") else group ~ 1
    lm(formula, data = data)
  }
  a <- fit(reduced)
  b <- fit(full)
  test <- anova(a, b)
  c(partial_r2 = (deviance(a) - deviance(b)) / deviance(a),
    F = test$F[2], p_value = test$"Pr(>F)"[2])
}
selected <- character()
candidates <- paste0("x", 1:6)
events <- list()
log_event <- function(action, variable, result) {
  c(action, sprintf("$X_%s$", substring(variable, 2)),
    number(result["partial_r2"], 4), number(result["F"], 4), number(result["p_value"], 5))
}

repeat {
  unselected <- setdiff(candidates, selected)
  if (!length(unselected)) break
  tests <- vapply(unselected, function(v) partial_f(ag_train, selected, c(selected, v)), numeric(3))
  best <- which.min(tests[3, ])
  if (tests[3, best] > 0.15) break
  variable <- unselected[best]
  selected <- c(selected, variable)
  events[[length(events) + 1L]] <- log_event("纳入", variable, tests[, best])

  repeat {
    tests <- vapply(selected, function(v) partial_f(ag_train, setdiff(selected, v), selected), numeric(3))
    worst <- which.max(tests[3, ])
    if (tests[3, worst] <= 0.15) break
    events[[length(events) + 1L]] <- log_event("剔除", selected[worst], tests[, worst])
    selected <- selected[-worst]
  }
}
# 新筛选结果为主模型；历史四指标只是预设对照，不强求入选相同。
ag_fixed_fit <- ag_fit
ag_fixed_predict <- ag_predict
main_variables <- selected
ag_fit <- fit_discriminant(ag_train[main_variables], ag_train$group)
ag_predict <- classify(ag_fit, ag_test[main_variables])
write_table("agriculture-selection", c("步骤", "操作", "指标", "偏 $R^2$", "$F$", "$p$ 值"),
            cbind(seq_along(events), do.call(rbind, events)), "clcrrr")

stat_names <- c("$X_1$", "$X_2$", "$X_3$", "$X_5$")
ag_long <- bind_rows(lapply(seq_along(ag_variables), function(i) {
  data.frame(variable = stat_names[i], value = ag_train[[ag_variables[i]]], group = ag_train$group)
}))
write_table("agriculture-coefficients", c("系数", "第 1 组", "第 2 组"),
            cbind(c("常数项", sprintf("$X_%s$",substring(main_variables,2))),
                  number(rbind(ag_fit$intercept, ag_fit$coefficient), 6)), "lrr")
write_table(
  "agriculture-predictions",
  c("地区", "主模型", "$p_1$", "固定四项", "$p_1$", "去 $X_1$", "$p_1$"),
  cbind(ag_test$region, ag_predict$group, number(ag_predict$p1, 4),
        ag_fixed_predict$group,number(ag_fixed_predict$p1,4),
        ag_sensitivity_predict$group, number(ag_sensitivity_predict$p1, 4)),
  "lcrcrcr", sep = 3L
)
ag_plot_data <- ag_long |>
  mutate(
    panel = factor(variable, levels = stat_names,
                   labels = c("X1 人均农业产值（元/人）", "X2 农业比重",
                              "X3 农作物播种面积比重（%）", "X5 人均农作物播种面积（亩/人）")),
    group_label = factor(group, levels = 1:2, labels = c("第 1 组", "第 2 组"))
  )
ag_plot <- ggplot(ag_plot_data, aes(group_label, value, fill = group_label)) +
  geom_boxplot(quantile.type = 2, width = 0.48, colour = "#263746", outlier.size = 1.8) +
  stat_summary(fun = mean, geom = "point", shape = 18, size = 2.4, colour = "#263746") +
  facet_wrap(vars(panel), ncol = 2, scales = "free_y") +
  scale_fill_manual(values = c("#C7DEEB", "#F1D4C6"), guide = "none") +
  labs(x = NULL, y = NULL) +
  theme_chapter05() +
  theme(panel.grid.major.x = element_blank())
save_plot("agriculture-boxplots", ag_plot, 5.7, 4.15)

# 完整输入和标签依据，数值显示时才舍入。
input_rows <- cbind(agriculture$region,show_group(agriculture$group),
                   number(agriculture$x1,2),number(agriculture$x2,4),
                   number(agriculture$x3,3),number(agriculture$x4,2),
                   number(agriculture$x5,3),number(agriculture$x6,4))
write_tex("agriculture-data",paste(apply(input_rows,1,paste,collapse=" & "),"\\\\"))
write_table("agriculture-label-audit",c("地区","第一产业人均增加值（元）","组别"),
            cbind(label_audit$region,number(label_audit$label_value,2),show_group(label_audit$group)),"lrr")
loo_accuracy <- function(cols) {
  pred <- vapply(seq_len(nrow(ag_train)),function(i) {
    fit <- fit_discriminant(ag_train[-i,cols,drop=FALSE],ag_train$group[-i])
    classify(fit,ag_train[i,cols,drop=FALSE])$group
  },numeric(1))
  sum(pred==ag_train$group)
}
assessment <- data.frame(model=c("筛选主模型：X1","历史预设四指标","排除X1的三指标"),
 back=c(sum(classify(ag_fit,ag_train[main_variables])$group==ag_train$group),
        sum(classify(ag_fixed_fit,ag_train[ag_variables])$group==ag_train$group),
        sum(classify(ag_sensitivity_fit,ag_train[ag_sensitivity])$group==ag_train$group)),
 loo=c(loo_accuracy(main_variables),loo_accuracy(ag_variables),loo_accuracy(ag_sensitivity)))
write_table("agriculture-assessment",c("模型","回代正确数/20","固定特征留一正确数/20"),assessment,"lrr")
print(assessment)
print(ag_test$region)
print(cbind(main=ag_predict$p1,fixed=ag_fixed_predict$p1,reduced=ag_sensitivity_predict$p1))
