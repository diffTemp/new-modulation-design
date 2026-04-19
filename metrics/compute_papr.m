function paprDb = compute_papr(x)
%COMPUTE_PAPR Compute waveform PAPR in dB.

powerInst = abs(x).^2;
paprDb = 10 * log10(max(powerInst) / mean(powerInst));
end
