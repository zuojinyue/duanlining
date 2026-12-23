function result = suppress_by_tf_sliding_window(rx,scene,p)
%SUPPRESS_BY_TF_SLIDING_WINDOW 严格按论文步骤3~6实现。
% 对每个受干扰子脉冲：STFT、频率滑窗、逐窗ISTFT、与参考信号
% 计算相关性、选择最大相关窗、重构并替换原受干扰子段。

rxClean = rx;
jammedIndices = find(scene.jammedSubpulseMask);
U = numel(jammedIndices);
extractedSegments = complex(zeros(U,p.NsSub));
cleanSegments = complex(zeros(U,p.NsSub));
extractedFull = complex(zeros(1,p.NsPulse));
cleanedFull = complex(zeros(1,p.NsPulse));
bestWindowRows = zeros(U,2);
bestScores = zeros(U,1);
allScores = cell(U,1);

df = p.fs/p.tf.nfft;
windowBins = max(3,round(p.tf.frequencyWindowWidth/df));
if mod(windowBins,2) == 0
    windowBins = windowBins+1;
end
stepBins = max(1,round(p.tf.frequencyStep/df));

for u = 1:U
    k = jammedIndices(u);
    local = (k-1)*p.NsSub+(1:p.NsSub);
    absolute = p.targetDelaySamples+local;
    segment = rx(absolute);
    extractedSegments(u,:) = segment;
    extractedFull(local) = segment;

    targetReference = scene.targetEcho(absolute);
    [S,stftInfo] = stft_exact(segment,p.tf.windowLength, ...
        p.tf.hopLength,p.tf.nfft);

    rowStarts = 1:stepBins:(p.tf.nfft-windowBins+1);
    scores = zeros(numel(rowStarts),1);
    candidates = complex(zeros(numel(rowStarts),p.NsSub));

    for r = 1:numel(rowStarts)
        rows = rowStarts(r):rowStarts(r)+windowBins-1;
        masked = complex(zeros(size(S)));
        masked(rows,:) = S(rows,:);
        candidate = istft_exact(masked,stftInfo);

        if numel(candidate) ~= p.NsSub
            error('子段长度错误：u=%d，期望%d，实际%d。', ...
                u,p.NsSub,numel(candidate));
        end
        candidates(r,:) = candidate;
        scores(r) = matched_correlation_score(candidate,targetReference);
    end

    [bestScores(u),best] = max(scores);
    bestStart = rowStarts(best);
    bestWindowRows(u,:) = [bestStart,bestStart+windowBins-1];
    cleanSegments(u,:) = candidates(best,:);
    cleanedFull(local) = cleanSegments(u,:);
    allScores{u} = scores;

    % 逐段按原始绝对索引回填，长度始终为NsSub。
    rxClean(absolute) = cleanSegments(u,:);
end

result = struct;
result.rxClean = rxClean;
result.jammedSubpulseIndices = jammedIndices;
result.extractedSegments = extractedSegments;
result.cleanSegments = cleanSegments;
result.extractedConcatenated = reshape(extractedSegments.',1,[]);
result.cleanedConcatenated = reshape(cleanSegments.',1,[]);
result.extractedFull = extractedFull;
result.cleanedFull = cleanedFull;
result.bestWindowRows = bestWindowRows;
result.bestScores = bestScores;
result.allScores = allScores;
result.df = df;
result.frequencyWindowBins = windowBins;
result.frequencyStepBins = stepBins;
end

