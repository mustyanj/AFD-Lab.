function Output = SAFD_Framework(train_data, TestData, para)
%% %%%%%%%%%%%%%%%%%  Round AFD Algorithm  %%%%%%%%%%%%%%
% 参数
labelname = para.Label;
NumFea = para.NumFea;
Verbose = para.Verbose;
SAFDFittingDegree = para.SAFDFittingDegree;
SAFDFittingError = 1-SAFDFittingDegree;
para.SAFDFittingError = SAFDFittingError;
tic;
% 训练
[ACC_Train, Coef, Feature, An, Iter]=Training_AFD(train_data, para);
timecost_training= toc;
%% %%%%%%%%%%%%%%%%%  Predict Algorithm  %%%%%%%%%%%%%%
% 参数
test_data = TestData;
para.Coef = Coef;
para.Feature = Feature;
para.LabelName = labelname;
% 预测
tic;
[ACC_Test, ConfusionMatrix, Score]=Predicting_AFD(test_data, para);
timecost_test= toc;
% 评价指标
[macro_results, class_results] = multiclass_metrics_for_SAFD(ConfusionMatrix, Verbose);
[XN, YN] = size(Score);
Score = 1./Score;
%
for i=1:XN
    Score(i, :) = Score(i, :)./max(Score(i, :));
end
auc_results = calculate_auc_for_SAFD(test_data(:,end), Score, Verbose);
% 生物标志物筛选结果
[xn, yn] = size(test_data);
t = linspace(0,2*pi,yn);
t = t(1:end-1);
for i=1:numel(An)
    Coef_Total = Coef{1,i};
    An_Total = An{1,i};
    %% 得到An后，还要用n-best校准
    
    an = An_Total;
    r= abs(an);
    theta = angle(an); 
    theta(theta<0) = theta(theta<0)+2*pi;
    % 将重复的标志物提取出来
    unique_values = unique(theta);
    % 找出每个元素的定位
    for j = 1:length(unique_values)
        value = unique_values(j);
        positions = find(theta == value);
        % 找出标志物的索引
        [~, idx] = min(abs(value-t));
        Indx(i,j) = idx;
        % 找出标志物对应的能量值
        Sore(i,j) = sum(abs(Coef_Total(1,positions)));
    end
end
% 最终筛选结果
Indx = Indx(:, 2:NumFea+1);
Sore = Sore(:, 2:NumFea+1);
%% 输出
if Verbose
disp(['模型准确率：' num2str(ACC_Train), '； 预测准确率：' num2str(ACC_Test)]);
disp(['训练时间：' num2str(timecost_training), '； 预测时间：' num2str(timecost_test)]);
end
% 标志物的输出
Output.Feature_Function_Library = Feature;
Output.Feature_Coefficient_Library = Coef;
Output.An = An;
Output.Biomarke_Indx = Indx;
Output.Biomarke_Sore = Sore;
% 模型评价指标的输出
Output.PRE = macro_results.macro_precision;
Output.SEN = macro_results.macro_sensitivity;
Output.SPE = macro_results.macro_specificity;
Output.F1 = macro_results.macro_f1;
Output.AUC = auc_results.macro_auc;
Output.ACC_CV = ACC_Train;
Output.ACC_Test = ACC_Test;
Output.Time_Train = timecost_training;
Output.Time_Test = timecost_test;
Output.Train_Iteration = Iter;
% 其他输出
Output.ConfusionMatrix = ConfusionMatrix;
% 混淆矩阵
if Verbose
    Plot_ConfusionMatrix(ConfusionMatrix, labelname);
end
end
%% Learning process
function [TrainError, Coef, Feature, An, Iter]=Training_AFD(Train_Data, para)
    % 原始参数
    Initial_Step = para.InitialStep;
    Level = para.CircleNum;
    SAFDFittingError = para.SAFDFittingError;
    TrainAccuracy = para.TrainAccuracy;
    MaxIter = para.MaxIter;
    % AFD模型训练
    TrainAFD=Training_AFD_Cal(Train_Data, Initial_Step, Level, SAFDFittingError, TrainAccuracy, MaxIter);
    [TrainError, Coef, Feature, An, Iter]=TrainAFD.trained_by_AFD(TrainAFD);
