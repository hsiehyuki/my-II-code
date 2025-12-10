function profit = mg_profit(j, a, v, parameters)
    % Calculate profit of MG j
    
    % 注意：这里我们重新计算发电量，以确保一致性
    % 因为SoC已经在stackelberg_noncooperative中更新了
    
    % 计算总需求
    total_demand_j = sum(v(:, j) ./ parameters.eta_trans(:, j));
    
    % 计算发电量（使用更新后的SoC）
    if parameters.SoC_prev(j) > parameters.SoC_std(j)
        available_discharge = parameters.eta_dis(j) * parameters.V_cap(j) * ...
                             (parameters.SoC_prev(j) - parameters.SoC_std(j));
    else
        available_discharge = 0;
    end
    
    actual_discharge = min(available_discharge, total_demand_j);
    net_demand = total_demand_j - actual_discharge;
    
    if net_demand > 0
        G_j = min(parameters.G_max(j), net_demand);
    else
        G_j = 0;
    end
    
    % 计算存储成本：基于当前SoC与标准SoC的差值
    % 注意：这里使用当前的SoC状态
    SoC_deviation = abs(parameters.SoC_prev(j) - parameters.SoC_std(j));
    cost_storage = parameters.c4 * parameters.V_cap(j) * SoC_deviation;
    
    % 计算收入
    revenue = sum(a(:, j) .* v(:, j));
    
    % 计算发电成本
    cost_gen = parameters.c1(j) * G_j;
    
    % 计算传输成本
    cost_trans = parameters.c2 * sum(v(:, j)) + ...
        parameters.c3 * (total_demand_j - sum(v(:, j)));
    
    % 计算固定成本
    cost_fixed = parameters.F(j);
    
    % 计算利润
    profit = revenue - cost_gen - cost_trans - cost_fixed - cost_storage;
end