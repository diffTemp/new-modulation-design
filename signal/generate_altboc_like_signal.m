function [x, meta] = generate_altboc_like_signal(spec)
%GENERATE_ALTBOC_LIKE_SIGNAL Generate a symmetric composite subcarrier reference.

numSamples = spec.num_samples;
t = (0:numSamples-1) ./ spec.sample_rate_hz;
subRate = spec.subcarrier_rate_hz;

codeA_I = generate_code_sequence(numSamples, spec.code_rate_hz, spec.sample_rate_hz, spec.rng_seed + 101);
codeA_Q = generate_code_sequence(numSamples, spec.code_rate_hz, spec.sample_rate_hz, spec.rng_seed + 102);
codeB_I = generate_code_sequence(numSamples, spec.code_rate_hz, spec.sample_rate_hz, spec.rng_seed + 103);
codeB_Q = generate_code_sequence(numSamples, spec.code_rate_hz, spec.sample_rate_hz, spec.rng_seed + 104);

if isfield(spec, 'altboc_phase_jitter')
    jitter = spec.altboc_phase_jitter;
else
    jitter = zeros(1, 4);
end

sq = @(u) 2 * double(u >= 0) - 1;
scI = sq(cos(2 * pi * subRate .* t));
scQ = sq(sin(2 * pi * subRate .* t));
scComplex = (scI + 1j * scQ) ./ sqrt(2);

lowerComposite = ((codeA_I .* exp(1j * jitter(1))) + 1j * (codeA_Q .* exp(1j * jitter(2)))) ./ sqrt(2);
upperComposite = ((codeB_I .* exp(1j * jitter(3))) + 1j * (codeB_Q .* exp(1j * jitter(4)))) ./ sqrt(2);

x = (lowerComposite .* conj(scComplex) + upperComposite .* scComplex) ./ sqrt(2);
[x, scaleFactor] = normalize_power(x);

meta = struct();
meta.generator = 'generate_altboc_like_signal';
meta.component_labels = ["E5a-I-like", "E5a-Q-like", "E5b-I-like", "E5b-Q-like"];
meta.subcarrier_rate_hz = subRate;
meta.scale_factor = scaleFactor;
meta.pre_norm_power = mean(abs(x ./ scaleFactor).^2);
meta.post_norm_power = mean(abs(x).^2);
end