end
%% Prediction process
function [True_Rate, ConfusionMatrix, Score]=Predicting_AFD(Test_Data, para)
    % 原始参数
    TestData = Test_Data(:, 1:end-1);
    label_matrix = Test_Data(:, end);
    Coef = para.Coef;
    Feature = para.Feature;
    LabelName = para.LabelName;
    %Predict_Method = para.Predict_Method;
    % AFD模型预测
    PredictAFD=Predicting_AFD_Cal(Coef, Feature, TestData, label_matrix, LabelName);
    [True_Rate, ConfusionMatrix, Score]=PredictAFD.predicted_by_AFD(PredictAFD);
end
%% Metries
function [macro_results, class_results] = multiclass_metrics_for_SAFD(CM, Verbose)
    % 从混淆矩阵计算多分类指标
    % 输入:
    %   CM - C×C混淆矩阵，CM(i,j): 真实类别i预测为类别j的样本数
    % 输出:
    %   macro_results - 结构体包含所有宏平均指标
    %   class_results - 每个类别的详细指标
    
    [n_classes, ~] = size(CM);
    
    % 初始化存储每个类别指标的数组
    precision_per_class = zeros(n_classes, 1);
    recall_per_class = zeros(n_classes, 1);
    specificity_per_class = zeros(n_classes, 1);
    f1_per_class = zeros(n_classes, 1);
    
    % 计算每个类别的指标
    for i = 1:n_classes
        % 真正例 (TP)
        TP = CM(i, i);
        
        % 假正例 (FP) - 预测为i但不是i的
        FP = sum(CM(:, i)) - TP;
        
        % 假负例 (FN) - 真实为i但预测不是i的
        FN = sum(CM(i, :)) - TP;
        
        % 真负例 (TN) - 既不是i也没有预测为i的
        TN = sum(sum(CM)) - TP - FP - FN;
        
        % 计算各项指标（避免除0）
        if (TP + FP) > 0
            precision_per_class(i) = TP / (TP + FP);
        else
            precision_per_class(i) = 0;
        end
        
        if (TP + FN) > 0
            recall_per_class(i) = TP / (TP + FN);
        else
            recall_per_class(i) = 0;
        end
        
        if (TN + FP) > 0
            specificity_per_class(i) = TN / (TN + FP);
        else
            specificity_per_class(i) = 0;
        end
        
        if (precision_per_class(i) + recall_per_class(i)) > 0
            f1_per_class(i) = 2 * (precision_per_class(i) * recall_per_class(i)) / ...
                              (precision_per_class(i) + recall_per_class(i));
        else
            f1_per_class(i) = 0;
        end
    end
    
    % 计算宏平均（简单平均）
    macro_precision = mean(precision_per_class);
    macro_recall = mean(recall_per_class);
    macro_specificity = mean(specificity_per_class);
    macro_f1 = mean(f1_per_class);
    
    % 计算加权平均（考虑每个类别的样本量）
    class_counts = sum(CM, 2);  % 每个类别的真实样本数
    total_samples = sum(class_counts);
    
    weighted_precision = sum(precision_per_class .* class_counts) / total_samples;
    weighted_recall = sum(recall_per_class .* class_counts) / total_samples;
    weighted_f1 = sum(f1_per_class .* class_counts) / total_samples;
    
    % 存储宏平均结果
    macro_results.macro_precision = macro_precision;
    macro_results.macro_recall = macro_recall;
    macro_results.macro_sensitivity = macro_recall;  % 敏感性就是召回率
    macro_results.macro_specificity = macro_specificity;
    macro_results.macro_f1 = macro_f1;
    macro_results.weighted_precision = weighted_precision;
    macro_results.weighted_recall = weighted_recall;
    macro_results.weighted_f1 = weighted_f1;
    
    % 存储每个类别的结果
    class_results.precision = precision_per_class;
    class_results.recall = recall_per_class;
    class_results.specificity = specificity_per_class;
    class_results.f1 = f1_per_class;
    
    % 计算并显示总体准确率
    overall_accuracy = sum(diag(CM)) / sum(CM(:));
    if Verbose
    fprintf('总体准确率: %.4f\n', overall_accuracy);
    fprintf('宏精确度: %.4f\n', macro_precision);
    fprintf('宏敏感性: %.4f\n', macro_recall);
    fprintf('宏特异性: %.4f\n', macro_specificity);
    fprintf('宏F1分数: %.4f\n', macro_f1);
    fprintf('加权F1分数: %.4f\n', weighted_f1);
    
    % 显示每个类别的指标
    fprintf('\n===== 每个类别的指标 =====\n');
    for i = 1:n_classes
        fprintf('类别 %d: 精确度=%.4f, 召回率=%.4f, 特异性=%.4f, F1=%.4f\n', ...
            i, precision_per_class(i), recall_per_class(i), ...
            specificity_per_class(i), f1_per_class(i));
    end
    
    % 可视化混淆矩阵（可选）
    figure('Position', [100, 100, 800, 600]);
    imagesc(CM);
    colorbar;
    title('混淆矩阵');
    xlabel('预测类别');
    ylabel('真实类别');
    
    % 在单元格中显示数值
    for i = 1:n_classes
        for j = 1:n_classes
            text(j, i, num2str(CM(i, j)), ...
                'HorizontalAlignment', 'center', ...
                'VerticalAlignment', 'middle', ...
                'Color', 'white');
        end
    end
    end
