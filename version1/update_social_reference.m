function parameters = update_social_reference(parameters, v_new, current_iter)
    % 更新社会影响参考值
    % 输入：
    %   parameters - 参数结构体
    %   v_new - 当前的消费矩阵
    %   current_iter - 当前迭代次数（时间步）
    
    % 计算当前平均消费量
    v_current_avg = mean(v_new, 1)';  % 按列平均，转换为列向量
    
    if current_iter == 1
        % t=1时，θ=1，只使用当前平均
        parameters.v_tilde = v_current_avg;
        parameters.v_hist_avg = v_current_avg;  % 更新历史平均
    else
        % 更新历史平均（累积平均）
        parameters.v_hist_avg = ((current_iter-1)*parameters.v_hist_avg + v_current_avg) / current_iter;
        
        % 计算加权平均（论文公式）
        parameters.v_tilde = parameters.theta * v_current_avg + ...
                            (1-parameters.theta) * parameters.v_hist_avg;
    end
    
    % 更新当前平均
    parameters.v_current_avg = v_current_avg;
    
    % 更新时间步
    parameters.time_step = current_iter;
end