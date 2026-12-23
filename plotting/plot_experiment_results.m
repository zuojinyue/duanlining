function figures = plot_experiment_results(p,before,after,history,suppression, ...
    pcBefore,pcAfter,pcTarget,metrics)
%PLOT_EXPERIMENT_RESULTS 统一绘制论文实验一~三对应的三组图。

figA = p.figureNumbers(1);
figB = p.figureNumbers(2);
figC = p.figureNumbers(3);
roi = after.targetIndex;
timeOffset = after.time(roi(1));

% ===== 图3.9/3.12/3.15：波形优化与收敛 =====
figures.waveformOptimization = figure('Color','w', ...
    'Name',sprintf('图3.%d 波形设计优化前后对比',figA), ...
    'Position',[80 100 1450 430]);
tiledlayout(1,3,'TileSpacing','compact','Padding','compact');
nexttile;
plot_tf_panel(before.rx(roi),p,timeOffset,'(a) 优化前的回波时频图');
nexttile;
plot_tf_panel(after.rx(roi),p,timeOffset,'(b) 优化后的回波时频图');
nexttile;
plot(history.generation,history.best,'Color',[0 0.4470 0.7410], ...
    'LineWidth',1.8);
grid on; xlim([0 p.ga.maxGenerations]);
xlabel('迭代次数'); ylabel('相关性');
title('(c) 收敛曲线');

% ===== 图3.10/3.13/3.16：时频抑制与单独脉压结果 =====
figures.suppression = figure('Color','w', ...
    'Name',sprintf('图3.%d 干扰抑制前后脉压结果对比',figB), ...
    'Position',[80 50 1350 850]);
tiledlayout(3,2,'TileSpacing','compact','Padding','compact');

nexttile;
plot(0:numel(after.rx)-1,abs(after.rx),'k','LineWidth',0.75);
grid on; xlabel('采样点数'); ylabel('幅值'); title('(a) 回波时域图');

nexttile;
plot_tf_panel(suppression.rxClean(roi),p,timeOffset, ...
    '(b) 干扰抑制后的时频图');

nexttile;
plot_tf_panel(suppression.extractedFull,p,timeOffset, ...
    '(c) 受干扰子段提取');

nexttile;
plot_tf_panel(suppression.cleanedFull,p,timeOffset, ...
    '(d) 子段干扰抑制后叠加时频图');

% 原文图(e)/(f)：每幅脉压图分别除以自身最大值，在线性域显示0~1。
xBefore = 0:numel(pcBefore.magnitude)-1;
xAfter = 0:numel(pcAfter.magnitude)-1;
beforeLinear = pcBefore.magnitude/(max(pcBefore.magnitude)+eps);
afterLinear = pcAfter.magnitude/(max(pcAfter.magnitude)+eps);
[~,targetPeakIndex] = max(pcTarget.magnitude);
pcWindow = [max(0,targetPeakIndex-round(0.7*p.NsPulse)), ...
    min(numel(pcBefore.magnitude)-1,targetPeakIndex+round(1.3*p.NsPulse))];

nexttile;
plot(xBefore,beforeLinear,'Color',[0 0.4470 0.7410],'LineWidth',0.9);
grid on; ylim([0 1]); xlim(pcWindow);
xlabel('采样点数'); ylabel('归一化幅值');
title('(e) 干扰抑制前脉压结果');

nexttile;
plot(xAfter,afterLinear,'Color',[0 0.4470 0.7410],'LineWidth',0.9);
grid on; ylim([0 1]); xlim(pcWindow);
xlabel('采样点数'); ylabel('归一化幅值');
title('(f) 干扰抑制后脉压结果');

% ===== 图3.11/3.14/3.17：共同基准的dB对比 =====
% 原文对比图使用同一归一化基准，才能真实显示抑制量和目标损失。
commonReference = max(pcBefore.magnitude)+eps;
beforeDb = 20*log10(pcBefore.magnitude/commonReference+eps);
afterDb = 20*log10(pcAfter.magnitude/commonReference+eps);

figures.comparison = figure('Color','w', ...
    'Name',sprintf('图3.%d 干扰抑制前后脉压结果对比',figC));
plot(xBefore,beforeDb,'Color',[0 0.4470 0.7410],'LineWidth',0.9); hold on;
plot(xAfter,afterDb,'Color',[0.8500 0.3250 0.0980],'LineWidth',0.9);
grid on; xlim(pcWindow); ylim([p.display.pcComparisonFloor_dB 0]);
xlabel('采样点数'); ylabel('归一化幅值 / dB');
legend('干扰抑制前','干扰抑制后','Location','best');
title(sprintf('目标损失 %.2f dB，干扰峰值降低 %.2f dB', ...
    metrics.targetLoss_dB,metrics.jammerPeakReduction_dB));

if p.saveFigures
    exportgraphics(figures.waveformOptimization,fullfile(p.outputDir, ...
        sprintf('Fig3_%d_波形优化与收敛.png',figA)),'Resolution',200);
    exportgraphics(figures.suppression,fullfile(p.outputDir, ...
        sprintf('Fig3_%d_干扰抑制六联图.png',figB)),'Resolution',200);
    exportgraphics(figures.comparison,fullfile(p.outputDir, ...
        sprintf('Fig3_%d_脉压结果对比.png',figC)),'Resolution',200);
end
end

