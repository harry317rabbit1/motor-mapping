clc; % 清理命令行窗口
clear; % 清理工作区

% 让用户选择要读取的文件夹
folderPath = uigetdir('', '请选择包含Excel文件的文件夹');
if folderPath == 0
    disp('用户取消选择');
    return;
else
    % 获取文件夹名称
    [~, folderName] = fileparts(folderPath);
end

% 检查文件夹中是否包含 averageOfAUCs.xlsx 和 averageOfAverages.xlsx 文件
aucFile = fullfile(folderPath, 'averageOfAUCs_Min_Max.xlsx');%配合Min_Max算法
avgFile = fullfile(folderPath, 'averageOfAverages.xlsx');
if ~isfile(aucFile) || ~isfile(avgFile)
    disp('未找到所需的 Excel 文件：averageOfAUCs.xlsx 或 averageOfAverages.xlsx');
    return;
end

% 定义 channel 标签
% CH_labels = {'左前屈', '左二头', '左前伸', '左三头', '右前屈', '右前伸', '右二头', '右三头'}; % 另一种通道顺序
%CH_labels = {'左前伸', '左前屈', '右前伸', '右前屈', '左肱二', '左肱三', '右肱二', '右肱三'}; %竺思远版本
CH_labels = {'左前伸', '左前屈', '右前伸', '右前屈', '左肱三', '左肱二', '右肱三', '右肱二'}; %竺思远特殊版本
% 定义画图参数
Xlabel = ["0" "400" "800" "1200" "1600" "2000" "2400" "2800" "3200" "3600" "4000"];
Ylabel = ["-2000" "-1600" "-1200" "-800" "-400" "0" "400" "800" "1200" "1600" "2000" "2400" "2800"];
ColorDef = [0];
ColorBank = {'blue';'none';'blue'};  % 使用花括号和单引号
MarkerBank = {'o', '^', 'o'};         % 注意 'o' 应该是小写字母

% 遍历两个 Excel 文件
for fileIdx = 1:1
    if fileIdx == 1
        fileName = 'averageOfAUCs_Min_Max.xlsx';
        filePath = aucFile;
        pointSizeFactor = 5; % 设置缩放因子，配合Min_Max算法
    else
        fileName = 'averageOfAverages.xlsx';
        filePath = avgFile;
        pointSizeFactor = 50; % 设置缩放因子
    end

    % 定义一个3D矩阵Zsize来保存8个sheet的数据
    Zsize = zeros(13, 11, 8);

    % 遍历Excel文件中的每个sheet
    for sheetIdx = 1:8
        sheetName = ['sheet' num2str(sheetIdx)];

        % 读取当前sheet的数据
        Zsize(:,:,sheetIdx) = readmatrix(filePath, 'Sheet', sheetName, 'Range', 'A1:K13');
    end

    % 生成图像并保存
    for i = 1:8
        hfig = figure;
        axes1 = axes('Parent', hfig);
        Zsize_i = Zsize(:,:,i);

        % 判断颜色和符号
        ColorRegister = strings(size(Zsize_i));
        MarkerRegister = strings(size(Zsize_i));
        for n = 1:size(Zsize_i,1)
            for m = 1:size(Zsize_i,2)
                if Zsize_i(n,m) == ColorDef(1)
                    ColorRegister(n,m) = ColorBank(2);
                    MarkerRegister(n,m) = MarkerBank(2);
                elseif Zsize_i(n,m) > ColorDef(1)
                    ColorRegister(n,m) = ColorBank(3);
                    MarkerRegister(n,m) = MarkerBank(3);
                elseif Zsize_i(n,m) < ColorDef(1)
                    ColorRegister(n,m) = ColorBank(1);
                    MarkerRegister(n,m) = MarkerBank(1);
                elseif isnan(Zsize_i(n,m))
                    ColorRegister(n,m) = ColorBank(2);
                    MarkerRegister(n,m) = MarkerBank(2);
                end
            end
        end

        % 开始画图
        hold on
        axis([0 12 0 13])
        grid on

        for j = 1:11 % iterate through Xlabel
            for k = 1:13 % iterate through Ylabel
                if ColorRegister(k,j) ~= "none" && MarkerRegister(k,j) ~= "none"
                   scatter(j,k,exp(abs(Zsize_i(k,j))*7)/pointSizeFactor, 'filled',... %配合Min_Max算法
                        'MarkerFaceColor', ColorRegister(k,j), ...
                        'MarkerEdgeColor', ColorRegister(k,j), ...
                        'Marker', MarkerRegister(k,j));
                end
            end
        end

% 修改图像保存为透明背景的 PDF 文件
        % 设置图像格式和标题
        box(axes1)
        yline(6,'--k',"LineWidth",1)
        xline(6,'--k',"LineWidth",1)
        xticks(1:11)
        xticklabels({'0','','','','','2','','','','','4'})
        yticks(1:13)
        yticklabels({'-2','','','','','0','','','','','2','',''})
        xlim([0.5 11.5])
        ylim([0.5 13.5])
        daspect([1 1 1])
        set(gca,'FontSize',20)

        % 设置透明背景
        set(gca, 'Color', 'none'); % 坐标区域背景透明
        set(hfig, 'Color', 'none'); % 图像窗口背景透明

        % 保存为背景透明的 PDF
        saveFileName = [fileName '_CH' CH_labels{i} '.pdf'];
        saveFilePath = fullfile(folderPath, saveFileName);
        print(hfig, saveFilePath, '-dpdf', '-r300', '-painters'); % 使用矢量图形保存为PDF
        close(hfig);
    end
end
