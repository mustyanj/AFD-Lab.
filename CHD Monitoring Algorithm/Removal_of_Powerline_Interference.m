function sig_out = Removal_of_Powerline_Interference(sig, obj)

Fs = obj.Fs;
tx = obj.tx;
%% Removal of Powerline Interference using Notch Filter
Fnotch = 50; % Notch Frequency
BW = 100; % Bandwidth
Apass = 1; % Bandwidth Attenuation
[b, a] = iirnotch (Fnotch/ (Fs/2), BW/ (Fs/2), Apass);
Hd1 = dfilt.df2 (b, a);
y1=filter (Hd1, sig);

sig_out = y1;
%{
figure;
plot(tx, sig, 'k', 'LineWidth', 1.5);
hold on;
plot(tx, sig_out, 'r', 'LineWidth', 1.5);
plot(tx, 0.1*ones(1,length(tx)),'g','LineWidth',0.5);
legend('ECG with baseline wander removed','ECG with powerline interference removed','StandarLine');
title('ECG Signal with powerline interference removed');
grid on;
%}


end