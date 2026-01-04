function [an,coef,time]=multichannel_AFD(sig, M, Error_Setting)
    para.sig = sig;
    para.M = M;
    para.error =  Error_Setting;
    [an,coef,time]=M_AFD(para);
end

function [an,Coef_Join,phase]=M_AFD(obj)
%% %%%%%%%%  Data Processing  %%%%%%
sig=obj.sig;
M=obj.M;
Round_step=obj.error;
% Complex Signal
[num_sig, len_sig]=size(sig);
SIG=hilbert(sig);
% Phase
phase= 0:(2*pi)/len_sig:(2*pi-(2*pi)/len_sig); 
% Boundary Value
z=exp(1i.*phase);
%% %%%%%%%%  Preparation for Multichannel-AFD  %%%%%%
% Unit Disk
abs_a=0:1/M:1-1/M;
Dic_an=zeros(length(abs_a),len_sig);
for i=1:length(abs_a)
      Dic_an(i,:)=abs_a(i).*z;
end
len_Dic_an=length(abs_a)*len_sig;
Dic_an=reshape(Dic_an,1,len_Dic_an);
% Szego Kernel
Szego=zeros(len_Dic_an,len_sig);
for i=1:len_Dic_an
    Szego(i,:)=e_a(Dic_an(i),z);
end
%% %%%%%%%%  The First Step of Multichannel-AFD  %%%%%% 
Weight=ones(len_sig,1);
an(1)=0;
for i=1:num_sig
    G_original=SIG(i,:);
    Coef_Join(i,1)=intg(G_original,ones(size(phase)),Weight);
    Energy_G(i)=intg(real(G_original),real(G_original),Weight);
end
%% %%%%%%%%  Multichannel-AFD Iteration %%%%%%
Bk(1,:)=(sqrt(1-abs(an(1))^2)./(1-conj(an(1))*z));
G_re_subsignal=Coef_Join(:,1).*Bk(1,:);
G_re_Total=sum(G_re_subsignal);
G=SIG;
Error_Total=0;
for n=2:Round_step
    e_an=e_a(an(n-1),z);
    Mobius=(1-conj(an(n-1))*z)./(z-an(n-1));
    Joint_MSP=0;
    for i=1:num_sig
        G_recovery(i,:)=Coef_Join(i,n-1).*e_an;
        G_remainder(i,:)=G(i,:)-G_recovery(i,:);
        G(i,:)=G_remainder(i,:).*Mobius;
       %% MSP
        Coef_MSP(i,:)=conj(Szego)*(G(i,:).'.*Weight)/len_sig; 
        Joint_MSP=abs(Coef_MSP(i,:))+Joint_MSP;
       %% Energy_rate of Sub-signal
        Energy_rate(i,n-1)=intg(real(G(i,:)),real(G(i,:)),Weight)/Energy_G(i);   
    end
    [~,Max_location]=max(Joint_MSP);
    
    %% Select an
    an(n)=Dic_an(Max_location);
    
    %% Joint Coef
     Coef_Join(1:num_sig,n)=Coef_MSP(1:num_sig,Max_location);
     
    %% TM System
     Bk(n,:)=(sqrt(1-abs(an(n))^2)./(1-conj(an(n))*z)).*((z-an(n-1))./(sqrt(1-abs(an(n-1))^2))).*Bk(n-1,:);
    
     %% Total Signal Recovery
     G_re_subsignal=Coef_Join(:,n).*Bk(n,:)+G_re_subsignal;
     G_re_Total=sum(Coef_Join(:,n).*Bk(n,:))+G_re_Total;
     Energy_reG=intg(real(G_re_Total),real(G_re_Total),Weight);
     Error_Total=Energy_reG/(sum(Energy_G));
end

end


%
function [ ret ] = e_a(a,z)
ret=((1-abs(a).^2).^(0.5))./(1-conj(a).*z);
end

%
%% %%%%%%%%%%%%% Elliptic Filter %%%%%%%%%%%%%
function [b,a]=elliptic_filter(wp1,wp2,ap,as,fs,m,M)
ap1=ap; ap2=ap; as1=as; as2=as;
    if m==1
         wp = wp2/(fs/2); 
         ws = (wp2+5)/(fs/2); 
         alpha_p = ap1; 
         alpha_s = as1;
         [ N1 wc1 ] = ellipord( wp , ws , alpha_p , alpha_s);
         [b,a] = ellip(N1,alpha_p,alpha_s,wc1,'low'); 
elseif m==M && M>1
         wp =(wp1-5)/(fs/2); 
         ws =wp1/(fs/2);  
         alpha_p = ap2; 
         alpha_s = as2;
         [ N2 wc2 ] = ellipord( wp , ws , alpha_p , alpha_s);
         [b,a] = ellip(N2,alpha_p,alpha_s,wc2,'high');
    else
        wp = [wp1,wp2 ] / (fs/2); 
        ws = [wp1+5,wp2-5] / (fs/2); 
        alpha_p = ap; 
        alpha_s =as;
        [ N3 wn ] = ellipord( wp , ws , alpha_p , alpha_s);
        [b,a] = ellip(N3,alpha_p,alpha_s,wn,'bandpass'); 
    end
end

%
%% %%%%%%%%%%%%% Energy Algorithm %%%%%%%%%%%%%%%
function [ ret ] = intg(f,g,Weight)
ret=f*(g'.*Weight)./length(f);
end