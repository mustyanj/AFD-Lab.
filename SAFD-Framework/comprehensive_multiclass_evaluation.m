function Output = comprehensive_multiclass_evaluation(Mdl, X_test, Y_test, class_labels,verbose)
    % 多分类问题的全面评估
    % 预测
    [Y_pred, scores] = predict(Mdl, X_test);

    % 确保数据类型一致
if iscell(Y_pred)
    % 如果预测结果是cell数组（TreeBagger常见）
    Y_test_pred0 = Y_pred;
    for i=1:numel(Y_test_pred0)
        Y_test_pred1 = Y_pred{i,1};
        Y_test_pred2 = str2double(Y_test_pred1);
        Y_test_pred3(i,1) = Y_test_pred2;
    end
    Y_pred = Y_test_pred3;
end

if isnumeric(Y_pred) && iscategorical(Y_test)
    % 如果预测是数值但标签是类别
    Y_pred = categorical(Y_pred);
elseif iscategorical(Y_pred) && isnumeric(Y_test)
    % 如果预测是类别但标签是数值
    Y_pred = double(string(Y_pred));
end
    
    % 基础指标
    accuracy = sum(Y_pred == Y_test) / length(Y_test);
    
    % 计算TP, FP, FN, TN
    metrics = multiclass_metrics_detailed(Y_test, Y_pred, class_labels);
    
    % 计算各项指标
    [precision_per_class, macro_precision, micro_precision] = ...
        calculate_precision(metrics.TP, metrics.FP, metrics.FN, metrics.TN);
    
    [sensitivity_per_class, macro_sensitivity, micro_sensitivity] = ...
        calculate_sensitivity(metrics.TP, metrics.FP, metrics.FN, metrics.TN);
    
    [specificity_per_class, macro_specificity, micro_specificity] = ...
        calculate_specificity(metrics.TP, metrics.FP, metrics.FN, metrics.TN);
    
    [f1_per_class, macro_f1, micro_f1] = ...
        calculate_f1(precision_per_class, sensitivity_per_class, ...
                    metrics.TP, metrics.FP, metrics.FN);
    
    % 计算AUC
    [auc_ovr, auc_ovo, macro_auc_ovr, macro_auc_ovo] = ...
        calculate_multiclass_auc(Y_test, scores, class_labels,verbose);
    
    % 显示结果
    if verbose
    display_results(accuracy, precision_per_class, sensitivity_per_class, ...
                   specificity_per_class, f1_per_class, auc_ovr, ...
                   macro_precision, macro_sensitivity, macro_specificity, ...
                   macro_f1, macro_auc_ovr, class_labels);
    end
    % 输出结果
    Output.PRE = macro_precision;
    Output.SEN = macro_sensitivity;
    Output.SPE = macro_specificity;
    Output.F1 = macro_f1;
    Output.AUC = macro_auc_ovr;
end
%% ----------   Function 1   ----------   
function display_results(accuracy, precision, sensitivity, specificity, ...
                        f1, auc_ovr, macro_precision, macro_sensitivity, ...
                        macro_specificity, macro_f1, macro_auc, class_labels)
    
    fprintf('=== 多分类模型性能评估 ===\n\n');
    fprintf('总体准确度: %.4f (%.2f%%)\n\n', accuracy, accuracy*100);
    
    fprintf('%-8s %-12s %-12s %-12s %-12s %-12s\n', ...
        '类别', '精确度', '敏感性', '特异性', 'F1分数', 'AUC(OVR)');
    fprintf('%-8s %-12s %-12s %-12s %-12s %-12s\n', ...
        '------', '----------', '----------', '----------', '----------', '----------');
    
    for i = 1:length(class_labels)
        fprintf('%-8d %-12.4f %-12.4f %-12.4f %-12.4f %-12.4f\n', ...
            class_labels(i), precision(i), sensitivity(i), ...
            specificity(i), f1(i), auc_ovr(i));
    end
    
    fprintf('\n=== 宏平均指标 ===\n');
    fprintf('宏平均精确度: %.4f\n', macro_precision);
    fprintf('宏平均敏感性: %.4f\n', macro_sensitivity);
    fprintf('宏平均特异性: %.4f\n', macro_specificity);
    fprintf('宏平均F1分数: %.4f\n', macro_f1);
    fprintf('宏平均AUC(OVR): %.4f\n', macro_auc);
    
    % 绘制性能对比图
    figure('Position', [200, 200, 1000, 600]);
    
    metrics_matrix = [precision; sensitivity; specificity; f1; auc_ovr]';
    subplot(1,2,1);
    bar(metrics_matrix);
    xlabel('类别');
    ylabel('分数');
    title('各类别性能指标对比');
    legend('精确度', '敏感性', '特异性', 'F1分数', 'AUC', 'Location', 'best');
    grid on;
    
    % 宏平均指标对比
    subplot(1,2,2);
    macro_metrics = [macro_precision, macro_sensitivity, macro_specificity, macro_f1, macro_auc];
    bar(macro_metrics);
    xlabel('指标类型');
    ylabel('分数');
    title('宏平均性能指标');
    set(gca, 'XTickLabel', {'精确度', '敏感性', '特异性', 'F1', 'AUC'});
    grid on;
    ylim([0, 1]);
