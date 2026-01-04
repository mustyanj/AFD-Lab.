function [TR, ConfusionMatrix, Score]=predicted_by_AFD(obj)
     %
     coef = obj.Coef;
     feature = obj.Feature; 
     test_data = obj.Test_Data;
     T_label0 = obj.label_matrix;
     labelname = obj.LabelName;
     %PredictMethod = obj.Predict_Method;
     %
     [XN,~] = size(test_data);
     % 首先判断特征数量
     NumFeatures = numel(feature);
     Results = zeros(NumFeatures, XN);
     %%%%%%%%%%%%%%% 方法一：Matching %%%%%%%%%%%%%%%%%%%%%%%%
     %if PredictMethod == 1
        for i = 1:NumFeatures
            % 测试数据 在每一类特征的投影
            Features = feature{i};
            Coef_Test2Feature = obj.projecting(test_data,Features); 
            % 投影与训练得到的系数做匹配
            Coefs = coef{i};
            MS=obj.Matching(Coefs,Coef_Test2Feature);
            % 结果
            Results(i,:) = MS;
        end
     %
     [~,Id] = min(Results,[],1);
     %{
     %%%%%%%%%%%%%%% 方法二：Spearman %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
     elseif PredictMethod == 2
        for i = 1:NumFeatures
            % 测试数据 在每一类特征的投影
            Features = feature{i};
            Coef_Test2Feature = obj.projecting(test_data,Features); 
            % 投影与训练得到的系数做匹配
            Coefs = coef{i};
            [SS,~]=obj.spearman(Coefs,Coef_Test2Feature);
            % 结果
            Results(i,:) = SS;
        end
        [~,Id] = min(Results,[],1);
     end
     %}
     len_id=length(Id);
     P_label0=cell(len_id,1);
     for i=1:len_id
         j=Id(i);
         P_label0{i}= labelname{j};
     end
     % 原标签
     T_label=cell(len_id,1);
     for i = 1:len_id
         T = T_label0(i);
         T_label{i} = labelname{T};
     end
    P_label=obj.cell2str(P_label0);
    T_label = obj.cell2str(T_label);
    Labels = [T_label, P_label];
    [m,order]=confusionmat(T_label,P_label);
    %{
    figure;cm = confusionchart(m,order);
    cm.ColumnSummary = 'column-normalized';
    cm.RowSummary = 'row-normalized';
    %}
    Top=sum(diag(m));
    % Output
    TR=Top/len_id;
    ConfusionMatrix = m;
    Score = Results.';
end
