function [value,terms] = code_correlation_cost(code,corrTable,links)
%CODE_CORRELATION_COST 严格按式(3-4)累加所有转发关系的Gamma_k。
% links每行：[被采样源子脉冲, 转发落入的目标子脉冲, 干扰机编号]。
% 每个Gamma_k本身已经是非负的归一化相关峰值，因此这里直接求和，
% 不再使用复数相消，也不额外缩放到论文曲线数值。

validateattributes(code,{'numeric'},{'vector','numel',size(corrTable,1)});
if ~isequal(sort(code(:).'),1:size(corrTable,1))
    error('编码必须是1:K的无重复排列。');
end

terms = zeros(size(links,1),1);
for n = 1:size(links,1)
    sourceSubpulse = links(n,1);
    targetSubpulse = links(n,2);
    terms(n) = corrTable( ...
        code(sourceSubpulse),code(targetSubpulse));
end
value = sum(terms);
end

