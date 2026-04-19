function plot_papr_ccdf(singlePreDb, singlePostDb, zGridDb, ccdfPre, ccdfPost, savePath, titleText)
%PLOT_PAPR_CCDF Save the single-frame PAPR and CCDF plot.

fig = figure('Visible', 'off', 'Color', 'w');

subplot(2,1,1);
bar(categorical({'Pre Filter', 'Post Filter'}), [singlePreDb, singlePostDb]);
grid on;
ylabel('PAPR (dB)');
title(sprintf('%s - Single Frame PAPR', titleText), 'Interpreter', 'none');

subplot(2,1,2);
semilogy(zGridDb, max(ccdfPre, eps), 'LineWidth', 1.2);
hold on;
semilogy(zGridDb, max(ccdfPost, eps), 'LineWidth', 1.2);
grid on;
xlabel('PAPR Threshold (dB)');
ylabel('CCDF');
legend({'Pre Filter', 'Post Filter'}, 'Location', 'southwest');
title(sprintf('%s - PAPR CCDF', titleText), 'Interpreter', 'none');

saveas(fig, savePath);
close(fig);
end
