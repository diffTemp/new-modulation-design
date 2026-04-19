function [zGridDb, ccdf] = compute_ccdf(paprSamplesDb, zGridDb)
%COMPUTE_CCDF Compute CCDF for a vector of PAPR samples.

paprSamplesDb = paprSamplesDb(:);

if nargin < 2 || isempty(zGridDb)
    zGridDb = linspace(floor(min(paprSamplesDb)) - 1, ceil(max(paprSamplesDb)) + 1, 250);
end

ccdf = zeros(size(zGridDb));
for k = 1:numel(zGridDb)
    ccdf(k) = mean(paprSamplesDb > zGridDb(k));
end
end
