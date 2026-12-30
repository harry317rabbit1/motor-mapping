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

Zc1_all = zeros(132, 132);
Zi1_all = zeros(132, 132);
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
        zi = readmatrix(xlsxFile, 'Range', 'A1:K12', 'Sheet', 5);%修改绘图的sheet
        h = fspecial('gaussian', [3 3], 0.5);
        zc = imfilter(zc, h, 'replicate');
        zi = imfilter(zi, h, 'replicate');
        zi2 = zi
        zc2 = zc;

        % 找到数据的前5个最大值
        Ac = sort(zc2(:))';
        Bc = maxk(Ac, 13);
        Bc1 = mink(Bc, 1);
        zc1 = zc2;
        zc1(zc2 < Bc1) = 0;

        Ai = sort(zi2(:))';
        Bi = maxk(Ai, 13);
        Bi1 = mink(Bi, 1);
        zi1 = zi2;
        zi1(zi2 < Bi1) = 0;
        % 插值生成等高线数据
        [Xc, Yc, Zc1] = griddata(x, y, zc1, linspace(0, 4000, 132)', linspace(-2000, 2400, 132), 'v4');
        [Xi, Yi, Zi1] = griddata(x, y, zi1, linspace(0, 4000, 132)', linspace(-2000, 2400, 132), 'v4');
        % 将 Zc1 中大于 Bc 的位置设置为 1，其他位置设置为 0
        Zc1_0 = zeros(size(Zc1));  % 初始化 Zc1_0 为 0
        Zc1_0(Zc1 > Bc1) = 1;  % 将 Zc1 中大于 Bc 的元素位置设置为 1
        Zc1_all = Zc1_all+Zc1_0

        Zi1_0 = zeros(size(Zi1));  % 初始化 Zc1_0 为 0
        Zi1_0(Zi1 > Bi1) = 1;  % 将 Zc1 中大于 Bc 的元素位置设置为 1
        Zi1_all = Zi1_all+Zi1_0
    else
        warning('File not found: %s', xlsxFile);
    end
end

        % 绘制填充的 Zc1 等高线
        contourf(Xc, Yc, Zc1_all, [2,6], ...
                 "LineWidth", 1, "FaceColor", [0,169,152]/ 255, ...
                 "EdgeColor", "none", "FaceAlpha", 0.8);

        contourf(Xi, Yi, Zi1_all, [2,6], ...
                 "LineWidth", 1, "FaceColor", [210, 20, 119]/ 255, ...
                 "EdgeColor", "none", "FaceAlpha", 0.8);

% 添加象限划分
hold on;
xline(2000, '--k', "LineWidth", 1);
xline(0, 'k', "LineWidth", 0.5, 'Alpha', 0.1);
xline(400:400:4000, 'k', "LineWidth", 0.5, 'Alpha', 0.1);
yline(0, '--k', "LineWidth", 1);
yline(-2000:400:2400, 'k', "LineWidth", 0.5, 'Alpha', 0.1);
hold off;

% 添加坐标标签
xticks([0 400 800 1200 1600 2000 2400 2800 3200 3600 4000]);
xticklabels({'0','','','','','2','','','','','4'});
yticks([-2000 -1600 -1200 -800 -400 0 400 800 1200 1600 2000 2400]);
yticklabels({'','2','','','','','0','','','','','-2'});
xlim([-200 4200]);
ylim([-2200 2600]);
daspect([1 1 1]);
set(gca, 'FontSize', 20);


disp('Processing complete.');
