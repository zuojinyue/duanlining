%% 依次运行论文第3.4节实验一、实验二、实验三
clear; clc; close all;
projectRoot = fileparts(mfilename('fullpath'));
addpath(genpath(projectRoot));

allResults = cell(1,3);
allResults{1} = run_ch3_experiment(config_exp1(projectRoot));
close all;
allResults{2} = run_ch3_experiment(config_exp2(projectRoot));
close all;
allResults{3} = run_ch3_experiment(config_exp3(projectRoot));

assignin('base','ch3_all_results',allResults);
fprintf('\n三个实验全部运行完成。\n');

