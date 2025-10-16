function sig_out  = Removal_of_EMG_noise(sig_in, obj)
tx = obj.tx;
%
[C, L] = wavedec (sig_in,2,'bior3.7'); % Decomposition
a2 = wrcoef ('a', C, L,'bior3.7',2); % Approximate Component
d2 = wrcoef ('d', C, L,'bior3.7',2); % Detailed components
d1 = wrcoef ('d', C, L,'bior3.7',1);
y2 = a2 + d2;

%
sig_out = y2;
%{
figure;
plot(tx, sig_in, 'k', 'LineWidth', 1.5);
hold on;
plot(tx, sig_out, 'r', 'LineWidth', 1.5);
legend('ECG with powerline interference removed', 'ECG with EMG denoise');
title('ECG Signal with EMG removed');
%}
end