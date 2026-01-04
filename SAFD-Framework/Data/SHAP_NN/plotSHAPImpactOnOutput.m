function plotSHAPImpactOnOutput(shap_values, X, feature_names, class_names, sample_indices)
% 绘制SHAP值对模型输出的影响图
% 这个图展示每个特征如何将预测从基线值推向最终输出值

    if nargin < 5
        sample_indices = 1:min(10, size(shap_values,1)); % 默认显示前10个样本
    end
    
    num_samples = length(sample_indices);
    num_features = length(feature_names);
    num_classes = length(class_names);
    
    % 选择要展示的类别（通常选择预测概率最高的类别）
    figure('Position', [100, 100, 1400, 800]);
    
    for class_idx = 1:min(2, num_classes) % 最多显示2个类别
        subplot(1, min(2, num_classes), class_idx);
        
        for sample_num = 1:num_samples
            sample_idx = sample_indices(sample_num);
            
            % 获取该样本对该类别的SHAP值
            sample_shap = squeeze(shap_values(sample_idx, :, class_idx));
            
            % 计算基线值和最终预测值
            base_value = 0; % SHAP的基线通常是0（相对于平均预测的偏移）
            final_prediction = base_value + sum(sample_shap);
            
            % 按SHAP值大小排序特征
            [sorted_shap, sort_idx] = sort(sample_shap, 'descend');
            sorted_features = feature_names(sort_idx);
            
            % 计算累积和（用于绘制瀑布图）
            cumulative = cumsum([base_value, sorted_shap]);
            
            % 绘制瀑布图
            hold on;
            
            % 绘制条柱
            for i = 1:num_features
                color = 'r'; % 正贡献用红色
                if sorted_shap(i) < 0
                    color = 'b'; % 负贡献用蓝色
                end
                
                % 绘制每个特征的贡献条柱
                barh(sample_num + (i-1)*0.1, sorted_shap(i), 0.08, ...
                     'FaceColor', color, 'EdgeColor', 'k');
                
                % 标注特征名称和值
                if abs(sorted_shap(i)) > 0.01 % 只标注重要贡献
                    text_x = cumulative(i) + sorted_shap(i)/2;
                    text(text_x, sample_num + (i-1)*0.1, ...
                         sprintf('%s\n%.3f', sorted_features{i}, sorted_shap(i)), ...
                         'HorizontalAlignment', 'center', 'FontSize', 7, ...
                         'VerticalAlignment', 'middle');
                end
            end
            
            % 绘制基线参考线
            plot([base_value, base_value], [sample_num-0.2, sample_num+num_features*0.1], ...
                 'k--', 'LineWidth', 1);
            
            % 标注基线值
            text(base_value, sample_num-0.3, sprintf('基线\n%.3f', base_value), ...
                 'HorizontalAlignment', 'center', 'FontSize', 8, 'FontWeight', 'bold');
            
            % 绘制最终预测值线
            plot([final_prediction, final_prediction], [sample_num-0.2, sample_num+num_features*0.1], ...
                 'g-', 'LineWidth', 2);
            
            % 标注最终预测值
            text(final_prediction, sample_num-0.3, sprintf('最终\n%.3f', final_prediction), ...
                 'HorizontalAlignment', 'center', 'FontSize', 8, 'FontWeight', 'bold', ...
                 'Color', 'g');
            
            % 绘制累积线
            plot(cumulative, sample_num + ((0:num_features)-0.5)*0.1, 'k-o', ...
                 'MarkerSize', 3, 'LineWidth', 1);
            
            % 样本标识
            text(-0.1, sample_num, sprintf('样本%d', sample_idx), ...
                 'HorizontalAlignment', 'right', 'FontSize', 9, 'FontWeight', 'bold');
        end
        
        % 图表美化
        xlabel('SHAP值贡献');
        ylabel('样本');
        title(sprintf('类别 "%s" 的SHAP影响分析', class_names{class_idx}), 'FontSize', 12);
        grid on;
        
        % 创建图例
        legend_elements = [
            fill(NaN, NaN, 'r'),  % 正贡献
            fill(NaN, NaN, 'b'),  % 负贡献  
            plot(NaN, NaN, 'k--'), % 基线
            plot(NaN, NaN, 'g-')   % 最终预测
        ];
        legend(legend_elements, {'正贡献', '负贡献', '基线值', '最终预测'}, ...
               'Location', 'best');
    end
    
    sgtitle('SHAP值对模型输出的影响分析', 'FontSize', 14, 'FontWeight', 'bold');
end