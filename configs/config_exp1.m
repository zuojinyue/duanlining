function p = config_exp1(projectRoot)
%CONFIG_EXP1 第3.4节实验一：单个间歇采样直接转发干扰。
% 论文参数来自表3.2、表3.3；论文未公开的GA/STFT参数集中列在后半部分。

if nargin < 1
    projectRoot = fileparts(fileparts(mfilename('fullpath')));
end

p.experimentId = 'exp1';
p.experimentNumber = 1;
p.name = '实验一：单个间歇采样直接转发干扰';
p.figureNumbers = [9 10 11];

% ===== 表3.2：雷达波形和目标参数 =====
p.c = 3e8;
p.fc = 8e9;
p.fs = 100e6;
p.K = 10;
p.Tsub = 3e-6;
p.Bsub = 5e6;
p.Btotal = 50e6;
p.targetRange = 10e3;
p.targetVelocity = 50;
p.SNR_dB = 5;

% ===== 表3.3：间歇采样转发干扰参数 =====
p.jammers = struct( ...
    'sampleWidth',3e-6, ...
    'samplePeriod',6e-6, ...
    'forwardCount',1, ...
    'JSR_dB',20, ...
    'startOffset',0, ...          % 原文三组实验均为同步采样
    'propagationOffset',0);

% 图3.9(a)对应的指定初始排列。
p.codeInitial = [9 5 1 10 8 4 3 6 7 2];

% ===== 式(3-3)/(3-4)离散实现 =====
% Gamma_k取两段子脉冲的归一化互相关峰值(百分数)，再按所有转发关系直接求和。
% 不使用反推时延，不把初始值强制缩放到60。
p.correlation.percentScale = 100;

% ===== 原文未公开的遗传算法参数 =====
p.ga.populationSize = 60;
p.ga.maxGenerations = 100;
p.ga.crossoverRate = 0.85;
p.ga.mutationRate = 0.25;
p.ga.eliteCount = 2;
p.ga.tolerance = 1e-8;

% ===== 原文未公开的时频滑窗参数 =====
p.tf.windowLength = 64;
p.tf.hopLength = 16;
p.tf.nfft = 512;
p.tf.frequencyWindowWidth = 8e6;
p.tf.frequencyStep = 0.5e6;

% ===== 显示参数 =====
p.display.windowLength = 128;
p.display.overlapLength = 112;
p.display.nfft = 1024;
p.display.dynamicRange_dB = 55;
p.display.frequencyLimit_MHz = 50;
p.display.tfColorLimits_dB = [0 55];
p.display.pcComparisonFloor_dB = -80;

% ===== 可复现随机种子（原文未公开） =====
p.random.gaSeed = 2027;
p.random.sceneSeed = 2028;

p.guardTime = 20e-6;
p.saveFigures = true;
p.outputDir = fullfile(projectRoot,'results',p.experimentId);

% 仅作为结果核对，不参与适应度计算或曲线缩放。
p.paperReference.initialApprox = 60;
p.paperReference.finalApprox = 12;
p.paperReference.convergedGenerationApprox = 20;

p = finalize_config(p);
end

