function fig = popin_map_gui(main, rows, columns, order)
% Optional grid arguments allow reopening a known acquisition layout.
if nargin < 1
    main = gcf;
end
fig = [];
gui = guidata(main);
if ~isfield(gui, 'flag') || ~gui.flag.flag_data || ...
        ~isfield(gui, 'data') || ~isfield(gui.data, 'data_h')
    helpdlg('Import data before generating a mechanical map.', 'Info');
    return;
end
if nargin < 4
    columns = ceil(sqrt(numel(gui.data)));
    rows = ceil(numel(gui.data) / columns);
    answer = inputdlg({ ...
        sprintf('X pixels (columns; %d imported curves):', numel(gui.data)), ...
        'Y pixels (rows; unused pixels remain blank):'}, 'Mechanical map grid', 1, ...
        {num2str(columns), num2str(rows)});
    if isempty(answer)
        return;
    end
    columns = str2double(answer{1});
    rows = str2double(answer{2});
    [order, accepted] = listdlg('PromptString', ...
        'First row: left to right. Subsequent rows:', ...
        'SelectionMode', 'single', 'ListString', ...
        {'Raster (each row left to right)', 'Serpentine (alternate row direction)'}, ...
        'ListSize', [350 80]);
    if ~accepted
        return;
    end
end
bounds = [str2double(get(gui.handles.value_mindepth, 'String')), ...
    str2double(get(gui.handles.value_maxdepth, 'String'))];
try
    [maps, curveGrid] = popin_map_data(gui.data, bounds, ...
        get(gui.handles.popinDet, 'Value'), ...
        get(gui.handles.popinDeltaDet, 'Value'), rows, columns, order);
catch exception
    if any(strcmp(exception.identifier, {'PopIn:InvalidMapGrid', ...
            'PopIn:InvalidMapDepthRange', 'PopIn:InvalidMapCurve', ...
            'PopIn:MapDetectionFailed'}))
        errordlg(exception.message, 'Cannot generate mechanical map');
        return;
    end
    rethrow(exception);
end
loadUnits = gui.settings.ListLoadUnits{get(gui.handles.unitLoad, 'Value')};
depthUnits = gui.settings.ListDispUnits{get(gui.handles.unitDisp, 'Value')};
labels = {'Pop-in presence', 'Number of detected pop-ins', ...
    ['First-peak displacement jump (' depthUnits ')'], ...
    ['First pop-in critical load (' loadUnits ')'], ...
    ['First pop-in critical displacement (' depthUnits ')']};
fig = figure('Name', 'PopIn - 2D mechanical map', 'NumberTitle', 'off', ...
    'Position', [150 100 900 700]);
uicontrol(fig, 'Style', 'text', 'Units', 'normalized', ...
    'Position', [0.05 0.93 0.18 0.035], 'String', 'Mapped parameter:');
selector = uicontrol(fig, 'Style', 'popupmenu', 'Units', 'normalized', ...
    'Position', [0.24 0.93 0.70 0.045], 'String', labels, ...
    'Callback', @update_map);
ax = axes('Parent', fig, 'Position', [0.10 0.20 0.72 0.66]);
imageHandle = imagesc(ax, maps(:, :, 1));
set(ax, 'YDir', 'reverse', 'Color', [0.8 0.8 0.8]);
axis(ax, 'image');
xlim(ax, [0.5 columns+0.5]);
ylim(ax, [0.5 rows+0.5]);
xlabel(ax, 'X pixel (column)');
ylabel(ax, 'Y pixel (row)');
bar = colorbar(ax);
note = uicontrol(fig, 'Style', 'text', 'Units', 'normalized', ...
    'Position', [0.05 0.025 0.90 0.11], 'String', '');
state.maps = maps;
state.curveGrid = curveGrid;
state.handles = struct('selector', selector, 'axes', ax, ...
    'image', imageHandle, 'colorbar', bar);
state.depthBounds = bounds;
state.labels = labels;
guidata(fig, state);
update_map();

    function update_map(varargin)
        metric = get(selector, 'Value');
        pixels = maps(:, :, metric);
        set(imageHandle, 'CData', pixels, 'AlphaData', double(isfinite(pixels)));
        colormap(ax, parula(256));
        set(bar, 'TicksMode', 'auto', 'TickLabelsMode', 'auto');
        if metric == 1
            caxis(ax, [-0.5 1.5]);
            colormap(ax, [0.2 0.4 0.8; 0.95 0.6 0.1]);
            set(bar, 'Ticks', [0 1], 'TickLabels', {'Absent', 'Present'});
        else
            finitePixels = pixels(isfinite(pixels));
            if isempty(finitePixels)
                caxis(ax, [0 1]);
            elseif min(finitePixels) == max(finitePixels)
                value = finitePixels(1);
                margin = max(1, abs(value) * 0.05);
                caxis(ax, [value-margin value+margin]);
            else
                caxis(ax, [min(finitePixels) max(finitePixels)]);
            end
        end
        title(ax, labels{metric}, 'Interpreter', 'none');
        ylabel(bar, labels{metric}, 'Interpreter', 'none');
        description = 'Gray = unused pixel or unavailable event value. Presence and count use zero for no event.';
        if metric == 3
            description = 'Single-sample h(i+1)-h(i) at the first detected peak; NOT the full burst length. Gray = unused / unavailable.';
        end
        set(note, 'String', {description, ...
            sprintf('Snapshot of current criterion and depth crop [%g, %g) %s. First curve is top-left.', ...
            bounds(1), bounds(2), depthUnits), ...
            'One pixel per imported curve, in worksheet order; skipped worksheets have no pixel. No interpolation.'});
    end
end
