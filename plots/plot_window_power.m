function plot_window_power(preWin, postWin, mask, savePath, titleText)
%PLOT_WINDOW_POWER Save 1 MHz sliding-power plots and mask deltas.

fig = figure('Visible', 'off', 'Color', 'w');

subplot(2,1,1);
plot(preWin.freq_hz ./ 1e6, preWin.power_db, 'LineWidth', 1.1);
hold on;
plot(postWin.freq_hz ./ 1e6, postWin.power_db, 'LineWidth', 1.1);
plot(mask.freq_hz ./ 1e6, mask.level_db, 'k--', 'LineWidth', 1.1);
grid on;
xlabel('Frequency Offset (MHz)');
ylabel('1 MHz Window Power (dB)');
legend({'Pre Filter', 'Post Filter', 'Mask'}, 'Location', 'best');
title(sprintf('%s - 1 MHz Sliding Power', titleText), 'Interpreter', 'none');

subplot(2,1,2);
plot(preWin.freq_hz ./ 1e6, preWin.delta_db, 'LineWidth', 1.1);
hold on;
plot(postWin.freq_hz ./ 1e6, postWin.delta_db, 'LineWidth', 1.1);
yline(0, 'k--', 'LineWidth', 1.0);
grid on;
xlabel('Frequency Offset (MHz)');
ylabel('\Delta to Mask (dB)');
legend({'Pre Filter', 'Post Filter', 'Zero Line'}, 'Location', 'best');
title(sprintf('%s - Sliding Power Minus Mask', titleText), 'Interpreter', 'none');

saveas(fig, savePath);
close(fig);
end
