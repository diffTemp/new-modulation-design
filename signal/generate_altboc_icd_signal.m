function [x, meta] = generate_altboc_icd_signal(spec)
%GENERATE_ALTBOC_ICD_SIGNAL Generate strict Galileo ICD E5ab-IQ waveform.

ref = get_galileo_e5_icd_reference(spec.svid);
numChips = ref.primary_code_length;
if numChips ~= spec.num_samples / spec.samples_per_chip
    error('Frame length must equal one Galileo E5 primary code epoch for strict ICD mode.');
end

[e5aILogic, val.e5a_i] = generate_galileo_e5_primary_logic("e5a_i", spec.svid, numChips);
[e5aQLogic, val.e5a_q] = generate_galileo_e5_primary_logic("e5a_q", spec.svid, numChips);
[e5bILogic, val.e5b_i] = generate_galileo_e5_primary_logic("e5b_i", spec.svid, numChips);
[e5bQLogic, val.e5b_q] = generate_galileo_e5_primary_logic("e5b_q", spec.svid, numChips);

componentSignals = struct();
componentSignals.e5a_i = expand_component(e5aILogic, ref.e5a_i, spec, spec.data_bits_logic.e5a_i);
componentSignals.e5a_q = expand_component(e5aQLogic, ref.e5a_q, spec, 0);
componentSignals.e5b_i = expand_component(e5bILogic, ref.e5b_i, spec, spec.data_bits_logic.e5b_i);
componentSignals.e5b_q = expand_component(e5bQLogic, ref.e5b_q, spec, 0);

productSignals = struct();
productSignals.e5a_i = componentSignals.e5a_q .* componentSignals.e5b_i .* componentSignals.e5b_q;
productSignals.e5a_q = componentSignals.e5a_i .* componentSignals.e5b_i .* componentSignals.e5b_q;
productSignals.e5b_i = componentSignals.e5b_q .* componentSignals.e5a_i .* componentSignals.e5a_q;
productSignals.e5b_q = componentSignals.e5b_i .* componentSignals.e5a_i .* componentSignals.e5a_q;

[scS, scSShift, scP, scPShift, coeffS, coeffP] = generate_altboc_subcarriers(spec);

x = ((componentSignals.e5a_i + 1j .* componentSignals.e5a_q) .* (scS - 1j .* scSShift) + ...
     (componentSignals.e5b_i + 1j .* componentSignals.e5b_q) .* (scS + 1j .* scSShift) + ...
     (productSignals.e5a_i + 1j .* productSignals.e5a_q) .* (scP - 1j .* scPShift) + ...
     (productSignals.e5b_i + 1j .* productSignals.e5b_q) .* (scP + 1j .* scPShift)) ./ (2 * sqrt(2));

[x, scaleFactor] = normalize_power(x);

meta = struct();
meta.generator = 'generate_altboc_icd_signal';
meta.svid = spec.svid;
meta.subcarrier_rate_hz = spec.subcarrier_rate_hz;
meta.secondary_epoch_index = spec.icd_epoch_index;
meta.sample_offset = spec.sample_offset;
meta.data_bits_logic = spec.data_bits_logic;
meta.subcarrier_coefficients = struct('single', coeffS, 'product', coeffP);
meta.icd_validation = struct();
meta.icd_validation.components = val;
meta.icd_validation.all_passed = val.e5a_i.pass && val.e5a_q.pass && val.e5b_i.pass && val.e5b_q.pass;
meta.scale_factor = scaleFactor;
meta.pre_norm_power = mean(abs(x ./ scaleFactor).^2);
meta.post_norm_power = mean(abs(x).^2);
end

function signalSamples = expand_component(primaryLogic, componentRef, spec, dataLogic)
primarySignal = logic_to_signal_level(primaryLogic);
secondaryLogic = hex_to_logic_bits(componentRef.secondary_hex, componentRef.secondary_length);
secondaryIndex = mod(spec.icd_epoch_index - 1, componentRef.secondary_length) + 1;
secondarySignal = logic_to_signal_level(secondaryLogic(secondaryIndex));

if componentRef.has_data
    dataSignal = logic_to_signal_level(dataLogic);
else
    dataSignal = 1;
end

chipSignal = primarySignal .* secondarySignal .* dataSignal;
signalSamples = repelem(chipSignal, spec.samples_per_chip);
signalSamples = signalSamples(1:spec.num_samples);
end

function [scS, scSShift, scP, scPShift, coeffS, coeffP] = generate_altboc_subcarriers(spec)
sqrt2 = sqrt(2);
coeffS = [-(sqrt2 + 1), 1, -1, (sqrt2 + 1), (sqrt2 + 1), -1, 1, -(sqrt2 + 1)] ./ 2;
coeffP = [(1 - sqrt2), 1, -1, (sqrt2 - 1), (sqrt2 - 1), -1, 1, (1 - sqrt2)] ./ 2;

sampleIndex = (0:spec.num_samples-1) + spec.sample_offset;
idx = mod(sampleIndex, 8) + 1;
idxShift = mod(sampleIndex - 2, 8) + 1;

scS = coeffS(idx);
scSShift = coeffS(idxShift);
scP = coeffP(idx);
scPShift = coeffP(idxShift);
end

function logicBits = hex_to_logic_bits(hexStr, numBits)
hexStr = char(hexStr);
logicBits = zeros(1, 4 * strlength(string(hexStr)));

cursor = 1;
for k = 1:numel(hexStr)
    nibble = dec2bin(hex2dec(hexStr(k)), 4) - '0';
    logicBits(cursor:cursor+3) = nibble;
    cursor = cursor + 4;
end

logicBits = logicBits(1:numBits);
end
