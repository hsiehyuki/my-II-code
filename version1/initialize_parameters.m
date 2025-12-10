function parameters = initialize_parameters()
    % System parameters
    parameters.I = 5;  % Number of consumers
    parameters.J = 3;  % Number of MGs

    % MG parameters (consistent with your paper)
    c1_MWh = [80, 82, 81];  % Production marginal cost ($/MWh)
    parameters.c1 = c1_MWh / 1000;     % Convert to $/kWh
    parameters.c2 = 2.0 / 1000;        % Network service fee ($/kWh)
    parameters.c3 = 1.5 / 1000;        % Transmission loss penalty ($/kWh)
    parameters.c4 = 0.5 / 1000;        % Storage usage fee ($/kWh)
    parameters.G_max = [50, 45, 48];   % MG maximum generation capacity (kWh)
    parameters.F = [100, 100, 100] / 1000;  % Fixed cost ($)
    
    % ========== 新增的储能系统参数 ==========
    parameters.V_cap = [50, 60, 70];          % Battery capacity (kWh) for each MG
    parameters.SoC_prev = [0.5, 0.6, 0.5];    % Initial state of charge (0-1) for each MG
    parameters.eta_ch = [0.95, 0.90, 0.92];   % Charging efficiency (0-1) for each MG
    parameters.eta_dis = [0.90, 0.85, 0.88];  % Discharging efficiency (0-1) for each MG
    parameters.SoC_std = [0.2, 0.2, 0.2];  % Standard state of charge (0-1) for each MG
    % Consumer parameters
    parameters.c5 = 0.8;           % Price sensitivity coefficient
    parameters.c6 = 10;            % Self-generation value perception coefficient
    parameters.v0 = 1;             % Baseline energy (kWh)

    % PT parameters (personality parameters) - consistent with paper
    parameters.alpha = [0.95, 0.84, 0.81, 0.88, 0.87];  % Gain sensitivity
    parameters.beta = [0.95, 0.84, 0.81, 0.88, 0.87];   % Loss sensitivity  
    parameters.gamma = [2.13, 2.25, 2.19, 2.22, 2.17];  % Loss aversion coefficient

    % Social influence parameters
    parameters.lambda = [0.2, 0.2, 0.2, 0.2, 0.2];  % Social influence coefficient
    parameters.theta = 0.7;                          % Current vs historical weight
    
    %社会学习系数
    parameters.mu = [0.05, 0.08, 0.03, 0.06, 0.04]; % [0.01, 0.2] 之间
    
    % Reference interval [v_min, v_max]
    parameters.v_min = [8, 9, 10, 8, 8];   % Minimum demand
    parameters.v_max = [15, 16, 17, 15, 15]; % Maximum demand
    
    % 初始化 v 矩阵，注意这里我们只初始化一次
    parameters.v = zeros(parameters.I, parameters.J);
for i = 1:parameters.I
    for j = 1:parameters.J
        % 基础需求 + 个性化调整
        base_demand = 5;
        
        % 根据个性参数调整需求
        % 高α（增益敏感）消费者初始需求较高
        % 高γ（损失厌恶）消费者初始需求较低
        % 高λ（社会影响）消费者需求接近平均
        
        alpha_effect = 0.5 * (parameters.alpha(i) - mean(parameters.alpha)) / std(parameters.alpha);
        gamma_effect = -0.3 * (parameters.gamma(i) - mean(parameters.gamma)) / std(parameters.gamma);
        
        personalized_demand = base_demand * (1 + alpha_effect + gamma_effect);
        
        % 确保在合理范围内
        parameters.v(i, j) = max(3, min(7, personalized_demand));
    end
end
     parameters.v_prev = zeros(parameters.I, parameters.J);
     
    % 初始化社会影响参考值
    % 使用初始v矩阵计算初始平均
    initial_v = 5 * ones(parameters.I, parameters.J);
    parameters.v_current_avg = mean(initial_v, 1)';   % 当前平均，初始时就是初始v的平均
    parameters.v_historical_avg = parameters.v_current_avg;   % 初始时历史平均等于当前平均
    parameters.v_tilde = parameters.v_current_avg;   % 初始加权平均等于当前平均（因为t=1，θ=1）
    parameters.time_step = 1;   % 初始时间步为1
    
    % Self-generation amount
    parameters.v_self = [4.88, 5.41, 5.99, 4.58, 4.64];  % kWh

    % Price constraints
    parameters.a_min = 0.05;  % Minimum price ($/kWh)
    parameters.a_max = 0.30;  % Maximum price ($/kWh)

    % Transmission efficiency
    parameters.eta_trans = 0.95 * ones(parameters.I, parameters.J);%all elements are 0.95

    % Iteration parameters
    parameters.max_macro_iter = 100;      % Maximum macro iterations
    parameters.max_meso_iter = 20;        % Maximum meso iterations  
    parameters.max_micro_iter = 30;        % Maximum micro iterations
    parameters.epsilon_v_micro = 1e-3;    % Micro convergence threshold
    parameters.epsilon_v_meso = 1e-4;     % Meso convergence threshold  
    parameters.epsilon_a_meso = 1e-4;     % Meso price convergence threshold
    parameters.kappa = 0.002;             % Consumer learning rate

    % Initialize variables (using your initialization strategy)
    marginal_cost_avg = mean(parameters.c1) + mean(parameters.c2) + mean(parameters.c3) * 0.05;
    a_base = marginal_cost_avg * 1.5;
    parameters.a = a_base * ones(parameters.I, parameters.J);
    parameters.a = max(parameters.a_min, min(parameters.a_max * 0.7, parameters.a));
    
     parameters.v_hist_avg = parameters.v_tilde; 
     parameters.v_current_avg_prev = parameters.v_current_avg;
   
end