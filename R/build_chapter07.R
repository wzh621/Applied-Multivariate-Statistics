# 从 GitHub-Pages 根目录运行 Rscript R/build_chapter07.R。
library(dplyr)
library(ggplot2)
source("R/chapter07.R")
load("data/chapter07.rda")
output <- "../Book/generated/chapter07"
dir.create(output, recursive = TRUE, showWarnings = FALSE)

number <- function(x, digits) {
  formatC(x, digits = digits, format = "f", decimal.mark = ".")
}

write_table <- function(stem, headers, data, alignment, sep = 4L) {
  tex_row <- function(x) paste(paste(x, collapse = " & "), "\\\\")
  contents <- c(
    "{", "\\small", sprintf("\\setlength{\\tabcolsep}{%dpt}", sep),
    sprintf("\\begin{tabular}{@{}%s@{}}", alignment), "\\toprule",
    tex_row(headers), "\\midrule", apply(data, 1, tex_row),
    "\\bottomrule", "\\end{tabular}", "}"
  )
  writeLines(enc2utf8(contents), file.path(output, paste0(stem, ".tex")), useBytes = TRUE)
}

theme_chapter07 <- function() {
  theme_minimal(base_size = 11) +
    theme(
      panel.grid.minor = element_blank(),
      panel.grid.major = element_line(colour = "#E1E9EF", linewidth = 0.35),
      axis.title = element_text(colour = "#263746"),
      axis.text = element_text(colour = "#263746"),
      legend.position = "none"
    )
}

save_plot <- function(stem, plot, width, height) {
  ggsave(paste0(stem, ".pdf"), plot = plot, path = output, device = grDevices::cairo_pdf,
         width = width, height = height)
}

diagnostic_row <- function(name, diagnostics) {
  p <- strsplit(sprintf("%.3e", diagnostics$p), "e", fixed = TRUE)[[1]]
  c(name, number(diagnostics$kmo, 5), number(diagnostics$chi_square, 2), diagnostics$df,
    sprintf("$%s\\times 10^{%d}$", p[1], as.integer(p[2])))
}

case_results <- function(id, data, labels, highlights) {
  x <- data[-1]
  r <- cor(x)
  n <- nrow(x)
  p <- ncol(x)
  x_symbol <- sprintf("$X_{%d}$", seq_len(p))
  diagnostic <- factorability(r, n)
  component <- component_loadings(r, k = 2L)
  paf <- tryCatch(principal_axis(r, k = 2L), error = function(e) NULL)
  b <- solve(r, component$rotated)
  scores <- scale(x) %*% b

  if (id == "consumption") {
    write_table("consumption-msa", c("指标", "MSA"),
                cbind(x_symbol, number(diagnostic$msa, 5)), "cr")
  }
  sp <- data.frame(axis = seq_len(p), eigenvalue = component$values)
  write_table(
    paste0(id, "-loadings"),
    c("指标", "未旋转 1", "未旋转 2", "旋转 1", "旋转 2", "$h_i^2$"),
    cbind(x_symbol, number(component$unrotated, 5), number(component$rotated, 5),
          number(rowSums(component$rotated^2), 5)), "crrrrr"
  )
  if (!is.null(paf)) {
    write_table(paste0(id, "-paf"), c("指标", "旋转 1", "旋转 2", "$h_i^2$", "$\\psi_i$"),
      cbind(x_symbol, number(paf$rotated, 5), number(paf$h2, 5), number(1-paf$h2, 5)), "crrrr")
  } else {
    writeLines("两因子主轴解出现共同度超过1，不报告为有效模型。", file.path(output, paste0(id,"-paf.tex")))
  }
  fit_row <- function(method, loadings) {
    residual <- off_diagonal_fit(r, loadings)
    pair <- sprintf("$X_{%d}, X_{%d}$", residual$pair[1], residual$pair[2])
    c(method, number(colSums(loadings^2), 5), number(residual$rms, 5),
      number(residual$largest, 5), pair)
  }
  write_table(
    paste0(id, "-fit"),
    c("提取口径", "第 1 轴平方和", "第 2 轴平方和", "非对角 RMS", "最大绝对残差", "指标对"),
    if (is.null(paf)) rbind(fit_row("PCA 型", component$rotated)) else rbind(fit_row("PCA 型", component$rotated), fit_row("主轴法", paf$rotated)), "lrrrrc", sep = 3L
  )

  # 两成分得分是原标准化列的线性组合，旋转不改变共同度。
  stopifnot(max(abs(cov(scores) - diag(2))) < 1e-10,
            max(abs(rowSums(component$unrotated^2) - rowSums(component$rotated^2))) < 1e-10)

  scree <- ggplot(sp, aes(axis, eigenvalue)) +
    geom_hline(yintercept = 1, linewidth = 0.5, linetype = "dashed", colour = "#A34B32") +
    geom_line(colour = "#24577B", linewidth = 0.65) +
    geom_point(colour = "#24577B", size = 2.35) +
    scale_x_continuous(breaks = sp$axis) +
    scale_y_continuous(expand = expansion(mult = c(0.02, 0.08))) +
    labs(x = "主成分序号", y = "相关矩阵的特征值") +
    theme_chapter07()
  save_plot(paste0(id, "-scree"), scree, 5.35, 3.1)

  score_data <- data.frame(region = data$region, score1 = scores[, 1], score2 = scores[, 2]) |>
    left_join(highlights, by = "region")
  chosen <- filter(score_data, !is.na(dx))
  scatter <- ggplot(score_data, aes(score1, score2)) +
    geom_hline(yintercept = 0, colour = "#A5B1BA", linewidth = 0.43) +
    geom_vline(xintercept = 0, colour = "#A5B1BA", linewidth = 0.43) +
    geom_point(data = filter(score_data, is.na(dx)), colour = "#24577B", size = 2.3, alpha = 0.82) +
    geom_point(data = chosen, colour = "#A34B32", shape = 17, size = 2.6) +
    geom_text(data = chosen, aes(score1 + dx, score2 + dy, label = region),
              size = 3.5, colour = "#263746") +
    scale_x_continuous(expand = expansion(mult = 0.10)) +
    scale_y_continuous(expand = expansion(mult = 0.09)) +
    coord_equal() +
    labs(x = paste0("得分 1 · ", labels[1]), y = paste0("得分 2 · ", labels[2])) +
    theme_chapter07()
  save_plot(paste0(id, "-scores"), scatter, 5.6, 3.9)

  list(diagnostic = diagnostic, component = component, scores = scores)
}

