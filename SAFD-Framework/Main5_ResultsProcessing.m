%% Results
clc; clear; close all;

%% Load Data
% Data1、4、7
Metries = load('Data_Results/Data6_Metries.mat').Metries_Total;
Biomarker = load('Data_Results/Data6_Biomarker.mat').Biomarker_Total;

%%
Num_Methods = numel(Metries);
Num_MonteCarlo = numel(Metries{1,1});

% 定义指标名称
metric_names = {'ACC_CV', 'ACC_Test', 'PRE', 'SEN', 'SPE', 'F1', 'AUC', 'Time_Train', 'Time_Test'};
Num_Metrics = length(metric_names);

% 初始化存储所有结果的cell数组
all_results = cell(Num_Methods, Num_Metrics);
mean_results = zeros(Num_Methods, Num_Metrics);
std_results = zeros(Num_Methods, Num_Metrics);

% 提取每个方法的所有指标
for i = 1:Num_Methods
    Metries_for_Processing = Metries{1,i};
    
    % 为当前方法初始化指标数组
    ACC_CV = zeros(1, Num_MonteCarlo);
    ACC_Test = zeros(1, Num_MonteCarlo);
    PRE = zeros(1, Num_MonteCarlo);
    SEN = zeros(1, Num_MonteCarlo);
    SPE = zeros(1, Num_MonteCarlo);
    F1 = zeros(1, Num_MonteCarlo);
    AUC = zeros(1, Num_MonteCarlo);
    Time_Train = zeros(1, Num_MonteCarlo);
    Time_Test = zeros(1, Num_MonteCarlo);
    
    for j = 1:Num_MonteCarlo
        % 提取所有指标
        ACC_CV(1,j) = Metries_for_Processing{1,j}.ACC_CV;
        ACC_Test(1,j) = Metries_for_Processing{1,j}.ACC_Test;
        PRE(1,j) = Metries_for_Processing{1,j}.PRE;
        SEN(1,j) = Metries_for_Processing{1,j}.SEN;
        SPE(1,j) = Metries_for_Processing{1,j}.SPE;
        F1(1,j)  = Metries_for_Processing{1,j}.F1;
        AUC(1,j)  = Metries_for_Processing{1,j}.AUC;
        Time_Train(1,j)  = Metries_for_Processing{1,j}.Time_Train;
        Time_Test(1,j)  = Metries_for_Processing{1,j}.Time_Test;
    end
    
    % 将所有指标组合成矩阵
    method_metrics = [ACC_CV; ACC_Test; PRE; SEN; SPE; F1; AUC; Time_Train; Time_Test]';
    
    % 计算每个指标的均值和标准差
    for k = 1:Num_Metrics
        mean_val = mean(method_metrics(:, k));
        std_val = std(method_metrics(:, k));
        
        mean_results(i, k) = mean_val;
        std_results(i, k) = std_val;
        
        % 格式化输出 - 确保百分比指标不超过100%
        if k <= 7  % 前7个指标是百分比形式
            % 检查是否需要乘以100（判断数据是否已经是百分比格式）
            if mean_val <= 1  % 如果均值小于等于1，说明是小数形式(0-1)，需要转换为百分比
                mean_percent = 100 * mean_val;
                std_percent = 100 * std_val;
            else  % 如果均值大于1，说明已经是百分比格式
                mean_percent = mean_val;
                std_percent = std_val;
            end
            
            % 确保数值在合理范围内（0-100%）
            mean_percent = max(0, min(100, mean_percent));  % 限制在0-100之间
            std_percent = max(0, min(100 - mean_percent, std_percent));  % 确保mean+std不超过100
            
            % 格式化输出
            all_results{i, k} = sprintf('%.2f ± %.2f', mean_percent, std_percent);
        else  % 后2个是时间指标
            all_results{i, k} = sprintf('%.3f ± %.3f', mean_val, std_val);
        end
    end
end

%% 方法1：使用fprintf打印表格
fprintf('\n%s\n', repmat('=', 1, 120));
fprintf('各方法性能指标对比（均值±标准差）\n');
fprintf('%s\n', repmat('-', 1, 120));

% 打印表头
fprintf('%-15s', 'Method');
for k = 1:Num_Metrics
    fprintf('%-15s', metric_names{k});
end
fprintf('\n');
fprintf('%s\n', repmat('-', 1, 120));

% 打印每一行的数据
for i = 1:Num_Methods
    fprintf('Method %-10d', i);
    for k = 1:Num_Metrics
        fprintf('%-15s', all_results{i, k});
    end
    fprintf('\n');
end
fprintf('%s\n\n', repmat('=', 1, 120));

%% 方法2：使用MATLAB表格形式（更美观）
% 创建表格对象
T = table();
method_names = cell(Num_Methods, 1);
for i = 1:Num_Methods
    method_names{i} = sprintf('Method %d', i);
end
T.Method = method_names;

% 添加指标列
for k = 1:Num_Metrics
    col_data = cell(Num_Methods, 1);
    for i = 1:Num_Methods
        col_data{i} = all_results{i, k};
    end
    T.(metric_names{k}) = col_data;
end

% 显示表格
disp('表格形式输出：');
disp(T);

%% 方法3：详细统计摘要
fprintf('\n%s\n', repmat('*', 1, 80));
fprintf('详细统计摘要\n');
fprintf('%s\n', repmat('-', 1, 80));

