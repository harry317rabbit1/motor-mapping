% 让用户选择 .mat 文件
[filename, pathname] = uigetfile('*.mat', 'Select the .mat file');
if isequal(filename, 0)
    disp('用户取消选择文件');
    return;
end
fullpath = fullfile(pathname, filename);

% 获取文件的基础名称
[~, baseFileName, ~] = fileparts(filename);

% 加载 .mat 文件
dataStruct = load(fullpath);

% 假设变量名为 dataMatrix
data = dataStruct.zScoreMatrix; % 根据实际变量名修改

% 获取数据的尺寸
[numRows, numCols, numSheets] = size(data); % 12x11x4

% 初始化一个空矩阵用于存放数列
numSequences = numRows * numCols; % 132 个数列
sequences = zeros(numSequences, numSheets); % 每个数列长度为 4

% 组装数列
idx = 1;
for i = 1:numRows
    for j = 1:numCols
        sequences(idx, :) = data(i, j, :); % 将每个位置的 4 个值存入数列
        idx = idx + 1;
    end
end

% 找到在所有 4 个 sheet 中均为 0 的点的位置
sequences(isnan(sequences)) = 0;
zeroPoints = all(sequences == 0, 2); % 标记所有 sheet 中均为 0 的点

% 提取非全 0 且非 NaN 的数列
nonZeroSequences = sequences(~zeroPoints, :);
nonNaNSequences = nonZeroSequences(~any(isnan(nonZeroSequences), 2), :); % 过滤掉含有 NaN 的行

% 计算每列的平均值、25%分位数、75%分位数和中位数
percentile25 = prctile(nonNaNSequences, 25);
percentile75 = prctile(nonNaNSequences, 75);
medianValues = median(nonNaNSequences);

% 显示计算的统计值
disp('25th percentile of each column:');
disp(percentile25);
disp('75th percentile of each column:');
disp(percentile75);
disp('Median values of each column:');
disp(medianValues);

% 绘制折线图
figure;
hold on;
plot(1:numSheets, percentile25, '-x', 'LineWidth', 1.5, 'DisplayName', '25th Percentile');
plot(1:numSheets, percentile75, '-s', 'LineWidth', 1.5, 'DisplayName', '75th Percentile');
plot(1:numSheets, medianValues, '-^', 'LineWidth', 1.5, 'DisplayName', 'Median'); % 新增中位数曲线
hold off;

% 设置图形标签和标题
title('Mean, 25th, 75th Percentiles and Median of Each Column');
xlabel('Column Index');
ylabel('Values');
xticks(1:numSheets);
grid on;
legend('show', 'Location', 'best');

% 保存折线图
linePlotSavePath = fullfile(pathname, [baseFileName, '_mean_percentiles_median_line_plot.tiff']);
saveas(gcf, linePlotSavePath, 'tiff');

% 对非全 0 且非 NaN 的数列进行 PCA 分析
nonNaNSequences_transposed = nonNaNSequences'; % 转置以进行 PCA
[coeff, scores, latent, tsquared, explained] = pca(nonNaNSequences_transposed);

% 选择保留 95% 以上方差的主成分
cumulativeExplained = cumsum(explained);
numComponents = find(cumulativeExplained >= 95, 1); % 找到使解释方差超过95%的最小主成分数

% 计算每个数列的贡献值（取绝对值并求和）
contributions = sum(abs(coeff(:, 1:numComponents)), 2);

% 找出贡献最大的数列（从大到小排序）
[sortedContributions, sortedIndices] = sort(contributions, 'descend');

% 获取原始序列索引映射回 sequences 的位置
originalIndices = find(~zeroPoints); % 排除全 0
originalIndices = originalIndices(~any(isnan(sequences(originalIndices, :)), 2)); % 排除 NaN

% 计算累积贡献度
cumulativeContributions = cumsum(sortedContributions);

% 找到累积贡献度达到 90% 的所有数列位置
threshold90Index = find(cumulativeContributions <= 0.9 * cumulativeContributions(end));

% 获取累积贡献度达到 90% 的所有数列的位置索引
topContributingIndices = originalIndices(sortedIndices(threshold90Index));

% 计算贡献度值的平均值和标准差
meanContribution = mean(sortedContributions(threshold90Index));
stdContribution = std(sortedContributions(threshold90Index));

% 计算平均值加上两个标准差
contributionThreshold = meanContribution + 1 * stdContribution;

% 生成 132×1 的新数据框，将满足贡献度阈值的数列按贡献度排序赋值
contributionRanks = zeros(numSequences, 1); % 初始化为 0
for i = 1:length(topContributingIndices)
        contributionRanks(topContributingIndices(i)) = length(topContributingIndices) - i + 1; % 按顺序赋值
end

% 将 contributionRanks 转换为 11×12 的矩阵
contributionMatrix = reshape(contributionRanks, [numCols, numRows])';

% 绘制贡献排名的矩阵
figure;
imagesc(contributionMatrix); % 显示贡献分布矩阵
colorbar;
colormap(jet(11)); % 使用 Jet 色图以便区分不同的贡献值
title('Contribution Ranking Matrix (11x12)');
xticks([1	2	3	4	5	6	7	8	9	10 11])
xticklabels({'0','','','','','2','','','','','4'})
yticks([1	2	3	4	5	6	7	8	9	10 11 12])
yticklabels({'-2','','','','','0','','','','','2',''})
[~, baseFileName, ~] = fileparts(filename);
savePath = fullfile(pathname, [baseFileName, '_PCA_contribution_local.tiff']);
% 保存当前图形为 TIFF 格式
saveas(gcf, savePath, 'tiff');

% 绘制贡献度柱状图
figure;
bar(sortedContributions(threshold90Index)); % 绘制贡献度达到 90% 的柱状图
title('PCA Contribution Values (Cumulative up to 90%)');
xlabel('Sequences');
ylabel('Contribution Value');
grid on;

% 标注平均值加两个标准差的位置
hold on;
yline(contributionThreshold, 'r--', 'LineWidth', 2);
text(length(threshold90Index) / 2, contributionThreshold, ...
    [' Mean + 1 Std'], 'VerticalAlignment', 'bottom', 'HorizontalAlignment', 'left', 'FontSize', 10, 'FontWeight', 'bold');
hold off;

% 保存柱状图
savePath = fullfile(pathname, [baseFileName, '_PCA_contributions_up_to_90%.tiff']);
saveas(gcf, savePath, 'tiff');
