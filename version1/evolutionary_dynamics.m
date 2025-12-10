function [v_new, converged] = evolutionary_dynamics(v_old, a, parameters, macro_iter)
    % Evolutionary dynamics with social learning (according to paper Eq.10)
    
    v_micro = v_old;
    converged = false;
    
    for micro_iter = 1:parameters.max_micro_iter
        v_micro_prev = v_micro;
        v_micro_new = v_micro;
        
        for i = 1:parameters.I
            for j = 1:parameters.J
                % Calculate partial derivative using strict PT formulation
                [~, dS_dv] = consumer_satisfaction(i, j, v_micro, a, parameters, true);
                
                % ========== 增强：个性化学习率 ==========
                % 不同性格的消费者有不同的学习速度
                
                % 基于个性参数调整学习率
                % 增益敏感型（高α）学习更快
                % 损失厌恶型（高γ）学习更谨慎
                alpha_effect = 0.3 * (parameters.alpha(i) - mean(parameters.alpha)) / std(parameters.alpha);
                gamma_effect = -0.2 * (parameters.gamma(i) - mean(parameters.gamma)) / std(parameters.gamma);
                
                personalized_kappa = parameters.kappa * (1 + alpha_effect + gamma_effect);
                personalized_kappa = max(parameters.kappa * 0.5, min(parameters.kappa * 1.5, personalized_kappa));
                
                % 计算社会学习项
                social_sum = 0;
                for l = 1:parameters.I
                    if l ~= i
                        social_sum = social_sum + (v_micro(l, j) - v_micro(i, j));
                    end
                end
                
                % 计算社会学习项
                social_learning_term = parameters.mu(i) * social_sum;
                
                % ========== 使用个性化学习率 ==========
                v_update = personalized_kappa * (dS_dv + social_learning_term);
                
                % 应用更新
                v_micro_new(i, j) = v_micro(i, j) + v_update;
                
                % 边界约束
                v_micro_new(i, j) = max(0.1, min(v_micro_new(i, j), parameters.G_max(j) * 0.4));
            end
        end
        
        v_micro = v_micro_new;
        
        % Check micro convergence
        v_micro_change = max(abs(v_micro(:) - v_micro_prev(:)));
        if v_micro_change < parameters.epsilon_v_micro
            converged = true;
            break;
        end
    end
    
    v_new = v_micro;
end