# Applied-Multivariate-Statistics

实用多元统计分析案例教材

R 与 Python 配套实验

王芝皓、刘茜、王建军 编著

[在线代码讲义](https://wzh621.github.io/Applied-Multivariate-Statistics/)

目前提供第一章《多元统计概述》、第二章《多元数据的矩阵分析》、第三章《多元统计的距离与相关》、第四章《聚类分析》、第五章《判别分析》、第六章《主成分分析》、第七章《因子分析》、[第八章《偏最小二乘路径建模》](https://wzh621.github.io/Applied-Multivariate-Statistics/pls-path-modeling.html)、第九章《对应分析》、第十章《典型相关分析》和[第十一章《分类与回归：梯度提升方法》](https://wzh621.github.io/Applied-Multivariate-Statistics/gradient-boosting.html)。每章的 R Markdown 文件包含统计公式、可按顺序运行的 R 与 Python 代码块、中文注释和官方函数文档链接。R 实验使用 ggplot2 绘图。第六至十一章 Python 实验另有独立的 Matplotlib 图形。

## 本地构建

需要 R 4.1 或更新版本、Pandoc，以及 R 包 bookdown、rmarkdown、knitr、reticulate、MASS、dplyr、ggplot2（4.0.3 或更新版本）、ggrepel、plspm、gbm 和 plotly。Python 实验依赖 requirements.txt 中的软件包。

在项目根目录运行以下命令。使用多套 Python 环境时，可用 RETICULATE_PYTHON 指定已安装依赖的解释器。

    python -m pip install -r requirements.txt
    Rscript build.R

打开 _book/index.html 阅读。从项目根目录运行 Rscript build.R docs 可生成 GitHub Pages 使用的静态站点。配套数据及来源见 [数据说明](data/README.md)。
