%% 不运行完整场景，快速检查三个实验的目标函数和转发关系
clear; clc;
projectRoot = fileparts(mfilename('fullpath'));
addpath(genpath(projectRoot));

configs = {@config_exp1,@config_exp2,@config_exp3};
for e = 1:3
    p = configs{e}(projectRoot);
    table = build_subpulse_correlation_table(p);
    links = build_jammer_links(p);
    [cost,terms] = code_correlation_cost(p.codeInitial,table,links);

    fprintf('\n===== %s =====\n',p.name);
    fprintf('K=%d，转发关系数=%d，初始目标函数=%.6f\n', ...
        p.K,size(links,1),cost);
    disp('转发关系 [源子脉冲 目标子脉冲 干扰机编号]：');
    disp(links);
    disp('各项Gamma_k：');
    disp(terms.');
    assert(all(terms>=0) && all(terms<=p.correlation.percentScale+1e-9), ...
        '归一化相关性超出合法范围。');
end
fprintf('\n目标函数与转发关系检查完成。\n');

