%%%%%%%%%%
function [Train_Error, Coef, Feature, An, ErrorSample, itr]=Round_AFD(obj, input_data, VerificationData, Initial_step, Level, xi, AccuracyOfModel,MaxIter)
    % 算法停止迭代的要求
    [num_data,len_data]=size(input_data);
    N=ceil(0.7*num_data);
    M=ceil(0.9*len_data);
    % 随机抽取N个样本用来训练
    N_index = randperm(num_data, N);
    train_data=input_data(N_index,:);
    input_data(N_index,:) = [];
    test_data = input_data;
    True_Rate = zeros(1,M);
    %% %%%%%%%%%%%%   AFD Methods  %%%%%%%%%%%%%%%%
    % 求数学期望
    data=mean(train_data);
    % 参数设置
    NumClass_Valid = numel(VerificationData);
    for itr = 1:MaxIter
        True_Rate = [];
        num_an = [];
        Cell_coef = [];
        Cell_feature = [];
        Cell_an = [];
        Cell_ErrorSample = [];
        for i=Initial_step:M
            % 相同类别下的AFD分解
            [an,coef,Error,~,time]=obj.Core_AFD(data, Level, i);
            % 用Matching做相关性验证
            % Matching 的参数设置
            paraMatching = [];
            paraMatching.an = an;
            paraMatching.coef = coef;
            paraMatching.time = time;
            paraMatching.Level = Level;
            paraMatching.i = i;
            % Matching 时其他类的数据
            Idx_ErrorSamples = [];
            for class = 1:NumClass_Valid
                valid_data = VerificationData{1,class};
                matching_data = mean(valid_data, 1);
                [Accuracy(class), feature, Idx_Error] = obj.FindBestLevel_Matching(obj, matching_data, test_data, paraMatching);
                Idx_ErrorSamples = [Idx_ErrorSamples, Idx_Error];
                jj=1;
            end
            Idx_ErrorSamples = unique(Idx_ErrorSamples);
            True_Rate(i) = mean(Accuracy);
            % 保存每一次AFD分解得到的结果
            num_an(i)=length(an);
            Cell_coef{i}=coef;
            Cell_feature{i}=feature;
            Cell_an{i} = an;
            Cell_ErrorSample{i} = Idx_ErrorSamples;
            % 算法终止条件：拟合度达到要求后停止拟合
            if Error <= xi
                break;
            end
        end
        %% 所有AFD迭代到此终止，接下来判断Matching是否符合要求
        %（如果不符合要求则继续下一轮训练，如果符合要求停止训练）
        % 查找准确率是否有1
        [~, Idx_ones] = find(True_Rate == 1 );
        if isempty(Idx_ones)
           % 如果没有1，则寻找最大值
           [VMTR,index_MTR]=max(True_Rate);
           Numidx = numel(True_Rate(True_Rate == VMTR));
           index_MTR = index_MTR + Numidx - 1;
        else
           index_MTR = max(Idx_ones);
        end
        % 查找最大准确率所对应的AFD结果，输出
        Max_num_an=num_an(index_MTR);
        Coef=cell2mat(Cell_coef(index_MTR));
        Feature=cell2mat(Cell_feature(index_MTR));
        An=cell2mat(Cell_an(index_MTR));
        TrainError(itr) = True_Rate(index_MTR);
        ErrorSample = cell2mat(Cell_ErrorSample(index_MTR));

        % 判断是否继续下一轮训练
        if TrainError(itr)<AccuracyOfModel && numel(ErrorSample)>=2
            % 找出误判的样本
            data3 = test_data(ErrorSample,:);
            % 与样本期望求平均
            data_renew = [train_data; data3];
            train_data = data_renew;
            data = mean(data_renew);
        else
            ErrorSample = 1;
            break;
        end
        % 训练迭代终止
    end
    Train_Error = TrainError(end);
    %figure;plot(1:numel(TrainError), TrainError,'r');
end
