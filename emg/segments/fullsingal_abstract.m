function fullsingal_abstract(main_folder, outputDir)
% 输入数据与输出目录分离。需先将 NPMK 的 openNSx 加入路径。
assert(isfolder(main_folder) && ~isfolder(outputDir), 'Check input and choose a new output folder.');
assert(exist('openNSx','file') == 2, 'Add NPMK to the MATLAB path first.');
mkdir(outputDir);
CHUSED = [1, 3, 5, 7, 9, 11, 13, 15]; % 输入通道
sti_fs = 10000; % 刺激信号采样频率
emg_fs = 1000;  % EMG信号采样频率

% 文件夹名称
subfolders = {'000', '400', '-400', '800', '-800', '1200', '-1200', '1600','-1600', '2000','-2000', '2400','2800'};

% 带通滤波器设计
[b, a] = butter(4, [10, 250] / (emg_fs / 2), 'bandpass'); % 4阶带通滤波器

% 循环遍历每个子文件夹
for folder_idx = 1:length(subfolders)
    current_folder = fullfile(main_folder, subfolders{folder_idx});

    % 获取当前子文件夹中的所有 .ns2 文件
    ns2_files = dir(fullfile(current_folder, '*.ns2'));

    % 如果当前子文件夹中有 .ns2 文件，则进行处理
    if ~isempty(ns2_files)
        for file_idx = 1:length(ns2_files)
            ns2_file = ns2_files(file_idx).name;
            fileNameWithoutExt = strtok(ns2_file, '.');
            ns2File = fullfile(current_folder, [fileNameWithoutExt, '.ns2']);
            ns4File = fullfile(current_folder, [fileNameWithoutExt, '.ns4']);

            disp(['当前处理文件: ', ns2File]);

            try
                stimulate_data = [];
                % 读取 .ns4 文件
                if exist(ns4File, 'file')
                    stimulate_raw = openNSx('read', ns4File);

                    if iscell(stimulate_raw.Data)
                        for i = 1:length(stimulate_raw.Data)
                            current_data = stimulate_raw.Data{i}(1, :);

                            if any(abs(current_data) > 1000)
                                stimulate_data = current_data;
                                %disp(['使用了第 ', num2str(i), ' 个 cell 中的刺激数据']);
                                break;
                            end
                        end
                    else
                        stimulate_data = stimulate_raw.Data(1, :);
                    end
                else
                    disp(['文件不存在: ', ns4File]);
                    continue;
                end

                % 读取 .ns2 文件
                if exist(ns2File, 'file')
                    emg_raw = openNSx('read', ns2File);

                    if iscell(emg_raw.Data)
                        emg_data_raw = double(emg_raw.Data{1});
                    else
                        emg_data_raw = double(emg_raw.Data);
                    end

                    emg_data = emg_data_raw(CHUSED, :) / 4; %系统提示data are in units of 1/4 µV; see 'uv' argument.每个数字除4得微伏值
                else
                    disp(['文件不存在: ', ns2File]);
                    continue;
                end

               % 找到所有刺激时间点
                sti_time = find(stimulate_data > 1000);
                assert(~isempty(sti_time), 'No stimulus detected.');
                sti_space = sti_fs * 2;
                pnum = 1;

                % 初始化 sti_point 数组，只保留前 5 个刺激点 注意，这里需要根据实验进行调整
                sti_point = zeros(1, 5);  %%%%这里需要修改
                sti_point(1, 1) = sti_time(1);

                for i = 2:length(sti_time)
                    if (sti_time(i) - sti_point(1, pnum) >= sti_space / 8)
                        % 检查是否已达到 5 个刺激点的限制
                        if pnum < 5  %%%%这里需要修改
                            pnum = pnum + 1;
                            sti_point(1, pnum) = sti_time(i);
                        else
                            break; % 达到 5 个后停止
                        end
                    end
                end

                assert(pnum == numel(sti_point), 'Insufficient repeats: check stimulation count.');
                exportFolder = fullfile(outputDir, subfolders{folder_idx});
                if ~isfolder(exportFolder)
                    mkdir(exportFolder);
                end
                % 对每个通道进行滤波和信号处理
                for ch = 1:size(emg_data, 1)
                    % 带通滤波
                    filtered_emg = filtfilt(b, a, emg_data(ch, :));

                    % 自动处理并保存为“运动”模式
                    process_emg('motion', filtered_emg, sti_point, emg_fs, sti_fs, ch, fullfile(exportFolder, [fileNameWithoutExt, '.xlsx']));
                end

            catch ME
                disp(['处理文件时发生错误: ', ME.message]);
                continue;
            end
        end
    end
end

end

function process_emg(~, emg_signal, sti_point, emg_fs, sti_fs, ch, xlsxFile)
    % 自动处理肌电信号并保存
    abs_emg = abs(emg_signal); %取绝对值
    segment_data = cell(length(sti_point), 150);

    for i = 1:length(sti_point)
        sti_time = floor(sti_point(i) * (1 / sti_fs) * emg_fs);

        % 截取刺激点后150个数据点
        start_index = sti_time;
        end_index = start_index + 149;

        if end_index < length(abs_emg)
            emg_segment = num2cell(abs_emg(start_index:end_index));
        else
            % 截取到 abs_emg 的结尾
            emg_segment = num2cell(abs_emg(start_index:end));
            % 使用 0 填充
            padding_length = 150 - length(emg_segment);
            emg_segment = [emg_segment, repmat({0}, 1, padding_length)];
            disp(['警告：超出信号长度，填充0']);
        end

        segment_data(i, :) = emg_segment;
    end

    % 保存到 Excel 文件
    try
        segment_table = cell2table(segment_data);
        writetable(segment_table, xlsxFile, 'Sheet', ['Channel ' num2str(ch)], 'WriteVariableNames', false);
        %disp(['成功保存通道 ', num2str(ch), ' 的数据到 ', xlsxFile]);
    catch ME
        disp(['保存数据时发生错误: ', ME.message]);
    end
end
