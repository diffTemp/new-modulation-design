function y = apply_tx_filter(x, filterCfg, sampleRateHz)
%APPLY_TX_FILTER Apply the transmitter-side band-limiting filter.

if ~isfield(filterCfg, 'enabled') || ~filterCfg.enabled
    y = x;
    return;
end

halfBandwidthHz = filterCfg.bandwidth_hz / 2;
nyquistHz = sampleRateHz / 2;
cutoff = min(0.99, halfBandwidthHz / nyquistHz);

if cutoff <= 0 || cutoff >= 1
    error('Invalid normalized cutoff %.4f.', cutoff);
end

h = fir1(filterCfg.order, cutoff, kaiser(filterCfg.order + 1, filterCfg.beta));
y = filtfilt(h, 1, real(x)) + 1j * filtfilt(h, 1, imag(x));
end
