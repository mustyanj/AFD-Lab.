%% 子函数: 定位ST段
function [ST_segment, ST_start_idx, ST_end_idx] = locate_st_segment(ecg_signal, qrs_locs, fs, locs_s, t)
% 根据QRS位置定位ST段

num_beats = length(qrs_locs);
ST_segment = cell(num_beats-1, 1);
ST_start_idx = zeros(num_beats-1, 1);
ST_end_idx = zeros(num_beats-1, 1);
ecg_filtered = ecg_signal;
%% 4. J波检测算法
j_peaks = zeros(1,num_beats);
j_amplitudes = zeros(1,num_beats);
for i = 1:num_beats
    % 定义J波搜索窗口（QRS终点后0-80ms）
    %start_j = locs_s(i)+round(0.005*fs);
    start_j = locs_s(i)+1;
    end_j = start_j + round(0.08*fs); % 80ms窗口
    if end_j > length(ecg_filtered)
        end_j = length(ecg_filtered);
    end
    j_window = start_j:end_j;
    J_sig = ecg_filtered(j_window);
    %[~, J_dx] = findpeaks( J_sig);
    [~, J_dx] = max( J_sig);
    %
    j_peaks(i) = start_j+J_dx(1);
    j_amplitudes(i) = ecg_filtered(j_peaks(i));
end

%
for i = 1:num_beats
    % J点(ST段起点): QRS波结束后约40ms
    j_point = j_peaks(i);
    
    % ST段终点: 大约在T波开始前
    st_end = qrs_locs(i) + round(0.23 * fs); % 通常ST段持续约80ms

    % 在这段时间内进行差分。
    
    % 确保索引不超出信号范围
    j_point = min(j_point, length(ecg_signal));
    %st_end = min(st_end, qrs_locs(i+1)); % 不超过下一个QRS波
    
    % 提取ST段
    ST_segment{i} = ecg_signal(j_point:st_end);
    ST_start_idx(i) = j_point;
    ST_end_idx(i) = st_end;
%
end
% 画图
y3 = ecg_signal;
%{
%
figure
plot(t,y3)
grid on
xlim([0,length(y3)])
hold on
plot(j_peaks, j_amplitudes,'^r');
% 标记ST段
for i = 1:length(ST_start_idx)
    st_range = ST_start_idx(i):ST_end_idx(i);
    plot(t(st_range), ecg_signal(st_range), 'g', 'LineWidth', 2);
end
%}
jj=1;
end