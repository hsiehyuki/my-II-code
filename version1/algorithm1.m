function results = algorithm1(parameters)
    
    % Initialize variables
    a = parameters.a;
    v = parameters.v;
    
    % Initialize history storage
    history_a = zeros(parameters.max_macro_iter, parameters.max_meso_iter, parameters.I, parameters.J);
    history_v = zeros(parameters.max_macro_iter, parameters.max_meso_iter, parameters.I, parameters.J);
    history_profit = zeros(parameters.max_macro_iter, parameters.max_meso_iter, parameters.J);
    history_satisfaction = zeros(parameters.max_macro_iter, parameters.max_meso_iter, parameters.I);
    
    % 添加社会影响参考值的历史存储
    history_v_tilde = zeros(parameters.J, parameters.max_macro_iter);
    history_v_current_avg = zeros(parameters.J, parameters.max_macro_iter);
    history_v_hist_avg = zeros(parameters.J, parameters.max_macro_iter);
    
    % Detailed price output flag
    print_detailed_prices = true;
    
    for macro_iter = 1:parameters.max_macro_iter
        fprintf('\n=== Macro Iteration %d ===\n', macro_iter);
        
        % ========== 关键修改：调用update_social_reference函数 ==========
        % 更新社会影响参考值（按照论文定义）
        parameters = update_social_reference(parameters, v, macro_iter);
        
        % 存储社会影响相关值
        history_v_tilde(:, macro_iter) = parameters.v_tilde;
        history_v_current_avg(:, macro_iter) = parameters.v_current_avg;
        history_v_hist_avg(:, macro_iter) = parameters.v_hist_avg;
        
        % 显示社会影响参考值信息
        fprintf('社会影响参考值: MG1=%.3f, MG2=%.3f, MG3=%.3f\n', ...
                parameters.v_tilde(1), parameters.v_tilde(2), parameters.v_tilde(3));
        fprintf('当前平均消费: MG1=%.3f, MG2=%.3f, MG3=%.3f\n', ...
                parameters.v_current_avg(1), parameters.v_current_avg(2), parameters.v_current_avg(3));
        
        % 不再需要手动计算v_ref，因为已在update_social_reference中计算
        % 直接使用parameters中已更新的值
        
        for meso_iter = 1:parameters.max_meso_iter
            %% Phase 1: Evolutionary Dynamics (Micro-timescale)
            fprintf('  Meso Iteration %d: ', meso_iter);
            
            % 使用更新后的parameters
            [v, micro_converged] = evolutionary_dynamics(v, a, parameters, macro_iter);
            
            if micro_converged
                fprintf('Micro converged at iteration %d', meso_iter);
            else
                fprintf('Micro reached max iterations (%d)', parameters.max_micro_iter);
            end
            %% Phase 1: Evolutionary Dynamics (Micro-timescale)
            fprintf('  Meso Iteration %d: ', meso_iter);
            
            if micro_converged
                fprintf('Micro converged at iteration %d', meso_iter);
            else
                fprintf('Micro reached max iterations (%d)', parameters.max_micro_iter);
            end
            
            %% Phase 2: Unified Stackelberg-Noncooperative Dynamics
            [a_new, parameters] = stackelberg_noncooperative(a, v, parameters, meso_iter);
            
            % Record history
            history_a(macro_iter, meso_iter, :, :) = a_new;
            history_v(macro_iter, meso_iter, :, :) = v;
            
            % Calculate profit and satisfaction
            for j = 1:parameters.J
                history_profit(macro_iter, meso_iter, j) = mg_profit(j, a_new, v, parameters);
            end
            
            for i = 1:parameters.I
                satisfaction = consumer_satisfaction(i, 1, v, a_new, parameters, false);
                history_satisfaction(macro_iter, meso_iter, i) = satisfaction;
            end
            
            % Detailed price information output
            if print_detailed_prices && (meso_iter <= 3 || mod(meso_iter, 5) == 0 || meso_iter == parameters.max_meso_iter)
                fprintf('\n    Price Statistics: Range=[%.4f, %.4f], Std=%.4f\n', ...
                        min(a_new(:)), max(a_new(:)), std(a_new(:)));
            end
            
            % Check meso convergence
            if meso_iter > 1
                temp_v_prev = squeeze(history_v(macro_iter, meso_iter-1, :, :));
                temp_a_prev = squeeze(history_a(macro_iter, meso_iter-1, :, :));

                v_change = max(abs(v(:) - temp_v_prev(:)));
                a_change = max(abs(a_new(:) - temp_a_prev(:)));
                
                if v_change < parameters.epsilon_v_meso && a_change < parameters.epsilon_a_meso
                    fprintf(' -> Meso converged\n');
                    a = a_new;
                    break;
                elseif meso_iter == parameters.max_meso_iter
                    fprintf(' -> Meso reached max iterations\n');
                    a = a_new;
                else
                    fprintf(' -> v_change=%.6f, a_change=%.6f\n', v_change, a_change);
                    a = a_new;
                end
            else
                fprintf('\n');
                a = a_new;
            end
        end
        
        
        % Check overall convergence
        if macro_iter > 1
            temp_v_prev_macro = squeeze(history_v(macro_iter-1, end, :, :));
            temp_a_prev_macro = squeeze(history_a(macro_iter-1, end, :, :));

            macro_v_change = max(abs(v(:) - temp_v_prev_macro(:)));
            macro_a_change = max(abs(a(:) - temp_a_prev_macro(:)));

            if macro_v_change < parameters.epsilon_v_meso && macro_a_change < parameters.epsilon_a_meso
                fprintf('\nOverall convergence achieved at macro iteration %d\n', macro_iter);
                break;
            end
        end
    end
    
    % Extract final iteration counts
    final_macro_iter = macro_iter;
    if exist('meso_iter', 'var')
        final_meso_iter = meso_iter;
    else
        final_meso_iter = parameters.max_meso_iter;
    end
    
    % Prepare results structure
    results.final_macro_iter = final_macro_iter;
    results.final_meso_iter = final_meso_iter;
    results.history_a = history_a;
    results.history_v = history_v;
    results.history_profit = history_profit;
    results.history_satisfaction = history_satisfaction;
    results.a_final = a;
    results.v_final = v;
    results.parameters = parameters;
end