function spec = build_signal_spec(caseName)
%BUILD_SIGNAL_SPEC Merge common and case-specific configuration into a spec.

cfg = get_common_config();
caseCfg = get_signal_case(caseName);

spec = struct();
spec.name = caseCfg.name;
spec.signal_family = caseCfg.signal_family;
spec.fc_hz = caseCfg.fc_hz;
spec.sample_rate_hz = cfg.sample_rate_hz;
spec.frame_duration_s = cfg.frame_duration_s;
spec.code_rate_hz = cfg.code_rate_hz;
spec.symbol_rate_hz = caseCfg.symbol_rate_hz;
spec.num_samples = round(spec.sample_rate_hz * spec.frame_duration_s);
spec.samples_per_chip = round(spec.sample_rate_hz / spec.code_rate_hz);
spec.rng_seed = cfg.default_rng_seed;
spec.random_phase_mode = cfg.random_phase_mode;
spec.ccdf_realizations = cfg.ccdf_realizations;
spec.mask_name = caseCfg.mask_name;
spec.output_root = cfg.output_root;
spec.filter_cfg = cfg.filter_cfg;
spec.filter_cfg.bandwidth_hz = caseCfg.filter_cfg.bandwidth_hz;
spec.expected_notes = caseCfg.expected_notes;

if isfield(caseCfg, 'subbands')
    spec.subbands = caseCfg.subbands;
else
    spec.subbands = struct([]);
end

if spec.signal_family == "altboc_icd"
    spec.subcarrier_rate_hz = caseCfg.subcarrier_rate_hz;
    spec.svid = caseCfg.svid;
    spec.icd_epoch_index = 1;
    spec.sample_offset = 0;
    spec.data_bits_logic = struct('e5a_i', 0, 'e5b_i', 0);
end
end
