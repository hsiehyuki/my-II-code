function [a_new, parameters] = stackelberg_noncooperative(a_old, v, parameters, meso_iter)
    % 修改为同时更新：所有MG基于上一轮价格同时计算新价格
    
    a_new = a_old;
    
    % ========== 第一步：同时计算所有MG的发电量和SoC更新 ==========
    G_j_array = zeros(parameters.J, 1);  % 存储每个MG的发电量
    SoC_new_array = zeros(parameters.J, 1);  % 存储每个MG的新SoC
    
    for j = 1:parameters.J
        % 计算总需求
        total_demand_j = sum(v(:, j) ./ parameters.eta_trans(:, j));
        
        % 计算发电量 G_j^t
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
        
        G_j_array(j) = G_j;
        
        % 计算新SoC（基于实际放电量和发电量）
        if G_j > total_demand_j
            charging = parameters.eta_ch(j) * (G_j - total_demand_j);
        else
            charging = 0;
        end
        
        if total_demand_j > G_j
            discharging = (total_demand_j - G_j) / parameters.eta_dis(j);
        else
            discharging = 0;
        end
        
        SoC_new_array(j) = parameters.SoC_prev(j) + (charging - discharging) / parameters.V_cap(j);
        SoC_new_array(j) = max(0, min(1, SoC_new_array(j)));
    end
    
    % ========== 第二步：同时更新所有MG的价格 ==========
    a_temp = a_old;
    
    for j = 1:parameters.J
        for i = 1:parameters.I
            % 边际成本计算
            eta_ij = parameters.eta_trans(i, j);
            marginal_cost_gen = parameters.c1(j);
            marginal_cost_trans = parameters.c2 + parameters.c3 * (1 / eta_ij - 1);
            marginal_cost = marginal_cost_gen + marginal_cost_trans;
            
            % 需求响应估计（基于旧价格）
            v_current = v(i, j);
            a_current = a_old(i, j);
            
            if v_current > 0 && a_current > 0
                % 1. 基于当前需求和成本计算目标价格
        if v_current > 0
            % 基础价格：边际成本加上一定加成
            cost_based_price = marginal_cost * (1 + 0.3);  % 30%加成
            
            % 2. 根据消费者个性调整加成率
            % 提取个性参数
            alpha_i = parameters.alpha(i);
            gamma_i = parameters.gamma(i);
            lambda_i = parameters.lambda(i);
            
            % 计算个性化调整因子
            % 增益敏感型（高α）：愿意支付更高价格
            % 损失厌恶型（高γ）：对价格更敏感，应该给予更低价格
            % 社会影响型（高λ）：价格应接近社会平均
            
            % 标准化处理（确保在[-0.2, 0.2]范围内）
            alpha_adj = 0.1 * (alpha_i - mean(parameters.alpha)) / std(parameters.alpha);
            gamma_adj = -0.15 * (gamma_i - mean(parameters.gamma)) / std(parameters.gamma);  % 负号：高γ得低价
            lambda_adj = 0.05 * (lambda_i - mean(parameters.lambda)) / std(parameters.lambda);
            
            personalization_factor = 1 + alpha_adj + gamma_adj + lambda_adj;
            
            % 个性化目标价格
            target_price = cost_based_price * personalization_factor;
            
            % 3. 考虑竞争因素
            competitor_prices = a_old(i, [1:j-1, j+1:end]);
            if ~isempty(competitor_prices)
                avg_competitor_price = mean(competitor_prices);
                % 如果我们的价格远高于竞争对手，适当降低
                if target_price > avg_competitor_price * 1.1
                    target_price = avg_competitor_price * 1.05;
                end
            end
            
            % 4. 平滑调整到目标价格
            adjustment_rate = 0.1 / (1 + meso_iter * 0.01);  % 衰减的调整率
            price_change = adjustment_rate * (target_price - a_current);
            
            % 5. 应用更新
            a_temp(i, j) = a_current + price_change;
        else
            a_temp(i, j) = a_current;
        end
    end
end
    
    % ========== 第三步：同时应用所有价格更新 ==========
    a_new = a_temp;
    
    % 应用价格约束
    a_new = max(parameters.a_min, min(parameters.a_max, a_new));
    
    % ========== 第四步：边界调整（保持原有逻辑） ==========
    % 边界调整
    for j = 1:parameters.J
        for i = 1:parameters.I
            if meso_iter > 2 && abs(a_new(i, j) - parameters.a_max) < 1e-6
                % 计算调整后的导数进行验证
                if v(i, j) > 0 && a_old(i, j) > 0
                    base_elasticity = -parameters.c5;
                    price_factor = 1 + 2 * (a_old(i, j) - parameters.a_min) / (parameters.a_max - parameters.a_min);
                    price_elasticity = base_elasticity * price_factor * (v(i, j) / a_old(i, j));
                    dU_da_check = v(i, j) + (a_old(i, j) - marginal_cost) * price_elasticity;
                    
                    competitor_prices_check = a_old(i, [1:j-1, j+1:end]);
                    if ~isempty(competitor_prices_check)
                        avg_competitor_price = mean(competitor_prices_check);
                        price_gap = a_old(i, j) - avg_competitor_price;
                        noncooperative_adjustment_check = -0.1 * price_gap / (parameters.a_max - parameters.a_min);
                    else
                        noncooperative_adjustment_check = 0;
                    end
                    
                    if dU_da_check + noncooperative_adjustment_check < -0.1
                        a_new(i, j) = parameters.a_max * 0.98;
                    end
                end
            elseif meso_iter > 2 && abs(a_new(i, j) - parameters.a_min) < 1e-6
                if v(i, j) > 0 && a_old(i, j) > 0
                    base_elasticity = -parameters.c5;
                    price_factor = 1 + 2 * (a_old(i, j) - parameters.a_min) / (parameters.a_max - parameters.a_min);
                    price_elasticity = base_elasticity * price_factor * (v(i, j) / a_old(i, j));
                    dU_da_check = v(i, j) + (a_old(i, j) - marginal_cost) * price_elasticity;
                    
                    competitor_prices_check = a_old(i, [1:j-1, j+1:end]);
                    if ~isempty(competitor_prices_check)
                        avg_competitor_price = mean(competitor_prices_check);
                        price_gap = a_old(i, j) - avg_competitor_price;
                        noncooperative_adjustment_check = -0.1 * price_gap / (parameters.a_max - parameters.a_min);
                    else
                        noncooperative_adjustment_check = 0;
                    end
                    
                    if dU_da_check + noncooperative_adjustment_check > 0.1
                        a_new(i, j) = parameters.a_min * 1.02;
                    end
                end
            end
        end
    end
    
    % ========== 第五步：同时更新所有MG的SoC状态 ==========
    for j = 1:parameters.J
        parameters.SoC_prev(j) = SoC_new_array(j);
    end
end