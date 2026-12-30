clc;
clear;

% 选择文件夹
folder = uigetdir;
if isequal(folder, 0)
    error('用户取消了文件夹选择。');
end

% 获取文件夹中的所有.xlsx文件
files = dir(fullfile(folder, '*.xlsx'));
if isempty(files)
    error('所选文件夹中没有找到.xlsx文件。');
end

% 让用户选择保存位置
save_folder = uigetdir('请选择保存位置');
if isequal(save_folder, 0)
    error('用户取消了保存位置选择。');
end

% 定义其他必要的变量
x = repmat(0:400:4000, 12, 1);
y = repmat((2400:-400:-2000)', 1, 11);

% 创建自定义颜色映射
custom_colormap = [
    1, 1, 1;        % 0, 白色
    230/255, 241/255, 216/255;  % 1, 颜色E6F1D8
    153/255, 209/255, 211/255;  % 2, 颜色99D1D3
    91/255, 189/255, 43/255;    % 3, 颜色5BBD2B
    249/255, 244/255, 0;        % 4, 颜色F9F400
    227/255, 53/255, 57/255;    % 5, 颜色E33539
];

% 读取每个文件并生成相应的图像
for k = 1:length(files)
    % 读取文件
    filename = fullfile(folder, files(k).name);
    zc_matrix = readmatrix(filename);

    % 检查zc矩阵是否为12x11矩阵
    if size(zc_matrix, 1) ~= 12 || size(zc_matrix, 2) ~= 11
        error('文件 %s 的zc矩阵必须为12x11矩阵。', files(k).name);
    end

    % 生成渐变颜色的区域填充图
    figure;
    hold on;

    % 显示矩阵的渐变颜色图
    [X, Y, zc_matrix_grid] = griddata(x, y, zc_matrix, linspace(0, 4000, 132)', linspace(-2000, 2400, 132), 'v4');
    imagesc(linspace(0, 4000, 132), linspace(-2000, 2400, 132), zc_matrix_grid);
    set(gca, 'YDir', 'normal')

    % 设置自定义颜色映射
    colormap(custom_colormap);
    colorbar;
    caxis([0 5]);

    % 象限划分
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

xticks([0	400	800	1200	1600	2000	2400	2800	3200	3600	4000])
xticklabels({'0','','','','','2','','','','','4'})
yticks([-2000 -1600 -1200 -800 -400	0 400	800	1200	1600	2000	2400])
yticklabels({'-2','','','','','0','','','','','2',''})
xlim([-200 4200])
ylim([-2200 2600])
daspect([1 1 1])
set(gca,'FontSize',20)


    % 保存图片
    [~, name, ~] = fileparts(files(k).name);
    save_filename = fullfile(save_folder, [name, '.tiff']);
    saveas(gcf, save_filename);
    disp(['图像保存到: ', save_filename]);
    close;
end
