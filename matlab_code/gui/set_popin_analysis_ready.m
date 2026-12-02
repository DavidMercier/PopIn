function gui = set_popin_analysis_ready(main, ready)
gui = guidata(main);
gui.flag.flag_popin_calculated = ready;
if ready
    color = [0 204/256 0];
else
    color = [0.745 0.745 0.745];
end
set([gui.handles.mechanical_map, gui.handles.popin_energy], ...
    'BackgroundColor', color);
guidata(main, gui);
end
