% 让用户选择文件夹
folderPath = uigetdir(pwd, '选择包含 averageOfAUCs.xlsx 的文件夹');

% 检查选择的文件夹是否有效
if folderPath == 0
    disp('未选择文件夹。');
    return;
end

% 定义文件路径
filePath = fullfile(folderPath, 'averageOfAUCs.xlsx');

% 检查文件是否存在
if ~isfile(filePath)
    disp('averageOfAUCs.xlsx 文件未找到。');
    return;
end

% 读取 Excel 文件中的所有 sheet 名称
[~, sheetNames] = xlsfinfo(filePath);

% 创建输出文件路径
outputFilePath = fullfile(folderPath, 'averageOfAUCs_Min_Max.xlsx');

% 遍历每个 sheet
for i = 1:numel(sheetNames)
    % 读取当前 sheet 的数据
    data = readmatrix(filePath, 'Sheet', sheetNames{i},'Range', 'A1:J12');
    % 确保数据为数值型，忽略非数值数据
    if ~isnumeric(data)
        disp(['Sheet ' sheetNames{i} ' 不包含有效数据，将跳过。']);
        continue;
    end

    % 计算Min-Max 标准化
    data_min = min(data(:));
    data_max = max(data(:));
    dataZ = (data - data_min) / (data_max - data_min);



    % 将处理后的数据写入新的 Excel 文件
    writematrix(dataZ, outputFilePath, 'Sheet', sheetNames{i});
end

disp('数据处理完成，结果已保存为 averageOfAUCs_Min_Max.xlsx');
