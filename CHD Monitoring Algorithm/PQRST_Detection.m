function Output  = PQRST_Detection(sig_in, obj)
tx = obj.tx;
t = obj.t;
y3 = sig_in;
Fs = obj.Fs;
gr = 0;
%% PQRST Detection
%R波检测： 使用findpeaks函数检测R波，设定最小峰值高度（0.4）和最小峰间距（50个采样点）。输出R波幅度（Rpeaks）和位置（locs_r）。
[Rpeaks,locs_r,delay]=pan_tompkin2(y3,Fs,gr);

%[Rpeaks,locs_r] = findpeaks(y3,t,'MinPeakHeight',0,'MinPeakDist',50);
nohb_r = length(locs_r);  
%S波检测：
for i = 1:nohb_r
    Speaks(i) = min(y3(locs_r(i):locs_r(i)+15));
    locs_s0 = find(y3==Speaks(i))-1;
    locs_s(i) = locs_s0(1,1);
    %locs_s(i) = find(y3==Speaks(i))-1;
end
%Q波检测：
for i = 1:nohb_r
    Qpeaks(i) = min(y3(locs_r(i)-15:locs_r(i)));
    locs_q0 = find(y3==Qpeaks(i));
    locs_q(i) = locs_q0(1,1);
end
%P波检测：
for i = 1:nohb_r
     if locs_q(i) - 60 > 0
        Ppeaks(i) = max(y3(locs_q(i)-60:locs_q(i)));
        locs_p0= find(y3==Ppeaks(i));
        locs_p(i) = locs_p0(1,1);
     else
         Ppeaks(i) = max(y3(locs_q(i)-5:locs_q(i)));
        %Ppeaks(i) = max(y3(locs_q(i)-10:locs_q(i)));
        locs_p0= find(y3==Ppeaks(i));
        locs_p(i) = locs_p0(1,1);
    end
end
%T波检测：
for i = 1:nohb_r
    if locs_s(i) + 130 <= length(y3)
        Tpeaks(i) = max(y3(locs_s(i):locs_s(i)+130));
        locs_t0 = find(y3==Tpeaks(i));
        locs_t(i) = locs_t0(1,1);
    else
        break
    end
end
%% S-T 段
[ST_segment, ST_start_idx, ST_end_idx] = locate_st_segment(y3, locs_r, Fs, locs_s, t);

% 心率计算：
timelimit = length(y3)/Fs;
hbpermin = (nohb_r*60)/timelimit;
disp(strcat('Heart Rate = ',num2str(hbpermin)));
% 输出
Output.Ppeaks = Ppeaks;
Output.Qpeaks = Qpeaks;
Output.Rpeaks = Rpeaks;
Output.Speaks = Speaks;
Output.Tpeaks = Tpeaks;
Output.Ppeaks = Ppeaks;
%
Output.locs_p = locs_p;
Output.locs_q = locs_q;
Output.locs_r = locs_r;
Output.locs_s = locs_s;
Output.locs_t = locs_t;
%
Output.ST_start_idx = ST_start_idx;
Output.ST_end_idx = ST_end_idx;
end