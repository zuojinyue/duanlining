%% 第三章3.4实验二完整入口
clear; clc; close all;
projectRoot = fileparts(mfilename('fullpath'));
addpath(genpath(projectRoot));
p = config_exp2(projectRoot);
results = run_ch3_experiment(p);
assignin('base','ch3_exp2_results',results);

