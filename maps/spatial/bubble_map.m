function [hfig, axes1] = bubble_map(Zsize)
validateattributes(Zsize, {'double'}, {'size', [12 11], 'finite'});
%定义需要输入到画图函数中的值
%坐标轴设置
Xlabel = ["0" "400" "800" "1200" "1600" "2000" "2400" "2800" "3200" "3600" "4000"];
Ylabel = ["-2000" "-1600" "-1200" "-800" "-400" "0" "400" "800" "1200" "1600" "2000" "2400"];
PointSize = 20;
ColorDef= [-30,-0.01,2]; %定义2个分界点，分界出3中颜色，color1 ->(-30,0); color2 -> [0,0.01]; color3 -> (0.01, Infinity);
ColorBank = ["blue", "none", "#D20079"]; %定义每种颜色，现为，红色、黄色、蓝色
MarkerBank = ["O","^","O"]; %定义每种符号，现为，圆形、三角形、五角星


%调用画图函数
[hfig, axes1] = BubleMatric(Xlabel, Ylabel, Zsize, PointSize, ColorDef, ColorBank,MarkerBank)

end
%%定义画图函数，这样函数才可以被调用
function [hfig, axes1] = BubleMatric(Xlabel, Ylabel, Zsize, PointSize, ColorDef, ColorBank,MarkerBank)
%初始化变量
Zsize1 = Zsize;
Zsize1(Zsize==0) = 1E-9;
hfig =  figure;
axes1 = axes('Parent',hfig);
set(axes1, 'YTick', 1:length(Ylabel), 'YTickLabel', Ylabel);
set(axes1, 'XTick', 1:length(Xlabel), 'XTickLabel', Xlabel);
col = length(Xlabel);
row = length(Ylabel);


%判断每个数据点应是什么颜色，使用什么符号
ColorRegister =strings(size(Zsize));
MarkerRegister=strings(size(Zsize));
for n = 1:size(Zsize,1)
    for m = 1:size(Zsize,2)
    if Zsize(n,m) < ColorDef(2) && Zsize(n,m) >= ColorDef(1)
        ColorRegister(n,m) = ColorBank(1);
        MarkerRegister(n,m) = MarkerBank(1);
    elseif Zsize(n,m) >= ColorDef(2) && Zsize(n,m) <= ColorDef(3)
        ColorRegister(n,m) = ColorBank(2);
        MarkerRegister(n,m) = MarkerBank(2);
     elseif Zsize(n,m) > ColorDef(3)
        ColorRegister(n,m) = ColorBank(end);
        MarkerRegister(n,m) = MarkerBank(end);
    else
        ColorRegister(n,m) = "none";
        MarkerRegister(n,m) = "none";
    end
    end
end

%开始画图
hold on
axis([0 col+1 0 row+1])
grid on
dim = [0.15 0.6 0.3 0.3];
str = {'color1 red -> [1, 4)', 'color2 none -> [4, 10]', 'color3 blue -> (10, Infinity)'};

for i = 1: col % iterate through 11个Xlabel
    %scatter(1:col, ones(1,col)*i, Zsize1(i,:)*PointSize, 'filled',ColorRegister(i,:));
    for j = 1: row % iterate through 12个Ylabel
        if ColorRegister(j,i) == "none"|MarkerRegister(j,i) == "none"

        else
            tmp = char(ColorRegister(j,i));
%             if  tmp(1)== '#'
%                 color = sscanf(tmp(2:end),'%2x%2x%2x',[1 3])/255;
%             else
%                 color = ColorRegister(j,i);
%             end

           scatter(i, j, abs(Zsize1(j,i))*PointSize, 'filled','MarkerFaceColor',ColorRegister(j,i), 'MarkerEdgeColor', ColorRegister(j,i), 'Marker', MarkerRegister(j,i));
        end
        if Zsize(j,i)>=30
            text(i, j, num2str(Zsize(j,i),"%g"), ...
                'HorizontalAlignment','center');
        end

    end

end
box(axes1)
yline(6,'--k',"LineWidth",1)
xline(6,'--k',"LineWidth",1)
xticks([1	2	3	4	5	6	7	8	9	10 11])
xticklabels({'0','','','','','2','','','','','4'})
yticks([1	2	3	4	5	6	7	8	9	10 11 12])
yticklabels({'-2','','','','','0','','','','','2',''})
xlim([0.5 11.5])
ylim([0.5 12.5])
daspect([1 1 1])
set(gca,'FontSize',20)
end
