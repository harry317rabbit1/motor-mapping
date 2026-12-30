function left_right_laterality(zc)
validateattributes(zc, {'double'}, {'size', [12 11], 'finite'});



% 定义需要输入到画图函数中的值
Xlabels = ["0" "" "" "" "" "2000" "" "" "" "" "4000"];
Ylabels = ["-2000" "" "" "" "" "0" "" "" "" "" "2000" ""];
x = [0, 400, 800, 1200, 1600, 2000, 2400, 2800, 3200, 3600, 4000];
x = repmat(x, 12, 1);
y = repmat((2400:-400:-2000)', 1, 11);

% 定义数据 zc


% 网格化数据
[X, Y, Zc] = griddata(x, y, zc, linspace(0, 4000, 132)', linspace(2400, -2000, 132), 'v4');

% 创建自定义颜色映射
num_colors = 256;
cmap_green_to_white = [linspace(0, 1, num_colors / 2)', linspace(0.66, 1, num_colors / 2)', linspace(0.6, 1, num_colors / 2)']; % [0, 169, 152] 到白色
cmap_white_to_red = [linspace(1, 0.82, num_colors / 2)', linspace(1, 0.08, num_colors / 2)', linspace(1, 0.47, num_colors / 2)']; % 白色到 [210, 20, 119]
cmap = [cmap_green_to_white; cmap_white_to_red]; % 合并颜色映射

% 调整 Zc 范围并重新映射
min_val = min(Zc(:));
max_val = max(Zc(:));

% 将 Zc 映射到范围 [1, 256]
Zc_mapped = round((Zc - min_val) / (max_val - min_val) * (num_colors - 1)) + 1;

% 创建图形
figure;
imagesc(linspace(0, 4000, 132), linspace(-2000, 2400, 132), Zc_mapped);
colormap(cmap);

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

end
