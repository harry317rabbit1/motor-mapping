clc;
clear;

% 让用户选择文件夹路径
folder_path = uigetdir('选择包含特定文件的文件夹');

% 检查用户是否取消选择
if folder_path == 0
    error('用户取消了文件夹选择。');
end

% 创建一个名字为“等级”的文件夹
level_folder = fullfile(folder_path, '等级');
if ~exist(level_folder, 'dir')
    mkdir(level_folder);
end

file_names = {'右肩', '右腕', '右掌指', '右肘', '左肩', '左腕', '左掌指', '左肘'};

% 创建弹窗让用户输入编号
prompt = {'编号:'};
dlgtitle = '输入编号';
dims = [1 50];
answer = inputdlg(prompt, dlgtitle, dims);
if isempty(answer)
    error('用户取消了输入。');
end
id = answer{1};

% 处理每个文件
for i = 1:length(file_names)
    % 生成文件名
    file_name = fullfile(folder_path, [file_names{i}, '.xlsx']);

    % 检查文件是否存在
    if ~isfile(file_name)
        warning('文件 %s 不存在，跳过。', file_name);
        continue;
    end

    % 读取文件中2-12列2-13行的内容
    data = xlsread(file_name, 'B2:L13');

    % 处理data并保存
    processed_data = process_data(data);

    % 根据文件名生成保存路径
    if contains(file_names{i}, '肩')
        new_file_name = fullfile(level_folder, [id '_' file_names{i}, '_外展_等级.xlsx']);
    elseif contains(file_names{i}, '腕')
        new_file_name = fullfile(level_folder, [id '_' file_names{i}, '_伸_等级.xlsx']);
    else
        new_file_name = fullfile(level_folder, [id '_' file_names{i}, '_屈_等级.xlsx']);
    end

    % 保存处理后的数据
    xlswrite(new_file_name, processed_data);

    % 对data取负并处理
    data0 = -data;
    processed_data0 = process_data(data0);

    % 根据文件名生成保存路径
    if contains(file_names{i}, '肩')
        new_file_name0 = fullfile(level_folder, [id '_' file_names{i}, '_前屈_等级.xlsx']);
    elseif contains(file_names{i}, '腕')
        new_file_name0 = fullfile(level_folder, [id '_' file_names{i}, '_屈_等级.xlsx']);
    else
        new_file_name0 = fullfile(level_folder, [id '_' file_names{i}, '_伸_等级.xlsx']);
    end

    % 保存处理后的数据
    xlswrite(new_file_name0, processed_data0);
end

disp('处理完成并保存所有文件。');