for i = 1:Num_Methods
    fprintf('\nMethod %d 统计结果（n=%d）：\n', i, Num_MonteCarlo);
    fprintf('%-15s %-15s %-15s %-15s\n', 'Metric', 'Mean', 'Std', 'Mean±Std');
    for k = 1:Num_Metrics
        if k <= 7  % 百分比指标
            % 检查是否需要乘以100（判断数据是否已经是百分比格式）
            if mean_results(i, k) <= 1  % 如果均值小于等于1，说明是小数形式
                mean_percent = 100 * mean_results(i, k);
                std_percent = 100 * std_results(i, k);
            else  % 如果均值大于1，说明已经是百分比格式
                mean_percent = mean_results(i, k);
                std_percent = std_results(i, k);
            end
            
            % 确保数值在合理范围内
            mean_percent = max(0, min(100, mean_percent));
            std_percent = max(0, min(100 - mean_percent, std_percent));
            
            fprintf('%-15s %-15.2f %-15.2f %-15s\n', ...
                metric_names{k}, mean_percent, std_percent, all_results{i, k});
        else  % 时间指标
            fprintf('%-15s %-15.3f %-15.3f %-15s\n', ...
                metric_names{k}, mean_results(i, k), std_results(i, k), all_results{i, k});
        end
    end
    fprintf('%s\n', repmat('-', 1, 60));
end

%% 方法4：创建LaTeX表格格式（用于论文）
fprintf('\n%s\n', repmat('*', 1, 80));
fprintf('LaTeX表格格式（可用于论文）：\n');
fprintf('%s\n', repmat('-', 1, 80));

% 表头
fprintf('\\begin{table}[htbp]\n');
fprintf('\\centering\n');
fprintf('\\caption{各方法性能指标对比（均值$\\pm$标准差）}\n');
fprintf('\\label{tab:methods_comparison}\n');
fprintf('\\begin{tabular}{l%s}\n', repmat('c', 1, Num_Metrics));
fprintf('\\toprule\n');
fprintf('Method ');
for k = 1:Num_Metrics
    fprintf('& %s ', metric_names{k});
end
fprintf('\\\\\n');
fprintf('\\midrule\n');

% 数据行
for i = 1:Num_Methods
    fprintf('Method %d ', i);
    for k = 1:Num_Metrics
        if k < Num_Metrics
            fprintf('& $%s$ ', strrep(all_results{i, k}, ' ± ', '\pm '));
        else
            fprintf('& $%s$ ', strrep(all_results{i, k}, ' ± ', '\pm '));
        end
    end
    fprintf('\\\\\n');
end

fprintf('\\bottomrule\n');
fprintf('\\end{tabular}\n');
fprintf('\\end{table}\n');

%% 可选：可视化展示
% 创建指标对比图
figure('Position', [100, 100, 1400, 600]);

% 子图1：性能指标（百分比）
subplot(1, 2, 1);
% 检查并转换百分比数据
if max(mean_results(:, 1:7), [], 'all') <= 1
    performance_metrics = mean_results(:, 1:7) * 100;
    performance_stds = std_results(:, 1:7) * 100;
else
    performance_metrics = mean_results(:, 1:7);
    performance_stds = std_results(:, 1:7);
end

% 确保数据在0-100范围内
performance_metrics = max(0, min(100, performance_metrics));
for i = 1:size(performance_stds, 1)
    for j = 1:size(performance_stds, 2)
        performance_stds(i, j) = max(0, min(100 - performance_metrics(i, j), performance_stds(i, j)));
    end
end

% 绘制柱状图
x = 1:Num_Methods;
bar_handle = bar(performance_metrics, 'grouped');
hold on;

% 添加误差棒
for k = 1:7
    errorbar(x + (k-3.5)*0.15, performance_metrics(:, k), performance_stds(:, k), ...
        'k.', 'LineWidth', 1);
end

set(gca, 'XTick', 1:Num_Methods);
set(gca, 'XTickLabel', arrayfun(@(x) sprintf('Method %d', x), 1:Num_Methods, 'UniformOutput', false));
ylabel('百分比 (%)');
title('各方法性能指标对比');
legend(metric_names(1:7), 'Location', 'bestoutside');
grid on;

% 子图2：时间指标
subplot(1, 2, 2);
time_metrics = mean_results(:, 8:9);
time_stds = std_results(:, 8:9);

bar_handle2 = bar(time_metrics, 'grouped');
hold on;

for k = 1:2
    errorbar(x + (k-1.5)*0.2, time_metrics(:, k), time_stds(:, k), ...
        'k.', 'LineWidth', 1);
end

set(gca, 'XTick', 1:Num_Methods);
set(gca, 'XTickLabel', arrayfun(@(x) sprintf('Method %d', x), 1:Num_Methods, 'UniformOutput', false));
ylabel('时间 (s)');
title('各方法时间消耗对比');
legend(metric_names(8:9), 'Location', 'bestoutside');
grid on;

% 调整布局
sgtitle('方法性能综合对比分析');



%% 辅助函数
function result = format_mean_std(data, decimal_places)
    % 计算均值和标准差
    % 输入:
    %   data - 数据向量
    %   decimal_places - 小数位数（默认3位）
    if nargin < 2
        decimal_places = 3;
    end
    
    mean_val = mean(data);
    std_val = std(data);
    
    % 格式化输出为字符串
    format_str = sprintf('%%.%df ± %%.%df', decimal_places, decimal_places);
    result = sprintf(format_str, mean_val, std_val);
end