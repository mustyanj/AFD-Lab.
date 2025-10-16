function [an,k_an,coef,t,Base,dic_an2, Q_Order]=POAFD(s,M,Fs,NumPhase,Error_Set,varargin)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sig = s;
% 利用FFT求最大求导次数
P2 = abs(fft(sig));
L = length(sig);
P1 = P2(1:L/2+1)/L;
P1(2:end-1) = 2*P1(2:end-1);
f = Fs/L*(0:(L/2));
[N, indx] = findpeaks(P1);
MeanN = mean(N);
[~, indx2] = find(P1>MeanN);
%{
figure;
plot(f,P1,"LineWidth",3);
hold on;
scatter(f(indx2), P1(indx2),'ro');
%}
Q=ceil(f(indx2(end)));
%Q = 3;
% 原始信号中的峰值个数表示分解水平
[N2, indx3] = findpeaks(sig);
max_level=numel(N2);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Convert the signal to its discrete time format
K=length(s);
t=0:2*pi/K:(2*pi-2*pi/K);
K2 = NumPhase;
L=0:2*pi/K2:(2*pi-2*pi/K2);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Convert the signal s to its analytic representation
if isreal(s)
    AA=hilbert(s);
    G=AA;
else
    G=s;
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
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
phase_a=L;
dic_an=zeros(length(abs_a),length(phase_a));
for m=1:length(abs_a)
    for h=1:length(phase_a)
        dic_an(m,h,:)=abs_a(m).*exp(1j.*phase_a(h));
    end
end
KK=length(abs_a)*length(phase_a);
dic_an2=reshape(dic_an,1,KK);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Generate evaluator
[Base,Normed_Base]=k_a(dic_an2,t,Q);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Generate weight for the numerical integration
Weight=ones(K,1);%weight(K,6);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Initilization
%an=zeros(1,max_level+1);%创建an空间
%coef=zeros(1,max_level+1);%创建coef空间
%e_an=zeros(max_level+1,K);%创建e_an空间
%figure;plot(FFT_Result);
SS=conj(Normed_Base*(G(1,:)'.*Weight));%计算S1矩阵
[~,I]=max(abs(SS));%%计算出I的值
II=mod(I,KK);%求I与KK（a的个数）的余数II
if II==0%%%%%%%%%%%%%当余数为0，an为dic_an的最后一个元素
   an(1)=dic_an2(KK) ;
   Q_Order(1)=floor(I/KK)-1;
else
   an(1)=dic_an2(II);%%%%%%%当余数不为0，an为dic_an的第II个元素
   Q_Order(1)=floor(I/KK);
end
e_an(1,:)=Normed_Base(I,:);
k_an(1,:)=e_an(1,:);
coef(1)=conj(k_an(1,:)*(G(1,:)'.*Weight))./length(t);
energy_G=intg(real(G(1,:)),real(G(1,:)),Weight);
G_recovery=coef(1).*k_an(1,:);

%figure; plot(real(G(1,:)),'k');hold on;plot(real(G_recovery),'r');hold off;
for n=2:(max_level+1)
    G(n,:)=(G(n-1,:)-coef(n-1).*k_an(n-1,:));
    signal=coef(n-1).*k_an(n-1,:);
    %figure;plot(t,real(k_an(n-1,:)),'r');
    %figure;plot(t,real(G(n-1,:)),'k',t,real(signal),'r');
    %%
    energy_reG=intg(real(G(n,:)),real(G(n,:)),Weight);
    Error=abs(energy_reG/energy_G);
    % 判断估计误差是否满足条件，误差不满足则继续迭代
    if Error>=Error_Set
        Base_ka=orthog_norm(Base,k_an);
        S1=conj(Base_ka*(G(n,:)'.*Weight));%极大选择
        A=abs(S1);
        [~,I]=max(A);%%计算出I的值
        k_an(n,:)=Base_ka(I,:);%将Base的第I行赋值给e_an的第n行
        II=mod(I,KK);%求I与KK（a的个数）的余数II
        if II==0%%%%%%%%%%%%%当余数为0，an为dic_an的最后一个元素
            an(n)=dic_an(KK) ;
            Q_Order(n)=floor(I/KK)-1;
        else
            an(n)=dic_an(II);%%%%%%%当余数不为0，an为dic_an的第II个元素
            Q_Order(n)=floor(I/KK);
        end
        coef(n)=conj(k_an(n,:)*(G(n,:)'.*Weight))./length(t);
        G_recovery=G_recovery+coef(n).*k_an(n,:);
    else
        break;
    end
end
%figure;plot(t,s,'k',t,real(G_recovery),'r');
end

%%
function [AA, CC] = k_a(a, t, k)
    % 计算复数共轭和指数
    aa = conj(a);
    z = exp(1j * t);
    % 计算核函数的符号导数
    syms x y;
    f = 1 / (1 - x * y);
    %%
    [~,w] = size(a);
    for i=0:k
        d = diff(f, x, i);  % 求k阶导数
        % 将符号表达式转换为函数句柄以提高计算速度
        d_func = matlabFunction(d, 'vars', {x, y});  % 转换为可计算的匿名函数
        % 初始化
        B = zeros(w, length(z));
        % 使用匿名函数进行代入计算
        for h = 1:w
            B(h, :) = d_func(aa(h), z);  % 直接用数值计算代替符号替代
        end
        A{i+1,1} = B;
        % 归一化
        for j=1:w
            Norm = norm(B(j,:),2)./sqrt(length(B(j,:)));
            c(j,:) = B(j,:)/Norm;
        end
        C{i+1,1} = c;
    end
    % 输出
    AA=cell2mat(A);
    CC=cell2mat(C);
end
%%
function [ ret ] = intg( f,g,Weigth)
%input:'f' is an array;
%      'g' is an array.
%Weigth=weight(length(f),6);
ret=f*(g'.*Weigth)./length(f);
end
%%
function [kb]=orthog_norm(ka,ea)
%%%%%%%%%%%%%%%%%
%正交单位化
%%%%%%%%%%%%%%%%%
[a,~]=size(ka);
[b,~]=size(ea);
% 初始化 
k = zeros(a, size(ka, 2));   
kc = zeros(a, size(ka, 2));  % 归一化后的向量
for i=1:a
    s=0;
    for j=1:b
        s=dot(ka(i,:),ea(j,:))./dot(ea(j,:),ea(j,:))*ea(j,:)+s;
        jj=1;
    end
    k(i,:)=ka(i,:)-s;
    kc(i,:)=k(i,:)./norm(k(i,:));
end
c=sqrt(length(ka(1,:)));
kb=kc.*c;
end


