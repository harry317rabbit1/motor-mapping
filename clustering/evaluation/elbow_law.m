% 让用户选择 .mat 文件
[filename, pathname] = uigetfile('*.mat', 'Select the .mat file');
fullpath = fullfile(pathname, filename);

% 加载 .mat 文件
dataStruct = load(fullpath);

% 假设变量名为 dataMatrix
data = dataStruct.dataMatrix; % 根据实际变量名修改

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

% 进行 PCA 降维，保留主要成分
[coeff, scores, ~, ~, explained] = pca(sequences);

% 选择保留 95% 以上方差的主成分
cumulativeExplained = cumsum(explained);
numComponents = find(cumulativeExplained >= 95, 1); % 找到使解释方差超过95%的最小主成分数

% 选择前 numComponents 个主成分
reducedData = scores(:, 1:numComponents);

% 设置最大聚类数
maxClusters = 10;
sse = zeros(maxClusters, 1);

% 计算不同聚类数量下的 SSE，使用 K-means++
for k = 1:maxClusters
    [~, ~, sumd] = kmeans(reducedData, k, 'Replicates', 10, 'Start', 'plus'); % 使用 K-means++ 方式
    sse(k) = sum(sumd);
end

% 绘制肘部法则图
figure;
plot(1:maxClusters, sse, '-o');
xlabel('Number of Clusters (k)');
ylabel('Sum of Squared Errors (SSE)');
title('Elbow Method for Optimal k after PCA');
grid on;

% 标注肘部位置
[~, optimalK] = min(diff(diff(sse))); % 简单近似肘部位置
hold on;
plot(optimalK+1, sse(optimalK+1), 'ro', 'MarkerSize', 10);
legend('SSE', 'Estimated Elbow Point');

% 保存图像
% 获取文件名（不包含扩展名）并构造保存路径
[~, baseFileName, ~] = fileparts(filename);
savePath = fullfile(pathname, [baseFileName, '_elbow_law.tiff']);

% 保存当前图形为 TIFF 格式
saveas(gcf, savePath, 'tiff');
