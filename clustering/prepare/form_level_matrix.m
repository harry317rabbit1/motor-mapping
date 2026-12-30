% 选择文件夹
folderPath = uigetdir(pwd, '选择文件夹');
if folderPath == 0
    error('没有选择文件夹');
end

% 选择表格文件
[fileName, filePath] = uigetfile(fullfile(folderPath, '*.xlsx'), '选择Excel文件');
if isequal(fileName, 0)
    error('没有选择文件');
end

fileFullPath = fullfile(filePath, fileName);

% 读取表格中的所有 sheet 名称
[~, sheetNames] = xlsfinfo(fileFullPath);

% 让用户选择一个 sheet
[selection, ok] = listdlg('PromptString', '选择一个 sheet:', 'SelectionMode', 'single', 'ListString', sheetNames);
if ~ok
    error('没有选择 sheet');
end

selectedSheet = sheetNames{selection};

% 读取指定区域的数据 A1:A132
data = xlsread(fileFullPath, selectedSheet, 'A1:A132');

% 将数据转为 1 行 132 列
dataRow = data(:)'; % 转换为行向量

% 重新组织数据为 12 行 11 列的新矩阵
numRows = 12;
numCols = 11;

% 检查数据长度是否匹配
if length(dataRow) ~= numRows * numCols
    error('数据长度不匹配，无法重新组织为 %d 行 %d 列的矩阵', numRows, numCols);
end

% 创建新的数据框
newDataMatrix = reshape(dataRow, numCols, numRows)'; % 转置以匹配目标格式

% 显示新的数据矩阵
disp(['从 sheet "', selectedSheet, '" 中读取的数据重新组织为新矩阵:']);
disp(newDataMatrix);

% 让用户选择保存位置和文件名
[saveFileName, savePath] = uiputfile(fullfile(folderPath, [selectedSheet, '.xlsx']), '保存数据框为Excel文件');
if isequal(saveFileName, 0)
    error('没有选择保存位置');
end

saveFullPath = fullfile(savePath, saveFileName);

% 将数据框写入 Excel 文件
writematrix(newDataMatrix, saveFullPath, 'Sheet', 'Sheet1');

disp(['数据已保存为: ', saveFullPath]);
