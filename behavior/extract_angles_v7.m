% V7 双侧关节角度变化量提取。请使用独立的本地 CSV 工作副本。
% 先阅读 README.md；不同版本的参考线和周期窗口不可互换。
% 用户定义变量：
CycleDef = 1; % (0 - 循环定义为Light on到下一次Light on； 1 - 循环定义为Light on到CycleDur个帧结束；其余值无效)
CycleDur = 50; % 仅 CycleDef=1 时使用，单位：帧
BulkProcess = 1; % 0：选择单个 CSV；1：选择文件夹批处理 CSV

% 3. 角度变化值的正负值规则：
% + ：角度变大
% - ：角度变小

%----------------------以下代码无需改变-----------------------%
if CycleDef == 0
    CycleDur = 0; %当不使用帧数来定义循环的时候，把CycleDur归零
end

if BulkProcess==0
    [file,folder_path] = uigetfile('*.csv');
    if isequal(file,0)
        return
    end
    MAIN(fullfile(folder_path,file), folder_path, CycleDef, CycleDur);
end


if BulkProcess == 1
    folder_path = uigetdir; % 显示文件夹选择对话框
    if isequal(folder_path, 0)
        disp('User selected Cancel');
    else
        dinfo = dir(fullfile(folder_path, '*.csv'));
        filenames = {dinfo.name};
        for K = 1 : length(filenames)
            file = fullfile(folder_path, filenames{K});
            file = strrep(file, '\', '/'); % 使用斜杠替换反斜杠
            disp(['Processing file: ', file]); % 显示正在处理的文件
            MAIN(file, folder_path, CycleDef, CycleDur);
        end
    end
end

%############################################################%
function MAIN(file, folder_path, CycleDef, CycleDur)
% ---通过识别文件，来区分拍摄角度--- %
[~, stem, ext] = fileparts(file);
csv_name = [stem ext];
POV_Flag = csv_name(strfind(csv_name,'DLC')-1); % 读取文件名中 DLC 前的视角标记

% ---准备好只含有Joint的X、Y、Likelihood数据--- %
T = readmatrix(file);
JointPosition = T;
JointPosition(:, 1) = []; % 去除第一列，也就是去除Index的列
LightSignal = JointPosition(:,end); % 提取Light的Likelihood列
JointPosition(:,end-3:end) = []; % 沿用原脚本：去掉最后四列（含末关节点的 likelihood）

% ---去除Likelihood的列--- %
for i = [1:size(JointPosition,2)/3]
    JointPosition(:,2*i+1) = [];
end

for i = [1:size(JointPosition,2)/2]
    JointPosition(:,2*i) = -JointPosition(:,2*i);
end

% ---统计有几个Joint点，存储为n个joint，经典范例中n=5--- %
n = size(JointPosition,2)/2; %总共10个点
N = n/2; %单手5个点

% ---分成右手和左手--- %
JointPosition_0 = JointPosition(:,1:n);
JointPosition_1 = JointPosition(:,n+1:2*n);

% ---计算初始位置的r0和l0--- %
r5_initial = JointPosition_0(:,9:10);
l5_initial = JointPosition_1(:,9:10);
r3_initial = JointPosition_0(:,5:6);
l3_initial = JointPosition_1(:,5:6);

%增加 r3_initial 和 l3_initial的辅助线
r3v_initial = r3_initial;
r3v_initial(:,2) = r3_initial(:,2) - 30;

l3v_initial = l3_initial;
l3v_initial(:,2) = l3_initial(:,2) - 30;

% 修改 r5_initial 和 l5_initial 的第一列元素都减去 30;
r6_initial = r5_initial;
r6_initial(:,1) = r6_initial(:,1) - 30;

l6_initial = l5_initial;
l6_initial(:,1) = l6_initial(:,1) - 30;

% ---添加r6_initial和l6_initial到JointPosition_0和JointPosition_1的结尾--- %
JointPosition_0 = [JointPosition_0, r6_initial];
JointPosition_1 = [JointPosition_1, l6_initial];
% 将 r3v_initial 插入 JointPosition_0 的第5和第6列之间
JointPosition_0 = [JointPosition_0(:, 1:6), r3v_initial, JointPosition_0(:, 7:end)];
JointPosition_1 = [JointPosition_1(:, 1:6), l3v_initial, JointPosition_1(:, 7:end)];
% ---运算夹角数据--- %
Angle_Right = Point2Angle(JointPosition_0);
Angle_Left = Point2Angle(JointPosition_1);

%{
% ---画图1--- %
figure()
% -可视化点轨迹--%
subplot(2,2,3);
hold on
PlotConnect(JointPosition_0) %画一侧
PlotConnect(JointPosition_1) %画另一侧
hold off
title("Joint Position Over Time")
xlabel("Joint X Position")
ylabel("Joint Y Position")

% ---可视化角度变化--- %
subplot(2,2,1);
hold on
PlotAngle(Angle_Right) %画右手的角度变化
title("Angle Right Arm vs. Time")
ylabel("Angle (Degree)")
ylim([0 200])
hold off

subplot(2,2,2);
hold on
PlotAngle(Angle_Left) %画左手的角度变化
title("Angle Left Arm vs. Time")
ylabel("Angle (Degree)")
ylim([0 200])
hold off

subplot(2,2,4);
title(csv_name) %在Figure中展示文件名
%}

AngleName = {csv_name,'Angle1','Angle2','Angle3','Angle4','<- Right Hand||Left Hand ->','Angle5','Angle6','Angle7','Angle8','CycleDef','CycleDur'};
CycleName = ["Cycle1",'Cycle2','Cycle3','Cycle4','Cycle5','Cycle6','Cycle7','Cycle8','Cycle9','Cycle10'];
G1 = FindMaxAngle(Angle_Right,LightSignal,CycleDef,CycleDur,POV_Flag);
G2 = FindMaxAngle(Angle_Left,LightSignal,CycleDef,CycleDur,POV_Flag);
Table0 = [G1,zeros(size(G1,1),1),G2,CycleDef*ones(size(G1,1),1),CycleDur*ones(size(G1,1),1)];
Table0 = [CycleName(1:size(Table0,1))',Table0];
Table0 = vertcat(AngleName,Table0);
Table1 = table(Table0(:,1));
for k = [2:size(Table0,2)]
    Table1 = addvars(Table1,Table0(:,k));
end
filename = fullfile(folder_path, 'output.xlsx');
writetable(Table1,filename,'Sheet',1,'WriteVariableNames',0,'WriteMode','append')
display(Table1)
end

%############################################################%
%建立画Angle变化的函数
function PlotAngle(Angle_Arm)
plot(Angle_Arm(:,1),'-','LineWidth',1.5,'Color','#D95319')
plot(Angle_Arm(:,2),'--','LineWidth',2,'Color','#EDB120')
plot(Angle_Arm(:,3),':','LineWidth',2,'Color','#7E2F8E')
plot(Angle_Arm(:,4),'-.','LineWidth',2,'Color','#77AC30')

MaxDeltaAngle1 = sprintf('Angle_1, Max Angle Change = %0.1f^o',max(Angle_Arm(:,1))-min(Angle_Arm(:,1)));
MaxDeltaAngle2 = sprintf('Angle_2, Max Angle Change = %0.1f^o',max(Angle_Arm(:,2))-min(Angle_Arm(:,2)));
MaxDeltaAngle3 = sprintf('Angle_3, Max Angle Change = %0.1f^o',max(Angle_Arm(:,3))-min(Angle_Arm(:,3)));
MaxDeltaAngle4 = sprintf('Angle_4, Max Angle Change = %0.1f^o',max(Angle_Arm(:,4))-min(Angle_Arm(:,4)));
legend('Angle1','Angle2','Angle3','Angle4')
end

%建立画轨迹的函数
function PlotConnect(JointPosition)
%---重塑数据，这样才可以可视化，n点连线每一瞬时的样子%
JointConnect_Per_Time =[];
n = size(JointPosition,2)/2;
for i=[1:size(JointPosition,1)] %循环过每一个瞬时
    for A = [1:n] %把一个瞬时的n点位置
            %把一个瞬时的n点位置，存储为新变量的新n行，这样这n行，是n点连成的线
        JointConnect_Per_Time = [JointConnect_Per_Time; JointPosition(i,2*A-1), JointPosition(i,2*A)];
    end
end

for Frame = [1:size(JointPosition,1)]
   % 连接第 1 到第 4 点
            plot(JointConnect_Per_Time((n*Frame-(n-1)):(n*Frame-(n-4)), 1), JointConnect_Per_Time((n*Frame-(n-1)):(n*Frame-(n-4)), 2));
            % 连接第 3 点和第 5 点
            plot(JointConnect_Per_Time([(n*Frame-(n-3)), (n*Frame-(n-5))], 1), JointConnect_Per_Time([(n*Frame-(n-3)), (n*Frame-(n-5))], 2));
            % 连接第 5 到第 7 点
            plot(JointConnect_Per_Time((n*Frame-(n-5)):(n*Frame-(n-7)), 1), JointConnect_Per_Time((n*Frame-(n-5)):(n*Frame-(n-7)), 2));
end

end

%建立用于转换n个点的数据到n-1个角的数据
function AngleMatrix = Point2Angle(JointPosition,LorR)
% ---数据转换：n点 => n-1线--- %
Vector_Arm = [];
n = size(JointPosition,2)/2;
for i=1:n-1
    if i == 4
        Vector_Arm = [Vector_Arm, JointPosition(:,(2*i-3):(2*i-2))-JointPosition(:,(2*i+1):(2*i+2))];
    else
        Vector_Arm = [Vector_Arm, JointPosition(:,(2*i-1):(2*i))-JointPosition(:,(2*i+1):(2*i+2))];
    end
end

% ---数据转换：n-1线 => n-2角--- %
Angle_Arm = [];
for i=[1:(size(Vector_Arm,2)/2)-1]
    Angle_Arm = [Angle_Arm, GetVectorAngle(Vector_Arm(:,(2*i-1):(2*i)),Vector_Arm(:,(2*i+1):(2*i+2)))];
end
AngleMatrix = Angle_Arm;
% 计算新的第二列
AngleMatrix(:, 2) = 180 - AngleMatrix(:, 2) + AngleMatrix(:, 3);

% 删除原来的第三列
AngleMatrix(:, 3) = [];
end

%建立用于计算两个矢量之间角度的函数
function Angle = GetVectorAngle(v_1, v_2)
v_1 = [v_1, zeros(size(v_1, 1),1)];
v_2 = [v_2, zeros(size(v_2, 1),1)];
Angle = [];
for i = [1:size(v_1, 1)]
    Angle = [Angle; atan2(norm(cross(v_1(i,:), v_2(i,:))), dot(v_1(i,:), v_2(i,:)))];
end

%---把Radian角度转换成Degree角度---%
Angle = Angle*180/pi;
end

%建立用于找到一个数据集中，角度变化最大值的函数，输出excel(含有一侧手的信息）
function MaxAngles_OneHand=FindMaxAngle(Angle_Arm,LightSignal,CycleDef,CycleDur,POV_Flag)
%Find Alpha and Omega array (to index the beginning and end of each cycle)
Alpha = [];
Beta = [];

L = length(LightSignal);
[w,v] = size(Angle_Arm);
for i = [4:L-3]
    if LightSignal(i:i+1) > 0.9 & LightSignal(i-2:i-1) < 0.9
        Alpha = [Alpha,i];
    end

    if LightSignal(i:i+1) < 0.9 & LightSignal(i-2:i-1) > 0.9
        Beta = [Beta,i];
    end
end

% 计算 Alpha 和 Beta 对应顺序数字的差的绝对值的平均值
if length(Alpha) == length(Beta)
    Differences = abs(Alpha - Beta);
    MeanDifference = ceil(mean(Differences));
else
    disp('Alpha 和 Beta 的长度不一致，无法计算平均值。');
    MeanDifference = NaN; % 返回 NaN 表示无法计算
end

%Find the Max angle change of each cycle
A = length(Alpha);
Collect = zeros(A,v);
if CycleDef == 0
    Omega = Alpha(2:end);
    Omega = [Omega,L];
elseif CycleDef==1
    Omega = Alpha + CycleDur;
    Omega(end) = L;
end
for m = [1:A]
    for n = [1:v]
        Range = [(Alpha(m)-3):(Alpha(m)-1), (Alpha(m)+MeanDifference+2):Omega(m)];
        Test_Plate = Angle_Arm(Range,n);

        % 计算Test_Plate前3个的平均值
        avg_first_3 = mean(Test_Plate(1:3));

        % 修改Temp_A的计算
        Temp_A = abs(max(Test_Plate) - avg_first_3);

        % 修改Temp_B的计算
        Temp_B = abs(avg_first_3 - min(Test_Plate));

        Sign = Temp_A - Temp_B; % 若正峰比反峰大，则Sign为正数；若反峰比正峰大，则Sign为负数
        Sign = sign(Sign); % 若正反峰相等，Sign为0

        %Assign +/- sign to angles
        if POV_Flag == 0 %当视频是侧方拍摄的
            Collect(m,n) = max(Temp_A,Temp_B)*Sign; % 用时间顺序上角度变化是变小了还是变大了，来决定+/-
        elseif POV_Flag ==1 %当是视频是正前方拍摄的
            Collect(m,n) = max(Temp_A,Temp_B)*Sign; % 也用时间顺序上角度变化是变小了还是变大了，来决定+/-
        else
            Collect(m,n) = max(Temp_A,Temp_B)*Sign; % 也用时间顺序上角度变化是变小了还是变大了，来决定+/-
        end
    end
end

%Collect the max into a matrix and output it
MaxAngles_OneHand = Collect;
end
