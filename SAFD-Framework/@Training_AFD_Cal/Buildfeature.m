function [feature]=Buildfeature(time,an)
    len_data=length(time);
    len_an=length(an);
    Time=time;%0:2*pi/(len_data):(2*pi-2*pi/(len_data));
    feature=zeros(len_an,len_data);
    feature(1,:)=(sqrt(1-abs(an(1))^2)./(1-conj(an(1))*exp(Time.*1i)));
    for i=2:len_an
        feature(i,:)=(sqrt(1-abs(an(i))^2)./(1-conj(an(i))*exp(Time.*1i))).*((exp(1i*Time)-an(i-1))./(sqrt(1-abs(an(i-1))^2))).*feature(i-1,:);
    end
end
