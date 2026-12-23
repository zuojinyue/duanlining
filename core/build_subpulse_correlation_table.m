function corrTable = build_subpulse_correlation_table(p)
%BUILD_SUBPULSE_CORRELATION_TABLE 式(3-3)的离散标量相关性表。
% corrTable(i,j)表示：编码i的子脉冲被干扰机采样转发后，与编码j的
% 当前目标子脉冲之间的归一化互相关峰值，单位为百分数。
%
% 原文式(3-3)给出了含时移tau的相关积分，但没有公开仿真采用的具体tau，
% 图3.3又将每组编码画成单个非负相关性。因此本工程采用相关函数幅值峰值：
%   Gamma(i,j)=100*max_tau |R_ij(tau)|/(||s_i||*||s_j||)
% 这是从公式出发的离散化，不使用人为反推时延，也不做结果定标。

% 先生成1:K编码对应的K种子脉冲，避免在双重循环内反复生成波形。
[~,subpulses] = generate_waveform(1:p.K,p);
corrTable = zeros(p.K,p.K);

for sourceCode = 1:p.K
    jammerPulse = subpulses(sourceCode,:);
    for targetCode = 1:p.K
        targetPulse = subpulses(targetCode,:);

        % xcorr(target,jammer)离散实现相关积分；max_tau将相关函数化为
        % 与图3.3一致的单个非负标量。
        r = xcorr(targetPulse,jammerPulse);
        denominator = norm(targetPulse)*norm(jammerPulse)+eps;
        corrTable(sourceCode,targetCode) = ...
            p.correlation.percentScale*max(abs(r))/denominator;
    end
end
end

