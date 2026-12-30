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
[IDX_nonZero, C] = kmeans(reducedData, k, 'Replicates', 10, 'Start', 'plus');

% 将非全 0 的点聚类分组结果填入完整的分类向量中
IDX = zeros(numSequences, 1);
IDX(~zeroPoints) = IDX_nonZero;  % 仅填入非全 0 的点的聚类结果

% 将全 0 的点单独作为一类，标记为类 0
IDX(zeroPoints) = 0;

% 将聚类分组结果按原数据位置组成 11x12 矩阵
clusterMatrix = reshape(IDX, numCols, numRows);
% 将 clusterMatrix 中的 NaN 转为 0
clusterMatrix(isnan(clusterMatrix)) = 0;

% 绘制聚类结果图
figure;
imagesc(clusterMatrix'); % 显示聚类分组矩阵
colorbar;
colormap(jet(k + 1)); % 使用 Jet 色图以便区分不同的簇 (包含额外的 0 类)
title(['Cluster Assignment Matrix (12x11) for k = ', num2str(k)]);
xlabel('Column Index');
ylabel('Row Index');

% 保存聚类结果图像
% 获取文件名（不包含扩展名）并构造保存路径
[~, baseFileName, ~] = fileparts(filename);
savePath = fullfile(pathname, [baseFileName, '_k', num2str(k), '_cluster_matrix.tiff']);

% 保存当前图形为 TIFF 格式
saveas(gcf, savePath, 'tiff');
