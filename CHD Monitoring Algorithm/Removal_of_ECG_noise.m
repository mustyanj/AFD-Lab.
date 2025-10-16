function sig_out  = Removal_of_ECG_noise(sig_in, obj)
tx = obj.tx;
SNR = obj.SNR;
%% WT
[C, L] = wavedec (sig_in,4,'bior6.8'); % Decomposition
a4 = wrcoef ('a', C, L,'bior6.8',4); % Approximate Component
d4 = wrcoef ('d', C, L,'bior6.8',4); % Detailed components
d3 = wrcoef ('d', C, L,'bior6.8',3);
d2 = wrcoef ('d', C, L,'bior6.8',2);
d1 = wrcoef ('d', C, L,'bior6.8',1);
y1 = a4 + d4 + d3;

%% EMD
[imf, R] = emd(sig_in);
[~, yn] = size(imf);
y2 = sum(imf(:,2:end),2)+R;

%% VMD
[imf2, R2] = vmd(sig_in);
[~, yn] = size(imf2);
y3 = sum(imf2(:,3:end),2)+R2;

%% Core AFD
Error_Set = 1-1/(1+1/(10^(SNR/10)));
[an,coef,t, G_recovery]=FFT_AFD(sig_in.', Error_Set, 100);
y4 = real(G_recovery).';

%% POAFD
%a = r*e^it;
Num_r = 3;
Num_t = 20;
ecgsig = sig_in.';
MES = mean(ecgsig);
Fs = obj.Fs;
es = ecgsig - MES;
Error_Set = 1-1/(1+1/(10^(SNR/10)));
[an,k_an,coef,t,Base,dic_an, K_estimated]=POAFD(es,NumCircle,Fs,Num_r, Num_t);
[G_re_conv, G_component, Reminder]=inverse_POAFD(ecgsig,an,k_an,coef,t);
y5 = real(G_re_conv) + MES;

sig_out.WT = y1;
sig_out.EMD = y2;
sig_out.VMD = y3;
sig_out.CoreAFD = y4;
sig_out.POAFD = y5;

end