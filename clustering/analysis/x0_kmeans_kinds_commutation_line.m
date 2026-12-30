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

% 找到在所有 4 个 sheet 中均为 0 的点的位置
zeroPoints = all(allSequences == 0, 2); % 标记所有 sheet 中均为 0 的点

% 提取非全 0 的数列
nonZeroSequences = allSequences(~zeroPoints, :);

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
if isnan(k) || k <= 0 || k > size(nonZeroSequences, 1)
    disp('无效的簇数 k');
    return;
end

% 进行 K-means++ 聚类（仅对非全 0 的点）
[idx_nonZero, C] = kmeans(nonZeroSequences, k, 'Replicates', 10, 'Start', 'plus');

% 将非全 0 的点聚类分组结果填入完整的分类向量中
idx = zeros(size(allSequences, 1), 1); % 初始化为 0
idx(~zeroPoints) = idx_nonZero;  % 仅填入非全 0 的点的聚类结果

% 将全 0 的点单独作为一类，标记为类 0
idx(zeroPoints) = 0;
idx(isnan(idx)) = 0;

% 计算每个聚类中来自每个文件的元素数量
clusterCounts = zeros(k + 1, length(fileNames)); % 初始化计数矩阵

startIdx = 1;
for fileIdx = 1:length(fileNames)
    endIdx = startIdx + fileSequenceCount(fileIdx) - 1; % 当前文件的索引范围
    for clusterIdx = 0:k
        % 统计当前聚类中来自该文件的元素数量
        clusterCounts(clusterIdx + 1, fileIdx) = sum(idx(startIdx:endIdx) == clusterIdx);
    end
    startIdx = endIdx + 1; % 更新起始索引
end

% 显示聚类结果计数
disp('每个聚类中来自每个文件的元素数量:');
disp(array2table(clusterCounts, 'VariableNames', fileNames, 'RowNames', arrayfun(@(x) ['Cluster ', num2str(x)], 0:k, 'UniformOutput', false)));

% 将聚类结果计数保存为 Excel 文件
% 创建一个表格
resultTable = array2table(clusterCounts, 'VariableNames', fileNames, 'RowNames', arrayfun(@(x) ['Cluster ', num2str(x)], 0:k, 'UniformOutput', false));

% 构造保存路径
savePath = fullfile(pathName, ['Cluster_Results_k', num2str(k), '.xlsx']);

% 将表格保存为 Excel 文件
writetable(resultTable, savePath, 'WriteRowNames', true);

% 假设 fileNames 包含所有文件的名称
% 用户选择是否自定义颜色
useCustomColors = questdlg('是否要自定义每个簇的颜色?', ...
    '选择颜色', '是', '否', '否');

