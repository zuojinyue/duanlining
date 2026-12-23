function [jammerBase,activeMask] = build_isrj_waveform(tx,p,jammer)
%BUILD_ISRJ_WAVEFORM 生成间歇采样转发基带波形。
%   输入：
%     tx     —— 1×NsPulse 的发射基带信号（被干扰机截获的信号）
%     p      —— 配置结构体，含 fs、NsPulse
%     jammer —— 单个干扰机参数：采样时长、采样周期、转发次数、起始偏移
%   输出：
%     jammerBase —— 1×NsPulse 干扰基带信号（与发射信号等长）
%     activeMask —— 1×NsPulse 逻辑掩码，true 表示该样本被干扰占据

%就是从雷达发射信号中间隔截取一段，再把截取的信号复制到后面的时间位置，构造间歇转发干扰。
%数组里全是干扰信号，回馈到场景仿真生成真正的干扰信号波形

%jammerBase：创建一个全零数组，准备存放干扰信号。
%activeMask：创建一个逻辑数组，用来标记哪些位置存在转发干扰
jammerBase = complex(zeros(1,p.NsPulse));
% 初始化干扰活跃掩码为全 false
activeMask = false(1,p.NsPulse);
% 采样时长对应的采样点数：T·fs 300个
NsSample = round(jammer.sampleWidth*p.fs);
% 采样周期对应的采样点数：Ts·fs 600个
NsPeriod = round(jammer.samplePeriod*p.fs);
% 起始偏移对应的采样点数（同步采样时为 0）
NsOffset = round(jammer.startOffset*p.fs);

% 按采样周期逐周期扫描整个脉冲
%   sampleStart：本周期采样段起点（1-based）
for sampleStart = 1+NsOffset:NsPeriod:p.NsPulse
    % 采样段终点，不超过脉冲末尾
    sampleEnd = min(sampleStart+NsSample-1,p.NsPulse);
    % 截取本周期采样到的信号段
    sampled = tx(sampleStart:sampleEnd);

    % 对采样段连续转发 M 次
    for q = 1:jammer.forwardCount
        % 第 q 次转发的起点：采样段之后第 q 个采样时长处
        forwardStart = sampleStart+q*NsSample;
        % 若转发起点超出脉冲末尾，跳过本次转发
        if forwardStart > p.NsPulse
            continue;
        end
        % 转发段终点，不超过脉冲末尾
        forwardEnd = min(forwardStart+numel(sampled)-1,p.NsPulse);
        % 本次实际转发的样本数（末端可能被截断）
        count = forwardEnd-forwardStart+1;
        % 把采样段叠加到转发位置（多干扰机时可能重叠，故用累加）
        jammerBase(forwardStart:forwardEnd) = ...
            jammerBase(forwardStart:forwardEnd)+sampled(1:count);
        % 标记该段被干扰占据
        activeMask(forwardStart:forwardEnd) = true;
    end
end
end

