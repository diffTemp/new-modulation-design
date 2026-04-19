function [xNorm, scaleFactor] = normalize_power(x)
%NORMALIZE_POWER Scale waveform so mean(abs(x).^2) becomes 1.

avgPower = mean(abs(x).^2);
if avgPower <= 0
    error('normalize_power received a zero-power waveform.');
end

scaleFactor = 1 ./ sqrt(avgPower);
xNorm = x .* scaleFactor;
end
