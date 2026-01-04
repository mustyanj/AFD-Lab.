function FV=Matching(coef_train,coef_test)
    [xl,yl]=size(coef_test);
    for i=1:xl
        coef_different=coef_train-coef_test(i,:);
        feature_value(i)=(coef_different*conj(coef_different).')/yl; 
    end
    value_mean=mean(feature_value);
    value_min=min(feature_value);
    value_max=max(feature_value);
    FV=feature_value;
end