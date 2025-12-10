function [G_j, SoC_new, actual_discharge] = compute_generation_soc(j, v, parameters)
    % 统一计算发电量和SoC更新
    % 输入：
    %   j - MG索引
    %   v - 需求矩阵
    %   parameters - 参数结构体
    % 输出：
    %   G_j - 发电量
    %   SoC_new - 新的SoC
    %   actual_discharge - 实际放电量
    
    % 计算总需求
    total_demand_j = sum(v(:, j) ./ parameters.eta_trans(:, j));
    
    % 计算可用放电量
    if parameters.SoC_prev(j) > parameters.SoC_std(j)
        available_discharge = parameters.eta_dis(j) * parameters.V_cap(j) * ...
                             (parameters.SoC_prev(j) - parameters.SoC_std(j));
    else
        available_discharge = 0;
    end
    
    % 实际放电量不超过需求
    actual_discharge = min(available_discharge, total_demand_j);
    
    % 计算净需求（放电后的剩余需求）
    net_demand = total_demand_j - actual_discharge;
    
    % 计算发电量
    if net_demand > 0
        G_j = min(parameters.G_max(j), net_demand);
    else
        G_j = 0;
    end
    
    % 根据公式更新SoC
    % SoC_j^t = SoC_j^{t-1} + 1/V_cap * [η_ch*(G-D)_+ - 1/η_dis*(D-G)_+]
    
    % 充电部分（如果发电量大于需求）
    if G_j > total_demand_j
        charging = parameters.eta_ch(j) * (G_j - total_demand_j);
    else
        charging = 0;
    end
    
    % 放电部分（如果需求大于发电量）
    if total_demand_j > G_j
        discharging = (total_demand_j - G_j) / parameters.eta_dis(j);
    else
        discharging = 0;
    end
    
    % 更新SoC
    SoC_new = parameters.SoC_prev(j) + (charging - discharging) / parameters.V_cap(j);
    
    % 确保SoC在[0,1]范围内
    SoC_new = max(0, min(1, SoC_new));
end