% 让用户选择多个 .mat 文件
[fileNames, pathName] = uigetfile('*.mat', 'Select the .mat files', 'MultiSelect', 'on');
if isequal(fileNames, 0)
    disp('用户取消选择文件');
    return;
end

% 处理单个文件选择的情况
if ischar(fileNames)
    fileNames = {fileNames};
end

% 初始化用于存放所有数据的矩阵
allSequences = [];
fileSequenceCount = zeros(length(fileNames), 1); % 记录每个文件的数据量

% 遍历每个选定的 .mat 文件
for fileIdx = 1:length(fileNames)
    fullpath = fullfile(pathName, fileNames{fileIdx});
    dataStruct = load(fullpath);

    % 假设变量名为 zScoreMatrix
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
    sequences(isnan(sequences)) = 0;
    % 记录当前文件的数据量
    fileSequenceCount(fileIdx) = numSequences;

    % 将所有的 sequences 纵向拼接
    allSequences = [allSequences; sequences]; % 拼接到总矩阵中
end

% 假设 allSequences 包含了所有文件的数列数据，
% 分开两个不同的数据框 sequences1 和 sequences2
% 例如假设 allSequences 的前 132 行和后 132 行分别是两个数据框
sequences1 = allSequences(1:132, :);
sequences2 = allSequences(133:end, :);

% 假设 sequences1 和 sequences2 具有相同的行数
numRows = size(sequences1, 1); % 获取行数

% 初始化用于存储每一行的皮尔森相关系数的向量
R = zeros(numRows, 1); % 用于存储每一行的相关系数

for row = 1:numRows
    % 获取当前行的两个向量
    rowSeq1 = sequences1(row, :);
    rowSeq2 = sequences2(row, :);

    % 检查是否存在 NaN 或 Inf，如果存在则跳过该行
    if any(isnan(rowSeq1)) || any(isnan(rowSeq2)) || any(isinf(rowSeq1)) || any(isinf(rowSeq2))
        R(row) = NaN; % 标记该行的相关系数为 NaN
        continue;
    end

    % 检查是否为常数行
    if std(rowSeq1) == 0 && std(rowSeq2) == 0
        % 如果 sequences1 和 sequences2 的当前行都为常数行且相同，设定相关系数为 1
        if isequal(rowSeq1, rowSeq2)
            R(row) = 1;
        else
            % 如果两行是不同的常数，设定为 0（无相关性）
            R(row) = 0;
        end
        continue;
    elseif std(rowSeq1) == 0 || std(rowSeq2) == 0
        % 如果只有一个常数行，设定相关系数为 0
        R(row) = 0;
        continue;
    end

    % 计算 sequences1 和 sequences2 的第 row 行的皮尔森相关系数
    C = corrcoef(rowSeq1, rowSeq2); % 返回 2x2 矩阵
    R(row) = C(1, 2); % 取矩阵中的相关系数值
end

% 将 R 转换为 12x11 矩阵
R_matrix = reshape(R, [11, 12]); % 转换为 12x11 矩阵

% 绘制皮尔森相关系数结果的热图
figure;
imagesc(R_matrix'); % 绘制热图
colorbar; % 显示颜色映射条

% 设置文件名为标题
fileTitle = strjoin(fileNames, ' 和 '); % 连接文件名
title([fileTitle ' 皮尔森相关系数热图']); % 显示标题

% 设置颜色范围为 -1 到 1
caxis([-1, 1]);

% 添加 x 和 y 轴标签
xticks(1:11);
yticks(1:12);
xlabel('列索引');
ylabel('行索引');

% 保存图像为 tiff 格式
saveFileName = fullfile(pathName, [fileTitle, '_皮尔森相关系数热图.tiff']);
saveas(gcf, saveFileName, 'tiff');
