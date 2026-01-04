classdef Predicting_AFD_Cal  < handle
    % AFD model with joint Fourier Basis & TM system
    %% %%%%%%%%%%%%%%%%%%%%%%%%
    properties
        Test_Data
        Coef
        Feature
        label_matrix
        LabelName
        %Predict_Method
    end
    %% %%%%%%%%%%%%%%%%%%%%%%%%
    methods
        function obj = Predicting_AFD_Cal(Coef, Feature, Test_Data, label_matrix, LabelName)
            obj.Coef=Coef;
            obj.Feature=Feature;
            obj.Test_Data=Test_Data;
            obj.label_matrix=label_matrix;
            obj.LabelName=LabelName;
            %obj.Predict_Method = Predict_Method;
        end
        
    end
    %% %%%%%%%%%%%%%%%%%%%%%%%%
    methods (Static)
        % 需要输出的函数
        [TR, ConfusionMatrix, Score]=predicted_by_AFD(Coef, Feature, Test_Data, label_matrix, LabelName,Predict_Method)
        FV=Matching(coef_train,coef_test)
        [Coef]=projecting(data,feature)
        str_matrix = cell2str(cell_matrix)
        [true_rata,id]=spearman(coef1,coef2)
    end

    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    
end