end

% ============================================
% 如果需要计算AUC（需要预测概率）
% ============================================
function auc_results = calculate_auc_for_SAFD(true_labels, predicted_probabilities, Verbose)
    % 计算多分类AUC（一对多方法）
    % 输入:
    %   true_labels - 真实标签（1,2,3,...）
    %   predicted_probabilities - N×C矩阵，每行是一个样本，每列是对应类别的预测概率
    %
    % 输出:
    %   auc_results - 包含每个类别AUC和宏平均AUC的结构体
    
    [n_samples, n_classes] = size(predicted_probabilities);
    
    % 确保真实标签是列向量
    if size(true_labels, 1) == 1
        true_labels = true_labels';
    end
    
    % 初始化存储AUC的数组
    auc_per_class = zeros(n_classes, 1);
    
    % 对每个类别计算一对多的AUC
    for i = 1:n_classes
        % 为当前类别创建二分类标签
        binary_labels = (true_labels == i);
        
        % 获取当前类别的预测概率
        class_probs = predicted_probabilities(:, i);
        
        % 使用perfcurve计算AUC
        [X, Y, ~, AUC] = perfcurve(binary_labels, class_probs, true);
        
        auc_per_class(i) = AUC;
        
        % 可选：绘制ROC曲线
        if Verbose
        figure;
        plot(X, Y, 'b-', 'LineWidth', 2);
        xlabel('假正率');
        ylabel('真正率');
        title(sprintf('类别 %d 的ROC曲线 (AUC = %.4f)', i, AUC));
        grid on;
        end
    end
    
    % 计算宏平均AUC
    macro_auc = mean(auc_per_class);
    
    % 返回结果
    auc_results.auc_per_class = auc_per_class;
    auc_results.macro_auc = macro_auc;
    auc_results.weighted_auc = sum(auc_per_class .* histcounts(true_labels, 1:n_classes+1)') / n_samples;
    if Verbose
    fprintf('宏平均AUC: %.4f\n', macro_auc);
    fprintf('加权平均AUC: %.4f\n', auc_results.weighted_auc);
    fprintf('\n每个类别的AUC:\n');
    for i = 1:n_classes
        fprintf('类别 %d: AUC = %.4f\n', i, auc_per_class(i));
    end
    end
end

%%
%{
function Plot_ConfusionMatrix(confusion_matrix, label)
% 计算准确率
total_samples = sum(confusion_matrix(:));
correct_predictions = sum(diag(confusion_matrix));
accuracy = correct_predictions / total_samples;

% 将混淆矩阵中的数值替换为准确率
accuracy_matrix = (confusion_matrix ./ sum(confusion_matrix, 2)); % 转换为百分比

% 绘制混淆矩阵图
figure;
imagesc(accuracy_matrix);
colorbar;
colormap("sky");               % 混淆矩阵的颜色系

% 在图中显示准确率
textStrings = num2str(accuracy_matrix(:), '%.2f');
textStrings = strtrim(cellstr(textStrings));
[x, y] = meshgrid(1:size(accuracy_matrix, 1));
hStrings = text(x(:), y(:), textStrings(:), 'HorizontalAlignment', 'center');
midValue = mean(get(gca, 'CLim'));
textColors = repmat(accuracy_matrix(:) > midValue, 1, 3);
set(hStrings, {'Color'}, num2cell(textColors, 2));

% 设置坐标轴标签
set(gca, 'XTick', 1:size(accuracy_matrix, 1), 'XTickLabel', label, ...
    'YTick', 1:size(accuracy_matrix, 1), 'YTickLabel', label,...
    'TickLength', [0 0]);
end
%}
function Plot_ConfusionMatrix(confusion_matrix, label)
% 计算准确率
total_samples = sum(confusion_matrix(:));
correct_predictions = sum(diag(confusion_matrix));
accuracy = correct_predictions / total_samples;

% 将混淆矩阵中的数值替换为准确率
accuracy_matrix = (confusion_matrix ./ sum(confusion_matrix, 2)); % 转换为百分比

% 绘制混淆矩阵图
figure;
imagesc(accuracy_matrix);
%{
% 创建从白色到绿色的颜色映射
green_gradient = [linspace(1,0,256)' linspace(1,0.5,256)' linspace(1,0,256)'];
colormap(green_gradient);
%}
% 添加颜色条
cb = colorbar;

% 指定目标绿色 [104,187,54]（RGB值，范围0-255）
target_green = [104, 187, 54] / 255; % 转换为MATLAB的0-1范围

% 创建从白色到目标绿色的颜色映射（256级渐变）
green_gradient = zeros(256, 3);
for i = 1:256
    % 白色 [1,1,1] 渐变到 target_green
    green_gradient(i, :) = [1, 1, 1] * (1 - (i-1)/255) + target_green * ((i-1)/255);
end
colormap(green_gradient);  % 应用自定义颜色映射

% 在图中显示准确率
textStrings = num2str(accuracy_matrix(:), '%.2f');
textStrings = strtrim(cellstr(textStrings));
[x, y] = meshgrid(1:size(accuracy_matrix, 1));
hStrings = text(x(:), y(:), textStrings(:), 'HorizontalAlignment', 'center', 'Color', 'k');
% 设置文本颜色为黑色，字体为Times New Roman
set(hStrings, 'Color', 'k', 'FontName', 'Times New Roman', 'FontSize', 10);
% 设置坐标轴标签和字体
ax = gca;
set(ax, 'XTick', 1:size(accuracy_matrix, 1), 'XTickLabel', label, ...
    'YTick', 1:size(accuracy_matrix, 1), 'YTickLabel', label, ...
    'TickLength', [0 0], 'FontName', 'Times New Roman');

% 设置标题和标签
%title('Confusion Matrix (Row Normalized)', 'FontName', 'Times New Roman', 'FontSize', 12);
xlabel('Predicted Label', 'FontName', 'Times New Roman', 'FontSize', 11);
ylabel('True Label', 'FontName', 'Times New Roman', 'FontSize', 11);

% 设置颜色条字体
set(cb, 'FontName', 'Times New Roman');
end
