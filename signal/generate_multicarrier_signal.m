function [x, meta] = generate_multicarrier_signal(spec)
%GENERATE_MULTICARRIER_SIGNAL Generate one of the multicarrier baseband cases.

numSamples = spec.num_samples;
t = (0:numSamples-1) ./ spec.sample_rate_hz;
x = complex(zeros(1, numSamples));

componentMeta = struct('name', {}, 'freq_offset_hz', {}, 'power_weight', {});

for k = 1:numel(spec.subbands)
    sb = spec.subbands(k);
    if ~sb.enabled
        continue;
    end

    code = generate_code_sequence(numSamples, spec.code_rate_hz, spec.sample_rate_hz, spec.rng_seed + 13 * k);
    carrier = exp(1j * (2 * pi * sb.freq_offset_hz .* t + sb.phase_rad));
    component = sqrt(sb.power_weight) .* code .* carrier;
    x = x + component;

    componentMeta(end+1).name = sb.name; %#ok<AGROW>
    componentMeta(end).freq_offset_hz = sb.freq_offset_hz;
    componentMeta(end).power_weight = sb.power_weight;
end

[x, scaleFactor] = normalize_power(x);

meta = struct();
meta.generator = 'generate_multicarrier_signal';
meta.component_count = numel(componentMeta);
meta.components = componentMeta;
meta.scale_factor = scaleFactor;
meta.pre_norm_power = mean(abs(x ./ scaleFactor).^2);
meta.post_norm_power = mean(abs(x).^2);
end
