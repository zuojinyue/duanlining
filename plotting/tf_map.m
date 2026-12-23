function [power_dB,time_us,frequency_MHz] = tf_map(x,p,timeOffset)
%TF_MAP 统一生成论文式时频显示数据。

if nargin < 3
    timeOffset = 0;
end
window = hamming(p.display.windowLength,'periodic');
[S,F,T] = spectrogram(x,window,p.display.overlapLength, ...
    p.display.nfft,p.fs,'centered');
%%%%%%%%
%power_dB = 20*log10(abs(S)/(max(abs(S(:)))+eps)+eps);
power_dB = 20*log10(abs(S)+eps);
time_us = (T+timeOffset)*1e6;
frequency_MHz = F/1e6;
end

