%% 第三章3.4实验三完整入口
clear; clc; close all;
projectRoot = fileparts(mfilename('fullpath'));
addpath(genpath(projectRoot));
p = config_exp3(projectRoot);
results = run_ch3_experiment(p);
assignin('base','ch3_exp3_results',results);

