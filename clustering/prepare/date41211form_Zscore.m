% 用户直接选择表格文件
[fileName, filePath] = uigetfile('*.xlsx', '选择Excel文件');
if isequal(fileName, 0)
    error('没有选择文件');
end

% 构建完整路径
fileFullPath = fullfile(filePath, fileName);

% 读取表格中的所有 sheet 名称
[~, sheetNames] = xlsfinfo(fileFullPath);

% 初始化区域和文件名映射
regions = {
    'C3:M14', '左前屈';
    'C17:M28', '左二头';
    'C31:M42', '左前伸';
    'C45:M56', '左三头';
    'C59:M70', '右前屈';
    'C73:M84', '右前伸';
    'C87:M98', '右二头';
    'C101:M112', '右三头'
};

% 遍历每个区域
for regionIdx = 1:size(regions, 1)
    regionRange = regions{regionIdx, 1};
    regionName = regions{regionIdx, 2};

    % 初始化一个空的三维矩阵，假设每个sheet的数据区域为12行11列
    numSheets = numel(sheetNames);
    dataMatrix = zeros(12, 11, numSheets); % 12行, 11列, 按sheet顺序排列

    % 遍历每个 sheet，并读取指定区域的数据
    for i = 1:numSheets
        sheetName = sheetNames{i};

        % 读取指定的区域，并存储到三维矩阵的相应位置
        data = xlsread(fileFullPath, sheetName, regionRange);

        % 将数据存入三维矩阵的第i层
        dataMatrix(:, :, i) = data;
    end

    % 找到在所有 4 个 sheet 中都为 0 的点的位置
    zeroMask = all(dataMatrix == 0, 3); % 在所有层上都为0的点

    % 初始化一个新的矩阵用于存储 Z-score 标准化后的数据
    zScoreMatrix = zeros(size(dataMatrix));

    % 对每个矩阵的非全 0 点进行 Z-score 标准化
    for i = 1:numSheets
        layer = dataMatrix(:, :, i);

        % 将非全零的点进行 Z-score 处理
        % 只考虑所有 sheet 中不全为 0 的位置
        nonZeroMask = ~zeroMask; % 非全零的位置
        layerZeroReplaced = layer; % 创建一个替代的层
        layerZeroReplaced(~nonZeroMask) = NaN; % 在非全零位置外赋值 NaN

        % 计算非全零位置的 Z-score
        zLayer = (layerZeroReplaced - nanmean(layerZeroReplaced(:))) / nanstd(layerZeroReplaced(:));

        % 将 Z-score 处理后的数据存入矩阵
        zScoreMatrix(:, :, i) = zLayer;
    end

    % 生成保存文件名
    saveFileName = [fileName(1:end-5), regionName, '_zscore.mat']; % 去掉文件名的扩展名部分
    save(fullfile(filePath, saveFileName), 'zScoreMatrix');

    disp(['Z-score 处理后的三维矩阵已保存为: ', fullfile(filePath, saveFileName)]);
end
