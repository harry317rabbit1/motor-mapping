# 多层矩阵与聚类

**简体中文** | [English](README.en.md) · [项目总览](../README.md)

在工作副本上运行，保存结果和输入文件分开归档。PCA 和 k-means 需要 Statistics and Machine Learning Toolbox。表的顺序即第三维顺序；先排除目录页、注释页，核对所有工作表的肌肉、位置与方向。

1. `prepare/date41211form.m` 为每块肌肉从各工作表读取固定 12×11 区域（C3:M14 至 C101:M112，起始行每次加 14）。每个 MAT 文件的变量为 `dataMatrix`。独立工具 `form_level_matrix.m` 将单列 132 个数按行重排。
2. 原值版用 `analysis/PCAK_mean.m`。标准化版用 `prepare/date41211form_Zscore.m` 生成 `zScoreMatrix`，供 `analysis/x0_*` 使用。两类 MAT 不可互换。不同脚本分别绘制 PCA 贡献、聚类折线或 Pearson 相关图。
3. `evaluation/` 对原值版评估肘部、Davies–Bouldin 指数、轮廓系数。评估与剔除全零点后的样本空间不同，不要直接沿用簇数。轮廓系数仅解释 k≥2。k 不得超过有效点数。复跑时先设置并记录随机种子，例如 `rng(42,'twister')`。

**历史实现待核实**：标准化把跨层全零点写成 NaN，而部分 x0 脚本只检查全零，不能排除 NaN。运行前检查非有限值、常量层和零点掩码；有缺失时先确认排除和回填规则，勿直接补零。这里没有更改缺失值策略或指定最佳簇数。
