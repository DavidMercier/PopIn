function tests = test_popin_map
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename('fullpath')));
for folder = {'statistics', 'gui'}
    testCase.applyFixture(matlab.unittest.fixtures.PathFixture( ...
        fullfile(root, 'matlab_code', folder{1})));
end
testCase.applyFixture(matlab.unittest.fixtures.PathFixture( ...
    fullfile(root, 'third_party_codes')));
end

function testMetricsKeepWorksheetOrderAndMissingEvents(testCase)
data = curves();
[maps, curveGrid] = popin_map_data(data, [0 20], 1, 2, 2, 3, 1);
testCase.verifyEqual(curveGrid, [1 2 3; 4 5 6]);
testCase.verifyEqual(maps(:, :, 1), [1 0 1; 1 1 1]);
testCase.verifyEqual(maps(:, :, 2), [1 0 1; 1 1 1]);
testCase.verifyEqual(maps(:, :, 3), [5 NaN 5; 5 5 5]);
testCase.verifyEqual(maps(:, :, 4), [18 NaN 12; 9 6 3]);
testCase.verifyEqual(maps(:, :, 5), [2 NaN 2; 2 2 2]);
end

function testSerpentineAndSingleDimensionGrids(testCase)
data = curves();
[raster, ~] = popin_map_data(data, [0 20], 1, 2, 2, 3, 1);
[snake, curveGrid] = popin_map_data(data, [0 20], 1, 2, 2, 3, 2);
testCase.verifyEqual(curveGrid, [1 2 3; 6 5 4]);
testCase.verifyEqual(snake(1, :, :), raster(1, :, :));
testCase.verifyEqual(snake(2, :, :), raster(2, end:-1:1, :));
[~, curveGrid] = popin_map_data(data, [0 20], 1, 2, 1, 6, 2);
testCase.verifyEqual(curveGrid, 1:6);
[~, curveGrid] = popin_map_data(data, [0 20], 1, 2, 6, 1, 2);
testCase.verifyEqual(curveGrid, (1:6)');
end

function testDepthCropAndMultipleEvents(testCase)
data = curves();
data = data(1);
data.data_h = [0 1 2 7 8 9 15 16 17]';
data.data_L = (1:9)';
maps = popin_map_data(data, [0 20], 1, 1, 1, 1, 1);
testCase.verifyEqual(reshape(maps, 1, []), [1 2 5 3 2]);
maps = popin_map_data(data, [7 15], 1, 2, 1, 1, 1);
testCase.verifyEqual(reshape(maps, 1, []), [0 0 NaN NaN NaN]);
end

function testSquareGridLeavesUnusedPixelsBlank(testCase)
data = curves();
for order = 1:2
    [maps, curveGrid] = popin_map_data(data, [0 20], 1, 2, 3, 3, order);
    if order == 1
        expected = [1 2 3; 4 5 6; NaN NaN NaN];
    else
        expected = [1 2 3; 6 5 4; NaN NaN NaN];
    end
    testCase.verifyEqual(curveGrid, expected);
    testCase.verifyTrue(all(isnan(maps(3, :, :)), 'all'));
    testCase.verifyEqual(maps(1, 2, 1:2), zeros(1, 1, 2));
end
end

function testPartiallyFilledSerpentineRow(testCase)
data = curves();
[maps, curveGrid] = popin_map_data(data, [0 20], 1, 2, 2, 4, 2);
testCase.verifyEqual(curveGrid, [1 2 3 4; NaN NaN 6 5]);
testCase.verifyTrue(all(isnan(maps(2, 1:2, :)), 'all'));
testCase.verifyEqual(maps(2, 3:4, 4), [3 6]);
end

function testInvalidGridCropAndDetectionAreNotAbsence(testCase)
data = curves();
for dimensions = {[2 2], [0 6], [1.5 4], [NaN 6]}
    pair = dimensions{1};
    testCase.verifyError(@() popin_map_data(data, [0 20], 1, 2, ...
        pair(1), pair(2), 1), 'PopIn:InvalidMapGrid');
end
testCase.verifyError(@() popin_map_data(data, [20 0], 1, 2, 2, 3, 1), ...
    'PopIn:InvalidMapDepthRange');
testCase.verifyError(@() popin_map_data(data, [NaN 20], 1, 2, 2, 3, 1), ...
    'PopIn:InvalidMapDepthRange');
testCase.verifyError(@() popin_map_data(data, [0 1], 1, 2, 2, 3, 1), ...
    'PopIn:MapDetectionFailed');
testCase.verifyError(@() detect_popin([0 1 2 3], [0 0 1 2], 4, 2), ...
    'PopIn:InvalidDetectionSignal');
testCase.verifyError(@() detect_popin([0 2 5 7], [0 1 2 3], 1, 1), ...
    'PopIn:InvalidDetectionDelta');
end

function testSharedDetectorPreservesLegacyCriteria(testCase)
h = [0 1 2 7 8 9 15 16 17]';
load = [0 1 3 4 8 9 10 14 15]';
dh = pad_diff(h);
dL = pad_diff(load);
ddh = pad_diff(dh);
dddh = pad_diff(ddh);
slope = dL ./ dh;
signals = {dh, ddh, dddh, 1 ./ slope, ...
    diff([slope; slope(end)]) ./ dh, dL ./ dh.^2};
for criterion = 1:6
    data = signals{criterion};
    for deltaCriterion = 1:4
        multipliers = [2 1 0.5 0];
        delta = max(data) - multipliers(deltaCriterion) * mean(data);
        if delta <= 0
            continue;
        end
        peaks = data;
        if criterion == 5
            peaks = -1 ./ peaks;
        end
        expected = peakdet(peaks, delta);
        actual = detect_popin(h, load, criterion, deltaCriterion);
        if isempty(expected)
            testCase.verifyEmpty(actual);
        else
            testCase.verifyEqual(actual, expected(:, 1));
        end
    end
end
[~, derivatives] = detect_popin(h, load, 1, 2);
testCase.verifyEqual(derivatives.data_dh_cleaned, dh);
testCase.verifyEqual(derivatives.data_ddh_cleaned, ddh);
testCase.verifyEqual(derivatives.data_dddh_cleaned, dddh);
testCase.verifyEqual(derivatives.data_dL_cleaned, dL);
testCase.verifyEqual(derivatives.data_ddL_cleaned, pad_diff(dL));
testCase.verifyEqual(derivatives.data_dddL_cleaned, pad_diff(pad_diff(dL)));
end

function testMapDropdownUpdatesPixelsWithoutChangingMainData(testCase)
main = figure('Visible', 'off');
testCase.addTeardown(@() delete(main));
gui.flag.flag_data = 1;
gui.data = curves();
gui.settings.ListDispUnits = {'nm', 'um', 'mm'};
gui.settings.ListLoadUnits = {'nN', 'uN', 'mN'};
gui.handles.value_mindepth = uicontrol(main, 'String', '0');
gui.handles.value_maxdepth = uicontrol(main, 'String', '20');
gui.handles.popinDet = uicontrol(main, 'Style', 'popupmenu', ...
    'String', {'First difference', 'Second difference'}, 'Value', 1);
gui.handles.popinDeltaDet = uicontrol(main, 'Style', 'popupmenu', ...
    'String', {'Max - 2Mean', 'Max - Mean'}, 'Value', 2);
gui.handles.unitDisp = uicontrol(main, 'Style', 'popupmenu', ...
    'String', gui.settings.ListDispUnits, 'Value', 2);
gui.handles.unitLoad = uicontrol(main, 'Style', 'popupmenu', ...
    'String', gui.settings.ListLoadUnits, 'Value', 1);
guidata(main, gui);
map = popin_map_gui(main, 3, 3, 2);
testCase.addTeardown(@() delete(map));
set(map, 'Visible', 'off');
state = guidata(map);
callback = get(state.handles.selector, 'Callback');
for metric = 1:5
    set(state.handles.selector, 'Value', metric);
    callback(state.handles.selector, []);
    pixels = state.maps(:, :, metric);
    testCase.verifyEqual(get(state.handles.image, 'CData'), pixels);
    testCase.verifyEqual(get(state.handles.image, 'AlphaData'), double(isfinite(pixels)));
end
testCase.verifySubstring(state.labels{3}, '(um)');
testCase.verifySubstring(state.labels{4}, '(nN)');
testCase.verifyEqual(get(state.handles.axes, 'YDir'), 'reverse');
testCase.verifyEqual(get(state.handles.axes, 'Color'), [0.8 0.8 0.8]);
testCase.verifyEqual(get(state.handles.axes, 'DataAspectRatio'), [1 1 1]);
testCase.verifyEqual(get(state.handles.axes, 'XLim'), [0.5 3.5]);
testCase.verifyEqual(get(state.handles.axes, 'YLim'), [0.5 3.5]);
testCase.verifyEqual(guidata(main), gui);
end

function data = curves()
for k = 1:6
    data(k).data_h = [0 1 2 7 8 9 10]';
    data(k).data_L = (1:7)' * (7-k);
end
data(2).data_h = (0:6)';
end

function result = pad_diff(values)
result = diff(values);
result(end+1) = result(end);
end