end

%% 精确度 (Precision)
function [precision_per_class, macro_precision, micro_precision] = ...
    calculate_precision(TP, FP, FN, TN)
    
    num_classes = length(TP);
    precision_per_class = zeros(1, num_classes);
    
    for i = 1:num_classes
        if (TP(i) + FP(i)) > 0
            precision_per_class(i) = TP(i) / (TP(i) + FP(i));
        else
            precision_per_class(i) = 0;
        end
    end
    
    % 宏平均精确度
    macro_precision = mean(precision_per_class);
    
    % 微平均精确度
    total_TP = sum(TP);
    total_FP = sum(FP);
    micro_precision = total_TP / (total_TP + total_FP);
end
%% 敏感性/召回率 (Sensitivity/Recall)
function [sensitivity_per_class, macro_sensitivity, micro_sensitivity] = ...
    calculate_sensitivity(TP, FP, FN, TN)
    
    num_classes = length(TP);
    sensitivity_per_class = zeros(1, num_classes);
    
    for i = 1:num_classes
        if (TP(i) + FN(i)) > 0
            sensitivity_per_class(i) = TP(i) / (TP(i) + FN(i));
        else
            sensitivity_per_class(i) = 0;
        end
    end
    
    % 宏平均敏感性
    macro_sensitivity = mean(sensitivity_per_class);
    
    % 微平均敏感性
    total_TP = sum(TP);
    total_FN = sum(FN);
    micro_sensitivity = total_TP / (total_TP + total_FN);
end
%% 特异性 (Specificity)
function [specificity_per_class, macro_specificity, micro_specificity] = ...
    calculate_specificity(TP, FP, FN, TN)
    
    num_classes = length(TP);
    specificity_per_class = zeros(1, num_classes);
    
    for i = 1:num_classes
        if (TN(i) + FP(i)) > 0
            specificity_per_class(i) = TN(i) / (TN(i) + FP(i));
        else
            specificity_per_class(i) = 0;
        end
    end
    
    % 宏平均特异性
    macro_specificity = mean(specificity_per_class);
    
    % 微平均特异性
    total_TN = sum(TN);
    total_FP = sum(FP);
    micro_specificity = total_TN / (total_TN + total_FP);
end
%% F1
function [f1_per_class, macro_f1, micro_f1] = ...
    calculate_f1(precision_per_class, sensitivity_per_class, TP, FP, FN)
    
    num_classes = length(precision_per_class);
    f1_per_class = zeros(1, num_classes);
    
    for i = 1:num_classes
        if (precision_per_class(i) + sensitivity_per_class(i)) > 0
            f1_per_class(i) = 2 * (precision_per_class(i) * sensitivity_per_class(i)) / ...
                (precision_per_class(i) + sensitivity_per_class(i));
        else
            f1_per_class(i) = 0;
        end
    end
    
    % 宏平均F1
    macro_f1 = mean(f1_per_class);
    
    % 微平均F1
    total_precision = sum(TP) / (sum(TP) + sum(FP));
    total_recall = sum(TP) / (sum(TP) + sum(FN));
    micro_f1 = 2 * (total_precision * total_recall) / (total_precision + total_recall);
end
%% 多分类AUC计算 - One-vs-Rest和One-vs-One方法
function [auc_ovr, auc_ovo, macro_auc_ovr, macro_auc_ovo] = ...
    calculate_multiclass_auc(Y_true, scores, class_labels,verbose)
