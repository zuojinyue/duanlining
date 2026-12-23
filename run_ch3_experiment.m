function results = run_ch3_experiment(p)
%RUN_CH3_EXPERIMENT 第3.4节实验一、二、三共用主流程。

fprintf('\n========== %s ==========\n',p.name);
fprintf('建立式(3-3)归一化互相关峰值表...\n');
corrTable = build_subpulse_correlation_table(p);
links = build_jammer_links(p);
fprintf('有效转发关系数量：%d\n',size(links,1));

fprintf('执行排列遗传算法...\n');
[codeOptimized,gaHistory,gaInfo] = ga_optimize_code(p,corrTable,links);

fprintf('优化前编码：%s\n',mat2str(p.codeInitial));
fprintf('优化后编码：%s\n',mat2str(codeOptimized));
fprintf('原理计算目标函数：%.6f -> %.6f\n', ...
    gaInfo.initialCost,gaInfo.bestCost);
fprintf('论文图中约为：%.1f -> %.1f（仅对照，不参与定标）\n', ...
    p.paperReference.initialApprox,p.paperReference.finalApprox);

% 优化前后使用同一噪声种子，避免噪声差异影响时频图比较。
sceneBefore = simulate_scene(p,p.codeInitial,p.random.sceneSeed);
sceneAfter = simulate_scene(p,codeOptimized,p.random.sceneSeed);

fprintf('执行频率维滑窗、逐窗逆STFT及相关性目标识别...\n');
suppression = suppress_by_tf_sliding_window(sceneAfter.rx,sceneAfter,p);

pcBefore = pulse_compress(sceneAfter.rx,sceneAfter.tx,p);
pcAfter = pulse_compress(suppression.rxClean,sceneAfter.tx,p);
pcTarget = pulse_compress(sceneAfter.targetEcho,sceneAfter.tx,p);
metrics = evaluate_exp1(sceneAfter,suppression,pcBefore,pcAfter,pcTarget,p);

if ~exist(p.outputDir,'dir')
    mkdir(p.outputDir);
end
figures = plot_experiment_results(p,sceneBefore,sceneAfter,gaHistory, ...
    suppression,pcBefore,pcAfter,pcTarget,metrics);

results = struct;
results.parameters = p;
results.codeInitial = p.codeInitial;
results.codeOptimized = codeOptimized;
results.correlationTable = corrTable;
results.jammerLinks = links;
results.gaHistory = gaHistory;
results.gaInfo = gaInfo;
results.sceneBefore = sceneBefore;
results.sceneAfter = sceneAfter;
results.suppression = suppression;
results.pcBefore = pcBefore;
results.pcAfter = pcAfter;
results.pcTarget = pcTarget;
results.metrics = metrics;

figA = p.figureNumbers(1); figB = p.figureNumbers(2); figC = p.figureNumbers(3);
results.figureFiles = struct( ...
    'waveformOptimization',fullfile(p.outputDir, ...
        sprintf('Fig3_%d_波形优化与收敛.png',figA)), ...
    'suppression',fullfile(p.outputDir, ...
        sprintf('Fig3_%d_干扰抑制六联图.png',figB)), ...
    'comparison',fullfile(p.outputDir, ...
        sprintf('Fig3_%d_脉压结果对比.png',figC)));

save(fullfile(p.outputDir,[p.experimentId '_results.mat']), ...
    'results','-v7.3');

fprintf('受干扰子脉冲：%s\n', ...
    mat2str(suppression.jammedSubpulseIndices));
fprintf('目标损失：%.3f dB\n',metrics.targetLoss_dB);
fprintf('干扰区峰值降低：%.3f dB\n',metrics.jammerPeakReduction_dB);
fprintf('结果目录：%s\n',p.outputDir);
end

