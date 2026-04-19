function cfg = get_common_config()
%GET_COMMON_CONFIG Shared simulation defaults for the v1 MATLAB platform.

cfg.sample_rate_hz = 122.76e6;
cfg.frame_duration_s = 1e-3;
cfg.code_rate_hz = 10.23e6;
cfg.default_symbol_rate_hz = 0;
cfg.ccdf_realizations = 200;
cfg.default_rng_seed = 20260419;
cfg.random_phase_mode = "uniform";

cfg.filter_cfg.enabled = true;
cfg.filter_cfg.order = 192;
cfg.filter_cfg.beta = 5.0;
cfg.filter_cfg.method = "fir_kaiser";

cfg.output_root = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'outputs');

% The custom 1 MHz mask is intentionally relative in v1 and not an
% engineering pass/fail mask.
cfg.default_mask_name = "default_relative_mask";
end
