function [satisfaction, dS_dv] = consumer_satisfaction(i, j, v, a, parameters, compute_gradient)
    % Calculate consumer i satisfaction and gradient using strict PT formulation
    
    if nargin < 6
        compute_gradient = false;
    end
    
    % Total consumption等于自产能源量加上购买的总能源量
    D_i_C = parameters.v_self(i) + sum(v(i, :));
    
    % PT evaluation term (strict piecewise function)
    if D_i_C >= parameters.v_min(i) && D_i_C <= parameters.v_max(i)
        % Within reference interval: gain
        if D_i_C > 0 && parameters.alpha(i) > 0
            PT_term = (D_i_C)^parameters.alpha(i);
        else
            PT_term = 0;
        end
    else
        % Outside reference interval: loss
        % 计算到两个参考点的最小绝对距离
        deviation_below = abs(parameters.v_min(i) - D_i_C);
        deviation_above = abs(D_i_C - parameters.v_max(i));
        deviation = min(deviation_below, deviation_above);
        
        if deviation > 0 && parameters.beta(i) > 0
            PT_term = -parameters.gamma(i) * (deviation)^parameters.beta(i);
        else
            PT_term = 0;
        end
    end
    
    % Economic cost term
    cost_term = -parameters.c5 * sum(a(i, :) .* v(i, :));
    
    % Self-generation utility term
    if parameters.v_self(i) > 0
        self_gen_term = parameters.c6 * log(1 + parameters.v_self(i) / parameters.v0);
    else
        self_gen_term = 0;
    end
    
    % Social influence term
    social_term = 0;
    for j_idx = 1:parameters.J
        social_term = social_term - parameters.lambda(i) * (v(i, j_idx) - parameters.v_tilde(j_idx))^2;
    end
    
    % ========== 确保函数的凸性性质 ==========
    % 添加小的二次项以确保凹性（有利于优化收敛）
    regularization = -0.0005 * sum(v(i, :).^2);  % 很小的惩罚项
    
    % Total satisfaction
    satisfaction = PT_term + cost_term + self_gen_term + social_term;
    
    % Gradient calculation if requested
    if compute_gradient
        if D_i_C >= parameters.v_min(i) && D_i_C <= parameters.v_max(i)
            % Within reference interval: gain
            if D_i_C > 0 && parameters.alpha(i) > 0
                dPT_dv = parameters.alpha(i) * (D_i_C)^(parameters.alpha(i) - 1);
            else
                dPT_dv = 0;
                % 添加凸性项的梯度
                dS_dv = dS_dv - 0.001 * v(i, j);
            end
        else
            % Outside reference interval: loss
            % 计算到两个参考点的最小绝对距离
            deviation_below = abs(parameters.v_min(i) - D_i_C);
            deviation_above = abs(D_i_C - parameters.v_max(i));
            deviation = min(deviation_below, deviation_above);
            
            if deviation > 0 && parameters.beta(i) > 0
                % 确定偏差方向
                if deviation_below <= deviation_above  % 更接近下限
                    % D_i_C < v_min(i)
                    dPT_dv = parameters.gamma(i) * parameters.beta(i) * (deviation)^(parameters.beta(i) - 1);
                else  % 更接近上限
                    % D_i_C > v_max(i)
                    dPT_dv = -parameters.gamma(i) * parameters.beta(i) * (deviation)^(parameters.beta(i) - 1);
                end
            else
                dPT_dv = 0;
            end
        end
        
        % Economic cost term derivative
        dCost_dv = -parameters.c5 * a(i, j);
        
        % Social influence term derivative
        dSocial_dv = -2 * parameters.lambda(i) * (v(i, j) - parameters.v_tilde(j));
        
        % Total partial derivative
        dS_dv = dPT_dv + dCost_dv + dSocial_dv;
    else
        dS_dv = 0;
    end
end