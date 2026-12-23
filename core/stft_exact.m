function [S,info] = stft_exact(x,windowLength,hopLength,nfft)
%STFT_EXACT 自定义STFT，记录精确长度，避免ISTFT重构长度不一致。

x = x(:).';
L = numel(x);
% 采用非零端点的Hamming窗，避免有限长子段首尾样本的重构权重为0。
window = sqrt(hamming(windowLength,'periodic')).';
starts = 1:hopLength:L;
lastLength = starts(end)+windowLength-1;
xPadded = [x zeros(1,max(0,lastLength-L))];
S = complex(zeros(nfft,numel(starts)));

for q = 1:numel(starts)
    frame = xPadded(starts(q):starts(q)+windowLength-1).*window;
    S(:,q) = fftshift(fft(frame,nfft)).';
end

info.originalLength = L;
info.paddedLength = numel(xPadded);
info.window = window;
info.windowLength = windowLength;
info.hopLength = hopLength;
info.nfft = nfft;
info.starts = starts;
end

