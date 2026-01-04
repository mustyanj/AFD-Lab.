%% Main1: Data Generation
clc;close all;clear;
%% -------- Parameters -------
DataAnlysisOrder = 0;
SNR = 30;                   % 信噪比
num_class = 4;           % 数据类别的个数
num_sample = 100;    %  每一类数据的样本数
num_gene = 75;         % 生物标志物的个数
len_data = 500;          % 基因序列的长度
%RNG = [11,29,36,58]; % 随机种子
RNG=5*[10, 26, 78, 164];
[Data, An_Set] = Data_Generate(num_class, num_sample, num_gene, len_data, SNR, RNG);

%% -------- Save Data -------
save('Data_SGED_Sam100_Gene75_SNR30.mat','Data');
save('Data_An_Sam100_Gene75_SNR30.mat','An_Set');

%% -------- Data Analysis -------
if DataAnlysisOrder==1
    % 将不同组数据放在一个cell数组
    for i=1:num_class
        DataO = Data{1,i};
        MeanData = mean(DataO,1);
        %MeanData = MeanData./max(MeanData);
        data_groups{1,i} = MeanData.';
    end
    group_names = {'Group 1', 'Group 2', 'Group 3', 'Group 4'};

    violin_data(data_groups, group_names);
end


%% Functions
function [Data, An] = Data_Generate(num_class, num_data, num_gene, len_data, noise_level, RNG)
for j = 1:num_class
    if isempty(RNG)
    else
        rng(RNG(j));
    end
    gene_index=ceil(unifrnd(1,len_data,num_gene,1));  % 均匀分布，区间1-100
    coef_an = rand(num_gene,1);                                   % 均匀分布,区间：0-1
    data_class = [];
    %figure;
    x = 0:len_data-1;
    for i=1:num_data 
        y = i*ones(1,len_data);
        [dc, an]=datagenerate(num_gene, len_data, gene_index, coef_an, noise_level);
        data_class(i,:) = dc;
        An0(i,:) = an;
        %{
        plot3(x,y,data_class(i,:),'LineWidth',1.5); 
        hold on;
        %}
    end
    %{
    xlabel('Gene serial number');
    ylabel('Samples');
    zlabel('Magnitude');
    grid on;
    hold off;
    view(45, 60);
    %}
    Data{j} = data_class;
    An{j} = An0;
end
end
%
function [data_class, an]=datagenerate(num_gene, len_data, gene_index, coef_an, noise_level)
    coef_feature=unifrnd(0,1,num_gene,1);%均匀分布，幅值区间： 1-10
    [an, phase]=buildan(coef_an, gene_index, len_data); 
    time=0:2*pi/(len_data): (2*pi-2*pi/(len_data));
    feature=Buildfeature(time,an);
    data_class=0;
    for i=1:length(coef_feature)
        %coef = coef_feature(i)*exp(1i*phase(i));
        coef = coef_feature(i);
        data_class=coef *feature(i,:)+ data_class;
    end
    data_class=real(data_class);
    if noise_level~=0
        data_class=awgn(data_class, noise_level, 'measured');
    end
    data_class=data_class+abs(min(data_class));
end

function [an, phase]=buildan(r, phase_index, len_data)
    % r与phase的数据长度相同
    t=0:2*pi/(len_data): (2*pi-2*pi/(len_data));
    phase=t(phase_index);
    len_r=length(r);
    an=zeros(1,len_r);
    for i=1:len_r
          an(i)=r(i)*exp(1i*phase(i));
    end
end

function [feature]=Buildfeature(time,an)
    len_data=length(time);
    len_an=length(an);
    Time=time;%0:2*pi/(len_data):(2*pi-2*pi/(len_data));
    feature=zeros(len_an,len_data);
    feature(1,:)=(sqrt(1-abs(an(1))^2)./(1-conj(an(1))*exp(Time.*1i)));
    for i=2:len_an
        feature(i,:)=(sqrt(1-abs(an(i))^2)./(1-conj(an(i))*exp(Time.*1i))).*((exp(1i*Time)-an(i-1))./(sqrt(1-abs(an(i-1))^2))).*feature(i-1,:);
    end
end
%% 画图
% 子程序
function violin_data(data_groups, group_names)
% 颜色设置
colors = [0, 191, 192;    %蓝色
            245, 145, 77;    % 橙色
          104, 188, 54;    % 绿色  
          242, 96, 119];   % 红色
colors = colors./256;
% 3. 绘制5个小提琴图
figure('Position', [100, 100, 1000, 600]);
hold on;

% 小提琴图的宽度
violin_width = 0.3;

