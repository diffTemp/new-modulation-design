function caseCfg = get_signal_case(caseName)
%GET_SIGNAL_CASE Return case-specific settings for the v1 experiments.

if nargin == 0 || strcmpi(caseName, 'list')
    caseCfg = ["equal_regular_mc", "sparse_equal_mc", "sparse_weighted_mc", "altboc_icd_ref"];
    return;
end

caseName = string(caseName);

switch caseName
    case "equal_regular_mc"
        caseCfg.name = caseName;
        caseCfg.signal_family = "multicarrier";
        caseCfg.fc_hz = 1191.795e6;
        caseCfg.symbol_rate_hz = 0;
        caseCfg.mask_name = "default_relative_mask";
        offsetsMHz = [-15.345, -10.230, -5.115, 5.115, 10.230, 15.345];
        weights = [1, 1, 1, 1, 1, 1];
        phases = zeros(size(offsetsMHz));
        enabled = true(size(offsetsMHz));
        caseCfg.subbands = buildSubbands(offsetsMHz, weights, phases, enabled, "bpsk_like");
        caseCfg.filter_cfg.bandwidth_hz = 40e6;
        caseCfg.expected_notes = "Most regular PSD; usually higher sliding-window peaks than sparse cases.";

    case "sparse_equal_mc"
        caseCfg.name = caseName;
        caseCfg.signal_family = "multicarrier";
        caseCfg.fc_hz = 1191.795e6;
        caseCfg.symbol_rate_hz = 0;
        caseCfg.mask_name = "default_relative_mask";
        offsetsMHz = [-15.345, -5.115, 5.115, 15.345];
        weights = [1, 1, 1, 1];
        phases = zeros(size(offsetsMHz));
        enabled = true(size(offsetsMHz));
        caseCfg.subbands = buildSubbands(offsetsMHz, weights, phases, enabled, "bpsk_like");
        caseCfg.filter_cfg.bandwidth_hz = 40e6;
        caseCfg.expected_notes = "Lower 1 MHz peak power than full regular multicarrier.";

    case "sparse_weighted_mc"
        caseCfg.name = caseName;
        caseCfg.signal_family = "multicarrier";
        caseCfg.fc_hz = 1191.795e6;
        caseCfg.symbol_rate_hz = 0;
        caseCfg.mask_name = "default_relative_mask";
        offsetsMHz = [-15.345, -5.115, 5.115, 15.345];
        weights = [0.35, 1.0, 1.0, 0.35];
        phases = zeros(size(offsetsMHz));
        enabled = true(size(offsetsMHz));
        caseCfg.subbands = buildSubbands(offsetsMHz, weights, phases, enabled, "bpsk_like");
        caseCfg.filter_cfg.bandwidth_hz = 40e6;
        caseCfg.expected_notes = "Best fit to the custom relative 1 MHz mask.";

    case "altboc_icd_ref"
        caseCfg.name = caseName;
        caseCfg.signal_family = "altboc_icd";
        caseCfg.fc_hz = 1191.795e6;
        caseCfg.symbol_rate_hz = 0;
        caseCfg.mask_name = "default_relative_mask";
        caseCfg.subcarrier_rate_hz = 15.345e6;
        caseCfg.svid = 1;
        caseCfg.filter_cfg.bandwidth_hz = 51.15e6;
        caseCfg.expected_notes = "Strict Galileo ICD E5ab-IQ reference for default SVID 1 with exact primary/secondary code generation.";

    otherwise
        error('Unknown case: %s', caseName);
end
end

function subbands = buildSubbands(offsetsMHz, weights, phases, enabled, codeFamily)
subbands = repmat(struct( ...
    'name', "", ...
    'freq_offset_hz', 0, ...
    'power_weight', 0, ...
    'phase_rad', 0, ...
    'code_family', string(codeFamily), ...
    'enabled', false), 1, numel(offsetsMHz));

for k = 1:numel(offsetsMHz)
    subbands(k).name = sprintf('sb_%02d', k);
    subbands(k).freq_offset_hz = offsetsMHz(k) * 1e6;
    subbands(k).power_weight = weights(k);
    subbands(k).phase_rad = phases(k);
    subbands(k).code_family = string(codeFamily);
    subbands(k).enabled = logical(enabled(k));
end
end
