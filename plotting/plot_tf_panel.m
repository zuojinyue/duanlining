
function plot_tf_panel(x,p,timeOffset,panelTitle) % 绘制单个时频子图

[power_dB,time_us,frequency_MHz] = tf_map(x,p,timeOffset); % 计算时频数据
imagesc(time_us,frequency_MHz,power_dB); % 绘制时频图
axis xy; % 设置频率轴从下向上增加
ylim([-p.display.frequencyLimit_MHz p.display.frequencyLimit_MHz]); % 设置频率显示范围
caxis(p.display.tfColorLimits_dB); % 论文图采用线性STFT幅值的dB显示范围
xlabel('快时间 / \mus'); % 设置横坐标名称
ylabel('基带频率 / MHz'); % 设置纵坐标名称
title(panelTitle); % 设置子图标题
colorbar; % 显示颜色条
end

