%% Copyright 2014 MERCIER David
function get_and_plot_popin
%% Function used to get and plot data
gui = set_popin_analysis_ready(gcf, false);

if gui.flag.flag_data == 0
    errorLoadingData;
else
    gui.handles.h_waitbar = waitbar(0, 'Calculations in progress...');
    guidata(gcf, gui);
    
    get_param_GUI_popin;
    gui = guidata(gcf); guidata(gcf, gui);
    
    set_param_GUI;
    gui = guidata(gcf); guidata(gcf, gui);
    gui.flag.flag_cleaned_data = 1;
    
    % Preallocation
    umax = NaN(length(gui.data_xls.sheets_xls));
    
    guidata(gcf, gui);
    %% Import data
    for ii_sheet = 1:1:gui.data_xls.sheets_xls_notEmpty
        gui = guidata(gcf);
        if gui.flag.flag_cleaned_data
            if ishandle(gui.handles.h_waitbar)
                waitbar(ii_sheet / gui.data_xls.sheets_xls_notEmpty, ...
                    gui.handles.h_waitbar);
            end
            
            % Cleaning and cropping of data from min and max depth set by user
            clean_data_popin(ii_sheet);
            gui = guidata(gcf); guidata(gcf, gui);
            
            if gui.flag.flag_cleaned_data == 1
                %% Calculation of the number of pop-in
                % Determination of the maximum displacement from cleaned and cropped data
                max_h = gui.settings.max_bound_h;
                
                for uu = max_h-2:1:max_h
                    if rem(uu, 1) == 0
                        umax(ii_sheet) = uu;
                    end
                end
                
                [indices, signals] = detect_popin( ...
                    gui.data(ii_sheet).data_h_cleaned, ...
                    gui.data(ii_sheet).data_L_cleaned, ...
                    get(gui.handles.popinDet, 'Value'), ...
                    get(gui.handles.popinDeltaDet, 'Value'));
                names = fieldnames(signals);
                for field = 1:numel(names)
                    gui.data(ii_sheet).(names{field}) = signals.(names{field});
                end
                
                % Attribution of pop-in indice(s) for each load-disp curve
                % (for each Excel sheet)...
                if ~isempty(indices)
                    gui.data(ii_sheet).num_popin_int = indices;
                else
                    delete(gui.handles.h_waitbar);
                    warndlg(['No pop-in detected on curve ', num2str(ii_sheet)]);
                    return;
                end
                
                if gui.data(ii_sheet).num_popin_int == -1
                    delete(gui.handles.h_waitbar);
                    warndlg(['No pop-in detected on curve ', num2str(ii_sheet)]);
                    return;
                end
                guidata(gcf, gui);
            else
                delete(gui.handles.h_waitbar);
            end
        end
    end
    
    if gui.flag.flag_cleaned_data == 1
        delete(gui.handles.h_waitbar);
        
        %% Calculation of probability for Weibull cumulative distribution function
        gui.results(1, 1).prob = (1/gui.data_xls.sheets_xls_notEmpty);
        for ii = 1:(gui.data_xls.sheets_xls_notEmpty-1),
            gui.results(ii+1, 1).prob = (((gui.results(ii, 1).prob * ...
                (gui.data_xls.sheets_xls_notEmpty+1))+1) / ...
                (gui.data_xls.sheets_xls_notEmpty+1));
        end
        
        %% Sum of data for statistic analysis and plot of pop-in distribution + fit
        gui.handles.h_waitbar = waitbar(0, 'Plots in progress...'); % Don't move into the loop !
        
        for ii_sheet = 1:1:gui.data_xls.sheets_xls_notEmpty
            waitbar(ii_sheet / gui.data_xls.sheets_xls_notEmpty);
            
            
            
            ind_popin_all = gui.data(ii_sheet).num_popin_int(:);
            if gui.settings.set_popin == 1
                if isempty(ind_popin_all)
                    ind_popin_all(1) = gui.settings.max_bound_h_init;
                end
                ind_popin = ind_popin_all(1);
                
            else
                if length(ind_popin_all) == 1
                    ind_popin_all(2) = gui.settings.max_bound_h_init;
                end
                ind_popin = ind_popin_all(2);
                
            end
            
            % Extraction of values of load or disp at the pop-in
            % indice obtained from peak detection (see above)
            if gui.settings.value_crit_param == 1
                gui.data(ii_sheet).sum_L = ...
                    gui.data(ii_sheet).data_L_cleaned(ind_popin);
                
            elseif gui.settings.value_crit_param == 2
                gui.data(ii_sheet).sum_h = ...
                    gui.data(ii_sheet).data_h_cleaned(ind_popin);
                
            end
            guidata(gcf, gui);
        end
        delete(gui.handles.h_waitbar);
        
        % Get all, mean, min and max critical load
        if gui.settings.value_crit_param == 1
            gui.popin.all_L = [gui.data(:).sum_L];
            gui.popin.mean_L = mean(abs(gui.popin.all_L));
            gui.popin.max_L = max(abs(gui.popin.all_L));
            gui.popin.min_L = min(abs(gui.popin.all_L));
            display('Mean, maximum and minimum critical load and standard deviation');
            display([gui.popin.mean_L, gui.popin.max_L, gui.popin.min_L, ...
                (gui.popin.max_L - gui.popin.min_L)/2]);
        end
        
        % Get all, mean, min and max critical displacement
        if gui.settings.value_crit_param == 2
            gui.popin.all_h = [gui.data(:).sum_h];
            gui.popin.mean_h = mean(abs(gui.popin.all_h));
            gui.popin.max_h = max(abs(gui.popin.all_h));
            gui.popin.min_h = min(abs(gui.popin.all_h));
            display('Mean, maximum and minimum critical displacement and standard deviation');
            display([gui.popin.mean_h, gui.popin.max_h, gui.popin.min_h, ...
                (gui.popin.max_h - gui.popin.min_h)/2]);
        end
        
        %% Set the data to plot
        Func = gui.settings.cumulFunction;
        FuncList = gui.settings.cumulFunctionList;
        
        if gui.settings.value_crit_param == 1
            
            for ii = 1:1:length(gui.data)
                gui.results(ii).binCtrs_init = gui.data(ii).sum_L;
                sorted_sumL = sort([gui.data.sum_L]);
                if strcmp(Func, FuncList(1,:)) || ...
                        strcmp(Func, FuncList(2,:))
                    gui.results(ii).binCtrs = gui.data(ii).sum_L / ...
                        mean([gui.data.sum_L]);
                elseif strcmp(Func, FuncList(3,:)) || ...
                        strcmp(Func, FuncList(4,:))
                    gui.results(ii).binCtrs = gui.data(ii).sum_L / ...
                        sorted_sumL(round(gui.data_xls.sheets_xls_notEmpty/2));
                    % round is used to avoid error when the Excel file contains odd number of sheets
                end
            end
            gui.resultsMax_binCtrs = max([gui.data.sum_L]);
        elseif gui.settings.value_crit_param  == 2
            for ii = 1:1:length(gui.data)
                gui.results(ii).binCtrs_init = gui.data(ii).sum_h;
                sorted_sumh = sort([gui.data.sum_h]);
                if strcmp(Func, FuncList(1,:)) || ...
                        strcmp(Func, FuncList(2,:))
                    gui.results(ii).binCtrs = gui.data(ii).sum_h / ...
                        mean([gui.data.sum_h]);
                elseif strcmp(Func, FuncList(3,:)) || ...
                        strcmp(Func, FuncList(4,:))
                    gui.results(ii).binCtrs = gui.data(ii).sum_h / ...
                        sorted_sumh(round(gui.data_xls.sheets_xls_notEmpty/2));
                    % round is used to avoid error when the Excel file contains odd number of sheets
                end
            end
            gui.resultsMax_binCtrs = max([gui.data.sum_h]);
        end
        
        if strcmp(Func, FuncList(1,:)) || ...
                strcmp(Func, FuncList(3,:))
            xdata_init = sort([gui.results(:).binCtrs_init]);
            xdata = sort([gui.results(:).binCtrs]);
            
        elseif strcmp(Func, FuncList(2,:)) || ...
                strcmp(Func, FuncList(4,:))
            xdata_init = sort([gui.results(:).binCtrs_init],'descend');
            xdata = sort([gui.results(:).binCtrs],'descend');
            
        else
            xdata = sort([gui.data(:).sum_L]);
            xdata_init = xdata;
            for ii = 1:1:length(gui.data)
                if xdata(ii) < 0
                    xdata(ii) = 0;
                end
            end
            
        end
        for ii = 1:1:length(gui.data)
            gui.results(ii).xdata_init = xdata_init(ii);
            gui.results(ii).xdata = xdata(ii);
        end
        
        for ii = 1:1:length(gui.data)
            gui.results(ii).ydata = gui.results(ii).prob;
        end
        guidata(gcf, gui);
        
        % Options settings
        OPTIONS = algoMinimization;
        
        % Calculations of the cumulative function
        if any(strcmp(strtrim(Func), cellstr(FuncList(1:4, :)))) && any(xdata_init <= 0)
            warning('PopIn:NonpositiveCriticalValues', ...
                ['%d critical values are at or below zero. Weibull models use CDF = 0 ' ...
                '(survival = 1) there; measured values are retained. Check the baseline, ' ...
                'depth range and detection settings.'], nnz(xdata_init <= 0));
        end
        if strcmp(Func, FuncList(1,:))
            weibull_cdf(OPTIONS, ...
                [gui.results.xdata_init],[gui.results.ydata]);
        elseif strcmp(Func, FuncList(2,:))
            weibull_cdf_survival(OPTIONS, ...
                [gui.results.xdata_init],[gui.results.ydata]);
        elseif strcmp(Func, FuncList(3,:))
            weibull_modified_cdf(OPTIONS, ...
                [gui.results.xdata_init],[gui.results.ydata]);
        elseif strcmp(Func, FuncList(4,:))
            weibull_modified_cdf_survival(OPTIONS, ...
                [gui.results.xdata_init],[gui.results.ydata]);
        elseif strcmp(Func, FuncList(5,:))
            mason_cdf(OPTIONS, ...
                [gui.results.xdata],[gui.results.ydata]);
        end
        gui = guidata(gcf); guidata(gcf, gui);
        if gui.config.licenceFlag && gui.cumulativeFunction.exitflag <= 0
            warning('PopIn:FitNotConverged', ...
                'CDF fitting did not converge (exit flag %d). Treat the plotted fit as provisional. %s', ...
                gui.cumulativeFunction.exitflag, gui.cumulativeFunction.output.message);
        end
        
        %% Plot of L-h curves
        % Calculations of Hertzian displacement and Hertzian load
        if gui.settings.cb_Hertzian_plot == 1
            gui.Hertz.elasticDisp_init = ...
                gui.settings.min_bound_h:0.1:gui.settings.max_bound_h;
            
            if strcat(gui.settings.unitDisp, 'nm');
                gui.Hertz.elasticDispUnit = 'nm';
                gui.Hertz.elasticDisp = gui.Hertz.elasticDisp_init * 1e-3;
            elseif strcat(gui.settings.unitDisp, 'um');
                gui.Hertz.elasticDispUnit = 'um';
                gui.Hertz.elasticDisp = gui.Hertz.elasticDisp_init;
            elseif strcat(gui.settings.unitDisp, 'mm');
                gui.Hertz.elasticDispUnit = 'mm';
                gui.Hertz.elasticDisp = gui.Hertz.elasticDisp_init * 1e3;
            end
            
            gui.Hertz.elasticLoad = elasticLoad(...
                gui.Hertz.elasticDisp, ...
                gui.settings.value_TipRadius, 0, ...
                gui.settings.value_YoungModulus);
        end
        guidata(gcf, gui);
        plot_load_disp;
        gui = guidata(gcf); guidata(gcf, gui);
        
        guidata(gcf, gui);
        
        %% Plot cumulative distribution curves
        plot_cdf;
        gui = guidata(gcf); guidata(gcf, gui);
        gui = set_popin_analysis_ready(gcf, true);
        
    end
end

% Update date and clock
set(gui.handles.date, ...
    'String', datestr(datenum(clock),'mmm.dd,yyyy HH:MM'));

guidata(gcf, gui);

end