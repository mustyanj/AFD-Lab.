function [True_Rate, feature] = FindBestLevel_Spearman(obj, test_data,paraSpearman)
% 参数
time = paraSpearman.time;
an = paraSpearman.an;
coef = paraSpearman.coef;
% 相关性计算准确率
feature=obj.Buildfeature(time,an);
[Coef_T2F]=obj.projecting(test_data,feature);
[True_Rate,~]=obj.spearman(coef,Coef_T2F);% Spearman correlation
end
