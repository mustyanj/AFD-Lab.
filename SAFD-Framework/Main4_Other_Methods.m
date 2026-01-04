%
clc;close all;clear;
%% -------- Load Data -------
% 原始数据
Data = load('Data/Data_SGED_Sam100_Gene75_SNR30.mat').Data;
DataSet_Num = 8;       % LGB处理后的数据集顺序（与原始数据顺序保持一致）
%% 用于蒙特卡洛仿真的RNG
% 如果希望数字范围更大
rng(123);
min_val = 1;
max_val = 2000;
M = 20;
% 生成 min_val 到 max_val 之间的M个不重复整数
range = max_val - min_val + 1;
random_numbers = min_val - 1 + randperm(range, M);
%% -------- Parameters -------
verbose = false; %true & false
% DataSet
if DataSet_Num<=4
    NumFea = 10;
elseif DataSet_Num==5
    NumFea = 15;
elseif DataSet_Num==6
    NumFea = 25;
elseif DataSet_Num==7
    NumFea = 50;
elseif DataSet_Num==8
    NumFea = 75;
end
TrainRate = 0.7;
% SAFD parameter
para.InitialStep=75;
para.MaxIter = 20;
para.CircleNum = 100;
para.TrainAccuracy = 0.99;
para.SAFDFittingDegree = 0.9;
threshold = 0.001;% 1 FCBF-NB
num_trees = 10;% 3 RF
Num_LGB = 100;% 7 
% Simulation parameters
MonteCarloNum = 20;
%%
for j=1:11
    Method = j;
    fprintf('运行算法：%.0f \n', Method);
    for i=1:MonteCarloNum
    rng(random_numbers(i));
    fprintf('MonteCarlo=%.0f, RNG=%.0f\n', i, random_numbers(i));
    %% -------- Train Set & Test Set -------
    labelname = cell(4,1);
    labelname{1} = 'Group 1';labelname{2} = 'Group 2';labelname{3} = 'Group 3';labelname{4} = 'Group 4';
    [TrainData, TestData] = DataSet_processing(Data, TrainRate);

    %% -------- Run Model -------
    [Metries, Biomarker] = Comparative_Method(TrainData, TestData, NumFea, verbose, ...
        DataSet_Num, threshold, num_trees, Num_LGB, Method);

    Metries_MonteCarlo{1,i} = Metries;
    Biomarker_MonteCarlo{1,i} = Biomarker;
    end
    Metries_Total{1,j} = Metries_MonteCarlo;
    Biomarker_Total{1,j} = Biomarker_MonteCarlo;
end
%
%% 保存结果
save('Data8_Metries.mat', 'Metries_Total');
save('Data8_Biomarker.mat', 'Biomarker_Total');




%% 所有对比方法的子程序
function [Metries, Biomarker] = Comparative_Method(TrainData, TestData, NumFea, verbose, ...
    DataSet_Num, threshold, num_trees, Num_LGB, Method)
%% 不同的分类及筛选方法
if Method==1
% 1、FCBF-NB (用生物标志物来建模，缺少细节信息)
[Metries, Biomarker] = M1_FCBF_NB(TrainData, TestData, threshold, NumFea, verbose);
elseif Method==2
% 2、CART(用原始特征来建模，根据得分来筛选标志物)
[Metries, Biomarker] = M2_CART(TrainData, TestData, NumFea, verbose);
elseif Method==3
% 3、RF(用原始特征来建模，根据模型得分来筛选标志物)
[Metries, Biomarker] = M3_RF(TrainData, TestData, NumFea, verbose,num_trees);
elseif Method==4
% 4、SVM-RFE
[Metries, Biomarker] = M4_SVM_RFE(TrainData, TestData, NumFea, verbose);
elseif Method==5
% 5、XGBoost
[Metries, Biomarker] = M5_XGBoost(TrainData, TestData, NumFea, verbose);
elseif Method==6
% 6、StabML-RFE
[Metries, Biomarker] = M6_StaML_RFE(TrainData, TestData, NumFea, verbose, num_trees);
elseif Method==7
% 7、LGB-DNN-SHAP
[Metries, Biomarker] = M7_LGB_DNN_SHAP(TrainData, TestData, NumFea, verbose, DataSet_Num, Num_LGB);
elseif Method==8
% 8、LGB-PNN-SHAP
[Metries, Biomarker] = M8_LGB_PNN_SHAP2(TrainData, TestData, NumFea, verbose, DataSet_Num, Num_LGB);
elseif Method==9
% 9、LGB-BPNN-SHAP
[Metries, Biomarker] = M9_LGB_BPNN_SHAP(TrainData, TestData, NumFea, verbose, DataSet_Num, Num_LGB);
elseif Method==10
% 10、LGB-GRNN-SHAP
[Metries, Biomarker] = M10_LGB_GRNN_SHAP(TrainData, TestData, NumFea, verbose, DataSet_Num,Num_LGB);
elseif Method==11
% 11、LGB-RBFNN-SHAP
[Metries, Biomarker] = M11_LGB_RBFNN_SHAP(TrainData, TestData, NumFea, verbose, DataSet_Num, Num_LGB);
end
end

%% 训练集与测试集
function [TrainData, TestData] = DataSet_processing(Data, TrainRate)
% 将数据7:3分(随机)
TrainData = []; TestData = [];
for i=1:numel(Data)
    DataSet = Data{1,i};
    [num_data,len_data]=size(DataSet);
    N=ceil(TrainRate*num_data);
    N_index = randperm(num_data, N);
    TrainSet = []; TestSet = [];
    TrainSet=DataSet(N_index,:);
    DataSet(N_index,:) =[];
    TestSet=DataSet;
    % 训练集与测试集的最后一列为分类
    Trainlabel = i*ones(N,1);
    TrainSet = [TrainSet,Trainlabel];
    Testlabel = i*ones(num_data-N,1);
    TestSet = [TestSet,Testlabel];
    % 将不同类的数据整合为一个矩阵
    TrainData = [TrainData; TrainSet]; 
    TestData = [TestData; TestSet];
end
end






