function p = config_exp3(projectRoot)
%CONFIG_EXP3 第3.4节实验三：两个同采样时长的间歇采样转发干扰机。
% 参数来自论文表3.6、表3.7。

if nargin < 1
    projectRoot = fileparts(fileparts(mfilename('fullpath')));
end
p = config_exp2(projectRoot);

p.experimentId = 'exp3';
p.experimentNumber = 3;
p.name = '实验三：两个同采样时长的间歇采样转发干扰机';
p.figureNumbers = [15 16 17];

% ===== 表3.6与实验二雷达参数一致 =====
% ===== 表3.7：两个同步采样干扰机 =====
j1 = struct( ...
    'sampleWidth',2e-6, ...
    'samplePeriod',4e-6, ...
    'forwardCount',1, ...
    'JSR_dB',20, ...
    'startOffset',0, ...
    'propagationOffset',0);
j2 = struct( ...
    'sampleWidth',2e-6, ...
    'samplePeriod',6e-6, ...
    'forwardCount',2, ...
    'JSR_dB',20, ...
    'startOffset',0, ...
    'propagationOffset',0);
p.jammers = [j1 j2];

rng(2046,'twister');
p.codeInitial = randperm(p.K);
p.random.gaSeed = 2047;
p.random.sceneSeed = 2048;

p.outputDir = fullfile(projectRoot,'results',p.experimentId);
p.paperReference.initialApprox = 115;
p.paperReference.finalApprox = 35;
p.paperReference.convergedGenerationApprox = NaN;

p = finalize_config(p);
end

