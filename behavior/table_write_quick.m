% 步骤1：检查文件是否存在并处理
fileNames = {'右掌指.xlsx', '右腕.xlsx', '右肘.xlsx', '右肩.xlsx', ...
             '左掌指.xlsx', '左腕.xlsx', '左肘.xlsx', '左肩.xlsx'};
rowNames = [2400, 2000, 1600, 1200, 800, 400, 0, -400, -800, -1200,-1600];
colNames = [400, 800, 1200, 1600, 2000, 2400, 2800, 3200, 3600];

% 已存在的同名工作簿不删除、不覆盖。请先切换到新建的空白工作目录。
if any(cellfun(@isfile, fileNames))
    error('当前工作目录已有同名工作簿，请先切换到新的工作目录。');
end
for k = 1:numel(fileNames)
    createExcelFile(fileNames{k}, rowNames, colNames);
end

% 步骤2：创建用户界面
hFig = figure('Name', '数据输入', 'NumberTitle', 'off', 'Position', [100, 100, 400, 300]);

% 创建文本框和按钮
uicontrol('Style', 'text', 'Position', [20, 240, 120, 20], 'String', '选择行名：');
rowPopup = uicontrol('Style', 'popupmenu', 'Position', [150, 240, 100, 20], ...
                    'String', arrayfun(@num2str, rowNames, 'UniformOutput', false));

uicontrol('Style', 'text', 'Position', [20, 200, 120, 20], 'String', '选择列名：');
colPopup = uicontrol('Style', 'popupmenu', 'Position', [150, 200, 100, 20], ...
                    'String', arrayfun(@num2str, colNames, 'UniformOutput', false));

uicontrol('Style', 'text', 'Position', [20, 160, 120, 20], 'String', '输入8个数字：');
dataInput = uicontrol('Style', 'edit', 'Position', [150, 160, 200, 20]);

% 状态文本框
statusText = uicontrol('Style', 'text', 'Position', [150, 100, 200, 20], 'String', '');

uicontrol('Style', 'pushbutton', 'Position', [150, 60, 100, 30], 'String', '填写数据', ...
          'Callback', @(src, event) fillData(fileNames, rowPopup, colPopup, dataInput, statusText, colNames));

% 步骤3：填充数据到Excel文件中
function createExcelFile(fileName, rowNames, colNames)
    % 创建空的数据表
    T = array2table(zeros(length(rowNames), length(colNames)), ...
                    'VariableNames', arrayfun(@num2str, colNames, 'UniformOutput', false), ...
                    'RowNames', arrayfun(@num2str, rowNames, 'UniformOutput', false));

    % 写入Excel文件
    writetable(T, fileName, 'WriteRowNames', true);
end

function fillData(fileNames, rowPopup, colPopup, dataInput, statusText, colNames)
    % 获取用户输入
    rowIdx = get(rowPopup, 'Value');
    colIdx = get(colPopup, 'Value');
    tokens = regexp(strtrim(get(dataInput, 'String')), '[,，;；\s]+', 'split');
    inputData = str2double(tokens);

    if numel(inputData) ~= 8 || any(~isfinite(inputData))
        errordlg('请输入8个数字！');
        return;
    end

    % 更新每个文件
    for k = 1:length(fileNames)
        % 读取现有的表格数据
        T = readtable(fileNames{k}, 'ReadRowNames', true, 'VariableNamingRule', 'preserve');

        % 填充数据
        T{rowIdx, colIdx} = inputData(k);

        % 写回Excel文件
        writetable(T, fileNames{k}, 'WriteRowNames', true);
    end

    % 更新列名
    colPopupItems = arrayfun(@num2str, colNames, 'UniformOutput', false);
    colIdx = get(colPopup, 'Value');
    newColIdx = mod(colIdx, length(colPopupItems)) + 1;
    set(colPopup, 'Value', newColIdx);

    % 更新列名字符串
    set(colPopup, 'String', colPopupItems);

    % 清空输入框
    set(dataInput, 'String', '');

    % 更新状态文本框
    set(statusText, 'String', '数据已成功填写！');
end
