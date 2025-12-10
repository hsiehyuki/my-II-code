function generate_detailed_analysis(results, parameters)
    % Generate detailed analysis and plots following your exact output format
    
    % Extract results
    final_macro_iter = results.final_macro_iter;
    final_meso_iter = results.final_meso_iter;
    history_a = results.history_a;
    history_v = results.history_v;
    history_profit = results.history_profit;
    history_satisfaction = results.history_satisfaction;
    a_final = results.a_final;
    v_final = results.v_final;
    
    % Flatten history for analysis
    final_history_a = zeros(final_macro_iter, parameters.I, parameters.J);
    final_history_v = zeros(final_macro_iter, parameters.I, parameters.J);
    final_history_profit = zeros(final_macro_iter, parameters.J);
    final_history_satisfaction = zeros(final_macro_iter, parameters.I);

    for t = 1:final_macro_iter
        final_history_a(t, :, :) = squeeze(history_a(t, final_meso_iter, :, :));
        final_history_v(t, :, :) = squeeze(history_v(t, final_meso_iter, :, :));
        final_history_profit(t, :) = squeeze(history_profit(t, final_meso_iter, :));
        final_history_satisfaction(t, :) = squeeze(history_satisfaction(t, final_meso_iter, :));
    end

    %% ==================== Generate Data Report ====================
    fprintf('\nGenerating detailed data report...\n');

    report_filename = 'figure1_data_report.txt';
    fid = fopen(report_filename, 'w');

    fprintf(fid, 'FIGURE 1 DATA ANALYSIS REPORT\n');
    fprintf(fid, '=============================\n\n');

    % Price evolution data
    fprintf(fid, '1. PRICE EVOLUTION DATA (Macro Iteration x Consumer)\n');
    fprintf(fid, '===================================================\n');
    for j = 1:parameters.J
        fprintf(fid, '\nMG %d Prices ($/kWh):\n', j);
        fprintf(fid, 'Iter\\Cons');
        for i = 1:parameters.I
            fprintf(fid, '\tC%d(α=%.2f)', i, parameters.alpha(i));
        end
        fprintf(fid, '\n');
        
        key_iters = [1, round(final_macro_iter/4), round(final_macro_iter/2), ...
                     round(3*final_macro_iter/4), final_macro_iter];
        for t = key_iters
            if t <= final_macro_iter
                fprintf(fid, '%d', t);
                prices_t = squeeze(final_history_a(t, :, j));
                for i = 1:parameters.I
                    fprintf(fid, '\t%.4f', prices_t(i));
                end
                fprintf(fid, '\n');
            end
        end
    end

    % Profit data
    fprintf(fid, '\n\n2. PROFIT EVOLUTION DATA ($)\n');
    fprintf(fid, '===========================\n');
    fprintf(fid, 'Iter\\MG\tMG1\tMG2\tMG3\n');
    for t = key_iters
        if t <= final_macro_iter
            fprintf(fid, '%d\t%.2f\t%.2f\t%.2f\n', t, ...
                    final_history_profit(t, 1), final_history_profit(t, 2), final_history_profit(t, 3));
        end
    end

    % Satisfaction data
    fprintf(fid, '\n\n3. SATISFACTION EVOLUTION DATA\n');
    fprintf(fid, '=============================\n');
    fprintf(fid, 'Iter\\Cons');
    for i = 1:parameters.I
        fprintf(fid, '\tC%d', i);
    end
    fprintf(fid, '\n');
    for t = key_iters
        if t <= final_macro_iter
            fprintf(fid, '%d', t);
            for i = 1:parameters.I
                fprintf(fid, '\t%.4f', final_history_satisfaction(t, i));
            end
            fprintf(fid, '\n');
        end
    end

    fclose(fid);
    fprintf('Data report saved to: %s\n', report_filename);

    %% ==================== Detailed Price Analysis ====================
    fprintf('\n\n=== Final Detailed Price Analysis ===\n');

    % 1. Price matrix detailed output
    fprintf('\n1. Final Price Matrix ($/kWh):\n');
    fprintf('MG\\Consumer');
    for i = 1:parameters.I
        fprintf('\tConsumer%d', i);
    end
    fprintf('\tMarginal Cost\tMG Avg Price\n');

    for j = 1:parameters.J
        fprintf('MG%d', j);
        mg_prices = a_final(:, j)';
        for i = 1:parameters.I
            fprintf('\t%.4f', mg_prices(i));
        end
        fprintf('\t%.4f\t\t%.4f\n', parameters.c1(j), mean(mg_prices));
    end

    fprintf('Consumer Avg');
    for i = 1:parameters.I
        consumer_avg = mean(a_final(i, :));
        fprintf('\t%.4f', consumer_avg);
    end
    fprintf('\t-\t\t%.4f\n', mean(a_final(:)));

    % 2. Analysis by consumer with all personality parameters
    fprintf('\n2. Analysis by Consumer:\n');
    fprintf('Consumer\tα\tβ\tγ\tλ\tAvg Price($/kWh)\n');
    for i = 1:parameters.I
        avg_price_i = mean(a_final(i, :));
        fprintf('C%d\t%.3f\t%.3f\t%.3f\t%.3f\t%.4f\n', i, parameters.alpha(i), parameters.beta(i), parameters.gamma(i), parameters.lambda(i), avg_price_i);
    end

    % 3. Analysis by MG
    fprintf('\n3. Analysis by MG:\n');
    fprintf('MG\tMarginal Cost($/kWh)\tAvg Price($/kWh)\tPrice Markup(%%)\n');
    for j = 1:parameters.J
        marginal_cost_kwh = parameters.c1(j) + parameters.c2 + parameters.c3 * 0.05;
        avg_price_j = mean(a_final(:, j));
        markup = (avg_price_j - marginal_cost_kwh) / marginal_cost_kwh * 100;
        fprintf('MG%d\t%.4f\t\t%.4f\t\t%.1f%%\n', j, marginal_cost_kwh, avg_price_j, markup);
    end

    % 4. Price vs all personality parameters correlation analysis
    fprintf('\n4. Price vs Personality Parameter Correlation Analysis:\n');
    consumer_avg_prices = mean(a_final, 2);
    corr_alpha = corr(parameters.alpha', consumer_avg_prices);
    corr_beta = corr(parameters.beta', consumer_avg_prices);
    corr_gamma = corr(parameters.gamma', consumer_avg_prices);
    corr_lambda = corr(parameters.lambda', consumer_avg_prices);

    fprintf('Parameter\tCorrelation with Avg Price\n');
    fprintf('α\t%.4f\n', corr_alpha);
    fprintf('β\t%.4f\n', corr_beta);
    fprintf('γ\t%.4f\n', corr_gamma);
    fprintf('λ\t%.4f\n', corr_lambda);

    % 5. Price differentiation analysis
    fprintf('\n5. Price Differentiation Analysis:\n');
    fprintf('Total Price Range: %.4f $/kWh\n', range(a_final(:)));
    fprintf('Average Price Difference: %.4f $/kWh\n', mean(std(a_final, 0, 2)));
    fprintf('Price Coefficient of Variation: %.4f\n', std(a_final(:))/mean(a_final(:)));

    max_personalization_effect = (max(consumer_avg_prices) - min(consumer_avg_prices)) / mean(a_final(:)) * 100;
    fprintf('Maximum Personalized Pricing Difference: %.1f%% (relative to homogeneous pricing)\n', max_personalization_effect);

    %% ==================== Result Visualization ====================
    fprintf('\nGenerating plots...\n');

    % Plot 1: Main results figure
    figure('Position', [100, 100, 1200, 800]);

    % Subplots 1-3: Prices for each MG
    for j = 1:parameters.J
        subplot(2, 3, j);
        mg_prices_evolution = zeros(final_macro_iter, parameters.I);
        for t = 1:final_macro_iter
            mg_prices_evolution(t, :) = squeeze(final_history_a(t, :, j));
        end
        plot(1:final_macro_iter, mg_prices_evolution, 'LineWidth', 1.5);
        xlabel('Macro Iteration');
        ylabel('Price ($/kWh)');
        title(sprintf('MG %d Prices to Consumers', j));
        legend(arrayfun(@(x) sprintf('Consumer%d (α=%.2f)', x, parameters.alpha(x)), 1:parameters.I, 'UniformOutput', false), ...
               'Location', 'best');
        grid on;
    end

    % Subplot 4: MG profits evolution
    subplot(2, 3, 4);
    plot(1:final_macro_iter, final_history_profit, 'LineWidth', 1.5);
    xlabel('Macro Iteration');
    ylabel('Profit ($)');
    title('MG Profit Evolution');
    legend('MG 1', 'MG 2', 'MG 3', 'Location', 'best');
    grid on;

    % Subplot 5: Consumer satisfaction evolution
    subplot(2, 3, 5);
    plot(1:final_macro_iter, final_history_satisfaction, 'LineWidth', 1.5);
    xlabel('Macro Iteration');
    ylabel('Satisfaction');
    title('Consumer Satisfaction Evolution');
    legend(arrayfun(@(x) sprintf('Consumer%d', x), 1:parameters.I, 'UniformOutput', false), ...
           'Location', 'best');
    grid on;

    % Subplot 6: Price vs all personality parameters relationship
    subplot(2, 3, 6);
    avg_price = mean(a_final, 2);
    personality_composite = parameters.alpha' + parameters.beta' + parameters.gamma' + parameters.lambda';
    scatter(personality_composite, avg_price, 100, 'filled');
    xlabel('Composite Personality Score (α+β+γ+λ)');
    ylabel('Average Price ($/kWh)');
    title('Price vs Composite Personality');
    for i = 1:parameters.I
        text(personality_composite(i), avg_price(i), sprintf('C%d', i), 'FontSize', 8);
    end
    grid on;

    corr_composite = corr(personality_composite, avg_price);
    corr_text = sprintf('Correlation: %.4f', corr_composite);
    text(0.05, 0.95, corr_text, 'Units', 'normalized', 'FontSize', 10, ...
         'BackgroundColor', [1 1 1 0.8], 'VerticalAlignment', 'top');

    sgtitle('Multi-Timescale Game with Strict PT Formulation', 'FontSize', 14, 'FontWeight', 'bold');
    saveas(gcf, 'strict_pt_simulation_results.png');
    fprintf('Main results figure saved as strict_pt_simulation_results.png\n');

    %% ==================== Additional Detailed Plots ====================

    % Plot 2: Personality parameter analysis
    figure('Position', [100, 100, 1200, 800]);

    % Subplot 1: Price vs individual personality parameters
    subplot(2, 3, 1);
    scatter(parameters.alpha, avg_price, 100, 'filled');
    xlabel('Gain Sensitivity α');
    ylabel('Average Price ($/kWh)');
    title('Price vs α');
    for i = 1:parameters.I
        text(parameters.alpha(i), avg_price(i), sprintf('C%d', i), 'FontSize', 8);
    end
    grid on;

    subplot(2, 3, 2);
    scatter(parameters.beta, avg_price, 100, 'filled');
    xlabel('Loss Sensitivity β');
    ylabel('Average Price ($/kWh)');
    title('Price vs β');
    for i = 1:parameters.I
        text(parameters.beta(i), avg_price(i), sprintf('C%d', i), 'FontSize', 8);
    end
    grid on;

    subplot(2, 3, 3);
    scatter(parameters.gamma, avg_price, 100, 'filled');
    xlabel('Loss Aversion γ');
    ylabel('Average Price ($/kWh)');
    title('Price vs γ');
    for i = 1:parameters.I
        text(parameters.gamma(i), avg_price(i), sprintf('C%d', i), 'FontSize', 8);
    end
    grid on;

    subplot(2, 3, 4);
    scatter(parameters.lambda, avg_price, 100, 'filled');
    xlabel('Social Influence λ');
    ylabel('Average Price ($/kWh)');
    title('Price vs λ');
    for i = 1:parameters.I
        text(parameters.lambda(i), avg_price(i), sprintf('C%d', i), 'FontSize', 8);
    end
    grid on;

    % Subplot 5: Correlation matrix
    subplot(2, 3, 5);
    personality_matrix = [parameters.alpha', parameters.beta', parameters.gamma', parameters.lambda', avg_price];
    corr_matrix = corrcoef(personality_matrix);
    imagesc(corr_matrix);
    colorbar;
    xticks(1:5);
    yticks(1:5);
    xticklabels({'α', 'β', 'γ', 'λ', 'Price'});
    yticklabels({'α', 'β', 'γ', 'λ', 'Price'});
    title('Correlation Matrix');
    for i = 1:5
        for j = 1:5
            text(j, i, sprintf('%.2f', corr_matrix(i,j)), 'HorizontalAlignment', 'center', 'Color', 'white');
        end
    end

    % Subplot 6: 3D scatter
    subplot(2, 3, 6);
    scatter3(parameters.alpha, parameters.gamma, avg_price, 100, avg_price, 'filled');
    xlabel('α');
    ylabel('γ');
    zlabel('Avg Price');
    title('3D: α, γ vs Price');
    colorbar;
    grid on;

    sgtitle('Personality Parameter Analysis', 'FontSize', 14, 'FontWeight', 'bold');
    saveas(gcf, 'personality_parameter_analysis.png');
    fprintf('Personality parameter analysis saved as personality_parameter_analysis.png\n');

    %% ==================== Final Summary ====================
    fprintf('\n=== Final Result Summary ===\n');
    fprintf('Final Price Matrix (Consumer x MG, $/kWh):\n');
    disp(a_final);
    fprintf('\nFinal Demand Matrix (Consumer x MG, kWh):\n');
    disp(v_final);

    fprintf('\nStrict PT formulation simulation completed successfully!\n');
    fprintf('All results and plots have been generated and saved.\n');
end