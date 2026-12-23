function p = config_exp3_template(projectRoot)
%CONFIG_EXP3_TEMPLATE 兼容旧调用；现在实验三已经补充完整。
if nargin < 1
    projectRoot = fileparts(fileparts(mfilename('fullpath')));
end
p = config_exp3(projectRoot);
end

