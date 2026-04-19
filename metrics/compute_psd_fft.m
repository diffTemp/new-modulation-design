function [freqHz, psdLinear, psdDb] = compute_psd_fft(x, sampleRateHz)
%COMPUTE_PSD_FFT Compute centered periodogram using a long FFT.

nfft = max(16384, 2^nextpow2(numel(x)));
X = fftshift(fft(x, nfft));
psdLinear = (abs(X).^2) ./ (numel(x) * sampleRateHz);
freqHz = ((-nfft/2):(nfft/2-1)) .* (sampleRateHz / nfft);
psdDb = 10 * log10(psdLinear + eps);
end
