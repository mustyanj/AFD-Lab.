clc;close all;clear;

% 绘制标准ECG信号示意图

% 创建时间轴
fs = 1000; % 采样率(Hz)
duration = 3; % 持续时间(秒)
t = 0:1/fs:duration;

% 初始化ECG信号
ecg = zeros(size(t));

% 模拟心跳周期
heart_rate = 72; % 心率(bpm)
rr_interval = 60/heart_rate; % RR间期(秒)
num_beats = floor(duration/rr_interval);

% 定义单个心跳的ECG波形
for beat = 0:num_beats-1
    beat_start = beat * rr_interval;
    
    % P波 (心房除极)
    %p_start = beat_start + 0.1;
    p_start = beat_start + 0.05;
    p_duration = 0.08;
    p_peak = p_start + p_duration/2;
    ecg = ecg + 0.25 * gaussian_pulse(t, p_peak, p_duration/4);
    
    % QRS波群 (心室除极)
    qrs_start = beat_start + 0.2;
    q_duration = 0.02;
    r_duration = 0.04;
    s_duration = 0.02;
    
    % Q波 (负向)
    q_peak = qrs_start;
    ecg = ecg - 0.5 * gaussian_pulse(t, q_peak, q_duration/4);
    
    % R波 (正向)
    r_peak = qrs_start + q_duration + r_duration/2;
    ecg = ecg + 1.5 * gaussian_pulse(t, r_peak, r_duration/4);
    
    % S波 (负向)
    s_peak = qrs_start + q_duration + r_duration + s_duration/2;
    ecg = ecg - 0.3 * gaussian_pulse(t, s_peak, s_duration/4);
    
    % ST段 (等电位线)
    st_start = qrs_start + q_duration + r_duration + s_duration;
    st_duration = 0.12;
    st_end = st_start + st_duration;
    
    % T波 (心室复极)
    t_start = st_end;
    t_duration = 0.16;
    t_peak = t_start + t_duration/2;
    ecg = ecg + 0.3 * gaussian_pulse(t, t_peak, t_duration/4);
end

% 添加基线漂移和噪声使信号更真实
%ecg = ecg + 0.02 * sin(2*pi*0.2*t); % 低频基线漂移
%ecg = ecg + 0.01 * randn(size(t)); % 高斯白噪声

% 绘制ECG信号
figure('Position', [100, 100, 600, 400]);
plot(t, ecg, 'k', 'LineWidth', 2);
hold on;

% 标记波形特征
mark_wave_features(t, ecg, rr_interval);

% 设置图形属性
xlabel('Time (s)', 'FontSize', 12);
ylabel('Magnitude (mV)', 'FontSize', 12);
%title('ECG信号示意图', 'FontSize', 14);
grid on;
xlim([0 0.7]); % 显示2个完整心跳
ylim([-0.8 1.8]);
set(gca, 'FontSize', 11);

% 添加网格线
ax = gca;
ax.XAxis.MinorTick = 'on';
ax.YAxis.MinorTick = 'on';
ax.XMinorGrid = 'on';
ax.YMinorGrid = 'on';
ax.GridLineStyle = ':';
ax.MinorGridLineStyle = ':';
ax.GridAlpha = 0.3;
ax.MinorGridAlpha = 0.1;

hold off;

%% 辅助函数: 生成高斯脉冲
function y = gaussian_pulse(t, center, width)
% 生成高斯脉冲
y = exp(-(t-center).^2/(2*width^2));
end

%% 辅助函数: 标记ECG波形特征
function mark_wave_features(t, ecg, rr_interval)
% 标记ECG波形特征(P波、QRS波群、T波等)

% 找到第一个R波的位置(最大值)
[~, r_peak_idx] = max(ecg(t >= 0.2 & t < 0.2+rr_interval));
r_peak_idx = r_peak_idx + find(t >= 0.2, 1) - 1;
r_peak_time = t(r_peak_idx);

% P波
p_region = t > r_peak_time-0.15 & t < r_peak_time-0.05;
[~, p_peak_idx] = max(ecg(p_region));
p_peak_idx = p_peak_idx + find(p_region, 1) - 1;
plot(t(p_peak_idx), ecg(p_peak_idx), 'ro', 'MarkerSize', 8, 'LineWidth', 1.5);
text(t(p_peak_idx), ecg(p_peak_idx)+0.1, 'P', 'FontSize', 12, 'HorizontalAlignment', 'center');

% Q波
q_region = t > r_peak_time-0.06 & t < r_peak_time-0.02;
[~, q_peak_idx] = min(ecg(q_region));
q_peak_idx = q_peak_idx + find(q_region, 1) - 1;
plot(t(q_peak_idx), ecg(q_peak_idx), 'ro', 'MarkerSize', 8, 'LineWidth', 1.5);
text(t(q_peak_idx), ecg(q_peak_idx)-0.15, 'Q', 'FontSize', 12, 'HorizontalAlignment', 'center');

% R波
plot(t(r_peak_idx), ecg(r_peak_idx), 'ro', 'MarkerSize', 8, 'LineWidth', 1.5);
text(t(r_peak_idx), ecg(r_peak_idx)+0.15, 'R', 'FontSize', 12, 'HorizontalAlignment', 'center');

% S波
s_region = t > r_peak_time+0.02 & t < r_peak_time+0.06;
[~, s_peak_idx] = min(ecg(s_region));
s_peak_idx = s_peak_idx + find(s_region, 1) - 1;
plot(t(s_peak_idx), ecg(s_peak_idx), 'ro', 'MarkerSize', 8, 'LineWidth', 1.5);
text(t(s_peak_idx), ecg(s_peak_idx)-0.15, 'S', 'FontSize', 12, 'HorizontalAlignment', 'center');

% T波
t_region = t > r_peak_time+0.15 & t < r_peak_time+0.3;
[~, t_peak_idx] = max(ecg(t_region));
t_peak_idx = t_peak_idx + find(t_region, 1) - 1;
plot(t(t_peak_idx), ecg(t_peak_idx), 'ro', 'MarkerSize', 8, 'LineWidth', 1.5);
text(t(t_peak_idx), ecg(t_peak_idx)+0.1, 'T', 'FontSize', 12, 'HorizontalAlignment', 'center');
%{
% 标记PR间期
pr_start = t(p_peak_idx);
pr_end = t(q_peak_idx);
line([pr_start pr_end], [0.5 0.5], 'Color', 'k', 'LineWidth', 1.5);
text(mean([pr_start pr_end]), 0.55, 'PR间期', 'FontSize', 10, 'HorizontalAlignment', 'center');

% 标记QT间期
qt_start = t(q_peak_idx);
qt_end = t(t_peak_idx);
line([qt_start qt_end], [1.2 1.2], 'Color', 'k', 'LineWidth', 1.5);
text(mean([qt_start qt_end]), 1.25, 'QT间期', 'FontSize', 10, 'HorizontalAlignment', 'center');

% 标记ST段
st_start = t(s_peak_idx)+0.015;
st_end = st_start + 0.10;
st_segment = ecg(t >= st_start & t <= st_end);
st_times = t(t >= st_start & t <= st_end);
plot(st_times, st_segment, 'g', 'LineWidth', 2);
text(mean([st_start st_end]), mean(st_segment)-0.2, 'ST段', 'FontSize', 12, 'HorizontalAlignment', 'center');
%}
end