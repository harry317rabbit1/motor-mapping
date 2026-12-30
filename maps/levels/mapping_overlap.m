clc;
clear;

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

% 循环让用户输入多个矩阵
while true
    prompt = {'zc矩阵内容(用空格分隔):'};
    dlgtitle = sprintf('输入第%d个矩阵', num_matrices + 1);
    dims = [5 70];  % 设置更大的输入框
    answer = inputdlg(prompt, dlgtitle, dims);
    if isempty(answer)
        if num_matrices == 0
            error('用户取消了输入，且没有输入任何矩阵。');
        else
            break;
        end
    end
    zc_matrix_str = answer{1};
    zc_matrix = str2num(zc_matrix_str, 'Evaluation', 'restricted');

    % 检查zc矩阵是否为12x11矩阵
    if size(zc_matrix, 1) ~= 12 || size(zc_matrix, 2) ~= 11
        error('zc矩阵必须为12x11矩阵。');
    end

    all_zc_matrices(:, :, num_matrices + 1) = zc_matrix;
    num_matrices = num_matrices + 1;

    % 询问用户是否继续输入
    choice = questdlg('是否继续输入下一个矩阵？', '继续输入', '是', '否', '否');
    if strcmp(choice, '否')
        break;
    end
end

% 创建选择左右的弹窗
leftRight = questdlg('选择左右:', '左右', '左', '右', '左');
if isempty(leftRight)
    error('用户取消了选择左右。');
end

% 创建选择部位的弹窗
part1 = questdlg('选择部位:', '部位', '掌指/腕', '肘/肩', '取消', '掌指/腕');
if isempty(part1) || strcmp(part1, '取消')
    error('用户取消了选择部位。');
end

if strcmp(part1, '掌指/腕')
    part = questdlg('选择具体部位:', '部位', '掌指', '腕', '取消', '掌指');
else
    part = questdlg('选择具体部位:', '部位', '肘', '肩', '取消', '肘');
end

if isempty(part) || strcmp(part, '取消')
    error('用户取消了选择具体部位。');
end

% 定义其他必要的变量
Xlabels = ["0" "" "" "" "" "2000" "" "" "" "" "4000"];
Ylabels = ["-2000" "" "" "" "" "0" "" "" "" "" "2000" ""];
x = repmat(0:400:4000, 12, 1);
y = repmat((2400:-400:-2000)', 1, 11);

% 创建一个累计矩阵来记录重叠次数
overlap_count = zeros(size(all_zc_matrices(:, :, 1)));

% 计算重叠次数
for i = 1:num_matrices
    zc_matrix = all_zc_matrices(:, :, i);
    zc2 = zc_matrix;
    zc2(zc2 < 0.3) = 0;
    overlap_count = overlap_count + (zc2 > 0);
end

% 创建自定义颜色映射
custom_colormap = [
    1, 1, 1;        % 无重叠区域，白色
    230/255, 241/255, 216/255;  % 重叠一次，颜色E6F1D8
    153/255, 209/255, 211/255;  % 重叠两次，颜色99D1D3
    91/255, 189/255, 43/255;    % 重叠三次，颜色5BBD2B
    249/255, 244/255, 0;        % 重叠四次，颜色F9F400
    227/255, 53/255, 57/255;    % 重叠五次，颜色E33539
];

% 生成渐变颜色的区域填充图
figure;
hold on;

% 显示重叠次数的渐变颜色图
[X, Y, overlap_count_grid] = griddata(x, y, overlap_count, linspace(0, 4000, 132)', linspace(-2000, 2400, 132), 'v4');
imagesc(linspace(0, 4000, 132), linspace(-2000, 2400, 132), overlap_count_grid);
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

% 保存图片
if strcmp(part, '肩')
    text_label = sprintf('%s %s%s关节外展', id, leftRight, part);
elseif strcmp(part, '腕')
    text_label = sprintf('%s %s%s关节伸', id, leftRight, part);
else
    text_label = sprintf('%s %s%s关节屈', id, leftRight, part);
end

saveas(gcf, [text_label '.tiff']);
close;
