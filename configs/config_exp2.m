function p = config_exp2(projectRoot)
%CONFIG_EXP2 第3.4节实验二：单个间歇采样重复转发干扰。
% 参数来自论文表3.4、表3.5。

if nargin < 1
    projectRoot = fileparts(fileparts(mfilename('fullpath')));
end
p = config_exp1(projectRoot);

p.experimentId = 'exp2';
p.experimentNumber = 2;
p.name = '实验二：单个间歇采样重复转发干扰';
p.figureNumbers = [12 13 14];

% ===== 表3.4 =====
p.K = 15;
p.Tsub = 2e-6;
p.Bsub = 3.3e6;
p.Btotal = 50e6;
% fc、距离、目标个数、SNR、速度和采样率与实验一相同。

% ===== 表3.5 =====
p.jammers = struct( ...
    'sampleWidth',2e-6, ...
    'samplePeriod',6e-6, ...
    'forwardCount',2, ...
    'JSR_dB',20, ...
    'startOffset',0, ...
    'propagationOffset',0);

% 原文只说明随机产生编码，没有公布具体数组；固定随机种子便于复现实验。
rng(2036,'twister');
p.codeInitial = randperm(p.K);
p.random.gaSeed = 2037;
p.random.sceneSeed = 2038;

p.outputDir = fullfile(projectRoot,'results',p.experimentId);
p.paperReference.initialApprox = 60;
p.paperReference.finalApprox = 18;
p.paperReference.convergedGenerationApprox = NaN;

p = finalize_config(p);
end

