function [TrainError, Coef, Feature, An, Iter]=trained_by_AFD(obj0)
    %% 原始参数
    input_data = obj0.Train_Data;
    Initial_step = obj0.Initial_Step; 
    Level = obj0.CircleNum;
    SAFDFittingDegree = obj0.SAFDFittingDegree;
    TrainAccuracy = obj0.TrainAccuracy;
    MaxIter = obj0.MaxIter;
    % 找出用来训练的数据与相应的标签
    DataForTrain = input_data(:, 1:end-1);
    LabelForTrain = input_data(:, end);

    %% 根据label来区分原始提供的数据的不同的类别
    Class = unique(LabelForTrain);
    NumClass = numel(Class);
    TrainSet = cell(1,NumClass);
    for i=1:NumClass
        % 找出每一类的训练样本
        [idx,~] = find(LabelForTrain==Class(i));
        TrainSet{i} = DataForTrain(idx,:);
    end

    %% 该类的训练样本用来训练，其他类的样本作为验证
    for i=1:NumClass
        Train = TrainSet{1,i};
        OtherClass = 1:NumClass; OtherClass(i)=[];
        Validation = TrainSet(1,OtherClass);
        [TrainError(1,i), Coef{i}, Feature{i}, An{i}, ~, Iter(i)]=obj0.Round_AFD(obj0, Train, Validation, Initial_step, Level, SAFDFittingDegree, TrainAccuracy, MaxIter);
        jj=1;
    end
    % 模型准确率
    TrainError = mean(TrainError);
end



