clc;
clear;

% 选择文件夹
folder = uigetdir('选择包含表格文件的文件夹');
if isequal(folder, 0)
    error('用户取消了文件夹选择。');
end

% 获取文件夹中的所有.xlsx文件
files = dir(fullfile(folder, '*.xlsx'));
if isempty(files)
    error('所选文件夹中没有找到.xlsx文件。');
end

% 创建弹窗让用户输入编号
prompt = {'编号:'};
dlgtitle = '输入编号';
dims = [1 50];
answer = inputdlg(prompt, dlgtitle, dims);
if isempty(answer)
    error('用户取消了输入。');
end
id = answer{1};

% 初始化变量
all_zc_matrices = [];
num_matrices = 0;

% 读取每个文件并合并矩阵
for k = 1:length(files)
    filename = fullfile(folder, files(k).name);
    zc_matrix = readmatrix(filename);

    % 检查zc矩阵是否为12x11矩阵
    if size(zc_matrix, 1) ~= 12 || size(zc_matrix, 2) ~= 11
        error('文件 %s 的zc矩阵必须为12x11矩阵。', files(k).name);
    end

    all_zc_matrices(:, :, num_matrices + 1) = zc_matrix;
    num_matrices = num_matrices + 1;
end

% 定义其他必要的变量
Xlabels = ["0" "" "" "" "" "2000" "" "" "" "" "4000"];
Ylabels = ["-2000" "" "" "" "" "0" "" "" "" "" "2000" ""];
x = repmat(0:400:4000, 12, 1);
y = repmat((2400:-400:-2000)', 1, 11);

% 计算每个位置除0外所有数字的平均数并生成新矩阵
average_matrix = zeros(12, 11);
for i = 1:12
    for j = 1:11
        non_zero_values = all_zc_matrices(i, j, all_zc_matrices(i, j, :) ~= 0);
        if ~isempty(non_zero_values)
            average_matrix(i, j) = fix(mean(non_zero_values)); % 向上取整
        end
    end
end

% 创建自定义颜色映射
custom_colormap = [
    1, 1, 1;        % 0, 白色
    230/255, 241/255, 216/255;  % 1, 颜色E6F1D8
    153/255, 209/255, 211/255;  % 2, 颜色99D1D3
    91/255, 189/255, 43/255;    % 3, 颜色5BBD2B
    249/255, 244/255, 0;        % 4, 颜色F9F400
    227/255, 53/255, 57/255;    % 5, 颜色E33539
];

% 生成渐变颜色的区域填充图
figure;
hold on;

% 显示平均数的渐变颜色图
[X, Y, average_grid] = griddata(x, y, average_matrix, linspace(0, 4000, 132)', linspace(-2000, 2400, 132), 'v4');
imagesc(linspace(0, 4000, 132), linspace(-2000, 2400, 132), average_grid);
set(gca, 'YDir', 'normal')

% 设置自定义颜色映射
colormap(custom_colormap);
colorbar;
caxis([0 5]);

% 添加象限划分线
xline(2000, '--k', "LineWidth", 1)
xline(0, 'k', "LineWidth", 0.5, 'Alpha', 0.1)
xline(400, 'k', "LineWidth", 0.5, 'Alpha', 0.1)
xline(800, 'k', "LineWidth", 0.5, 'Alpha', 0.1)
xline(1200, 'k', "LineWidth", 0.5, 'Alpha', 0.1)
xline(1600, 'k', "LineWidth", 0.5, 'Alpha', 0.1)
xline(2400, 'k', "LineWidth", 0.5, 'Alpha', 0.1)
xline(2800, 'k', "LineWidth", 0.5, 'Alpha', 0.1)
xline(3200, 'k', "LineWidth", 0.5, 'Alpha', 0.1)
xline(3600, 'k', "LineWidth", 0.5, 'Alpha', 0.1)
xline(4000, 'k', "LineWidth", 0.5, 'Alpha', 0.1)

yline(0, '--k', "LineWidth", 1)
yline(-2000, 'k', "LineWidth", 0.5, 'Alpha', 0.1)
yline(-1600, 'k', "LineWidth", 0.5, 'Alpha', 0.1)
yline(-1200, 'k', "LineWidth", 0.5, 'Alpha', 0.1)
yline(-800, 'k', "LineWidth", 0.5, 'Alpha', 0.1)
yline(-400, 'k', "LineWidth", 0.5, 'Alpha', 0.1)
yline(400, 'k', "LineWidth", 0.5, 'Alpha', 0.1)
yline(800, 'k', "LineWidth", 0.5, 'Alpha', 0.1)
yline(1200, 'k', "LineWidth", 0.5, 'Alpha', 0.1)
yline(1600, 'k', "LineWidth", 0.5, 'Alpha', 0.1)
yline(2000, 'k', "LineWidth", 0.5, 'Alpha', 0.1)
yline(2400, 'k', "LineWidth", 0.5, 'Alpha', 0.1)

% 设置坐标轴
xticks([0 400 800 1200 1600 2000 2400 2800 3200 3600 4000])
xticklabels({'0', '', '', '', '', '2', '', '', '', '', '4'})
yticks([-2000 -1600 -1200 -800 -400 0 400 800 1200 1600 2000 2400])
yticklabels({'-2', '', '', '', '', '0', '', '', '', '', '2', ''})
xlim([-200 4200])
ylim([-2200 2600])
daspect([1 1 1])
set(gca, 'FontSize', 20)

% 获取文件夹名称
[~, folder_name, ~] = fileparts(folder);

% 保存图片和矩阵
text_label = sprintf('%s_%s', id, folder_name);

% 定义保存路径
save_folder = folder;

% 保存矩阵为xlsx文件
matrix_filename = fullfile(save_folder, [text_label '.xlsx']);
writematrix(average_matrix, matrix_filename);
disp(['矩阵保存到: ', matrix_filename]);

% 保存图片
image_filename = fullfile(save_folder, [text_label '.tiff']);
saveas(gcf, image_filename);
disp(['图片保存到: ', image_filename]);
close;
