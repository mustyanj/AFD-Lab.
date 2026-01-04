clc;clear;close all;

% 首先创建并训练一个神经网络分类模型
load fisheriris
X = meas';
Y = dummyvar(categorical(species))';

% 创建神经网络
net = patternnet(5);  % 10个隐藏层神经元
net = train(net, X, Y);

% 使用神经网络SHAP分析
feature_names = {'SepalLength', 'SepalWidth', 'PetalLength', 'PetalWidth'};
class_names = {'setosa', 'versicolor', 'virginica'};

% 选择背景数据（减少计算量）
background_idx = randperm(size(X,2), 50);
background_data = X(:, background_idx);

% 计算SHAP值
C1 = 1:10;
C2 = 51:60;
C3 = 101:110;
test_samples = [C1, C2, C3];  % 只分析前20个样本以减少计算时间
shap_values_nn = fastSHAP_NeuralNet(net, X(:, test_samples), background_data, ...
    'num_samples', 500, 'batch_size', 25);

% 可视化结果
plotNeuralNetSHAP(shap_values_nn, X(:, test_samples), feature_names, class_names, net);

% 输出特征重要性排序
MeanShap = mean(abs(shap_values_nn), 1);
MeanShap = MeanShap(1, :, :);
MeanShap = squeeze(MeanShap); 
EachBiomarkerScore = MeanShap.'; % 行是类，列是特征
for i=1:size(EachBiomarkerScore,1)
 [v, Idx] = sort(EachBiomarkerScore(i,:),'descend');
 Biomarker.Index(i,:) = Idx;
 Biomarker.Score(i,:) = v;
end
fprintf('\n=== 神经网络特征重要性排序 ===\n');
global_importance = squeeze(mean(mean(abs(shap_values_nn), 1), 3));
[sorted_importance, sort_idx] = sort(global_importance, 'descend');

for i = 1:length(feature_names)
    fprintf('%d. %s: %.4f\n', i, feature_names{sort_idx(i)}, sorted_importance(i));
end

%%
% 1. 基本影响图
plotSHAPImpactOnOutput(shap_values_nn, X, feature_names, class_names, 1:5);

% 2. 汇总影响图
plotAggregatedSHAPImpact(shap_values_nn, X, feature_names, class_names);

% 3. 交互式影响图（如果样本数不多）
if size(shap_values_nn, 1) <= 100
    plotInteractiveSHAPImpact(shap_values_nn, X, Y, feature_names, class_names);
end




