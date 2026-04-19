function mask = get_mask_template(maskName, freqCenterHz)
%GET_MASK_TEMPLATE Return the relative 1 MHz sliding power template.

if nargin < 2
    error('get_mask_template requires maskName and freqCenterHz.');
end

mask.name = string(maskName);
mask.freq_hz = freqCenterHz(:);
fMHz = abs(mask.freq_hz) ./ 1e6;
mask.level_db = zeros(size(fMHz));

switch string(maskName)
    case "default_relative_mask"
        mask.level_db(fMHz < 2.5) = -12;
        mask.level_db(fMHz >= 2.5 & fMHz < 8.0) = 0;
        mask.level_db(fMHz >= 8.0 & fMHz < 12.5) = -4;
        mask.level_db(fMHz >= 12.5 & fMHz < 18.0) = -7;
        mask.level_db(fMHz >= 18.0) = -14;
    otherwise
        error('Unknown mask template: %s', maskName);
end
end
