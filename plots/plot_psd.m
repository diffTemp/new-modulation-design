function plot_psd(preWelch, postWelch, preFft, postFft, savePath, titleText)
%PLOT_PSD Save PSD before/after filtering with Welch and FFT cross-checks.

fig = figure('Visible', 'off', 'Color', 'w');

subplot(2,1,1);
plot(preWelch.freq_hz ./ 1e6, preWelch.psd_db, 'LineWidth', 1.2);
hold on;
plot(preFft.freq_hz ./ 1e6, preFft.psd_db, '--', 'LineWidth', 0.8);
grid on;
xlabel('Frequency Offset (MHz)');
ylabel('PSD (dB)');
legend({'Welch', 'FFT'}, 'Location', 'best');
title(sprintf('%s - Pre Filter', titleText), 'Interpreter', 'none');

subplot(2,1,2);
plot(postWelch.freq_hz ./ 1e6, postWelch.psd_db, 'LineWidth', 1.2);
hold on;
plot(postFft.freq_hz ./ 1e6, postFft.psd_db, '--', 'LineWidth', 0.8);
grid on;
xlabel('Frequency Offset (MHz)');
ylabel('PSD (dB)');
legend({'Welch', 'FFT'}, 'Location', 'best');
title(sprintf('%s - Post Filter', titleText), 'Interpreter', 'none');

saveas(fig, savePath);
close(fig);
end
