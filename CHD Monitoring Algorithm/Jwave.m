clc;clear;close all;
%% J波检测MATLAB示例代码
% 作者：X.AI
% 功能：从ECG信号中检测J波（需配合QRS检测结果）

%% 1. 生成模拟ECG信号（包含J波）
fs = 1000;               % 采样率1000Hz
t = 0:1/fs:5;            % 5秒时长
f_heart = 1.2;           % 心率72次/分（1.2Hz）

% 生成基础ECG波形（包含PQRST-J波）
ecg_clean = ecg_simulation(t, f_heart);  % 自定义函数或使用ECG合成工具包
j_wave = 0.05 * sin(2*pi*15*t).*exp(-5*(t-2.5).^2); % 添加模拟J波（15Hz振荡）
ecg_signal = ecg_clean + j_wave + 0.02*randn(size(t)); % 加入噪声

%% 2. 预处理：带通滤波（0.5-40Hz）
[b,a] = butter(2, [0.5 40]/(fs/2), 'bandpass');
ecg_filtered = filtfilt(b, a, ecg_signal);

%% 3. QRS波群检测（简化版Pan-Tompkins算法）
% 此处假设已实现QRS检测，直接使用模拟的QRS位置
% 实际应用时需替换为真实QRS检测结果
qrs_peaks = [500, 1500, 2500, 3500, 4500]; % 模拟R波位置（采样点）

% 寻找QRS终点（S波最低点）
qrs_ends = zeros(size(qrs_peaks));
for i = 1:length(qrs_peaks)
    search_window = qrs_peaks(i):qrs_peaks(i)+100; % 在R波后100ms内找S波
    [~, min_idx] = min(ecg_filtered(search_window));
    qrs_ends(i) = search_window(min_idx);
end

%% 4. J波检测算法
j_peaks = zeros(size(qrs_ends));
j_amplitudes = zeros(size(qrs_ends));

for i = 1:length(qrs_ends)
    % 定义J波搜索窗口（QRS终点后0-80ms）
    start_j = qrs_ends(i);
    end_j = start_j + round(0.08*fs); % 80ms窗口
    if end_j > length(ecg_filtered)
        end_j = length(ecg_filtered);
    end
    j_window = start_j:end_j;
    %{
    % 检测J波：寻找幅度最大的正/负波动
    [max_val, max_idx] = max(ecg_filtered(j_window));
    [min_val, min_idx] = min(ecg_filtered(j_window));
    
    % 选择更显著的波动作为J波
    if abs(max_val) > abs(min_val)
        j_peaks(i) = j_window(max_idx);
        j_amplitudes(i) = max_val;
    else
        j_peaks(i) = j_window(min_idx);
        j_amplitudes(i) = min_val;
    end
    %}
    % 在窗口内寻找第一个波峰就是J波
    J_sig = ecg_filtered(j_window);
    [J_V, J_dx] = findpeaks( J_sig);
    jj=1;
end

%% 5. 异常J波标记（振幅>0.1mV）
abnormal_j = find(abs(j_amplitudes) > 0.1);

%% 6. 可视化结果
figure;
plot(t, ecg_filtered); 
hold on;
scatter(t(qrs_peaks), ecg_filtered(qrs_peaks), 'ro', 'DisplayName', 'R波');
scatter(t(qrs_ends), ecg_filtered(qrs_ends), 'go', 'DisplayName', 'QRS终点');
scatter(t(j_peaks), ecg_filtered(j_peaks), 'm*', 'DisplayName', 'J波');
scatter(t(j_peaks(abnormal_j)), ecg_filtered(j_peaks(abnormal_j)),...
    'ks', 'DisplayName', '异常J波');
xlabel('时间 (s)'); ylabel('幅度 (mV)');
title('J波检测结果');
legend;
grid on;

%% 辅助函数：ECG模拟（需自行实现或使用工具箱）
function ecg = ecg_simulation(t, f_heart)
    % 简化版ECG生成（包含PQRST-J波）
    % 实际应用建议使用ECGSYN工具箱或更精确的模型
    ecg = 0.7*sin(2*pi*f_heart*t) + 0.1*sin(2*pi*5*f_heart*t) + ...
          0.05*sin(2*pi*0.5*f_heart*t);
end