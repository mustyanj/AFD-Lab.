% 神经网络专用的SHAP可视化函数
function plotNeuralNetSHAP(shap_values, X, feature_names, class_names, net)
    % 计算全局特征重要性
    global_shap = squeeze(mean(mean(abs(shap_values), 1), 3));
    
    figure('Position', [100, 100, 1200, 800]);
    
    % 子图1: 全局特征重要性
    subplot(2, 3, 1);
    [sorted_imp, idx] = sort(global_shap, 'descend');
    barh(sorted_imp);
    set(gca, 'YTickLabel', feature_names(idx));
    xlabel('平均 |SHAP 值|');
    title('神经网络特征重要性排名');
    grid on;
    
    % 子图2: 每个类别的特征重要性
    subplot(2, 3, 2);
    class_importance = squeeze(mean(abs(shap_values), 1));
    imagesc(class_importance');
    set(gca, 'XTick', 1:length(feature_names), 'XTickLabel', feature_names);
    set(gca, 'YTick', 1:length(class_names), 'YTickLabel', class_names);
    colorbar;
    title('各类别特征重要性热图');
    xlabel('特征');
    ylabel('类别');
    
    % 子图3: SHAP依赖图示例
    subplot(2, 3, 3);
    most_important_feature = idx(1);
    scatter(X(most_important_feature, :), shap_values(:, most_important_feature, 1), 50, 'filled');
    xlabel(feature_names{most_important_feature});
    ylabel('SHAP 值 (类别1)');
    title(sprintf('%s的SHAP依赖图', feature_names{most_important_feature}));
    grid on;
    
    % 子图4: 各类别SHAP值分布
    subplot(2, 3, 4);
    boxData = [];
    groupData = [];
    for i = 1:length(class_names)
        class_data = abs(shap_values(:,:,i));
        boxData = [boxData; class_data(:)];
        groupData = [groupData; i*ones(numel(class_data), 1)];
    end
    boxplot(boxData, groupData, 'Labels', class_names);
    ylabel('|SHAP 值|');
    title('各类别SHAP值分布');
    grid on;
    
    % 子图5: 特征交互分析（最重要的两个特征）
    subplot(2, 3, 5);
    if length(feature_names) >= 2
        feat1 = idx(1); feat2 = idx(2);
        scatter(X(feat1, :), X(feat2, :), 50, shap_values(:, feat1, 1), 'filled');
        colorbar;
        xlabel(feature_names{feat1});
        ylabel(feature_names{feat2});
        title(sprintf('%s vs %s 交互', feature_names{feat1}, feature_names{feat2}));
    end
    
    % 子图6: 累积SHAP贡献
    subplot(2, 3, 6);
    cumulative_shap = zeros(size(shap_values, 1), length(class_names));
    for i = 1:length(class_names)
        cumulative_shap(:, i) = sum(shap_values(:, :, i), 2);
    end
    plot(cumulative_shap, 'LineWidth', 2);
    legend(class_names, 'Location', 'best');
    xlabel('样本索引');
    ylabel('累积SHAP值');
    title('各样本的累积SHAP贡献');
    grid on;
end