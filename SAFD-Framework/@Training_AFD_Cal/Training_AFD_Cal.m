classdef Training_AFD_Cal  < handle
    % AFD model with joint Fourier Basis & TM system
    %% %%%%%%%%%%%%%%%%%%%%%%%%
    properties
        Train_Data
        Initial_Step
        CircleNum
        SAFDFittingDegree
        TrainAccuracy
        MaxIter
        %AFD_Method
        %Validation_Method
    end
    %% %%%%%%%%%%%%%%%%%%%%%%%%
    methods
        function obj = Training_AFD_Cal(Train_Data, Initial_Step, CircleNum, SAFDFittingDegree, TrainAccuracy,MaxIter)
            obj.Train_Data=Train_Data;
            obj.Initial_Step=Initial_Step;
            obj.CircleNum=CircleNum;
            obj.SAFDFittingDegree=SAFDFittingDegree;
            obj.TrainAccuracy=TrainAccuracy;
            obj.MaxIter=MaxIter;
        end
        
    end
    %% %%%%%%%%%%%%%%%%%%%%%%%%
    methods (Static)
        % 需要输出的函数
        [TrainError, Coef, Feature, An, Iter]=trained_by_AFD(Train_Data, Label, Initial_Step, Level, AFD_Method, Validation_Method)
        [TrainError, Coef, Feature, An, ErrorSample,itr]=Round_AFD(obj0, input_data, VerificationData, Initial_step, Level, AFD_Method, FindbestAn_Method, MaxIter)
        [an,coef,Error,dic_an,t]=Core_AFD(sig, M, Error_Setting)
        [True_Rate, feature, Idx_Error] = FindBestLevel_Matching(obj, data2, test_data, paraMatching)
        [True_Rate, feature] = FindBestLevel_Spearman(obj, test_data,paraSpearman)
        [true_rata,id]=spearman(coef1,coef2)
        [feature]=Buildfeature(time,an)
        FV=Matching(coef_train,coef_test)
        [Coef]=projecting(data,feature)
        %
        [an,coef,time]=multichannel_AFD(sig, M, Error_Setting)
    end

    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    
end