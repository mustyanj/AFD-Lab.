function [p,id]=spearman(coef1,coef2)
    [numx,~] = size(coef1);
    [xt,~]=size(coef2);
    id = zeros(1,xt);
    for j = 1:numx
        X=abs(coef1(j,:)).';
        for i=1:xt
            Y=abs(coef2(i,:)).';
            [rho,pval]=corr(X,Y,'type','spearman');
            r(i)=rho; 
            p(j,i)=pval;
            % 如果现在的位置小于0.05则更新id的值
            if pval<0.05 
                id(i)=1; 
            else
                id(i)=0; 
            end
        end
    end
    %{
    if numx == 1
       Mp = p;
    else
       Mp = mean(p);
    end
    %
    for j = 1:xt
        pval = Mp(j);
        if pval<0.05 id(i)=1; else id(i)=0; end
    end
    %}
end