%% 生物标志物筛选及其重要度计算
clc;close all;clear;
%% 加载数据
An_Original = load('Data/Data_An_Sam100_Gene10_SNR5.mat','An_Set').An_Set;
An_SAFD = load('Data/SAFD_Results_An_G15.mat','An').An;

num_class = numel(An_Original);
phase_a=linspace(0,2*pi,200+1);
t=phase_a(1:end-1);
fig = figure;fig.Position = [100, 100, 800, 700];
for i=1:num_class
    % 原始an参数
    Original_an = An_Original{1,i};
    Original_an = Original_an(1,:);
    [r1, t1] = An_parameters(Original_an);
    %t1 = unique(theta1);
    % SAFD的an参数
    SAFD_an = An_SAFD{1,i};
    SAFD_an = SAFD_an(2:end);
    [r2, t2] = An_parameters(SAFD_an);
    %t2 = unique(theta2);
    jj=1;
   % 两种参数组合
    r1 = ones(1,length(t1));
    r2 = r1;
    r = [r1; r2];
    theta = [t1; t2(1:numel(t1))];
    %figure;
    subplot(1,4,i)
    plot_disc(t, r, theta);
    jj=1;
end


%%
function plot_disc(t, r, theta)
% 圆心
center = [0, 0];
% 半径
radius = 1;
% 画圆
num_t = numel(t);
thetaO = linspace(0, 2*pi, num_t); % 参数方程的角度范围
x = center(1) + radius * cos(thetaO); % 圆的X坐标
y = center(2) + radius * sin(thetaO); % 圆的Y坐标
plot(x, y, 'k', 'LineWidth', 1); % 画圆
axis equal; % 确保x和y轴的刻度一致，使得圆看起来是圆形的
hold on;
% 标注圆内的点
[xl, yl] = size(r); % xl:类数；yl：点数
for i=1:xl
    P = [];
    for j=1:yl
        P(j,:) = [center(1) + r(i, j) * cos(theta(i, j)), center(2) + r(i, j) * sin(theta(i, j))];
    end
    if i==1
    plot(P(:,1), P(:,2), 'b*', 'MarkerSize',10, 'LineWidth', 2); % 原始的点
    else
    plot(P(:,1), P(:,2), 'ro', 'MarkerSize',10, 'LineWidth', 2); % 检测的点
    end
end
%{
% 画半径
P1 = [center(1) + radius, center(2)]; % 圆上一点的坐标
plot([center(1), P1(1)], [center(2), P1(2)]); % 画半径
%}
% 画圆心
plot(0, 0, 'k.', 'MarkerSize',10, 'LineWidth', 2);
%
% 画圆的12条分割线
for i = 1:12
    theta = linspace(pi/6 * (i-1), pi/6 * i, 100);
    x = center(1) + radius * cos(theta);
    y = center(2) + radius * sin(theta);
    hold on;
    plot([center(1), x], [center(2), y],'--k', 'LineWidth', 0.5);
end
% 画出同心圆
% 半径
radius = 0.5;
% 画圆
x = center(1) + radius * cos(thetaO); % 圆的X坐标
y = center(2) + radius * sin(thetaO); % 圆的Y坐标
plot(x, y, '--k', 'LineWidth', 0.5); % 画圆
end


function [r, theta] = An_parameters(an)
r = abs(an);
theta = angle(an); 
theta(theta<0) = theta(theta<0)+pi;
end











