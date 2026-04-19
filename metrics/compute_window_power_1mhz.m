function [freqCenterHz, powerLinear, powerDb] = compute_window_power_1mhz(freqHz, psdLinear)
%COMPUTE_WINDOW_POWER_1MHZ Integrate PSD in a 1 MHz sliding window.

freqCenterHz = freqHz(:);
psdLinear = psdLinear(:);
df = mean(diff(freqCenterHz));
windowHalfHz = 0.5e6;

powerLinear = zeros(size(freqCenterHz));

for k = 1:numel(freqCenterHz)
    inWindow = abs(freqCenterHz - freqCenterHz(k)) <= windowHalfHz;
    powerLinear(k) = sum(psdLinear(inWindow)) * df;
end

powerDb = 10 * log10(powerLinear + eps);
end
