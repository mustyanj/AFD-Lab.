function plotAggregatedSHAPImpact(shap_values, X, feature_names, class_names)
% 绘制汇总的SHAP影响图，显示所有样本的平均影响模式
    
    figure('Position', [100, 100, 1200, 600]);
    
    num_classes = length(class_names);
    
    for class_idx = 1:num_classes
        subplot(1, num_classes, class_idx);
        
        % 计算该类别的平均SHAP值
        mean_shap = mean(shap_values(:,:,class_idx), 1);
        std_shap = std(shap_values(:,:,class_idx), 0, 1);
        
        % 按重要性排序
        [sorted_mean, sort_idx] = sort(mean_shap, 'descend');
        sorted_std = std_shap(sort_idx);
        sorted_features = feature_names(sort_idx);
        
        % 绘制平均影响条形图
        bars = barh(sorted_mean, 'FaceColor', 'flat');
        
        % 设置颜色（正值为红，负值为蓝）
        for i = 1:length(sorted_mean)
            if sorted_mean(i) >= 0
                bars.CData(i,:) = [1, 0.3, 0.3]; % 红色
            else
                bars.CData(i,:) = [0.3, 0.3, 1]; % 蓝色
            end
        end
        
        % 添加误差线
        hold on;
        for i = 1:length(sorted_mean)
            x_pos = sorted_mean(i);
            y_pos = i;
            
            % 绘制误差线
            plot([x_pos - sorted_std(i), x_pos + sorted_std(i)], [y_pos, y_pos], ...
                 'k-', 'LineWidth', 2);
            plot([x_pos - sorted_std(i), x_pos - sorted_std(i)], [y_pos-0.2, y_pos+0.2], ...
                 'k-', 'LineWidth', 1);
            plot([x_pos + sorted_std(i), x_pos + sorted_std(i)], [y_pos-0.2, y_pos+0.2], ...
                 'k-', 'LineWidth', 1);
            
            % 标注数值
            text(x_pos, y_pos + 0.3, sprintf('%.3f', sorted_mean(i)), ...
                 'HorizontalAlignment', 'center', 'FontSize', 9);
        end
        
        set(gca, 'YTick', 1:length(sorted_features), 'YTickLabel', sorted_features);
        xlabel('平均SHAP值');
        title(sprintf('类别 "%s" 的特征影响排名', class_names{class_idx}));
        grid on;
        
        % 添加零线参考
        xlim_range = xlim;
        plot([0, 0], [0, length(sorted_features)+1], 'k--', 'LineWidth', 1);
        
        % 添加解释文本
        text(0.05, 0.95, '正值推动预测↑', 'Units', 'normalized', ...
             'HorizontalAlignment', 'left', 'VerticalAlignment', 'top', ...
             'BackgroundColor', [1, 0.9, 0.9], 'FontSize', 10);
        text(0.05, 0.05, '负值拉低预测↓', 'Units', 'normalized', ...
             'HorizontalAlignment', 'left', 'VerticalAlignment', 'bottom', ...
             'BackgroundColor', [0.9, 0.9, 1], 'FontSize', 10);
    end
    
    sgtitle('SHAP值对模型输出的平均影响', 'FontSize', 14, 'FontWeight', 'bold');
end