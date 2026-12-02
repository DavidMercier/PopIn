function [maps, curveGrid] = popin_map_data(data, bounds, criterion, deltaCriterion, rows, columns, order)
% Metrics follow imported curve order, never the sorted CDF samples.
dimensions = {rows, columns};
for k = 1:numel(dimensions)
    value = dimensions{k};
    if ~isnumeric(value) || ~isscalar(value) || ~isreal(value) || ...
            ~isfinite(value) || value < 1 || value ~= fix(value)
        error('PopIn:InvalidMapGrid', 'X pixels and Y pixels must be positive whole numbers.');
    end
end
validateattributes(order, {'numeric'}, {'scalar', 'integer', '>=', 1, '<=', 2});
if rows * columns < numel(data)
    error('PopIn:InvalidMapGrid', ...
        'X pixels times Y pixels must accommodate all %d imported curves.', numel(data));
end
if ~isnumeric(bounds) || ~isreal(bounds) || numel(bounds) ~= 2 || ...
        any(~isfinite(bounds(:))) || bounds(1) >= bounds(2)
    error('PopIn:InvalidMapDepthRange', ...
        'Enter finite depth bounds with minimum depth less than maximum depth.');
end
values = NaN(numel(data), 5);
for k = 1:numel(data)
    h = data(k).data_h(:);
    load = data(k).data_L(:);
    if numel(h) ~= numel(load)
        error('PopIn:InvalidMapCurve', 'Curve %d has mismatched displacement and load lengths.', k);
    end
    selected = isfinite(h) & isfinite(load) & h >= bounds(1) & h < bounds(2);
    h = h(selected);
    load = load(selected);
    try
        indices = detect_popin(h, load, criterion, deltaCriterion);
    catch exception
        contextual = MException('PopIn:MapDetectionFailed', ...
            'Curve %d: %s', k, exception.message);
        throw(addCause(contextual, exception));
    end
    values(k, 1:2) = [~isempty(indices), numel(indices)];
    if ~isempty(indices)
        first = indices(1);
        values(k, 4:5) = [load(first), h(first)];
        if first < numel(h)
            values(k, 3) = h(first+1) - h(first);
        end
    end
end
curveIndices = NaN(1, rows * columns);
curveIndices(1:numel(data)) = 1:numel(data);
curveGrid = reshape(curveIndices, columns, rows)';
if order == 2
    curveGrid(2:2:end, :) = fliplr(curveGrid(2:2:end, :));
end
maps = NaN(rows, columns, size(values, 2));
occupied = isfinite(curveGrid);
for metric = 1:size(values, 2)
    pixels = NaN(rows, columns);
    pixels(occupied) = values(curveGrid(occupied), metric);
    maps(:, :, metric) = pixels;
end
end
