clc;clear;close all;
%% 数据转换
filename = 'LGB_Rank_Score.xlsx'; % 替换为您的实际文件名
allData = extractXLSData(filename);

%% 保存数据
save('LGB_Data.mat', 'allData');

%% 子函数
function extractedData = extractXLSDataSimple(filename)
% 简化版：提取XLS数据并处理第一列

    [~, sheetNames] = xlsfinfo(filename);
    extractedData = cell(1, length(sheetNames));
    
    for sheetIdx = 1:length(sheetNames)
        % 读取数据
        [~, ~, raw] = xlsread(filename, sheetIdx);
        
        % 处理第一列
        firstCol = raw(2:end, 1);
        processedFirstCol = zeros(length(firstCol), 1);
        
        for i = 1:length(firstCol)
            if ischar(firstCol{i}) || isstring(firstCol{i})
                numStr = regexp(firstCol{i}, '\d+', 'match');
                if ~isempty(numStr)
                    processedFirstCol(i) = str2double(numStr{1});
                else
                    processedFirstCol(i) = NaN;
                end
            else
                processedFirstCol(i) = firstCol{i};
            end
        end
        
        % 处理其他列
        otherCols = raw(2:end, 2:end);
        otherData = cell2mat(cellfun(@(x) double(x), otherCols, 'UniformOutput', false));
        
        % 合并数据
        extractedData{sheetIdx} = [processedFirstCol, otherData];
    end
end

%%
function extractedData = extractXLSData(filename)
% 提取XLS文件数据，处理第一列的特征名称
% 输入: filename - XLS文件名
% 输出: extractedData - 包含8个sheet数据的cell数组

    % 读取文件中的所有sheet名
    [~, sheetNames] = xlsfinfo(filename);
    
    % 初始化输出cell数组
    extractedData = cell(1, length(sheetNames));
    
    % 循环处理每个sheet
    for sheetIdx = 1:length(sheetNames)
        fprintf('正在处理 Sheet %d: %s\n', sheetIdx, sheetNames{sheetIdx});
        
        % 读取当前sheet的数据
        [numData, txtData, rawData] = xlsread(filename, sheetIdx);
        
        % 获取第一列数据（特征名称）
        firstColumn = rawData(2:end, 1); % 跳过标题行
        
        % 初始化处理后的第一列
        processedFirstCol = zeros(length(firstColumn), 1);
        
        % 处理每个特征名称
        for i = 1:length(firstColumn)
            featureName = firstColumn{i};
            
            % 检查是否为字符串类型
            if ischar(featureName) || isstring(featureName)
                % 使用正则表达式提取数字部分
                numbers = regexp(featureName, '\d+', 'match');
                
                if ~isempty(numbers)
                    % 将提取的数字转换为double
                    processedFirstCol(i) = str2double(numbers{1});
                else
                    % 如果没有找到数字，设为NaN
                    processedFirstCol(i) = NaN;
                    warning('在Sheet %d的第%d行未找到数字: %s', sheetIdx, i+1, featureName);
                end
            elseif isnumeric(featureName)
                % 如果已经是数字，直接使用
                processedFirstCol(i) = featureName;
            else
                % 其他类型设为NaN
                processedFirstCol(i) = NaN;
            end
        end
        
        % 组合处理后的数据
        % 假设其他列都是数值数据
        if ~isempty(numData)
            % 如果xlsread成功分离出数值数据
            extractedData{sheetIdx} = [processedFirstCol, numData];
        else
            % 如果数值数据为空，尝试从rawData中提取
            otherColumns = rawData(2:end, 2:end);
            
            % 将其他列转换为double
            otherData = zeros(size(otherColumns));
            for col = 1:size(otherColumns, 2)
                for row = 1:size(otherColumns, 1)
                    if isnumeric(otherColumns{row, col})
                        otherData(row, col) = otherColumns{row, col};
                    else
                        try
                            otherData(row, col) = str2double(otherColumns{row, col});
                        catch
                            otherData(row, col) = NaN;
                        end
                    end
                end
            end
            
            extractedData{sheetIdx} = [processedFirstCol, otherData];
        end
        
        fprintf('Sheet %d 处理完成: %d行 x %d列数据\n', sheetIdx, ...
                size(extractedData{sheetIdx}, 1), size(extractedData{sheetIdx}, 2));
    end
    
    fprintf('\n所有sheet处理完成!\n');
end
