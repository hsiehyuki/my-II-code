%% Main Simulation Program: Demand Response Scheme Based on Game Prospect Theory

clear; clc; close all;

%% Initialize parameters
parameters = initialize_parameters();

%% Run multi-timescale algorithm
results = algorithm1(parameters);

%% Generate detailed analysis and plots
generate_detailed_analysis(results, parameters);

fprintf('Simulation completed successfully!\n');