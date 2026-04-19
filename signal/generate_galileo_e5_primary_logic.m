function [logicBits, validation] = generate_galileo_e5_primary_logic(componentName, svid, numChips)
%GENERATE_GALILEO_E5_PRIMARY_LOGIC Generate strict ICD Galileo E5 primary code logic bits.

if nargin < 3
    numChips = 10230;
end

ref = get_galileo_e5_icd_reference(svid);
component = ref.(char(componentName));
conv = resolve_lfsr_convention(ref);
logicBits = simulate_component(component, numChips, conv);

validation = struct();
validation.component = string(componentName);
validation.expected_initial_hex = component.initial_hex;
validation.generated_initial_hex = logic_bits_to_hex(logicBits(1:24));
validation.pass = strcmpi(validation.generated_initial_hex, validation.expected_initial_hex);
validation.convention = conv;
end

function conv = resolve_lfsr_convention(ref)
persistent cachedConv;
if ~isempty(cachedConv)
    conv = cachedConv;
    return;
end

components = {ref.e5a_i, ref.e5a_q, ref.e5b_i, ref.e5b_q};
found = [];

for reverseInit = [false, true]
    for reverseTaps = [false, true]
        for outputLast = [false, true]
            candidate = struct('reverseInit', reverseInit, 'reverseTaps', reverseTaps, 'outputLast', outputLast);
            allPass = true;
            for idx = 1:numel(components)
                bits = simulate_component(components{idx}, 24, candidate);
                if ~strcmpi(logic_bits_to_hex(bits), components{idx}.initial_hex)
                    allPass = false;
                    break;
                end
            end
            if allPass
                found = candidate;
                break;
            end
        end
        if ~isempty(found)
            break;
        end
    end
    if ~isempty(found)
        break;
    end
end

if isempty(found)
    error('Unable to resolve Galileo E5 ICD LFSR convention from Table 17-20.');
end

cachedConv = found;
conv = cachedConv;
end

function logicBits = simulate_component(component, numChips, conv)
registerLength = 14;
state1 = ones(1, registerLength);
state2 = octal_start_to_state(component.start2_octal, registerLength);
taps1 = octal_taps_to_state(component.tap1_octal, registerLength);
taps2 = octal_taps_to_state(component.tap2_octal, registerLength);

if conv.reverseInit
    state1 = fliplr(state1);
    state2 = fliplr(state2);
end
if conv.reverseTaps
    taps1 = fliplr(taps1);
    taps2 = fliplr(taps2);
end

logicBits = zeros(1, numChips);
for chip = 1:numChips
    if conv.outputLast
        out1 = state1(end);
        out2 = state2(end);
    else
        out1 = state1(1);
        out2 = state2(1);
    end

    logicBits(chip) = xor(out1, out2);

    feedback1 = mod(sum(state1(taps1 == 1)), 2);
    feedback2 = mod(sum(state2(taps2 == 1)), 2);

    if conv.outputLast
        state1 = [feedback1, state1(1:end-1)];
        state2 = [feedback2, state2(1:end-1)];
    else
        state1 = [state1(2:end), feedback1];
        state2 = [state2(2:end), feedback2];
    end
end
end

function state = octal_start_to_state(octalStr, registerLength)
value = base2dec(char(octalStr), 8);
bitsMsbToLsb = dec2bin(value, registerLength) - '0';
state = fliplr(bitsMsbToLsb);
end

function taps = octal_taps_to_state(octalStr, registerLength)
value = base2dec(char(octalStr), 8);
bitsMsbToLsb = dec2bin(value, registerLength + 1) - '0';
bitsLsbToMsb = fliplr(bitsMsbToLsb);
taps = bitsLsbToMsb(2:end);
end

function hexStr = logic_bits_to_hex(logicBits)
logicBits = logicBits(:).';
pad = mod(4 - mod(numel(logicBits), 4), 4);
if pad > 0
    logicBits = [logicBits, zeros(1, pad)];
end

hexChars = strings(1, numel(logicBits) / 4);
for k = 1:numel(hexChars)
    nibble = logicBits((4*k-3):(4*k));
    hexChars(k) = upper(dec2hex(bin2dec(char(nibble + '0')), 1));
end
hexStr = join(hexChars, "");
hexStr = char(hexStr);
end
