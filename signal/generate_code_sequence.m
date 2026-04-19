function seq = generate_code_sequence(numSamples, codeRateHz, sampleRateHz, seed)
%GENERATE_CODE_SEQUENCE Create a reproducible bipolar chip sequence.

samplesPerChip = round(sampleRateHz / codeRateHz);
if abs(samplesPerChip - (sampleRateHz / codeRateHz)) > 1e-9
    error('sampleRateHz/codeRateHz must be an integer for v1.');
end

numChips = ceil(numSamples / samplesPerChip);
rng(seed, 'twister');
chips = 2 * randi([0, 1], 1, numChips) - 1;
seq = repelem(chips, samplesPerChip);
seq = double(seq(1:numSamples));
end
