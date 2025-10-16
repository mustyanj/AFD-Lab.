function sig_out = Remove_baseline_drift(ecgsig, obj)
% 参数
Method_baseline = obj.Method_baseline;
tx = obj.tx;
Fs = obj.Fs;
%
%if Method_baseline ==1
%% DWT
[C, L] = wavedec (ecgsig,9,'bior3.7'); % Decomposition 
a9 = wrcoef ('a', C, L,'bior3.7',9); % Approximate Component
d9 = wrcoef ('d', C, L,'bior3.7',9); % Detailed components
d8 = wrcoef ('d', C, L,'bior3.7',8);
d7 = wrcoef ('d', C, L,'bior3.7',7);
d6 = wrcoef ('d', C, L,'bior3.7',6);
d5 = wrcoef ('d', C, L,'bior3.7',5);
d4 = wrcoef ('d', C, L,'bior3.7',4);
d3 = wrcoef ('d', C, L,'bior3.7',3);
d2 = wrcoef ('d', C, L,'bior3.7',2);
d1 = wrcoef ('d', C, L,'bior3.7',1);
y0= d9+d8+d7+d6+d5+d4+d3+d2+d1;
sig_out = y0;
%{
figure;
plot(tx, ecgsig, 'k', 'LineWidth', 1.5);
hold on;
plot(tx, y0, 'r', 'LineWidth', 1.5);
plot(tx, a9, 'b', 'LineWidth', 1.5);
plot(tx, 0.1*ones(1,length(tx)),'g','LineWidth',0.5);
legend('Original ECG', 'ECG with baseline wander removed','Baseline','StandarLine');
%}
% ECG是心脏电活动的时空综合表现，
% 它由P波、QRS波群、T波等周期性波形及P-R间期、S-T间期构成，如图2所示。
% 通过导联系统系统获取到ECG后，对PQRST点进行检测和分析，可以为心脏疾病的诊断提供关键的电生理信息。因此，解码ECG的PQRST点是揭示心脏健康的核心秘密。
% 开发PQRST检测算法前，需要基于临床标准明确各波形的时间范围和幅值特征为检测提供依据，如表1所示。
% 通过PT算法，我们可以准确地获取到ECG中的R波峰值，而S波的最低点通常在R波峰值后的40至60毫秒内出现。因此，本研究在R波峰值后的60毫秒内搜索S波最低点。
% 类似地，Q波结束于R波上升支的起点，一般不超过R波峰值前20-40毫秒。因此本研究在R波峰值前20毫秒内搜索负向的Q波。

end