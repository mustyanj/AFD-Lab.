function plotInteractiveSHAPImpact(shap_values, X, Y, feature_names, class_names)
% 绘制交互式SHAP影响图，可以查看不同样本的详细影响
    
    figure('Position', [100, 100, 1500, 800]);
    
    % 选择第一个类别进行分析
    class_idx = 1;
    class_shap = shap_values(:,:,class_idx);
    
    % 计算每个样本的预测强度（SHAP绝对值之和）
    prediction_strength = sum(abs(class_shap), 2);
    
    % 按预测强度排序样本
    [~, strength_sort] = sort(prediction_strength, 'descend');
    
    % 选择前20个最具代表性的样本
    display_samples = strength_sort(1:min(20, length(strength_sort)));
    
    % 创建热图显示所有样本的特征影响
    subplot(2, 3, [1, 2, 4, 5]);
    
    % 准备数据：样本×特征的热图数据
    heatmap_data = class_shap(display_samples, :);
    
    % 按特征重要性排序
    feature_importance = mean(abs(heatmap_data), 1);
    [~, feat_sort] = sort(feature_importance, 'descend');
    heatmap_data_sorted = heatmap_data(:, feat_sort);
    feature_names_sorted = feature_names(feat_sort);
    
    imagesc(heatmap_data_sorted);
    colorbar;
    
    % 设置坐标轴
    set(gca, 'XTick', 1:length(feature_names_sorted), ...
             'XTickLabel', feature_names_sorted, ...
             'XTickLabelRotation', 45);
    set(gca, 'YTick', 1:length(display_samples), ...
             'YTickLabel', arrayfun(@(x) sprintf('样本%d', x), display_samples, 'UniformOutput', false));
    
    xlabel('特征');
    ylabel('样本');
    title(sprintf('类别 "%s" 的SHAP值热图\n(红色:正影响, 蓝色:负影响)', class_names{class_idx}));
    
    % 添加样本选择交互功能
    subplot(2, 3, 3);
    text(0.1, 0.9, '点击左侧热图中的样本', 'FontSize', 12, 'FontWeight', 'bold');
    text(0.1, 0.8, '查看该样本的详细影响', 'FontSize', 12);
    text(0.1, 0.7, '分析模式:', 'FontSize', 11, 'FontWeight', 'bold');
    text(0.1, 0.65, '- 红色条: 推动预测上升', 'Color', 'r', 'FontSize', 10);
    text(0.1, 0.6, '- 蓝色条: 拉低预测下降', 'Color', 'b', 'FontSize', 10);
    text(0.1, 0.55, '- 绿色线: 最终预测值', 'Color', 'g', 'FontSize', 10);
    text(0.1, 0.5, '- 黑色虚线: 基线值', 'Color', 'k', 'FontSize', 10);
    axis off;
    
    % 为选中的样本预留详细视图区域
    subplot(2, 3, 6);
    initial_text = text(0.5, 0.5, '点击热图选择样本查看详情', ...
                       'HorizontalAlignment', 'center', 'FontSize', 12, ...
                       'FontWeight', 'bold');
    axis off;
    
    % 设置点击回调函数
    set(gcf, 'WindowButtonDownFcn', @clickCallback);
    
    function clickCallback(~, ~)
        % 获取点击位置
        pt = get(gca, 'CurrentPoint');
        x = round(pt(1,1));
        y = round(pt(1,2));
        
        % 检查是否点击在热图范围内
        if x >= 1 && x <= size(heatmap_data_sorted, 2) && ...
           y >= 1 && y <= size(heatmap_data_sorted, 1)
            
            % 获取选中的样本索引
            selected_sample_idx = display_samples(y);
            selected_feature_idx = feat_sort(x);
            
            % 更新详细视图
            subplot(2, 3, 6);
            cla;
            
            % 绘制选中样本的详细影响图
            sample_shap = squeeze(shap_values(selected_sample_idx, :, class_idx));
            base_value = 0;
            final_pred = base_value + sum(sample_shap);
            
            % 按SHAP值排序
            [sorted_shap, sort_idx] = sort(sample_shap, 'descend');
            sorted_features = feature_names(sort_idx);
            
            % 绘制瀑布图
            hold on;
            
            % 绘制基线
            plot([base_value, base_value], [0, length(sorted_features)+1], 'k--', 'LineWidth', 2);
            
            % 绘制每个特征的贡献
            current_value = base_value;
            for i = 1:length(sorted_shap)
                color = 'r';
                if sorted_shap(i) < 0
                    color = 'b';
                end
                
                % 绘制特征贡献条
                plot([current_value, current_value + sorted_shap(i)], [i, i], ...
                     color, 'LineWidth', 8);
                
                % 标注特征和值
                text((current_value + current_value + sorted_shap(i))/2, i + 0.2, ...
                     sprintf('%s\n%.3f', sorted_features{i}, sorted_shap(i)), ...
                     'HorizontalAlignment', 'center', 'FontSize', 9, ...
                     'FontWeight', 'bold');
                
                current_value = current_value + sorted_shap(i);
            end
            
            % 绘制最终预测线
            plot([final_pred, final_pred], [0, length(sorted_features)+1], ...
                 'g-', 'LineWidth', 3);
            
            % 标注关键值
            text(base_value, 0.2, sprintf('基线: %.3f', base_value), ...
                 'HorizontalAlignment', 'center', 'BackgroundColor', 'white', ...
                 'FontWeight', 'bold');
            text(final_pred, 0.2, sprintf('最终: %.3f', final_pred), ...
                 'HorizontalAlignment', 'center', 'Color', 'g', ...
                 'BackgroundColor', 'white', 'FontWeight', 'bold');
            
            xlabel('预测值');
            ylabel('特征（按影响排序）');
            title(sprintf('样本%d的详细SHAP影响分解', selected_sample_idx));
            grid on;
            set(gca, 'YTick', 1:length(sorted_features), 'YTickLabel', sorted_features);
            
            % 高亮热图中的选中样本
            subplot(2, 3, [1, 2, 4, 5]);
            hold on;
            plot(x, y, 'ro', 'MarkerSize', 10, 'LineWidth', 2);
            hold off;
        end
    end
end