function [indices, signals] = detect_popin(h, load, criterion, deltaCriterion)
% Shared detection for the statistics workflow and mechanical maps.
validateattributes(h, {'numeric'}, {'vector', 'finite', 'real', 'numel', numel(load)});
validateattributes(load, {'numeric'}, {'vector', 'finite', 'real'});
validateattributes(criterion, {'numeric'}, {'scalar', 'integer', '>=', 1, '<=', 6});
validateattributes(deltaCriterion, {'numeric'}, {'scalar', 'integer', '>=', 1, '<=', 4});
if numel(h) < 3
    error('PopIn:InsufficientData', 'Detection requires at least three finite samples.');
end
h = h(:);
load = load(:);
signals.data_dh_cleaned = padded_difference(h);
signals.data_dL_cleaned = padded_difference(load);
signals.data_ddh_cleaned = padded_difference(signals.data_dh_cleaned);
signals.data_ddL_cleaned = padded_difference(signals.data_dL_cleaned);
signals.data_dddh_cleaned = padded_difference(signals.data_ddh_cleaned);
signals.data_dddL_cleaned = padded_difference(signals.data_ddL_cleaned);
switch criterion
    case 1
        data = signals.data_dh_cleaned;
    case 2
        data = signals.data_ddh_cleaned;
    case 3
        data = signals.data_dddh_cleaned;
    case 4
        data = 1 ./ (signals.data_dL_cleaned ./ signals.data_dh_cleaned);
    case 5
        slope = signals.data_dL_cleaned ./ signals.data_dh_cleaned;
        data = diff([slope; slope(end)]) ./ signals.data_dh_cleaned;
    case 6
        data = signals.data_dL_cleaned ./ signals.data_dh_cleaned.^2;
end
if any(~isfinite(data))
    error('PopIn:InvalidDetectionSignal', ...
        'The detection criterion produced non-finite values. Change the criterion or depth range.');
end
indices = zeros(0, 1);
if all(data == data(1))
    return;
end
switch deltaCriterion
    case 1
        delta = max(data) - 2 * mean(data);
    case 2
        delta = max(data) - mean(data);
    case 3
        delta = max(data) - mean(data) / 2;
    case 4
        delta = max(data);
end
if ~isfinite(delta) || delta <= 0
    error('PopIn:InvalidDetectionDelta', ...
        'The detection threshold must be finite and positive. Change the delta setting.');
end
if criterion == 5
    data = -1 ./ data;
end
peaks = peakdet(data, delta);
if ~isempty(peaks)
    indices = peaks(:, 1);
end
end

function result = padded_difference(values)
result = diff(values);
result(end+1) = result(end);
end
