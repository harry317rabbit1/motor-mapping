function Area_Under_the_Curve(basePath)
% 选择前一步生成的中间目录；不覆盖同名结果。
assert(isfolder(basePath), 'Select the folder of extracted waveforms.');
% 定义子文件夹名称
folderNames = {'2800','2400','2000','1600','1200','800','400','000','-400','-800','-1200','-1600','-2000'};

% 定义两组可能的文件名
fileNames1 = {'datafile000.xlsx','datafile040.xlsx','datafile080.xlsx','datafile120.xlsx','datafile160.xlsx','datafile200.xlsx','datafile240.xlsx','datafile280.xlsx','datafile320.xlsx','datafile360.xlsx','datafile400.xlsx'};
fileNames2 = {'000000.xlsx','000040.xlsx','000080.xlsx','000120.xlsx','000160.xlsx','000200.xlsx','000240.xlsx','000280.xlsx','000320.xlsx','000360.xlsx','000400.xlsx'};

% 创建 Excel 文件和初始化结果数组
writename1 = fullfile(basePath, 'averageOfAverages.xlsx');
writename2 = fullfile(basePath, 'averageOfAUCs.xlsx');
assert(~isfile(writename1) && ~isfile(writename2), 'Output files already exist.');
% 初始化存储结果的数组
averageOfAverages = NaN(13, 11);
averageOfAUCs     = NaN(13, 11);

% 主循环：每个 sheet
for sheetIdx = 1:8
    % 对应每个子文件夹
    for folderIdx = 1:length(folderNames)
        currentFolder = fullfile(basePath, folderNames{folderIdx});

        % 判断使用哪组文件名：先测试 fileNames1 中第一个是否存在
        testFile1 = fullfile(currentFolder, fileNames1{1});
        if isfile(testFile1)
            fileNames = fileNames1;
        else
            fileNames = fileNames2;
        end

        % 遍历当前文件名列表
        for fileIdx = 1:length(fileNames)
            filePath = fullfile(currentFolder, fileNames{fileIdx});
            if isfile(filePath)
                try
                    data = readtable(filePath, 'Sheet', sheetIdx, 'ReadVariableNames', false);
                    data = table2array(data);

                    allData      = reshape(data, [], 1);
                    threshold93  = prctile(allData, 93);
                    threshold50  = prctile(allData, 50);
                    threshold70  = prctile(allData, 70);

                    qualifyingRows = find(any(data(:,45:60) > threshold93, 2));
                    % 此处如果你也要记录 activeCounts，则初始化 activeCounts 同维度
                    % activeCounts(folderIdx, fileIdx) = length(qualifyingRows);

                    toppointColumns = [];

                    if length(qualifyingRows) >= 0  % 可视情修改为 >= 某个最小值
                        averageValues = zeros(length(qualifyingRows), 1);
                        aucValues     = zeros(length(qualifyingRows), 1);
                        count = 0;

                        % 本版本遍历所有行，不使用 qualifyingRows 过滤
                        for rowIdx = 1:size(data, 1)
                            segment93  = data(rowIdx, 45:60);
                            position93 = find(segment93 > threshold93, 1);
                            if ~isempty(position93)
                                toppointColumns = [toppointColumns, position93 + 44];
                            end

                            segment70  = data(rowIdx, 10:60);
                            position70 = find(segment70 >= threshold70, 1);

                            segment50  = data(rowIdx, 60:100);
                            position50 = find(segment50 >= threshold50, 1);
                            if isempty(position50)
                                position50 = 41;
                            end

                            if ~isempty(position70) && ~isempty(position50)
                                startIndex = position70 + 9;
                                endIndex   = position50 + 59;
                                if startIndex <= endIndex
                                    count = count + 1;
                                    segment = data(rowIdx, startIndex:endIndex);
                                    averageValues(count) = mean(segment);
                                    aucValues(count)     = trapz(segment);
                                end
                            end
                        end

                        if count > 0
                            averageOfAverages(folderIdx, fileIdx) = mean(averageValues(1:count));
                            averageOfAUCs    (folderIdx, fileIdx) = mean(aucValues(1:count));
                        end

                        if ~isempty(toppointColumns)
                            averageOfToppoint(folderIdx, fileIdx) = mean(toppointColumns);
                        end
                    end
                catch ME
                    fprintf('读取文件 %s 时出错: %s\n', filePath, ME.message);
                end
            end
        end
    end

    % 写入结果到每个 sheet
    writetable(array2table(averageOfAverages), writename1, 'Sheet', sheetIdx, 'WriteVariableNames', false);
    writetable(array2table(averageOfAUCs),     writename2, 'Sheet', sheetIdx, 'WriteVariableNames', false);

    % 重置数组为 NaN，为下一 sheet 做准备
    averageOfAverages = NaN(13, 11);
    averageOfAUCs     = NaN(13, 11);
end

disp('结果已保存到 averageOfAverages.xlsx 与 averageOfAUCs.xlsx');
end
