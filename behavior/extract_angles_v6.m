% V6 双侧关节角度变化量提取。请使用独立的本地 CSV 工作副本。
% 先阅读 README.md；不同版本的参考线和周期窗口不可互换。
% 用户定义变量：
CycleDef = 0; % (0 - 循环定义为Light on到下一次Light on； 1 - 循环定义为Light on到CycleDur个帧结束；其余值无效)
CycleDur = 100; % 仅 CycleDef=1 时使用，单位：帧
BulkProcess = 1; % 0：选择单个 CSV；1：处理当前工作目录内的 CSV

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
    MAIN(fullfile(folder_path,file), CycleDef, CycleDur);
end


if BulkProcess==1
    %dinfo = dir('*.csv');
    dinfo = dir(fullfile('*.csv'));
    filenames = {dinfo.name};
    for K = 1 : length(filenames)
        file = filenames{K};
        MAIN(file,CycleDef,CycleDur)
    end
end

%############################################################%
function MAIN(file,CycleDef,CycleDur)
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
r1_initial = JointPosition_0(1,9:10);
r2_initial = JointPosition_0(1,7:8);
l1_initial = JointPosition_1(1,9:10);
l2_initial = JointPosition_1(1,7:8);

r0_initial = r1_initial + (r1_initial - r2_initial);
l0_initial = l1_initial + (l1_initial - l2_initial);

% ---添加r0和l0到JointPosition_0和JointPosition_1--- %
JointPosition_0 = [JointPosition_0,repmat(r0_initial, size(JointPosition_0, 1), 1)];
JointPosition_1 = [JointPosition_1,repmat(l0_initial, size(JointPosition_1, 1), 1)];

% ---保持r0和r1以及l0和l1的角度一致性--- %
for i = 2:size(JointPosition_0,1)
    JointPosition_0(i,11:12) = JointPosition_0(i,9:10) + (r1_initial - r0_initial);
end

for i = 2:size(JointPosition_1,1)
    JointPosition_1(i,11:12) = JointPosition_1(i,9:10) + (l1_initial - l0_initial);
end

% ---运算夹角数据--- %
Angle_Right = Point2Angle(JointPosition_0);
Angle_Left = Point2Angle(JointPosition_1);

% ---画图1--- %
figure()
% -可视化点轨迹--%
subplot(2,2,3);
hold on
PlotConnect(JointPosition_0) %画一侧
PlotConnect(JointPosition_1) %画另一侧
%display(JointPosition_0)
%display(JointPosition_1)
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
filename = 'output.xlsx';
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
    plot(JointConnect_Per_Time((n*Frame-(n-1)):(n*Frame),1),JointConnect_Per_Time((n*Frame-(n-1)):(n*Frame),2))
end

end

%建立用于转换n个点的数据到n-1个角的数据
function AngleMatrix = Point2Angle(JointPosition,LorR)
% ---数据转换：n点 => n-1线--- %
Vector_Arm = [];
n = size(JointPosition,2)/2;
for i=[1:n-1]
    Vector_Arm = [Vector_Arm, JointPosition(:,(2*i-1):(2*i))-JointPosition(:,(2*i+1):(2*i+2))];
end

% ---数据转换：n-1线 => n-2角--- %
Angle_Arm = [];
for i=[1:(size(Vector_Arm,2)/2)-1]
    Angle_Arm = [Angle_Arm, GetVectorAngle(Vector_Arm(:,(2*i-1):(2*i)),Vector_Arm(:,(2*i+1):(2*i+2)))];
end
AngleMatrix = Angle_Arm;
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
L = length(LightSignal);
[w,v] = size(Angle_Arm);
for i = [4:L-3]
    if LightSignal(i:i+1) > 0.9 & LightSignal(i-2:i-1) < 0.9
        Alpha = [Alpha,i];
    end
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
        Range = [Alpha(m):Omega(m)];
        Test_Plate = Angle_Arm(Range,n);
        Temp_A = abs(max(Test_Plate)-Test_Plate(1)); %|最大值-起始值|
        Temp_B = abs(Test_Plate(1)-min(Test_Plate)); %|起始值-最小值|
        Sign = Temp_A-Temp_B; %若正峰比反峰大，则Sign为正数；若反峰比正峰大，则Sign为负数
        Sign = sign(Sign); %若正反峰相等，Sign为0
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
