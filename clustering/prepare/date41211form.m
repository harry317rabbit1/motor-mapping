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

    % 生成保存文件名
    saveFileName = [fileName(1:end-5), regionName, '.mat']; % 去掉文件名的扩展名部分
    save(fullfile(filePath, saveFileName), 'dataMatrix');

    disp(['三维矩阵已保存为: ', fullfile(filePath, saveFileName)]);
end
