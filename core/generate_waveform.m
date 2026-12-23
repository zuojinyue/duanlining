function [tx,subpulses,frequencyOffsets] = generate_waveform(code,p)
%GENERATE_WAVEFORM 生成式(3-2)所用脉内频率编码LFM基带波形。
%   输入：
%     code —— 1×K 编码序列，必须是 1:K 的无重复排列
%     p    —— 配置结构体，需包含 K、Tsub、Bsub、fs、NsSub
%   输出：
%     tx               —— 1×(K·NsSub) 全脉冲复基带发射信号
%     subpulses        —— K×NsSub 子脉冲矩阵，每行一个子脉冲
%     frequencyOffsets —— 1×K 各子脉冲中心频点 f_k

% 校验 code 是长度为 p.K 的数值向量
validateattributes(code,{'numeric'},{'vector','numel',p.K});
% 校验 code 是 1:p.K 的无重复排列（对应式3-4 的 c_i≠c_j 约束）
if ~isequal(sort(code(:).'),1:p.K)
    error('编码序列必须是1:%d的无重复排列。',p.K);
end

% 子脉冲内局部时间轴，长度 NsSub，从 0 开始
tLocal = (0:p.NsSub-1)/p.fs;%采样点从0到300 对应时间从0到3us
% 子脉冲调频斜率 γ = Bsub/Tsub
chirpRate = p.Bsub/p.Tsub;
% 各子脉冲中心频点 f_k = (c_k-(K+1)/2)·Bsub（式2-8 下方）
frequencyOffsets = (code-(p.K+1)/2)*p.Bsub;
% 预分配子脉冲矩阵：K 行，每行 NsSub 个采样点
subpulses = complex(zeros(p.K,p.NsSub));

% 逐个子脉冲生成复基带信号
%%%%%%  Fk是中心载频 子脉冲幅值为1
for k = 1:p.K
    % 第 k 个子脉冲相位：
    %   第一项 (f_k - Bsub/2)·t —— 以 f_k 为中心的载频搬移
    %   第二项 0.5·γ·t²         —— 线性调频项
    phase = 2*pi*((frequencyOffsets(k)-p.Bsub/2).*tLocal ...
        + 0.5*chirpRate.*tLocal.^2);
    % 复基带子脉冲 = exp(j·phase)
    subpulses(k,:) = exp(1j*phase);
end

% 把 K×NsSub 的子脉冲矩阵按子脉冲顺序拼接成 1×(K·NsSub) 全脉冲
tx = reshape(subpulses.',1,[]);

%subpulses =
%  [ 子脉冲1 (300点) ]   ← 第1行，编码 c_1
%  [ 子脉冲2 (300点) ]   ← 第2行，编码 c_2
 % ...
%  [ 子脉冲K (300点) ]   ← 第K行，编码 c_K
%tx = [子脉冲1的全部300点 | 子脉冲2的全部300点 | ... | 子脉冲K的全部300点]

%mean(abs(tx).^2) 是平均功率（不是总能量）。归一化后平均功率=1，总能量=NsPulse=3000。
% 全脉冲功率归一化，使平均功率为 1，这步没啥意义

%前面生成的信号是 exp(1j*phase)，其幅度理论上恒为1，因此当前情况下归一化基本不会改变信号，只是统一功率标准。

tx = reshape(subpulses.',1,[]);
% 全脉冲功率归一化，使平均功率为 1
tx = tx/sqrt(mean(abs(tx).^2));
% 归一化后同步拆回 K×NsSub 子脉冲矩阵（保持 tx 与 subpulses 幅度一致）
subpulses = reshape(tx,p.NsSub,p.K).';
end

