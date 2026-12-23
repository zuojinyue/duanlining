function metrics = evaluate_exp1(scene,suppression,pcBefore,pcAfter,pcTarget,p)
%EVALUATE_EXP1 计算用于检查复现合理性的两个基础指标。

targetRange_km = p.targetRange/1e3;
targetGate = abs(pcAfter.range_km-targetRange_km) <= 0.15;
jammerGate = pcAfter.range_km >= targetRange_km+0.2 & ...
    pcAfter.range_km <= targetRange_km+5;

if ~any(targetGate) || ~any(jammerGate)
    error('评价距离门为空，请检查观测时长或距离轴设置。');
end

targetPeakBefore = max(pcTarget.magnitude(targetGate));
targetPeakAfter = max(pcAfter.magnitude(targetGate));
metrics.targetLoss_dB = 20*log10((targetPeakBefore+eps)/(targetPeakAfter+eps));

jammerPeakBefore = max(pcBefore.magnitude(jammerGate));
jammerPeakAfter = max(pcAfter.magnitude(jammerGate));
metrics.jammerPeakReduction_dB = 20*log10((jammerPeakBefore+eps)/(jammerPeakAfter+eps));
metrics.cleanedSampleFraction = ...
    numel(suppression.jammedSubpulseIndices)/p.K;
end

