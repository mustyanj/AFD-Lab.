function [True_Rate, feature, Idx_Error] = FindBestLevel_Matching(obj, data2, test_data, paraMatching)
% 参数              
an = paraMatching.an;
coef = paraMatching.coef;
time = paraMatching.time;
Level = paraMatching.Level;
i = paraMatching.i;
% 不同类别下的AFD分解，用来做验证
[an2,coef2,~,~,time2]=obj.Core_AFD(data2, Level, i);
% 建立两种类别的特征库
feature=obj.Buildfeature(time,an);                   % Build the feature library
feature2=obj.Buildfeature(time2,an2);
% 验证数据分别在不同的特征库进行投影
[Coef_T2F]=obj.projecting(test_data,feature);            % Association of test data and features
[Coef_T2F2]=obj.projecting(test_data,feature2); 
% 投影后的系数做Matching
Result1 = obj.Matching(coef,Coef_T2F);
Result2 = obj.Matching(coef2,Coef_T2F2);
Result = [Result1; Result2];
[~,Id] = min(Result,[],1);
[~,Idx] = find(Id == 1);
True_Rate = length(Idx)/length(Id);
[~,Idx_Error] = find(Id == 2);
end