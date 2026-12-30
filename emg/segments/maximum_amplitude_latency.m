function maximum_amplitude_latency(basePath)
% 选择前一步生成的中间目录；不覆盖同名结果。
assert(isfolder(basePath), 'Select the folder of extracted waveforms.');
% 定义文件夹名称和文件名
folderNames = {'2800','2400', '2000', '1600', '1200', '800', '400', '000', '-400', '-800', '-1200', '-1600', '-2000'};
fileNames = {'datafile000.xlsx', 'datafile040.xlsx', 'datafile080.xlsx', 'datafile120.xlsx', ...
             'datafile160.xlsx', 'datafile200.xlsx', 'datafile240.xlsx', ...
             'datafile280.xlsx', 'datafile320.xlsx', 'datafile360.xlsx', 'datafile400.xlsx'};

% 创建 Excel 文件和初始化结果数组
writename1 = fullfile(basePath, 'averageOfmaximum_amplitude.xlsx');
writename2 = fullfile(basePath, 'averageOflatency.xlsx');
assert(~isfile(writename1) && ~isfile(writename2), 'Output files already exist.');

% 循环读取每个 sheet 并进行计算
for sheetIdx = 1:8
    % 初始化存储结果的数组
    averageOfmaximum_amplitude = NaN(13, 11);
    averageOflatency = NaN(13, 11);

    % 循环读取每个文件夹及其文件
    for folderIdx = 1:length(folderNames)
        currentFolder = fullfile(basePath, folderNames{folderIdx});

        for fileIdx = 1:length(fileNames)
            filePath = fullfile(currentFolder, fileNames{fileIdx});

            % 如果文件存在，则进行数据处理
            if isfile(filePath)
                try
                    % 使用 readtable 读取当前 sheet 的所有数据
                    data = readtable(filePath, 'Sheet', sheetIdx, 'ReadVariableNames', false);
                    % 将数据转换为矩阵
                    data = table2array(data);

                    % 用于存储每行的最大波幅和潜伏期
                    maximum_amplitude = zeros(4, 1); %按刺激次数修改
                    latency = zeros(4, 1); %按刺激次数修改
                    count = 0;

                    % 遍历符合条件的行
                    for rowIdx = 1:4 %按刺激次数修改
                        % 提取数据并计算平均值和 AUC
                        segment = data(rowIdx, 1:100);
                        count = count + 1;
                        maximum_amplitude(count) = range(segment);
                        [~, row_index] = max(abs(segment));
                        latency(count) = row_index/1000;
                    end

                    % 计算所有平均值和 AUC 的平均值
                    if count > 0
                        averageOfmaximum_amplitude(folderIdx, fileIdx) = mean(maximum_amplitude(1:count));
                        averageOflatency(folderIdx, fileIdx) = mean(latency(1:count));
                    end
                catch
                    warning('Error processing file: %s', filePath);
                end
            end
        end
    end

    % 写入结果到每个 sheet
    writetable(array2table(averageOfmaximum_amplitude), writename1, 'Sheet', sheetIdx, 'WriteVariableNames', false);
    writetable(array2table(averageOflatency), writename2, 'Sheet', sheetIdx, 'WriteVariableNames', false);
end

disp('结果已保存到 averageOfmaximum_amplitude.xlsx 和 averageOflatency.xlsx');
end
