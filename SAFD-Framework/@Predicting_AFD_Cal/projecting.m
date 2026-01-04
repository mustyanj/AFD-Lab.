function [Coef]=projecting(data,feature)
    [xs,~]=size(data);
    Coef=[];
    for i=1:xs
        sample_data=data(i,:);
        [Co,~]=Projecting(sample_data,feature);
        Coef(i,:)=Co;
    end
end

function [Coef,Re_G] = Projecting(test_data,feature)
    % Column 2 Row
    [a1,b1]=size(feature);
    if a1>b1
        len_an=b1;
        Feature=feature.';
    else
        len_an=a1;
        Feature=feature;
    end
    % Column 2 Row 
    [a2,b2]=size(test_data);
    if a2>b2
        len_data=a2;
        data=test_data.';
        num_data=b2;
    else
        len_data=b2;
        data=test_data;
        num_data=a2;
    end
    % Hilbert transform
    if isreal(data)
        G=hilbert(data);
    else
        G=data;
    end
    % 
    Re_G=zeros(num_data,len_data);
    Coef=zeros(num_data,len_an);
    for i=1:num_data
        Weight=ones(len_data,1);
        Re_test=0;
        G1=G(i,:);
        for j=1:len_an
            Coef(i,j)=conj(Feature(j,:)*(G1'.*Weight))./len_data;
            Re_test=Coef(i,j)*Feature(j,:)+Re_test; 
            G1=G1-Coef(i,j)*Feature(j,:);
        end
        Re_G(i,:)=Re_test;
    end   
end