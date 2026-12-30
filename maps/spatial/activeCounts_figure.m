clc; % 清理命令行窗口
clear; % 清理工作区

% 让用户选择要读取的文件夹
mainFolderPath = uigetdir('', '请选择包含子文件夹的主文件夹');
if mainFolderPath == 0
    disp('用户取消选择');
    return;
end

% 定义要处理的文件名称
fileNames = {'averageOfAUCs.xlsx', 'averageOfAverages.xlsx'};
outputData = struct();

% 获取主文件夹下所有子文件夹
subFolders = dir(mainFolderPath);
subFolders = subFolders([subFolders.isdir] & ~startsWith({subFolders.name}, '.'));

% 遍历每个文件名称
for fileIdx = 1:length(fileNames)
    fileName = fileNames{fileIdx};
    sheetData = {}; % 用于存储每个 sheet 的数据，以便后续平均化处理

    % 遍历每个子文件夹
    for subFolderIdx = 1:length(subFolders)
        subFolderPath = fullfile(mainFolderPath, subFolders(subFolderIdx).name);
        filePath = fullfile(subFolderPath, fileName);

        % 检查文件是否存在
        if isfile(filePath)
            % 获取文件中的 sheet 名称
            [~, sheets] = xlsfinfo(filePath);

            % 遍历文件中的每个 sheet
            for sheetIdx = 1:length(sheets)
                sheetName = sheets{sheetIdx};
                data = readmatrix(filePath, 'Sheet', sheetName, 'Range', 'A1:K12');

                % 如果该 sheet 还未被读取，初始化存储单元
                if length(sheetData) < sheetIdx
                    sheetData{sheetIdx} = data;
                    countData{sheetIdx} = ~isnan(data); % 记录非 NaN 元素的数量
                else
                    % 累加数据并记录非 NaN 元素数量
                    sheetData{sheetIdx} = sheetData{sheetIdx} + data;
                    countData{sheetIdx} = countData{sheetIdx} + ~isnan(data);
                end
            end
        end
    end

    % 计算每个单元格的平均值
    for sheetIdx = 1:length(sheetData)
        sheetData{sheetIdx} = sheetData{sheetIdx} ./ countData{sheetIdx}; % 计算平均
    end

    % 将平均结果写入新的 Excel 文件
    outputFileName = fullfile(mainFolderPath, fileName);
    for sheetIdx = 1:length(sheetData)
        sheetName = ['Sheet' num2str(sheetIdx)];
        writematrix(sheetData{sheetIdx}, outputFileName, 'Sheet', sheetName, 'Range', 'A1');
    end
end

disp('计算完成，平均值已写入目标文件夹。');
