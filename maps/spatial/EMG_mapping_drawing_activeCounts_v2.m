clc;
clear;

% 选择包含 activeCounts.xlsx 文件的文件夹
folder = uigetdir('', '请选择包含activeCounts.xlsx的文件夹');
if isequal(folder, 0)
    error('用户取消了文件夹选择。');
end

% 文件路径
filename = fullfile(folder, 'activeCounts.xlsx');
if ~isfile(filename)
    error('所选文件夹中没有找到activeCounts.xlsx文件。');
end

% 获取文件夹名称
[~, folderName] = fileparts(folder);

% 定义 sheet 标签
CH_labels = {'左前屈', '左二头', '左前伸', '左三头', '右前屈', '右前伸', '右二头', '右三头'};

% 定义绘图参数
x = repmat(0:400:4000, 12, 1);
y = repmat((2800:-400:-2000)', 1, 13);
custom_colormap = [
    1, 1, 1;              % 0, 白色
    230/255, 241/255, 216/255;  % 1, 颜色E6F1D8
    153/255, 209/255, 211/255;  % 2, 颜色99D1D3
    91/255, 189/255, 43/255;    % 3, 颜色5BBD2B
    249/255, 244/255, 0;        % 4, 颜色F9F400
    227/255, 53/255, 57/255;    % 5, 颜色E33539
    238/255, 108/255, 13/255;
];

% 遍历每个 sheet 并生成相应的图像
for sheetIdx = 1:8
    % 读取当前 sheet 的数据
    zc_matrix = readmatrix(filename, 'Sheet', sheetIdx, 'Range', 'A1:K12');

    % 检查 zc 矩阵大小
    if size(zc_matrix, 1) ~= 12 || size(zc_matrix, 2) ~= 11
        error('文件 %s 的sheet %d 必须为12x11矩阵。', filename, sheetIdx);
    end

    % 创建图像
    figure;
    hold on;

    % 显示矩阵的渐变颜色图
    [X, Y, zc_matrix_grid] = griddata(x, y, zc_matrix, linspace(0, 4000, 132)', linspace(-2000, 2400, 132), 'v4');
    imagesc(linspace(0, 4000, 132), linspace(-2000, 2400, 132), zc_matrix_grid);
    set(gca, 'YDir', 'normal');

    % 设置自定义颜色映射
    colormap(custom_colormap);
    colorbar;
    caxis([0 6]);

    % 添加象限划分线
    xline(2000, '--k', "LineWidth", 1);
    yline(0, '--k', "LineWidth", 1);

    % 设置坐标轴
    xticks(0:400:4000);
    xticklabels({'0', '', '', '', '', '2', '', '', '', '', '4'});
    yticks(-2000:400:2400);
    yticklabels({'-2', '', '', '', '', '0', '', '', '', '', '2', ''});
    xlim([-200 4200]);
    ylim([-2200 2600]);
    daspect([1 1 1]);
    set(gca, 'FontSize', 20);

    % 设置图像标题
    title([folderName ' - activeCounts.xlsx - ' CH_labels{sheetIdx}], 'Interpreter', 'none');

    % 保存图像
    save_filename = fullfile(folder, ['activeCounts_' CH_labels{sheetIdx} '.tiff']);
    saveas(gcf, save_filename);
    disp(['图像保存到: ', save_filename]);
    close;
end
