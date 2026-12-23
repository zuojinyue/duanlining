function pc = pulse_compress(signal,reference,p)
%PULSE_COMPRESS 匹配滤波并给出距离轴。

y = conv(signal,conj(fliplr(reference)),'full');
lag = (0:numel(y)-1)-(numel(reference)-1);
pc.signal = y;
pc.range_km = lag/p.fs*p.c/2/1e3;
pc.magnitude = abs(y);
end

