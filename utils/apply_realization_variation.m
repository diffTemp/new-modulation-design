function specOut = apply_realization_variation(specIn, realizationIndex)
%APPLY_REALIZATION_VARIATION Create a deterministic per-realization variant.

specOut = specIn;
specOut.rng_seed = specIn.rng_seed + 97 * realizationIndex;

rng(specOut.rng_seed, 'twister');

if isfield(specOut, 'subbands') && ~isempty(specOut.subbands)
    for k = 1:numel(specOut.subbands)
        if specOut.subbands(k).enabled
            if specOut.random_phase_mode == "uniform"
                specOut.subbands(k).phase_rad = 2 * pi * rand();
            end
        end
    end
end

if specOut.signal_family == "altboc_icd"
    specOut.icd_epoch_index = randi([1, 100]);
    specOut.sample_offset = randi([0, 7]);
    specOut.data_bits_logic.e5a_i = randi([0, 1]);
    specOut.data_bits_logic.e5b_i = randi([0, 1]);
end
end