% 遍历5个组别，每个组别绘制一个小提琴图
for group_idx = 1:length(data_groups)
    data = data_groups{group_idx};
    
    % 计算核密度估计
    [f, xi] = ksdensity(data, 'Bandwidth', 0.2);
    %xi = abs(xi);xi = xi./max(xi);
    % 归一化密度值
    f_normalized = f / max(f) * violin_width;
    
    % 计算位置
    x_pos = group_idx;
    
    % 绘制小提琴的左右两侧
    x_left = x_pos - f_normalized;
    x_right = x_pos + f_normalized;
    
    fill([x_left, fliplr(x_right)], [xi, fliplr(xi)], ...
         colors(group_idx, :), 'FaceAlpha', 0.7, ...
         'EdgeColor', colors(group_idx, :)*0.7, 'LineWidth', 1);
    
    % 添加中位数线
    %{
    median_val = median(data);
    plot([x_pos - violin_width/2, x_pos + violin_width/2], ...
         [median_val, median_val], 'k-', 'LineWidth', 2);
    
    % 添加四分位数箱体
    q1 = quantile(data, 0.25);
    q3 = quantile(data, 0.75);
    rectangle('Position', [x_pos - violin_width/2, q1, violin_width, q3 - q1], ...
              'FaceColor', 'none', 'EdgeColor', 'k', 'LineWidth', 1);
    
    % 在图上标注中位数
    text(x_pos, median_val + 0.1, sprintf('%.2f', median_val), ...
         'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 10);
    %}
end

% 4. 设置图形属性
% 设置x轴
set(gca, 'XTick', 1:length(group_names), ...
         'XTickLabel', group_names, 'FontSize', 12);
xlim([0.5, length(group_names) + 0.5]);

% 设置y轴
ylabel('Intensity', 'FontSize', 13, 'FontWeight', 'bold');

% 标题和网格
grid on;

hold off;

% 5. 显示统计信息
fprintf('\n各组的统计信息:\n');
fprintf('%-10s %-10s %-10s %-10s %-10s\n', '组别', '样本数', '中位数', '均值', '标准差');
fprintf('%s\n', repmat('-', 1, 60));

for group_idx = 1:length(data_groups)
    data = data_groups{group_idx};
    fprintf('%-10s %-10d %-10.3f %-10.3f %-10.3f\n', ...
            group_names{group_idx}, length(data), median(data), mean(data), std(data));
end
end
%%
function[h,L,MX,MED,bw]=violin(Y,varargin)

%defaults:
%_____________________
xL=[];
fc=[1 0.5 0];
lc='k';
alp=0.5;
mc='k';
medc='r';
b=[]; %bandwidth
plotlegend=1;
plotmean=1;
plotmedian=1;
x = [];
%_____________________

%convert single columns to cells:
if iscell(Y)==0
    Y = num2cell(Y,1);
end

%get additional input parameters (varargin)
if isempty(find(strcmp(varargin,'xlabel')))==0
    xL = varargin{find(strcmp(varargin,'xlabel'))+1};
end
if isempty(find(strcmp(varargin,'facecolor')))==0
    fc = varargin{find(strcmp(varargin,'facecolor'))+1};
end
if isempty(find(strcmp(varargin,'edgecolor')))==0
    lc = varargin{find(strcmp(varargin,'edgecolor'))+1};
end
if isempty(find(strcmp(varargin,'facealpha')))==0
    alp = varargin{find(strcmp(varargin,'facealpha'))+1};
end
if isempty(find(strcmp(varargin,'mc')))==0
    if isempty(varargin{find(strcmp(varargin,'mc'))+1})==0
        mc = varargin{find(strcmp(varargin,'mc'))+1};
        plotmean = 1;
    else
        plotmean = 0;
    end
end
if isempty(find(strcmp(varargin,'medc')))==0
    if isempty(varargin{find(strcmp(varargin,'medc'))+1})==0
        medc = varargin{find(strcmp(varargin,'medc'))+1};
        plotmedian = 1;
    else
        plotmedian = 0;
    end
end
if isempty(find(strcmp(varargin,'bw')))==0
    b = varargin{find(strcmp(varargin,'bw'))+1}
    if length(b)==1
        disp(['same bandwidth bw = ',num2str(b),' used for all cols'])
        b=repmat(b,size(Y,2),1);
    elseif length(b)~=size(Y,2)
        warning('length(b)~=size(Y,2)')
        error('please provide only one bandwidth or an array of b with same length as columns in the data set')
    end
end
if isempty(find(strcmp(varargin,'plotlegend')))==0
    plotlegend = varargin{find(strcmp(varargin,'plotlegend'))+1};
end
if isempty(find(strcmp(varargin,'x')))==0
    x = varargin{find(strcmp(varargin,'x'))+1};
end
%%
if size(fc,1)==1
    fc=repmat(fc,size(Y,2),1);
end

%% Calculate the kernel density
i=1;
for i=1:size(Y,2)
    
    if isempty(b)==0
        [f, u, bb]=ksdensity(Y{i},'bandwidth',b(i));
    elseif isempty(b)
        [f, u, bb]=ksdensity(Y{i});
    end
    
    f=f/max(f)*0.3; %normalize
    F(:,i)=f;
    U(:,i)=u;
    MED(:,i)=nanmedian(Y{i});
    MX(:,i)=nanmean(Y{i});
    bw(:,i)=bb;
    
end
%%
%-------------------------------------------------------------------------
% Put the figure automatically on a second monitor
% mp = get(0, 'MonitorPositions');
% set(gcf,'Color','w','Position',[mp(end,1)+50 mp(end,2)+50 800 600])
%-------------------------------------------------------------------------
%Check x-value options
if isempty(x)
    x = zeros(size(Y,2));
    setX = 0;
else
    setX = 1;
    if isempty(xL)==0
        disp('_________________________________________________________________')
        warning('Function is not designed for x-axis specification with string label')
        warning('when providing x, xlabel can be set later anyway')
        error('please provide either x or xlabel. not both.')
    end
end

%% Plot the violins
i=1;
for i=i:size(Y,2)
    if isempty(lc) == 1
        if setX == 0
            h(i)=fill([F(:,i)+i;flipud(i-F(:,i))],[U(:,i);flipud(U(:,i))],fc(i,:),'FaceAlpha',alp,'EdgeColor','none');
        else
            h(i)=fill([F(:,i)+x(i);flipud(x(i)-F(:,i))],[U(:,i);flipud(U(:,i))],fc(i,:),'FaceAlpha',alp,'EdgeColor','none');
        end
    else
        if setX == 0
            h(i)=fill([F(:,i)+i;flipud(i-F(:,i))],[U(:,i);flipud(U(:,i))],fc(i,:),'FaceAlpha',alp,'EdgeColor',lc);
        else
            h(i)=fill([F(:,i)+x(i);flipud(x(i)-F(:,i))],[U(:,i);flipud(U(:,i))],fc(i,:),'FaceAlpha',alp,'EdgeColor',lc);
        end
    end
    hold on
    if setX == 0
        if plotmean == 1
            p(1)=plot([interp1(U(:,i),F(:,i)+i,MX(:,i)), interp1(flipud(U(:,i)),flipud(i-F(:,i)),MX(:,i)) ],[MX(:,i) MX(:,i)],mc,'LineWidth',2);
        end
        if plotmedian == 1
            p(2)=plot([interp1(U(:,i),F(:,i)+i,MED(:,i)), interp1(flipud(U(:,i)),flipud(i-F(:,i)),MED(:,i)) ],[MED(:,i) MED(:,i)],medc,'LineWidth',2);
        end
    elseif setX == 1
        if plotmean == 1
            p(1)=plot([interp1(U(:,i),F(:,i)+i,MX(:,i))+x(i)-i, interp1(flipud(U(:,i)),flipud(i-F(:,i)),MX(:,i))+x(i)-i],[MX(:,i) MX(:,i)],mc,'LineWidth',2);
        end
        if plotmedian == 1
            p(2)=plot([interp1(U(:,i),F(:,i)+i,MED(:,i))+x(i)-i, interp1(flipud(U(:,i)),flipud(i-F(:,i)),MED(:,i))+x(i)-i],[MED(:,i) MED(:,i)],medc,'LineWidth',2);
        end
    end
end

%% Add legend if requested
if plotlegend==1 & plotmean==1 | plotlegend==1 & plotmedian==1
    
    if plotmean==1 & plotmedian==1
        L=legend([p(1) p(2)],'Mean','Median');
    elseif plotmean==0 & plotmedian==1
        L=legend([p(2)],'Median');
    elseif plotmean==1 & plotmedian==0
        L=legend([p(1)],'Mean');
    end
    
    set(L,'box','off','FontSize',14)
else
    L=[];
end

%% Set axis
if setX == 0
    axis([0.5 size(Y,2)+0.5, min(U(:)) max(U(:))]);
elseif setX == 1
    axis([min(x)-0.05*range(x) max(x)+0.05*range(x), min(U(:)) max(U(:))]);
end

%% Set x-labels
xL2={''};
i=1;
for i=1:size(xL,2)
    xL2=[xL2,xL{i},{''}];
end
set(gca,'TickLength',[0 0],'FontSize',12)
box on

if isempty(xL)==0
    set(gca,'XtickLabel',xL2)
end
%-------------------------------------------------------------------------
end %of function