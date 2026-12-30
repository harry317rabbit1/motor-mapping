clc; % 清理命令行窗口
clear; % 清理工作区

% 让用户选择主文件夹
folderPath = uigetdir('', 'Select the folder containing subfolders');
if folderPath == 0
    error('No folder selected. Exiting.');
end

% 获取主文件夹中的所有子文件夹
subFolders = dir(folderPath);
subFolders = subFolders([subFolders.isdir]); % 仅选择文件夹

% 删除 . 和 .. 目录
subFolders = subFolders(~ismember({subFolders.name}, {'.', '..'}));

% 定义 x 和 y 坐标网格
x = repmat(0:400:4000, 12, 1);
y = repmat(2400:-400:-2000, 11, 1)';

% 定义颜色映射
colors = [
    25, 97, 56;  % 颜色 E6F1D8
    0, 72, 219;  % 颜色 99D1D3
    185, 40, 0;    % 颜色 5BBD2B
    194, 0, 209;    % 颜色 F9F400
    152, 223, 0;    % 颜色 E33539
    202, 142, 20;   % 颜色 EE6C0D
];

% 创建一张图用于叠加绘制
figure;
hold on;

% 遍历每个子文件夹并读取数据
for i = 1:length(subFolders)
    subFolderPath = fullfile(folderPath, subFolders(i).name);

    % 检查是否存在 averageOfAUCs.xlsx 文件
    xlsxFile = fullfile(subFolderPath, 'averageOfAUCs.xlsx');
    if exist(xlsxFile, 'file') == 2
        % 读取 A1:K12 区域的数据
        zc = readmatrix(xlsxFile, 'Range', 'A1:K12', 'Sheet', 1);%修改绘图的sheet
        zc(zc<3000)=0;
        h = fspecial('gaussian', [3 3], 0.5);
        zc = imfilter(zc, h, 'replicate');
        zc2 = zc;
        % 找到数据的前5个最大值
        Ac = sort(zc2(:))';
        Bc = maxk(Ac, 12);
        Bc1 = mink(Bc, 1);
        zc1 = zc2;
        zc1(zc2 < Bc1) = 0;

        % 插值生成等高线数据
        [X, Y, Zc2] = griddata(x, y, zc2, linspace(0, 4000, 132)', linspace(-2000, 2400, 132), 'v4');

        % 计算 Zc2 数据的 90%、95% 分位数
        quantiles = quantile(Zc2(:), [0.50, 0.96]);

        % 绘制 Zc2 的等高线
        % 绘制 0.99 分位数的实线
        contour(X, Y, Zc2, [quantiles(2), quantiles(2)], ...
                'LineWidth', 2, 'LineStyle', '-', ...
                'EdgeColor', colors(mod(i-1, size(colors, 1)) + 1, :) / 255);

        % 绘制 0.5 分位数的虚线
        contour(X, Y, Zc2, [quantiles(1), quantiles(1)], ...
                'LineWidth', 2, 'LineStyle', '--', ...
                'EdgeColor', colors(mod(i-1, size(colors, 1)) + 1, :) / 255);


        % 绘制填充的 Zc1 等高线
        %contourf(X, Y, Zc1, Bc, ...
                 %"LineWidth", 1, "FaceColor", colors(mod(i-1, size(colors, 1)) + 1, :) / 255, ...
                 %"EdgeColor", "none", "FaceAlpha", 0.8);
    else
        warning('File not found: %s', xlsxFile);
    end
end

%象限划分
xline(2000,'--k',"LineWidth",1)
xline(0,'k',"LineWidth",0.5,Alpha=0.1)
xline(400,'k',"LineWidth",0.5,Alpha=0.1)
xline(800,'k',"LineWidth",0.5,Alpha=0.1)
xline(1200,'k',"LineWidth",0.5,Alpha=0.1)
xline(1600,'k',"LineWidth",0.5,Alpha=0.1)
xline(2400,'k',"LineWidth",0.5,Alpha=0.1)
xline(2800,'k',"LineWidth",0.5,Alpha=0.1)
xline(3200,'k',"LineWidth",0.5,Alpha=0.1)
xline(3600,'k',"LineWidth",0.5,Alpha=0.1)
xline(4000,'k',"LineWidth",0.5,Alpha=0.1)

yline(0,'--k',"LineWidth",1)
yline(-2000,'k',"LineWidth",0.5,Alpha=0.1)
yline(-1600,'k',"LineWidth",0.5,Alpha=0.1)
yline(-1200,'k',"LineWidth",0.5,Alpha=0.1)
yline(-800,'k',"LineWidth",0.5,Alpha=0.1)
yline(-400,'k',"LineWidth",0.5,Alpha=0.1)
yline(400,'k',"LineWidth",0.5,Alpha=0.1)
yline(800,'k',"LineWidth",0.5,Alpha=0.1)
yline(1200,'k',"LineWidth",0.5,Alpha=0.1)
yline(1600,'k',"LineWidth",0.5,Alpha=0.1)
yline(2000,'k',"LineWidth",0.5,Alpha=0.1)
yline(2400,'k',"LineWidth",0.5,Alpha=0.1)

%坐标轴设置
xticks([0	400	800	1200	1600	2000	2400	2800	3200	3600	4000])
xticklabels({'0','','','','','2','','','','','4'})
yticks([-2000 -1600 -1200 -800 -400	0 400	800	1200	1600	2000	2400])
yticklabels({'-2','','','','','0','','','','','2',''})
xlim([-200 4200])
ylim([-2200 2600])
daspect([1 1 1])
set(gca,'FontSize',20)

disp('Processing complete.');
