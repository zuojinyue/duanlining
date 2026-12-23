function scene = simulate_scene(p,code,noiseSeed)
%SIMULATE_SCENE 生成目标回波、间歇采样转发干扰和噪声。
%   输入：
%     p         —— 配置结构体
%     code      —— 1×K 编码序列（1:K 的排列）
%     noiseSeed —— 噪声随机种子
%   输出：
%     scene     —— 场景结构体，含目标回波、干扰、噪声、总回波 rx 及元信息

% 生成发射波形：tx 全脉冲、subpulses 子脉冲矩阵、frequencyOffsets 各子脉冲中心频点
[tx,subpulses,frequencyOffsets] = generate_waveform(code,p);
% 接收窗总长度 = 目标时延采样点 + 脉冲采样点 + 保护时间采样点
Nobs = p.targetDelaySamples+p.NsPulse+round(p.guardTime*p.fs);
% 接收窗时间轴
t = (0:Nobs-1)/p.fs;
% 目标回波在接收窗中的索引：从目标时延开始，长度 = 全脉冲
targetIndex = p.targetDelaySamples+(1:p.NsPulse);

% 初始化目标回波（复数，长度 Nobs）
targetEcho = complex(zeros(1,Nobs));
% 目标回波 = 发射波形 × 多普勒相位（只在回波段加多普勒）
targetEcho(targetIndex) = tx.*exp(1j*2*pi*p.targetDoppler*t(targetIndex));
% 目标回波平均功率（用于后续 JSR/SNR 定标）
targetPower = mean(abs(targetEcho(targetIndex)).^2);

% 初始化总干扰回波（长度 Nobs）
jammerEcho = complex(zeros(1,Nobs));
% 初始化"脉冲内哪些样本被干扰"的掩码（长度 = NsPulse）
jammerMaskPulse = false(1,p.NsPulse);
% 各干扰机独立回波（每行一个干扰机）
individualJammers = complex(zeros(numel(p.jammers),Nobs));

% 逐个干扰机生成回波
for m = 1:numel(p.jammers)
    % 生成第 m 个干扰机的基带转发波形 jamBase 及其活跃掩码 mask
    [jamBase,mask] = build_isrj_waveform(tx,p,p.jammers(m));
    % 干扰的时延 = 目标时延 + 干扰机额外传播时延（同步场景 propagationOffset=0）
    delay = p.targetDelaySamples+round(p.jammers(m).propagationOffset*p.fs);
    % 干扰在接收窗中的索引
    idx = delay+(1:p.NsPulse);
    % 有效性检查：索引不超出接收窗
    valid = idx >= 1 & idx <= Nobs;
    % 临时容器：把基带干扰放到接收窗对应位置
    temp = complex(zeros(1,Nobs));
    temp(idx(valid)) = jamBase(valid);

    % 找干扰活跃样本（非零）
    active = abs(temp) > 0;
    % 若该干扰机没有产生任何有效转发片段，报错
    if ~any(active)
        error('第%d个干扰机没有产生有效转发片段，请检查采样参数。',m);
    end
    % 干扰活跃段的平均功率
    rawPower = mean(abs(temp(active)).^2);
    % 按 JSR 定标：让干扰功率 = 目标功率 × 10^(JSR/10)
    scale = sqrt(targetPower*10^(p.jammers(m).JSR_dB/10)/(rawPower+eps));
    % 定标后的干扰
    temp = scale*temp;
    % 保存该干扰机独立回波
    individualJammers(m,:) = temp;
    % 累加到总干扰
    jammerEcho = jammerEcho+temp;
    % 合并活跃掩码（多干扰机取并集）
    jammerMaskPulse = jammerMaskPulse | mask;
end

% 固定噪声随机种子
rng(noiseSeed,'twister');
% 噪声功率 = 目标功率 / 10^(SNR/10)
noisePower = targetPower/10^(p.SNR_dB/10);
% 复白高斯噪声（实部虚部各方差 noisePower/2）
noise = sqrt(noisePower/2)*(randn(1,Nobs)+1j*randn(1,Nobs));
% 总回波 = 目标 + 干扰 + 噪声
rx = targetEcho+jammerEcho+noise;

% 初始化"每个子脉冲是否被干扰"的布尔向量
jammedSubpulse = false(1,p.K);
% 逐子脉冲判断：该子脉冲内是否有任一样本被干扰
for k = 1:p.K
    local = (k-1)*p.NsSub+(1:p.NsSub);
    jammedSubpulse(k) = any(jammerMaskPulse(local));
end

% 打包场景结构体
scene = struct;
scene.code = code;                          % 编码序列
scene.tx = tx;                              % 发射波形
scene.subpulses = subpulses;                % 子脉冲矩阵
scene.frequencyOffsets = frequencyOffsets;  % 各子脉冲中心频点
scene.time = t;                             % 接收窗时间轴
scene.targetIndex = targetIndex;            % 目标回波索引
scene.targetEcho = targetEcho;              % 目标回波
scene.jammerEcho = jammerEcho;              % 总干扰回波
scene.individualJammers = individualJammers;% 各干扰机独立回波
scene.noise = noise;                        % 噪声
scene.rx = rx;                              % 总回波
scene.jammerMaskPulse = jammerMaskPulse;    % 样本级干扰掩码
scene.jammedSubpulseMask = jammedSubpulse;  % 子脉冲级受扰掩码
scene.targetPower = targetPower;            % 目标功率
scene.noisePower = noisePower;              % 噪声功率
end

