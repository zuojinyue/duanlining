%% 第三章 3.4 实验一完整复现入口
% 运行本脚本即可完成：
% 1) 优化前/后的回波时频图；2) GA收敛曲线；
% 3) 回波时域图；4) 受干扰子段提取图；
% 5) 论文式频率滑窗干扰抑制；6) 脉压结果。

clear; clc; close all;

projectRoot = fileparts(mfilename('fullpath'));
addpath(genpath(projectRoot));

p = config_exp1(projectRoot);
results = run_ch3_experiment(p);

assignin('base','ch3_exp1_results',results);
fprintf('\n结果结构体已保存到工作区变量 ch3_exp1_results。\n');

