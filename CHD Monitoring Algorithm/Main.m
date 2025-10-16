%% The most primitive implementation of the CHD monitoring algorithm.
clc;clear;close all;
%% ------------- 导入数据 --------------
sig = load('Signal100.mat').signal;sig = sig(1:2000,1);
%% ------------- 参数设置 --------------
SNR = 10;
Fs = 360;                                        % Sampling Frequency
obj.Method_baseline = 1;                % 1-WT,
ecgsig = sig;
t = 0:length(ecgsig)-1;
tx = t./Fs;
obj.tx = tx;
obj.Fs = Fs;
obj.t = t;
obj.SNR = SNR;
%% ------------- 去除基线漂移 --------------
sig_baseline_removed = Remove_baseline_drift(ecgsig, obj);

%% ------------- 去除电源线干扰 ------------
sig_powerline_removed = Removal_of_Powerline_Interference(sig_baseline_removed, obj);

%% ------------- 去除EMG干扰 ------------
sig_EMG_removed  = Removal_of_EMG_noise(sig_powerline_removed, obj);

%% ------------- 去除ECG噪声 ------------
sig_denoise  = Removal_of_ECG_noise(sig_EMG_removed, obj);
sig_denoise.RAW = sig_EMG_removed;
%
DenoisedECG(1,:) = sig_denoise.RAW;
DenoisedECG(2,:) = sig_denoise.WT;
DenoisedECG(3,:) = sig_denoise.EMD;
DenoisedECG(4,:) = sig_denoise.VMD;
DenoisedECG(5,:) = sig_denoise.CoreAFD;
DenoisedECG(6,:) = sig_denoise.POAFD;

%
%% ------------- PQRST检测 -------------
%
figure('Position',[1000, 1000, 1000, 1000]);
for i=1:6
    Output  = PQRST_Detection(DenoisedECG(i,:), obj);
    subplot(6,1,i);
    plot(t,DenoisedECG(i,:),'k', 'LineWidth',1.5)
    hold on
    plot(Output.locs_r,DenoisedECG(i,Output.locs_r),'^r','LineWidth',1.5);
    plot(Output.locs_s,Output.Speaks,'xb','LineWidth',1.5)
    plot(Output.locs_q,Output.Qpeaks,'*','Color',[0.8500 0.3250 0.0980],'LineWidth',1.5)
    plot(Output.locs_p,Output.Ppeaks,'om','LineWidth',1.5)
    plot(Output.locs_t,Output.Tpeaks,'^','Color',[0.4940 0.1840 0.5560],'LineWidth',1.5)
    %
    ST_start_idx = Output.ST_start_idx;
    ST_end_idx = Output.ST_end_idx;
    % 标记ST段
    for ij = 1:length(ST_start_idx)
        st_range = ST_start_idx(ij):ST_end_idx(ij);
        %plot(t(st_range), DenoisedECG(i,st_range), 'Color',[0.4660 0.6740 0.1880], 'LineWidth', 2);
        plot(t(st_range), DenoisedECG(i,st_range), 'g', 'LineWidth', 2);
    end
    %plot(t,0.1*ones(1, length(t)),'Color',[0.8500 0.3250 0.0980])
    ylabel('Amplitude')
    legend('','Rpeaks','Speaks','Qpeaks','Ppeaks','Tpeaks','S-T segment','Location','bestoutside')
    hold off;
    if i==1
        title('Noisy ECG');
    elseif i==2
        title('WT-based method');
    elseif i==3
        title('EMD-based method');
    elseif i==4
        title('VMD-based method');
    elseif i==5
        title('Core AFD-based method');
    elseif i==6
        xlabel('Samples')
        title('POAFD-based method');
    end
    jj=1;
end