% 初始化颜色矩阵
if strcmp(useCustomColors, '是')
    clusterColors = zeros(k + 1, 3); % RGB 三元组
    defaultColor = jet(k + 1); % 默认颜色方案
    for clusterIdx = 0:k
        colorConfirmed = false; % 标志颜色是否确认
        while ~colorConfirmed
            % 选择颜色
            selectedColor = uisetcolor(defaultColor(clusterIdx + 1, :), ...
                ['选择 Cluster ', num2str(clusterIdx), ' 的颜色']);
            if isequal(selectedColor, [1 1 1]) % 用户关闭颜色选择窗口
                disp(['Cluster ', num2str(clusterIdx), ' 使用默认颜色']);
                selectedColor = defaultColor(clusterIdx + 1, :);
            end

            % 暂存颜色
            clusterColors(clusterIdx + 1, :) = selectedColor;

            % 预览当前颜色设置的聚类结果图
            figure;
            imagesc(reshape(idx, numCols, numRows * length(fileNames))'); % 显示聚类分布矩阵
            colormap(clusterColors); % 使用当前选择的颜色
            colorbar;
            title(['预览: Cluster Assignment Matrix for k = ', num2str(k)]);
            xlabel('Column Index');
            ylabel('Row Index');

            % 添加矩阵名称标注
            yticksPositions = 1.5 + (0:length(fileNames) - 1) * numRows; % 计算每个矩阵对应的 Y 轴位置
            yticks(yticksPositions); % 设置 Y 轴刻度
            yticklabels(fileNames); % 设置 Y 轴标签为文件名

            % 设置 X 轴刻度和标签
            xticks(1:numCols); % 设置 X 轴刻度
            xticklabels(1:numCols); % 直接显示列编号或可根据需要调整为其他内容

            % 询问用户是否确认颜色或重新选择
            userChoice = questdlg('确认颜色还是重新选择?', ...
                ['Cluster ', num2str(clusterIdx)], ...
                '确认', '重新选择', '确认');

            % 关闭预览图
            close(gcf);

            if strcmp(userChoice, '确认')
                colorConfirmed = true; % 用户确认颜色
            end
        end
    end
else
    % 使用默认的 jet colormap
    clusterColors = jet(k + 1);
end

% 绘制最终聚类结果图
figure;
imagesc(reshape(idx, numCols, numRows * length(fileNames))'); % 显示聚类分布矩阵
colormap(clusterColors); % 使用用户确认的颜色
colorbar;
title(['Cluster Assignment Matrix for k = ', num2str(k)]);
xlabel('Column Index');
ylabel('Row Index');

% 添加矩阵名称标注
yticksPositions = 1.5 + (0:length(fileNames) - 1) * numRows; % 计算每个矩阵对应的 Y 轴位置
yticks(yticksPositions); % 设置 Y 轴刻度
yticklabels(fileNames); % 设置 Y 轴标签为文件名

% 设置 X 轴刻度和标签
xticks(1:numCols); % 设置 X 轴刻度
xticklabels(1:numCols); % 直接显示列编号或可根据需要调整为其他内容

% 保存聚类结果图像
[~, baseFileName, ~] = fileparts(pathName);
savePath = fullfile(pathName, [baseFileName, '_k', num2str(k), '_cluster_matrix_with_labels.tiff']);

% 保存当前图形为 TIFF 格式
saveas(gcf, savePath, 'tiff');

% 初始化统计量矩阵
prctile25Values = zeros(k + 1, numSheets);
medianValues = zeros(k + 1, numSheets);
prctile75Values = zeros(k + 1, numSheets);

% 计算每个簇的统计量
for clusterIdx = 0:k
    % 获取当前簇的所有数据点
    clusterData = allSequences(idx == clusterIdx, :);

    % 计算统计量
    prctile25Values(clusterIdx + 1, :) = prctile(clusterData, 25, 1);
    medianValues(clusterIdx + 1, :) = median(clusterData, 1);
    prctile75Values(clusterIdx + 1, :) = prctile(clusterData, 75, 1);
end

% 绘制统计量折线图
for clusterIdx = 0:k
    % 创建一个新的图形
    figure;

    % 绘制 25% 值
    plot(1:numSheets, prctile25Values(clusterIdx + 1, :), '-^', 'DisplayName', '25% Value', 'LineWidth', 1.5);
    hold on;

    % 绘制中位数
    plot(1:numSheets, medianValues(clusterIdx + 1, :), '-d', 'DisplayName', 'Median Value', 'LineWidth', 1.5);

    % 绘制 75% 值
    plot(1:numSheets, prctile75Values(clusterIdx + 1, :), '-v', 'DisplayName', '75% Value', 'LineWidth', 1.5);

    % 添加图例和标题
    title(['Cluster ', num2str(clusterIdx), ' Statistics']);
    xlabel('Dimension');
    ylabel('Value');
    legend('show', 'Location', 'best');
    grid on;

    % 在图中标注每一簇中的数列数量
    text(1, max(prctile75Values(clusterIdx + 1, :)), ['Number of Sequences: ', num2str(sum(idx == clusterIdx))], ...
        'VerticalAlignment', 'bottom', 'HorizontalAlignment', 'right', 'FontSize', 10, 'FontWeight', 'bold');

    % 保存统计量图像
    % 获取文件名（不包含扩展名）并构造保存路径
    savePath = fullfile(pathName, ['Cluster_', num2str(clusterIdx), '_k', num2str(k), '_stats.tiff']);

    % 保存当前图形为 TIFF 格式
    saveas(gcf, savePath, 'tiff');
end
