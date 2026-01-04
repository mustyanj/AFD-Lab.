function [true_rata,id]=spearman(coef1,coef2)
    [numx,~] = size(coef1);
    for j = 1:numx
        X=abs(coef1(j,:)).';
        [xt,~]=size(coef2);
        for i=1:xt
            Y=abs(coef2(i,:)).';
            [rho,pval]=corr(X,Y,'type','spearman');
            r(i)=rho; p(i)=pval;
            if pval<0.05 id(i)=1; else id(i)=0; end 
        end
        num_true=id(id==1); 
        true_rata(j)=length(num_true)/xt;
    end
    if numx>1
        true_rata = mean(true_rata);
    end
end