function shap_values = fastSHAP_NeuralNet(net, X, background_data, varargin)
% 快速SHAP计算 for 神经网络
% 支持批处理提高效率

    p = inputParser;
    addOptional(p, 'num_samples', 1000, @isnumeric);
    addOptional(p, 'batch_size', 50, @isnumeric);
    parse(p, varargin{:});
    
    num_samples = p.Results.num_samples;
    batch_size = p.Results.batch_size;
    
    [m, n] = size(X);
    num_classes = size(net(background_data), 1);
    shap_values = zeros(n, m, num_classes);
    
    % 预计算基础概率
    base_probs = net(background_data);
    
    for i = 1:n
        fprintf('处理样本 %d/%d\n', i, n);
        current_sample = X(:, i);
        
        % 批量处理提高效率
        for batch_start = 1:batch_size:num_samples
            batch_end = min(batch_start + batch_size - 1, num_samples);
            batch_size_current = batch_end - batch_start + 1;
            
            % 生成批量的特征掩码
            feature_masks = randi([0 1], batch_size_current, m);
            
            for batch_idx = 1:batch_size_current
                feature_mask = feature_masks(batch_idx, :);
                
                % 创建混合实例
                bg_idx = randi(size(background_data, 2));
                background_sample = background_data(:, bg_idx);
                
                mixed_with = background_sample;
                mixed_with(feature_mask == 1) = current_sample(feature_mask == 1);
                
                % 计算预测差异
                prob_with = net(mixed_with);
                prob_without = net(background_sample);
                
                for class_idx = 1:num_classes
                    diff = prob_with(class_idx) - prob_without(class_idx);
                    shap_values(i, feature_mask == 1, class_idx) = ...
                        shap_values(i, feature_mask == 1, class_idx) + diff;
                end
            end
        end
        
        % 平均SHAP值
        shap_values(i, :, :) = shap_values(i, :, :) / num_samples;
    end
end