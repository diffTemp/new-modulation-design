function [freqHz, psdLinear, psdDb] = compute_psd_welch(x, sampleRateHz)
%COMPUTE_PSD_WELCH Compute centered Welch PSD.

nfft = max(8192, 2^nextpow2(numel(x)));
window = hamming(min(4096, numel(x)));
noverlap = round(0.5 * numel(window));
[psdLinear, freqHz] = pwelch(x, window, noverlap, nfft, sampleRateHz, 'centered', 'power');
psdDb = 10 * log10(psdLinear + eps);
end
