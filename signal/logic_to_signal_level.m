function signalLevel = logic_to_signal_level(logicBits)
%LOGIC_TO_SIGNAL_LEVEL Convert ICD logic values to signal levels.
% Table 12 in the Galileo OS SIS ICD: logic 1 -> -1, logic 0 -> +1.

signalLevel = 1 - 2 .* double(logicBits);
end
