function snake_game()
    % 初始化游戏界面
    fig = figure('Name', 'MATLAB贪吃蛇', 'NumberTitle', 'off', ...
                 'KeyPressFcn', @keypress, ...
                 'MenuBar', 'none', 'ToolBar', 'none');
    ax = axes('Parent', fig, 'Position', [0.1 0.1 0.8 0.8], ...
              'XLim', [0 50], 'YLim', [0 50], ...
              'XTick', [], 'YTick', [], ...
              'Color', [0.2 0.2 0.2], 'Box', 'on');
    hold(ax, 'on');
    
    % 游戏参数设置
    grid_size = 50;
    snake_speed = 0.1; % 控制蛇的速度（秒）
    direction = 'right'; % 初始方向
    score = 0;
    
    % 初始化蛇身（从3个方块开始）
    snake = [25 25; 25 24; 25 23];
    snake_plot = plot(ax, snake(:,1), snake(:,2), 'wo-', ...
                     'MarkerFaceColor', 'w', 'MarkerSize', 8, ...
                     'LineWidth', 2);
    
    % 生成食物
    food = generate_food(snake, grid_size);
    food_plot = plot(ax, food(1), food(2), 'ro', ...
                    'MarkerFaceColor', 'r', 'MarkerSize', 10);
    
    % 显示分数
    score_text = text(ax, 1, 51, sprintf('得分: %d', score), ...
                     'Color', 'w', 'FontSize', 12);
    
    % 游戏主循环
    game_over = false;
    while ~game_over
        % 移动蛇
        snake = move_snake(snake, direction);
        
        % 检查碰撞
        if check_collision(snake, grid_size)
            game_over = true;
            break;
        end
        
        % 检查是否吃到食物
        if all(snake(1,:) == food)
            score = score + 10;
            set(score_text, 'String', sprintf('得分: %d', score));
            food = generate_food(snake, grid_size);
            set(food_plot, 'XData', food(1), 'YData', food(2));
        else
            % 如果没有吃到食物，移除尾部
            snake(end,:) = [];
        end
        
        % 更新蛇的显示
        set(snake_plot, 'XData', snake(:,1), 'YData', snake(:,2));
        
        % 控制游戏速度
        pause(snake_speed);
    end
    
    % 游戏结束显示
    text(ax, 25, 25, '游戏结束!', 'Color', 'r', ...
        'FontSize', 20, 'HorizontalAlignment', 'center');
    text(ax, 25, 23, sprintf('最终得分: %d', score), 'Color', 'w', ...
        'FontSize', 16, 'HorizontalAlignment', 'center');
    
    % 嵌套函数：键盘控制
    function keypress(~, event)
        switch event.Key
            case 'uparrow'
                if ~strcmp(direction, 'down')
                    direction = 'up';
                end
            case 'downarrow'
                if ~strcmp(direction, 'up')
                    direction = 'down';
                end
            case 'leftarrow'
                if ~strcmp(direction, 'right')
                    direction = 'left';
                end
            case 'rightarrow'
                if ~strcmp(direction, 'left')
                    direction = 'right';
                end
            case 'escape'
                game_over = true;
        end
    end
end

% 辅助函数：移动蛇
function new_snake = move_snake(snake, direction)
    head = snake(1,:);
    switch direction
        case 'up'
            new_head = head + [0 1];
        case 'down'
            new_head = head + [0 -1];
        case 'left'
            new_head = head + [-1 0];
        case 'right'
            new_head = head + [1 0];
    end
    new_snake = [new_head; snake];
end

% 辅助函数：检查碰撞
function collision = check_collision(snake, grid_size)
    head = snake(1,:);
    % 检查是否撞墙
    if any(head < 1) || any(head > grid_size)
        collision = true;
        return;
    end
    % 检查是否撞到自己
    if size(snake,1) > 1 && any(ismember(snake(2:end,:), head, 'rows'))
        collision = true;
        return;
    end
    collision = false;
end

% 辅助函数：生成食物
function food = generate_food(snake, grid_size)
    while true
        food = randi(grid_size, 1, 2);
        if ~any(ismember(snake, food, 'rows'))
            break;
        end
    end
end