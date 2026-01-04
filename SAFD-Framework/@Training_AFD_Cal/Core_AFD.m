function [an,coef,Error,dic_an,t]=Core_AFD(sig, M, Error_Setting)
    para.sig = sig;
    para.M = M;
    para.error = Error_Setting;
    [an,coef,Error,dic_an,t]=conv_AFD(para);
end

%
function [an,coef,Error,dic_an,t]=conv_AFD(obj,varargin)
%
s = obj.sig;
M = obj.M;
max_level = obj.error;
%
L=0:2*pi/length(s):(2*pi-2*pi/length(s));
% Convert the signal to its discrete time format
K=length(s);
t=0:2*pi/K:(2*pi-2*pi/K);
% Convert the signal s to its analytic representation
if isreal(s)
    G=hilbert(s);
else
    G=s;
end
% Generate a_n dictionary
if size(M)==[1 1]
    abs_a=linspace(0,1,M+1);
    abs_a=abs_a(1:end-1);
else
    if find(size(M)==1)==1
        abs_a=M;
    elseif find(size(M)==1)==2
        abs_a=M.';
    else
        disp('Error: the size of M is not correct.');
        return;
    end
end
if size(L)==[1 1]
    phase_a=linspace(0,2*pi,L+1);
    phase_a=phase_a(1:end-1);
else
    if find(size(L)==1)==1
        phase_a=L;
    elseif find(size(L)==1)==2
        phase_a=L.';
    else
        disp('Error: the size of L is not correct.');
        return;
    end
end
dic_an=zeros(length(abs_a),length(phase_a));
for m=1:length(abs_a)
    for l=1:length(phase_a)
        dic_an(m,l,:)=abs_a(m).*exp(1j.*phase_a(l));
    end
end
dic_an=reshape(dic_an,1,length(abs_a)*length(phase_a));
% Generate evaluator
%{
Base=zeros(length(abs_a)*length(phase_a),K);
for k=1:size(Base,1)
    Base(k,:)=e_a(dic_an(k),exp(1j.*t));
end
%}
% Generate evaluator
Base=zeros(length(abs_a),length(phase_a));
for k=1:size(Base,1)
    Base(k,:)=fft(e_a(dic_an(k),exp(1j.*phase_a)),length(phase_a));
end
% Generate weight for the numerical integration
Weight=ones(K,1);
if max_level<=1
    round_step=length(s);
    an=[]; coef=[];
    an(1)=0;
    coef(1)=intg(G,ones(size(t)),Weight);
    energy_G=intg(real(G),real(G),Weight);
    tem_B=(sqrt(1-abs(an(1))^2)./(1-conj(an(1))*exp(t.*1i)));
    G_recovery=coef(1).*tem_B;
    for n=2:round_step
        e_an=e_a(an(n-1),exp(1j.*t));
        G=(G-coef(n-1).*e_an).*(1-conj(an(n-1)).*exp(1j.*t))./(exp(1j.*t)-an(n-1));
        %{
        S1=conj(Base*(G'.*Weight));
        [~,I]=max(abs(S1));
        an(n)=dic_an(I);
        %}
        S1=ifft(repmat(fft(G.*Weight.',length(phase_a)),size(Base,1),1).*Base,length(phase_a),2);
        [S2,I1]=max(abs(S1));
        [~,I2]=max(S2);
        an(n)=dic_an(I1(I2)).*exp(1j.*phase_a(I2));
        %
        coef(n)=conj(e_a(an(n),exp(t.*1i))*(G'.*Weight))./length(t);
        e_ann(n-1,:)=e_an;
        %%%%%%%%%%%%%%
        tem_B=(sqrt(1-abs(an(n))^2)./(1-conj(an(n))*exp(t.*1i))).*((exp(1i*t)-an(n-1))./(sqrt(1-abs(an(n-1))^2))).*tem_B;
        G_recovery=G_recovery+coef(n).*tem_B;
        energy_reG=intg(real(G_recovery),real(G_recovery),Weight);
        Error=abs(energy_reG/energy_G-1);
        Normal_error=1-max_level;
        if Error<=Normal_error
            break;
        end
    end  
else
    energy_G=intg(real(G),real(G),Weight);
    % Initilization
    an=zeros(1,max_level+1);
    coef=zeros(1,max_level+1);
    coef(1)=intg(G,ones(size(t)),Weight);
    tem_B=(sqrt(1-abs(an(1))^2)./(1-conj(an(1))*exp(t.*1i)));
    G_recovery=coef(1).*tem_B;
    for n=2:(max_level+1)
        e_an=e_a(an(n-1),exp(1j.*t));
        G=(G-coef(n-1).*e_an).*(1-conj(an(n-1)).*exp(1j.*t))./(exp(1j.*t)-an(n-1));
        %{
        S1=conj(Base*(G'.*Weight));
        [~,I]=max(abs(S1));
        an(n)=dic_an(I);
        %}
        S1=ifft(repmat(fft(G.*Weight.',length(phase_a)),size(Base,1),1).*Base,length(phase_a),2);
        [S2,I1]=max(abs(S1));
        [~,I2]=max(S2);
        an(n)=dic_an(I1(I2)).*exp(1j.*phase_a(I2));
        coef(n)=conj(e_a(an(n),exp(t.*1i))*(G'.*Weight))./length(t);
        e_ann(n-1,:)=e_an;
        tem_B=(sqrt(1-abs(an(n))^2)./(1-conj(an(n))*exp(t.*1i))).*((exp(1i*t)-an(n-1))./(sqrt(1-abs(an(n-1))^2))).*tem_B;
        G_recovery=G_recovery+coef(n).*tem_B;
    end
    energy_reG=intg(real(G_recovery),real(G_recovery),Weight);
    Error=abs(energy_reG/energy_G-1);
    %Error='No Error';
end
end
%
function [ ret ] = e_a(a,z)
ret=((1-abs(a).^2).^(0.5))./(1-conj(a).*z);
end
%
function [ ret ] = intg(f,g,Weight)
ret=f*(g'.*Weight)./length(f);
end
