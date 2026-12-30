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
dbi = zeros(maxClusters, 1);

% 计算不同聚类数量下的 Davies-Bouldin Index，使用 K-means++
for k = 2:maxClusters
    % 使用 K-means++ 聚类
    [idx, C] = kmeans(reducedData, k, 'Replicates', 10, 'Start', 'plus');

    % 计算 Davies-Bouldin Index
    dbi(k) = daviesbouldin(reducedData, idx, C);
end

% 绘制 Davies-Bouldin Index 图
figure;
plot(2:maxClusters, dbi(2:end), '-o');
xlabel('Number of Clusters (k)');
ylabel('Davies-Bouldin Index (DBI)');
title('Davies-Bouldin Index for Different k after PCA');
grid on;

% 标注最佳 DBI 对应的 k
[~, bestDBIK] = min(dbi(2:end));
hold on;
plot(bestDBIK + 1, dbi(bestDBIK + 1), 'ro', 'MarkerSize', 10);
legend('DBI', 'Optimal k');

% 保存图像
% 获取文件名（不包含扩展名）并构造保存路径
[~, baseFileName, ~] = fileparts(filename);
savePath = fullfile(pathname, [baseFileName, '_dbi.tiff']);

% 保存当前图形为 TIFF 格式
saveas(gcf, savePath, 'tiff');

% Davies-Bouldin Index 计算函数
function dbi = daviesbouldin(data, idx, centroids)
    k = max(idx);
    S = zeros(k, 1);
    M = pdist2(centroids, centroids);

    % 计算簇内距离
    for i = 1:k
        clusterPoints = data(idx == i, :);
        S(i) = mean(pdist2(clusterPoints, centroids(i, :)));
    end

    % 计算 Davies-Bouldin Index
    R = zeros(k, k);
    for i = 1:k
        for j = 1:k
            if i ~= j
                R(i, j) = (S(i) + S(j)) / M(i, j);
            end
        end
    end

    dbi = mean(max(R, [], 2));
end