consumption_fit <- case_results(
  "consumption", consumption, c("居住与文教医疗支出", "衣着与日常用品支出"),
  data.frame(region = c("上海", "北京", "广东", "福建"),
             dx = c(0.08, 0.12, 0.13, 0.12), dy = c(0.20, 0.18, -0.20, -0.20))
)
economy_fit <- case_results(
  "economy", economy, c("人均生产与收支", "农业产出--收支对比"),
  data.frame(region = c("上海", "北京", "山东", "广东", "江苏", "浙江"),
             dx = c(0.15, -0.12, -0.13, 0.31, 0.31, 0.18),
             dy = c(0.16, -0.20, -0.20, 0.16, -0.10, 0.17))
)
write_table(
  "factorability", c("案例", "KMO", "Bartlett $\\chi^2$", "自由度", "$p$ 值"),
  rbind(diagnostic_row("消费支出", consumption_fit$diagnostic),
        diagnostic_row("人均经济", economy_fit$diagnostic)), "lrrrr"
)

# 新版主方案按旋转后平方和加权；等权只作敏感性比较。
score <- economy_fit$scores
ss <- colSums(economy_fit$component$rotated^2)
ranking <- tibble(region=economy$region, score1=score[,1], score2=score[,2],
  rotated=drop(score %*% (ss/sum(ss))), equal=rowMeans(score)) |>
  mutate(rotated_rank=rank(-rotated), equal_rank=rank(-equal)) |>
  arrange(desc(rotated)) |> slice_head(n=12)
write_table("economy-ranking",c("主方案位次","地区","得分1","得分2","加权得分","等权位次"),
  cbind(ranking$rotated_rank,ranking$region,number(ranking$score1,5),number(ranking$score2,5),
        number(ranking$rotated,5),ranking$equal_rank),"rlrrrr",sep=3L)
