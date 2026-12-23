function links = build_jammer_links(p)
%BUILD_JAMMER_LINKS 建立“被采样子脉冲 -> 转发所在子脉冲”的索引关系。
%根据干扰机的采样和转发参数，建立一个对应关系表，告诉遗传算法哪个子脉冲被采样，又在哪个子脉冲中被转发。
% 每行为[sourceSubpulse,targetSubpulse,jammerIndex]。

%被采样的子脉冲编号	转发所在的子脉冲编号	干扰机编号编号
%回馈到遗传算法


links = zeros(0,3);
for m = 1:numel(p.jammers)
    j = p.jammers(m);
    sampleStarts = j.startOffset:j.samplePeriod:(p.Tp-j.sampleWidth);
    for s = sampleStarts
        sourceSub = floor((s+1e-12)/p.Tsub)+1;
        for q = 1:j.forwardCount
            forwardStart = s+q*j.sampleWidth;
            targetSub = floor((forwardStart+1e-12)/p.Tsub)+1;
            if sourceSub >= 1 && sourceSub <= p.K && ...
                    targetSub >= 1 && targetSub <= p.K
                links(end+1,:) = [sourceSub,targetSub,m]; %#ok<AGROW>
            end
        end
    end
end

if isempty(links)
    error('未得到有效干扰转发关系，请检查干扰参数。');
end
end

