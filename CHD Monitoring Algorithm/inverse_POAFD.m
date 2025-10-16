function [G_recovery, G_component, Reminder]=inverse_POAFD(s,an,e_an,coef,t,varargin)
% Inverse AFD 
%
if isreal(s)
    AA=hilbert(s);
    G=AA;
else
    G=s;
end
if isempty(varargin)
    max_level=length(an)-1;
    max_energy=inf;
elseif length(varargin)==2
    switch lower(varargin{1})
        case 'level'
            max_level=varargin{2};
            max_energy=inf;
        case 'energy'
            max_level=length(an)-1;
            max_energy=varargin{2};
        otherwise
            disp('Error: the limit condition must be level or energy')
            return;
    end
else
    disp('Error: wrong inputs')
    return;
end
Weight=ones(length(t),1);%weight(length(t),6);
tem_B=e_an;
%e_a(an(n),exp(1j.*t),Q);
G_recovery=coef(1).*tem_B(1,:);
max_level = size(tem_B,1)-1;
n=1;
G_component(1,:) = coef(1).*tem_B(1,:);
energy=intg(real(G_recovery),real(G_recovery),Weight);
while n<(max_level+1) && energy<max_energy && n<length(an)
    n=n+1;
    G_component(n,:) = coef(n).*tem_B(n,:);
    G_recovery=G_recovery+coef(n).*tem_B(n,:);
    energy=intg(real(G_recovery),real(G_recovery),Weight);
end
Reminder = G - G_recovery;
end
%%
function [ ret ] = intg( f,g,Weigth)
%input:'f' is an array;
%      'g' is an array.
%Weigth=weight(length(f),6);
ret=f*(g'.*Weigth)./length(f);
end


