function p = config_exp2_template(projectRoot)
%CONFIG_EXP2_TEMPLATE 兼容旧调用；现在实验二已经补充完整。
if nargin < 1
    projectRoot = fileparts(fileparts(mfilename('fullpath')));
end
p = config_exp2(projectRoot);
end

