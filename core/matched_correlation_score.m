function score = matched_correlation_score(candidate,reference)
%MATCHED_CORRELATION_SCORE 以脉压峰值衡量候选窗与参考子脉冲相关性。

correlation = conv(candidate,conj(fliplr(reference)));
score = max(abs(correlation))/(norm(reference)^2+eps);
end

