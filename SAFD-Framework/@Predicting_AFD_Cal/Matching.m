function FV=Matching(coef_train,coef_test)
    [numx,~] = size(coef_train);
    for j = 1:numx
        [xl,yl]=size(coef_test);
        for i=1:xl
            %coef_different=abs(coef_train(j,:))-abs(coef_test(i,:));
            coef_different=coef_train(j,:)-coef_test(i,:);
            feature_value(i)=(coef_different*conj(coef_different).')/yl; 
        end
        FV(j,:)=feature_value;
    end
    if numx > 1
        FV = mean(FV);
    end
end