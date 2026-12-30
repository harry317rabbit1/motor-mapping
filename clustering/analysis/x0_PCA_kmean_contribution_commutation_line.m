% 让用户选择 .mat 文件
[filename, pathname] = uigetfile('*.mat', 'Select the .mat file');
if isequal(filename, 0)
    disp('用户取消选择文件');
    return;
end
fullpath = fullfile(pathname, filename);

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

% 提取非全 0 的数列
nonZeroSequences = sequences(~zeroPoints, :);

% 进行 PCA 降维，保留主要成分
[coeff, scores, ~, ~, explained] = pca(nonZeroSequences);

% 选择保留 95% 以上方差的主成分
cumulativeExplained = cumsum(explained);
numComponents = find(cumulativeExplained >= 95, 1); % 找到使解释方差超过95%的最小主成分数

% 选择前 numComponents 个主成分
reducedData = scores(:, 1:numComponents);

% 弹出输入框让用户输入簇数 k
prompt = {'请输入簇数 k:'};
dlgTitle = '输入簇数';
numLines = 1;
defaultAns = {''}; % 默认值
answer = inputdlg(prompt, dlgTitle, numLines, defaultAns);

% 获取用户输入的簇数
if isempty(answer)
    disp('用户取消输入簇数');
    return;
end
k = str2double(answer{1});

% 检查用户输入是否有效
if isnan(k) || k <= 0 || k > numSequences
    disp('无效的簇数 k');
    return;
end

% 进行 K-means++ 聚类（仅对非全 0 的点）
[idx_nonZero, C] = kmeans(reducedData, k, 'Replicates', 10, 'Start', 'plus');

% 将非全 0 的点聚类分组结果填入完整的分类向量中
idx = zeros(numSequences, 1); % 初始化为 0
idx(~zeroPoints) = idx_nonZero;  % 仅填入非全 0 的点的聚类结果

% 将全 0 的点单独作为一类，标记为类 0
idx(zeroPoints) = 0;
idx(isnan(idx)) = 0;

% 将聚类分组结果按原数据位置组成 12x11 矩阵
clusterMatrix = reshape(idx, numCols, numRows);


% 绘制聚类结果图
figure;
imagesc(clusterMatrix'); % 显示聚类分组矩阵
colorbar;
colormap(jet(k + 1)); % 使用 Jet 色图以便区分不同的簇 (包含额外的 0 类)
title(['Cluster Assignment Matrix (12x11) for k = ', num2str(k)]);
Xlabel = ["0" "400" "800" "1200" "1600" "2000" "2400" "2800" "3200" "3600" "4000"];
Ylabel = ["-2000" "-1600" "-1200" "-800" "-400" "0" "400" "800" "1200" "1600" "2000" "2400"];


% 保存聚类结果图像
% 获取文件名（不包含扩展名）并构造保存路径
[~, baseFileName, ~] = fileparts(filename);
savePath = fullfile(pathname, [baseFileName, '_k', num2str(k), '_cluster_matrix.tiff']);
% 设置 x 轴和 y 轴坐标
xticks([1	2	3	4	5	6	7	8	9	10 11])
xticklabels({'0','','','','','2','','','','','4'})
yticks([1	2	3	4	5	6	7	8	9	10 11 12])
yticklabels({'-2','','','','','0','','','','','2',''})

% 保存当前图形为 TIFF 格式
saveas(gcf, savePath, 'tiff');

% 计算每个簇中每个维度的统计量
% 初始化统计量矩阵
meanValues = zeros(k, numSheets);
maxValues = zeros(k, numSheets);
minValues = zeros(k, numSheets);
medianValues= zeros(k, numSheets);
prctile25Values = zeros(k, numSheets);
prctile75Values = zeros(k, numSheets);

clusterSizes = zeros(k, 1); % 保存每个簇中的数列数量

% 计算每个簇的统计量
for clusterIdx = 0:k
    % 获取当前簇的所有数据点
    sequences(isnan(sequences)) = 0
    clusterData = sequences(idx == clusterIdx, :);

    % 计算统计量
    meanValues(clusterIdx+1, :) = mean(clusterData, 1);
    maxValues(clusterIdx+1, :) = max(clusterData, [], 1);
    minValues(clusterIdx+1, :) = min(clusterData, [], 1);
    medianValues(clusterIdx+1, :) = median(clusterData, 1);
    prctile25Values(clusterIdx+1, :) = prctile(clusterData, 25, 1);
    prctile75Values(clusterIdx+1, :) = prctile(clusterData, 75, 1);

    % 计算当前簇的大小
    clusterSizes(clusterIdx+1) = size(clusterData, 1);
end

% 绘制统计量折线图
for clusterIdx = 0:k
    % 创建一个新的图形
    figure;

    % 绘制平均值
    plot(1:numSheets, meanValues(clusterIdx+1, :), '-o', 'DisplayName', 'Mean Value');
    hold on;

    % 绘制最大值
    plot(1:numSheets, maxValues(clusterIdx+1, :), '-x', 'DisplayName', 'Max Value');
    % 绘制最小值
    plot(1:numSheets, minValues(clusterIdx+1, :), '-s', 'DisplayName', 'Min Value');
    % 绘制中位数
    plot(1:numSheets, medianValues(clusterIdx+1, :), '-d', 'DisplayName', 'Median Value');
    % 绘制 25% 值
    plot(1:numSheets, prctile25Values(clusterIdx+1, :), '-^', 'DisplayName', '25% Value');
    % 绘制 75% 值
    plot(1:numSheets, prctile75Values(clusterIdx+1, :), '-v', 'DisplayName', '75% Value');

    % 添加图例和标题
    title(['Cluster ', num2str(clusterIdx), ' Statistics']);
    xlabel('Dimension');
    ylabel('Value');
    legend('show');
    grid on;

    % 在图中标注每一簇中的数列数量
    text(1, max(maxValues(clusterIdx+1, :)), ['Number of Sequences: ', num2str(clusterSizes(clusterIdx+1))], ...
        'VerticalAlignment', 'bottom', 'HorizontalAlignment', 'right', 'FontSize', 10, 'FontWeight', 'bold');

    % 保存统计量图像
    % 获取文件名（不包含扩展名）并构造保存路径
    [~, baseFileName, ~] = fileparts(filename);
    savePath = fullfile(pathname, [baseFileName, '_k', num2str(k), '_cluster_', num2str(clusterIdx), '_stats.tiff']);

    % 保存当前图形为 TIFF 格式
    saveas(gcf, savePath, 'tiff');
end
