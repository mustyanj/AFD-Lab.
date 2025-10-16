function SNR_dB = SNR_Function(s, n)
% 假设信号和噪声分别为向量s和n
Ps = mean(s.^2);      % 计算信号的平均功率
Pn = mean(n.^2);      % 计算噪声的平均功率
SNR_dB = 10 * log10(Ps / Pn);  % 计算信噪比（dB）
end