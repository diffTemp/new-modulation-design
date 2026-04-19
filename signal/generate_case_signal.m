function [x, meta] = generate_case_signal(spec)
%GENERATE_CASE_SIGNAL Dispatch to the correct generator for one case.

switch string(spec.signal_family)
    case "multicarrier"
        [x, meta] = generate_multicarrier_signal(spec);
    case "altboc_icd"
        [x, meta] = generate_altboc_icd_signal(spec);
    otherwise
        error('Unsupported signal family: %s', spec.signal_family);
end
end
