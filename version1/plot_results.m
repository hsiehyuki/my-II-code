function plot_results(results, parameters)
    % Plot all result graphs

    % 1. Price evolution (similar to paper Figure 4)
    figure('Position', [100, 100, 1200, 800]);
    for j = 1:parameters.J
        subplot(2, 2, 1);
        hold on;
        prices = squeeze(results.a(:, j, :));
        plot(1:parameters.T, prices', 'LineWidth', 1.5);
    end
    title('Microgrid Prices Evolution');
    xlabel('Time (hours)');
    ylabel('Price ($/kWh)');
    legend('MG1-C1', 'MG1-C2', 'MG1-C3', 'MG1-C4', 'MG1-C5', ...
           'MG2-C1', 'MG2-C2', 'MG2-C3', 'MG2-C4', 'MG2-C5', ...
           'MG3-C1', 'MG3-C2', 'MG3-C3', 'MG3-C4', 'MG3-C5', ...
           'Location', 'eastoutside');
    grid on;

    % 2. Demand evolution (similar to paper Figure 5)
    subplot(2, 2, 2);
    for j = 1:parameters.J
        hold on;
        demands = squeeze(results.v(:, j, :));
        plot(1:parameters.T, demands', 'LineWidth', 1.5);
    end
    title('Consumer Demand Evolution');
    xlabel('Time (hours)');
    ylabel('Demand (kWh)');
    legend('MG1-C1', 'MG1-C2', 'MG1-C3', 'MG1-C4', 'MG1-C5', ...
           'MG2-C1', 'MG2-C2', 'MG2-C3', 'MG2-C4', 'MG2-C5', ...
           'MG3-C1', 'MG3-C2', 'MG3-C3', 'MG3-C4', 'MG3-C5', ...
           'Location', 'eastoutside');
    grid on;

    % 3. Consumer satisfaction (similar to paper Figure 7)
    subplot(2, 2, 3);
    plot(1:parameters.T, results.S', 'LineWidth', 2);
    title('Consumer Satisfaction');
    xlabel('Time (hours)');
    ylabel('Satisfaction');
    legend('Consumer 1', 'Consumer 2', 'Consumer 3', 'Consumer 4', 'Consumer 5');
    grid on;

    % 4. Microgrid profits (similar to paper Figure 8)
    subplot(2, 2, 4);
    plot(1:parameters.T, results.U', 'LineWidth', 2);
    title('Microgrid Profits');
    xlabel('Time (hours)');
    ylabel('Profit ($)');
    legend('MG1', 'MG2', 'MG3');
    grid on;
end