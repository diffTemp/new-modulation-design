function plot_waveform(x, sampleRateHz, savePath, titleText)
%PLOT_WAVEFORM Save a waveform plot with real/imaginary/envelope traces.

numShow = min(numel(x), 4096);
tUs = (0:numShow-1) ./ sampleRateHz .* 1e6;

fig = figure('Visible', 'off', 'Color', 'w');
plot(tUs, real(x(1:numShow)), 'LineWidth', 1.0);
hold on;
plot(tUs, imag(x(1:numShow)), 'LineWidth', 1.0);
plot(tUs, abs(x(1:numShow)), 'k', 'LineWidth', 1.2);
grid on;
xlabel('Time (\mus)');
ylabel('Amplitude');
legend({'Real', 'Imag', 'Envelope'}, 'Location', 'best');
title(titleText, 'Interpreter', 'none');
saveas(fig, savePath);
close(fig);
end
