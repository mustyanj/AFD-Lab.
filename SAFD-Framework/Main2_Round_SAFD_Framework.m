%% SAFD
clc;close all;clear;
%% -------- Load Data -------
Data = load('Data/Data_SGED_Sam100_Gene75_SNR30.mat').Data;
rng(123);
%% -------- Parameters -------
TrainRate = 0.7;
% SAFD parameter
para.InitialStep=75;
para.MaxIter = 20;
para.CircleNum = 10;
para.TrainAccuracy = 0.99;
para.SAFDFittingDegree = 0.9;
para.NumFea = 10;      % 要小于或等于InitialStep
para.Verbose = false;
%% -------- Train Set & Test Set -------
labelname = cell(4,1);
labelname{1} = 'Group 1';
labelname{2} = 'Group 2';
labelname{3} = 'Group 3';
labelname{4} = 'Group 4';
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

%% -------- Round SAFD Framework -------
train_data = TrainData; 
test_data = TestData;
para.Label = labelname;
Output = SAFD_Framework(train_data, test_data, para);

%% -------- Results -------
An = Output.An;
Feature_Coefficient = Output.Feature_Coefficient_Library;
save('SAFD_Results_An_G75.mat', 'An');
save('SAFD_Results_FeatureCoef_G75.mat', 'Feature_Coefficient');