for (id in c("consumption","economy")) {
 d <- get(id)
 writeLines(paste(apply(cbind(d$region,number(as.matrix(d[-1]),0)),1,paste,collapse=" & "),"\\\\"),
   file.path(output,paste0(id,"-data.tex")))
}
ext_r <- cor(extension2024[-1]); ext <- principal_axis(ext_r,2L)
write_table("extension-paf",c("指标","旋转1","旋转2","共同度","特殊方差"),
 cbind(sprintf("$X_{%d}$",1:10),number(ext$rotated,5),number(ext$h2,5),number(1-ext$h2,5)),"crrrr")

# 主例：历史认知测验的真正共同因子解，不与2024地区数据拼接。
cognitive_x <- cognitive[paste0("x", 1:9)]
cognitive_r <- cor(cognitive_x)
cognitive_fit <- principal_axis(cognitive_r, 3L)
cognitive_two <- principal_axis(cognitive_r, 2L)
L_cognitive <- cognitive_fit$rotated
rownames(L_cognitive) <- paste0("x", 1:9)
colnames(L_cognitive) <- paste0("F", 1:3)
stopifnot(all(cognitive_fit$h2 >= 0), all(cognitive_fit$h2 < 1))
test_names <- c("视觉知觉", "立方体", "菱形图形", "段落理解", "句子补全", "词义",
                "限时加法", "限时数点", "限时字母辨别")
# 数据只显示前6名；完整301名学生仍在CSV/RDA中。
write_table("cognitive-data", c("编号", sprintf("$X_{%d}$", 1:9)),
 cbind(head(cognitive$student_id),number(as.matrix(head(cognitive_x)),3)),"rrrrrrrrrr",sep=2L)
write_table("cognitive-correlation", c("指标",sprintf("$X_{%d}$",1:9)),
 cbind(sprintf("$X_{%d}$",1:9),number(cognitive_r,3)),"crrrrrrrrr",sep=2L)
write_table("cognitive-loadings",c("指标","测验","$F_1$","$F_2$","$F_3$","$h_i^2$","$\\psi_i$"),
 cbind(sprintf("$X_{%d}$",1:9),test_names,number(L_cognitive,3),
       number(cognitive_fit$h2,3),number(1-cognitive_fit$h2,3)),"clrrrrr",sep=3L)
comparison_row <- function(fit,k) {
 e<-off_diagonal_fit(cognitive_r,fit$rotated)
 c(k,fit$iterations,number(e$rms,5),number(e$largest,5),
   sprintf("$X_{%d},X_{%d}$",e$pair[1],e$pair[2]),number(min(1-fit$h2),5))
}
write_table("cognitive-comparison",c("因子数","迭代次数","非对角 RMS","最大残差","变量对","最小特殊方差"),
 rbind(comparison_row(cognitive_two,2),comparison_row(cognitive_fit,3)),"crrrcr",sep=3L)
# 中文测量名称和全部交叉载荷同时显示，不把次载荷隐藏成空格。
heat <- as.data.frame(as.table(L_cognitive))
names(heat)<-c("item","factor","loading")
heat$item <- factor(heat$item,levels=rev(rownames(L_cognitive)))
heat$factor <- factor(heat$factor,levels=paste0("F",1:3),
 labels=c("F1\n言语理解","F2\n视觉空间","F3\n限时加工速度"))
item_labels<-setNames(paste0("X",1:9,"  ",test_names),paste0("x",1:9))
heat_plot <- ggplot(heat,aes(factor,item,fill=loading))+
 geom_tile(colour="white",linewidth=.6)+
 geom_text(aes(label=sprintf("%.2f",loading),colour=abs(loading)>=.65),size=3.7)+
 scale_colour_manual(values=c("FALSE"="#263746","TRUE"="white"),guide="none")+
 scale_fill_gradient2(low="#A34B32",mid="#FAFCFD",high="#24577B",limits=c(-1,1),midpoint=0)+
 scale_y_discrete(labels=item_labels)+
 labs(x=NULL,y=NULL,fill="载荷")+theme_minimal(base_size=11)+
 theme(panel.grid=element_blank(),axis.text=element_text(colour="#263746"),
       axis.text.x=element_text(size=10),legend.position="right")
save_plot("cognitive-loadings",heat_plot,6.4,4.5)

cognitive_scores <- scale(cognitive_x) %*% solve(cognitive_r,L_cognitive)
write_table("cognitive-scores",c("编号","言语理解","视觉空间","限时加工速度"),
 cbind(head(cognitive$student_id),number(head(cognitive_scores),4)),"rrrr",sep=5L)
