function x = istft_exact(S,info)
%ISTFT_EXACT 与stft_exact配对，重构后强制恢复原始长度。

xAccum = complex(zeros(1,info.paddedLength));
weight = zeros(1,info.paddedLength);

for q = 1:numel(info.starts)
    frameFull = ifft(ifftshift(S(:,q)),info.nfft).';
    frame = frameFull(1:info.windowLength).*info.window;
    idx = info.starts(q):info.starts(q)+info.windowLength-1;
    xAccum(idx) = xAccum(idx)+frame;
    weight(idx) = weight(idx)+info.window.^2;
end

valid = weight > 1e-10;
xAccum(valid) = xAccum(valid)./weight(valid);
x = xAccum(1:info.originalLength);
end

