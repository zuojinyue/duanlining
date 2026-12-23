function p = finalize_config(p)
%FINALIZE_CONFIG 统一计算三个实验的派生量并检查参数自洽性。

p.Tp = p.K*p.Tsub;
p.NsSub = round(p.Tsub*p.fs);
p.NsPulse = p.K*p.NsSub;
p.targetDelay = 2*p.targetRange/p.c;
p.targetDelaySamples = round(p.targetDelay*p.fs);
p.targetDoppler = 2*p.targetVelocity*p.fc/p.c;

assert(abs(p.NsSub/p.fs-p.Tsub)<1e-12, ...
    '子脉冲宽度必须对应整数采样点。');
assert(abs(p.Tp-30e-6)<1e-12, ...
    '三个实验的总脉宽应为30 us。');
assert(p.tf.windowLength<=p.NsSub, ...
    'STFT窗长不能超过一个子脉冲的采样点数。');
assert(isequal(sort(p.codeInitial(:).'),1:p.K), ...
    '初始编码必须是1:K的无重复排列。');

for m = 1:numel(p.jammers)
    assert(abs(p.jammers(m).sampleWidth-p.Tsub)<1e-12, ...
        '论文算法要求子脉冲宽度与干扰采样时长相同。');
end
end