% 多分类AUC计算 - One-vs-Rest和One-vs-One方法
    
    num_classes = length(class_labels);
    auc_ovr = zeros(1, num_classes);  % One-vs-Rest AUC
    auc_ovo = zeros(nchoosek(num_classes, 2), 1);  % One-vs-One AUC
    
    if verbose
    % One-vs-Rest AUC
    figure('Position', [100, 100, 800, 600]);
    subplot(2,1,1);
    hold on;
    
    for i = 1:num_classes
        % 创建二分类标签
        binary_labels = double(Y_true == class_labels(i));
        
        % 计算AUC
        [X, Y, ~, auc_val] = perfcurve(binary_labels, scores(:, i), 1);
        auc_ovr(i) = auc_val;
        
        % 绘制ROC曲线
        plot(X, Y, 'LineWidth', 1.5, 'DisplayName', ...
            sprintf('Class %d (AUC=%.3f)', class_labels(i), auc_val));
    end
    
    plot([0 1], [0 1], 'k--', 'DisplayName', 'Random');
    xlabel('False Positive Rate');
    ylabel('True Positive Rate');
    title('One-vs-Rest ROC Curves');
    legend('show', 'Location', 'southeast');
    grid on;
    
    % One-vs-One AUC
    subplot(2,1,2);
    hold on;
    k = 1;
    
    for i = 1:num_classes
        for j = i+1:num_classes
            % 选择两个类别的样本
            idx = ismember(Y_true, [class_labels(i), class_labels(j)]);
            binary_scores = scores(idx, i);
            binary_labels = double(Y_true(idx) == class_labels(i));
            
            % 计算AUC
            [X, Y, ~, auc_val] = perfcurve(binary_labels, binary_scores, 1);
            auc_ovo(k) = auc_val;
            
            plot(X, Y, 'LineWidth', 1, 'DisplayName', ...
                sprintf('Class %d vs %d (AUC=%.3f)', class_labels(i), class_labels(j), auc_val));
            k = k + 1;
        end
    end
    
    plot([0 1], [0 1], 'k--', 'DisplayName', 'Random');
    xlabel('False Positive Rate');
    ylabel('True Positive Rate');
    title('One-vs-One ROC Curves');
    legend('show', 'Location', 'southeast');
    grid on;
    else
        for i = 1:num_classes
        % 创建二分类标签
        binary_labels = double(Y_true == class_labels(i));
        
        % 计算AUC
        [X, Y, ~, auc_val] = perfcurve(binary_labels, scores(:, i), 1);
        auc_ovr(i) = auc_val;
        end
        k = 1;
    
    for i = 1:num_classes
        for j = i+1:num_classes
            % 选择两个类别的样本
            idx = ismember(Y_true, [class_labels(i), class_labels(j)]);
            binary_scores = scores(idx, i);
            binary_labels = double(Y_true(idx) == class_labels(i));
            
            % 计算AUC
            [X, Y, ~, auc_val] = perfcurve(binary_labels, binary_scores, 1);
            auc_ovo(k) = auc_val;
            k = k + 1;
        end
    end

    end
    % 计算宏平均AUC
    macro_auc_ovr = mean(auc_ovr);
    macro_auc_ovo = mean(auc_ovo);
end
%%
function [metrics] = multiclass_metrics_detailed(Y_true, Y_pred, class_labels)
% 多分类详细性能指标计算
    
    num_classes = length(class_labels);
    C = confusionmat(Y_true, Y_pred);
    
    % 初始化指标存储
    TP = zeros(1, num_classes);
    FP = zeros(1, num_classes);
    FN = zeros(1, num_classes);
    TN = zeros(1, num_classes);
    
    % 计算每个类别的TP, FP, FN, TN
    for i = 1:num_classes
        TP(i) = C(i, i);  % 对角线元素
        FP(i) = sum(C(:, i)) - TP(i);  % 列和减去TP
        FN(i) = sum(C(i, :)) - TP(i);  % 行和减去TP
        TN(i) = sum(C(:)) - TP(i) - FP(i) - FN(i);  % 总数减去其他
    end
    
    metrics.TP = TP;
    metrics.FP = FP;
    metrics.FN = FN;
    metrics.TN = TN;
    metrics.ConfusionMatrix = C;
end