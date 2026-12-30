% 清理命令行窗口和工作区
clc;
clear;

% 获取当前文件夹的名称
% 获取当前路径
currentFolder = pwd;
% 获取当前路径的父文件夹路径
parentFolder = fileparts(currentFolder);
% 提取父文件夹名称
[~, folderName, ~] = fileparts(parentFolder);
% 创建弹窗
prompt = {'编号:', 'zc矩阵内容(用空格分隔):'};
dlgtitle = '输入信息';
dims = [5 70];  % 设置更大的输入框
defaultInput = {folderName, ''};  % 使用文件夹名称作为编号的默认输入
answer = inputdlg(prompt, dlgtitle, dims, defaultInput);

% 检查输入是否为空
if isempty(answer)
    error('用户取消了输入。');
end

% 提取编号和zc矩阵内容
id = answer{1};
zc_matrix_str = answer{2};

% 转换zc矩阵字符串为数值矩阵
zc_matrix = str2num(zc_matrix_str, 'Evaluation', 'restricted');

% 检查zc矩阵是否为13x11矩阵
if size(zc_matrix, 1) ~= 13 || size(zc_matrix, 2) ~= 11
    error('zc矩阵必须为13x11矩阵。');
end

% 创建选择左右的弹窗
leftRight = questdlg('选择左右:', '左右', '左', '右', '左');
if isempty(leftRight)
    error('用户取消了选择左右。');
end

% 创建选择部位的弹窗
part1 = questdlg('选择部位:', '部位', '前臂', '上臂', '取消', '前臂');
if isempty(part1) || strcmp(part1, '取消')
    error('用户取消了选择部位。');
end

if strcmp(part1, '前臂')
    part = questdlg('选择具体部位:', '部位', '前臂屈肌', '前臂伸肌', '取消', '前臂屈肌');
else
    part = questdlg('选择具体部位:', '部位', '肱二头肌', '肱三头肌', '取消', '肱二头肌');
end

if isempty(part) || strcmp(part, '取消')
    error('用户取消了选择具体部位。');
end

% 根据选择设置颜色
if strcmp(leftRight, '左')
    switch part
        case '前臂屈肌'
            color = '#87ff0f';
        case '前臂伸肌'
            color = '#2b0fff';
        case '肱二头肌'
            color = '#b30fff';
        case '肱三头肌'
            color = '#ff6f0f';
    end
else
    switch part
        case '前臂屈肌'
            color = '#d5ffac';
        case '前臂伸肌'
            color = '#cec8ff';
        case '肱二头肌'
            color = '#ebbeff';
        case '肱三头肌'
            color = '#ffd3b5';
    end
end

% 定义其他必要的变量
Xlabels = ["0" "" "" "" "" "2000" "" "" "" "" "4000"];
Ylabels = ["-2000" "" "" "" "" "0" "" "" "" "" "2000" "" ""];
x = repmat(0:400:4000, 13, 1);
y = repmat((2800:-400:-2000)', 1, 11);

% 对zc矩阵进行过滤和处理
zc = zc_matrix;
zc2 = zc;
zc2(zc2 < 0.3) = 0;

zi2 = -zc; % zc取负值
zi2(zi2 < 0.3) = 0;

% 找出对侧最大的8个坐标值，生成新的矩阵
Ac = sort(zc2(:))';
Bc = maxk(Ac, 5);   % 找出排序后的前5个最大值
Bc = Bc(Bc > 0);    % 保留 Bc 中所有大于 0 的值
% 从这5个最大值中找出最小的值（即第5大的值）
Bc1 = mink(Bc, 1);
zc1 = zc2;
zc1(zc2 < Bc1) = 0;

Ai = sort(zi2(:))';
Bi = maxk(Ai, 5);
Bi = Bi(Bi > 0);    % 保留 Bc 中所有大于 0 的值
Bi1 = mink(Bi, 1);
zi1 = zi2;
zi1(zi2 < Bi1) = 0;

% 计算R矩阵
R = zi1 ./ zc;
R(isnan(R)) = 0;

zi1a = zeros(size(R));
zi1a(R <= 0.9) = zi1(R <= 0.9);
ziA = zi1a(zi1a ~= 0);
MAa = max(ziA);
MIa = min(ziA);

zi1b = zeros(size(R));
zi1b(R > 0.9) = zi1(R > 0.9);
ziB = zi1b(zi1b ~= 0);
MAb = max(ziB);
MIb = min(ziB);

% 生成等高线图 - zc
figure;
[X, Y, Zc2] = griddata(x, y, zc2, linspace(0, 4000, 143)', linspace(-2000, 2400, 143), 'v4');
[X, Y, Zc1] = griddata(x, y, zc1, linspace(0, 4000, 143)', linspace(-2000, 2400, 143), 'v4');

contourf(X, Y, Zc2, [0.3, 2, 4, 10], 'LineWidth', 1, 'FaceColor', 'none', 'EdgeColor', color, 'EdgeAlpha', 0.8);
hold on;
contourf(X, Y, Zc1, [2, Bc], 'LineWidth', 1, 'FaceColor', color, 'EdgeColor', 'none', 'FaceAlpha', 0.8);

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
yline(2800, 'k', "LineWidth", 0.5, 'Alpha', 0.1)

xticks([0	400	800	1200	1600	2000	2400	2800	3200	3600	4000])
xticklabels({'0','','','','','2','','','','','4'})
yticks([-2000 -1600 -1200 -800 -400	0 400	800	1200	1600	2000	2400	2800])
yticklabels({'-2','','','','','0','','','','','2','',''})
xlim([-200 4200])
ylim([-2200 3000])
daspect([1 1 1])
set(gca,'FontSize',20)

% 生成文本标签
if strcmp(part, '肩')
    text_label_zc = sprintf('%s %s%s关节外展', id, leftRight, part);
    text_label_zi = sprintf('%s %s%s关节前屈', id, leftRight, part);
elseif strcmp(part, '腕')
    text_label_zc = sprintf('%s %s%s关节伸', id, leftRight, part);
    text_label_zi = sprintf('%s %s%s关节屈', id, leftRight, part);
else
    text_label_zc = sprintf('%s %s%s关节屈', id, leftRight, part);
    text_label_zi = sprintf('%s %s%s关节伸', id, leftRight, part);
end

saveas(gcf, [text_label_zc '.tiff']);
close;

% 生成等高线图 - zi
figure;
[X, Y, Zi2] = griddata(x, y, zi2, linspace(0, 4000, 132)', linspace(-2000, 2400, 132), 'v4');
[X, Y, Zi1] = griddata(x, y, zi1, linspace(0, 4000, 132)', linspace(-2000, 2400, 132), 'v4');

contourf(X, Y, Zi2, [0.3, 2, 4, 10], 'LineWidth', 1, 'FaceColor', 'none', 'EdgeColor', color, 'EdgeAlpha', 0.8);
hold on;
contourf(X, Y, Zi1, [2, Bi], 'LineWidth', 1, 'FaceColor', color, 'EdgeColor', 'none', 'FaceAlpha', 0.8);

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

%坐标轴设置
xticks([0	400	800	1200	1600	2000	2400	2800	3200	3600	4000])
xticklabels({'0','','','','','2','','','','','4'})
yticks([-2000 -1600 -1200 -800 -400	0 400	800	1200	1600	2000	2400])
yticklabels({'-2','','','','','0','','','','','2',''})
xlim([-200 4200])
ylim([-2200 2600])
daspect([1 1 1])
set(gca,'FontSize',20)


saveas(gcf, [text_label_zi '.tiff']);
close;
