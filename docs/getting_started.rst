Getting started
================

.. include:: includes.rst

First, download the source code for the |matlab| toolbox.

`The source code is hosted on GitHub. <https://github.com/DavidMercier/PopIn>`_

For more information about using the toolbox, see:

.. code-block:: matlab

   README.rst

Python notebook
###############

The independent Python workflow loads MTS Excel worksheets, detects the
first or second pop-in using the MATLAB criteria and plots the curves and
an empirical and fitted Weibull cumulative distribution. It does not require
MATLAB. It does not implement the GUI, Hertz fitting, modified Weibull,
Mason, survival functions or the pop-in energy workflow.

From the repository root, create and activate a Python environment, then run:

.. code-block:: shell

   python -m pip install -r python/requirements.txt
   jupyter lab python/popin_detection.ipynb

Run all cells in order. The default workbook is the included example. Change
the path and settings in the notebook to use another file. Both ``.xls`` and
``.xlsx`` files are supported: each test worksheet must start with Segment,
Displacement and Load columns and two header rows, followed by samples. The
selected segment marker must occur exactly once in every nonempty worksheet.
The notebook includes the marker row as the final sample; the default
``Hold Segment Type`` therefore selects the loading portion. Set a different
marker only when it represents the intended end of loading. Check the source
units and update the axis labels; no unit conversion is performed.

The default criterion is the MATLAB GUI's second displacement difference with
delta ``max - 2*mean``. Optional depth bounds use an inclusive minimum and
exclusive maximum; unlike the GUI, the notebook does not automatically crop
to the common depth range. Peak indices are zero-based after cleaning and
cropping. The MATLAB-style peak detector needs a subsequent drop greater than
delta to confirm a positive peak, so an unconfirmed final peak is not counted.
Derivative criteria with non-finite values and invalid deltas cause an error:
inspect the data or change the settings rather than interpreting an invalid
result.

The notebook lists curves without the requested event and detected events with
nonpositive critical values, excluding them from the Weibull fit. Exclusion
can bias the distribution; inspect the events and curves before interpreting
results. Fitting requires at least two positive values. The empirical
probabilities follow the MATLAB toolbox's plotting positions and the fit is
least-squares; the fitted Weibull scale is not the arithmetic mean. The
notebook is not a substitute for validating the physical origin of each event.

How to use the GUI for pop-in analysis of indentation tests
#################################################################

GUI stands for Graphical User Interface.

* Run the following |matlab| script :

.. code-block:: matlab

   demo.m
   
* Answer 'y' or 'yes' (or press 'Enter') to add the toolbox to the |matlab| search path by running this script:

.. code-block:: matlab

   path_management.m

The path setup loads its helper functions from ``matlab_code/util``.
Keep this directory name lowercase: MATLAB Online and other case-sensitive
environments distinguish it from ``Matlab_Code``.

Optimization Toolbox is optional for CDF fitting. PopIn checks that the
toolbox is installed, that ``lsqcurvefit`` is on the MATLAB path, and that
its license can be checked out, then runs a small solver availability check.
A successful license check alone does not mean that the toolbox is installed
or usable. If an installation or license check fails, PopIn warns and uses
``fminsearch`` for CDF fits, without parameter bounds. Loading-curve
models that use ``lsqcurvefit`` still require Optimization Toolbox.

If MATLAB reports that ``lsqcurvefit`` requires Optimization Toolbox, check
the installation and active MATLAB path in the same session:

.. code-block:: matlab

   ver optim
   which lsqcurvefit -all
   [status, message] = license('checkout', 'Optimization_Toolbox')

Install or enable Optimization Toolbox for that MATLAB environment if it
is missing. In MATLAB Online, verify the license selected for the session
and restart the session after changing toolbox access. Restart PopIn after
correcting the installation or license so its fitting mode is checked again.

For ``lsqcurvefit``, ``MaxIter_value`` in the numerics YAML config sets both
the iteration and function-evaluation budgets (10,000 by default). Setting
only the iteration limit leaves MATLAB's much smaller default evaluation
budget in place. If fitting still stops without convergence, PopIn warns
that the displayed fit is provisional; increasing a budget does not guarantee
a valid fit. Check the detection settings, samples and model suitability.
The default function and step tolerances are ``1e-10`` rather than ``1e-20``,
which is below useful double-precision accuracy. Weibull and modified Weibull
models use their real-valued support: CDF zero (survival one) at nonpositive
critical values. Those measured values are retained, not made positive or
discarded, and a warning requests checking the baseline and detection settings.

On current MATLAB releases, PopIn uses the supported figure ``Icon``
property rather than the removed ``JavaFrame`` property. Older desktop
releases retain the legacy icon implementation; environments without
either icon API keep the default icon and display a warning.

* The following window opens:

.. figure:: ./_pictures/GUI_Main_Window_empty.png
   :width: 100%
   :align: center
   :alt: Empty PopIn GUI with gray mapping and energy buttons above HELP and SAVE.
   
   *Main window before import. The mapping and energy buttons are gray.*

The static screenshots in this guide were captured in MATLAB Online.
Window decorations can differ in desktop MATLAB.

* Import your (nano)indentation results by pressing **Select file**. The toolbox accepts `.xls` files from MTS software and requires at least 20 indentation tests for statistical analysis.
  Worksheets are read by name, so import also works in MATLAB Online's
  basic spreadsheet-reading mode without Microsoft Excel.
* If segments are present, select the final segment to set the maximum indentation depth.
  The minimum and maximum depth fields are initialized from the finite
  displacement samples common to the imported curves. The text Segment
  column is not used as displacement. To narrow the range, edit the depth
  fields and press **RUN CALCULATIONS and PLOT**; valid inputs can be retried
  after an input error without reloading the workbook.
* Set the units and the criterion for detecting pop-in events.
* Once the dataset is loaded and the parameters are set, run the calculations by pressing the green **RUN CALCULATIONS and PLOT** button.
  The **2D mechanical map** and **Pop-in energy / KIc** buttons are located
  directly above **HELP** and **SAVE**. They turn green when pop-in
  calculations and plotting finish, and reset to gray on a new import or
  calculation attempt. Green indicates that pop-in results are ready, not
  that the CDF fit has converged. The map can still be opened directly after
  import.
  For interval selection, energy inputs and CSV export, see the GUI workflow
  in :ref:`popin_energy_balance` under **The 'pop-in' phenomenon**.
* The load-displacement curves and selected cumulative distribution function (CDF) are plotted in the left and right graphs, respectively.
* Tick **PDF** above the right-hand plot to overlay a probability-density
  histogram of the selected pop-in load or displacement samples. The CDF
  keeps its left-hand scale; histogram density uses the right-hand scale.
  The histogram uses the same normalized x coordinates as the experimental
  CDF and has unit area, not unit total bar height. Bin widths are selected
  automatically using the Freedman-Diaconis rule. Untick **PDF** to return
  to the CDF-only view. Toggling PDF redraws the plot without refitting.
* Press **SAVE** to create a `.png` image of the main window and save the CDF fit results to a `.txt` file.
* To access the results, enter the following in the MATLAB command window (shown here for 50 indentation tests):

.. code-block:: matlab

   gui = guidata(gcf)
   
   gui =
      config: [1x1 struct]                % GUI configuration
      data_xls: [1x1 struct]              % details about the .xls file
      handles: [1x1 struct]               % GUI handles: buttons, boxes, etc.
      settings: [1x1 struct]              % GUI settings
      flag: [1x1 struct]                  % error and calculation flags
      data: [1x50 struct]                 % cropped data
      results: [50x1 struct]              % calculation results
      Hertz: [1x1 struct]                 % details about the Hertz fit
      cumulativeFunction: [1x1 struct]    % CDF fit results

.. figure:: ./_pictures/GUI_select_segment.png
   :width: 230px
   :align: center
   :alt: End-segment selector with Hold Segment Type selected.
   
   *End-segment selection for the example workbook.*

.. figure:: ./_pictures/GUI_Main_Window.png
   :width: 100%
   :align: center
   :alt: PopIn results with Weibull CDF and green mapping and energy buttons.
   
   *Load-displacement curves and fitted Weibull CDF after calculations.
   The mapping and energy buttons above HELP and SAVE are green.*
   
.. figure:: ./_pictures/GUI_Main_Window_survival.png
   :width: 100%
   :align: center
   :alt: PopIn main window with the Weibull survival model selected.
   
   *Load-displacement curves and the Weibull survival function.*
   
.. figure:: ./_pictures/GUI_Main_Window_chechenin.png
   :width: 100%
   :align: center
   :alt: PopIn main window with the Chechenin mortal model selected.
   
   *Load-displacement curves and the modified Weibull cumulative distribution function (Chechenin's model).*

MATLAB Online messages and troubleshooting
###########################################

``ans = logical 1`` after launching the toolbox and a printed ``Figure``
object after opening a map are return values, not errors. Use a semicolon
when calling functions to suppress this display, for example ``demo;``.

``Local minimum possible`` is a solver stopping message, not the
function-evaluation-limit failure. For Optimization Toolbox fits, select the
main PopIn window, not a map or energy window, then inspect:

.. code-block:: matlab

   gui = guidata(gcf);
   gui.cumulativeFunction.exitflag
   gui.cumulativeFunction.output

A positive exit flag means the solver met a stopping criterion; it does not
validate the physical model or detected events. A nonpositive flag triggers
``PopIn:FitNotConverged`` and the plotted fit must be treated as provisional.
Green mapping and energy buttons indicate completed pop-in calculations,
not successful CDF convergence.

``PopIn:NonpositiveCriticalValues`` identifies detected loads or displacements
at or below zero. Fractional powers of negative values would make the old
Weibull expression complex. The models now evaluate their real-valued support
while retaining the measured values. Review baseline correction, the depth
crop and event detection before interpreting the fit; do not make measurements
positive or discard them merely to remove the warning.

An ``Invalid text character`` or ``MATLAB:scriptNotAFunction`` error after an
upload requires checking the deployed source and MATLAB path. MATLAB Online
can retain an unreadable or stale file after an archive replacement. First
check the file named in the error, for example:

.. code-block:: matlab

   which popin_map_gui -all
   source = fileread(which('popin_map_gui'));
   assert(~isempty(source), 'The deployed source is empty or unreadable.');

If the file is empty, corrupted, or still loads incorrectly, upload a fresh
copy of that original ``.m`` file from the repository and replace the affected
copy. Do not overwrite experimental workbooks or sample metadata. Then clear
the affected function and refresh MATLAB's function cache:

.. code-block:: matlab

   clear popin_map_gui
   rehash

Use the function named in your error if it is not ``popin_map_gui``. From the
toolbox root, the focused regression checks can then be run with:

.. code-block:: matlab

   results = runtests({fullfile('tests', 'test_runtime_compatibility.m'), ...
                      fullfile('tests', 'test_popin_map.m')});
   assertSuccess(results);

These check button layout and readiness, real-valued Weibull fitting with
nonpositive inputs when Optimization Toolbox is available, square and
serpentine grids, unused pixels, and map parameter switching.

2D mechanical maps
###################

After importing a workbook, press **2D mechanical map**. Enter the number of
**X pixels (columns)** and **Y pixels (rows)**, then choose raster or serpentine
acquisition order. The dialog suggests a near-square layout: for example,
50 curves default to 8 X pixels by 7 Y pixels, rather than a single row.
Use your actual acquisition dimensions when known, such as 10 by 5.
Their product must accommodate all imported curves; extra pixels remain
blank (gray/NaN) and are not counted as curves without a pop-in.
Pixels are displayed as squares. The first imported curve
is at the top-left pixel. Raster fills each row left to right; serpentine
reverses every second row. Rows progress downwards. Coordinates are grid
indices, not measured physical positions. Curves fill the grid consecutively
in acquisition order: empty or unmatched worksheets are skipped
by the importer and have no placeholder pixel.

.. figure:: ./_pictures/GUI_Mechanical_Map_grid.png
   :width: 360px
   :align: center
   :alt: Mechanical map dialog asking for 8 X pixels and 7 Y pixels for 50 curves.

   *X/Y grid dimensions for 50 imported curves. Confirm the dimensions,
   then select raster or serpentine acquisition order.*

The new window has a **Mapped parameter** popup menu for:

* Pop-in presence (0 = absent, 1 = present).
* Number of detected pop-ins.
* First-peak displacement jump: ``h(i+1) - h(i)`` at the first detected peak.
  This automatic, single-sample estimate is **not the full burst length**.
  Review complete burst boundaries with **Pop-in energy / KIc** when needed.
* Critical load and critical displacement at the first detected peak.

.. figure:: ./_pictures/GUI_Mechanical_Map_Popin_Count.png
   :width: 100%
   :align: center
   :alt: Pop-in count map with one pixel per imported curve in a 10-column by 5-row grid.

   *Number of detected pop-ins for each curve. Pixel locations follow worksheet
   order; the color scale encodes the count, not pop-in size.*

.. figure:: ./_pictures/GUI_Mechanical_Map_Critical_Load.png
   :width: 100%
   :align: center
   :alt: First-pop-in critical-load map with one pixel per imported curve in a 10-column by 5-row grid.

   *First-pop-in critical load in mN for each curve. Gray pixels indicate an
   unused location or an unavailable event value; a zero value means no event.*

.. figure:: ./_pictures/GUI_Mechanical_Map.png
   :width: 100%
   :align: center
   :alt: Critical-load map with 8 columns, 7 rows, square pixels and 6 unused gray cells.

   *First-pop-in critical load selected in the map popup. This example uses
   an illustrative 8 by 7 raster layout for 50 curves; the six unused cells
   are gray. Use the actual acquisition dimensions for a physical map.*

Each pixel represents one curve, without interpolation or sorting by critical
value. Maps use the current detection criterion, delta, units and depth bounds
(inclusive minimum, exclusive maximum) from the main window, regardless of
the first/second-event or critical-parameter selection for the CDF.
No statistical fit or prior **RUN CALCULATIONS and PLOT** is required.
Curves with no event have zero presence and count, and gray/NaN event-valued
pixels, never fabricated critical values. Unused grid pixels are also gray.
A constant finite detection signal
has no peaks. Invalid thresholds, non-finite detection signals and depth crops
with fewer than three finite samples report an error identifying the curve,
rather than labeling a failed calculation as absence.

Maps are snapshots: changing the popup redraws the same calculated data and
does not modify the main GUI or CDF. Reopen the map after changing detection
settings or importing a different workbook. The figure's standard save
controls can save the displayed map. For a known layout, the same window can
also be opened from MATLAB (order 1 = raster, 2 = serpentine):

.. code-block:: matlab

   main = gcf;  % the main PopIn window
   popin_map_gui(main, 5, 10, 2);

The YAML configuration files
#################################

The default YAML configuration files, stored in the `yaml_config_files <https://github.com/DavidMercier/PopIn/tree/master/yaml_config_files>`_ folder, are loaded automatically to configure the GUI:

* `data_config.yaml <https://github.com/DavidMercier/PopIn/blob/master/yaml_config_files/data_config_popin.yaml>`_
* `indenters_config.yaml <https://github.com/DavidMercier/PopIn/blob/master/yaml_config_files/indenter_config_popin.yaml>`_
* `numerics_config.yaml <https://github.com/DavidMercier/PopIn/blob/master/yaml_config_files/numerics_config_popin.yaml>`_

Update these YAML configuration files to change the indenter properties, model parameters, least-squares fitting parameters, or the path to your datasets.

`Visit the YAML website for more information. <http://www.yaml.org/>`_

`Visit the YAML for MATLAB project page. <http://code.google.com/p/yamlmatlab/>`_

Links
#######

* `Guidata on Matlab website. <https://www.mathworks.com/help/matlab/ref/guidata.html>`_
* `fitdist - Fit probability distribution object to data <http://de.mathworks.com/help/stats/fitdist.html>`_
* `dfittool - Open Distribution Fitting app <http://de.mathworks.com/help/stats/dfittool.html>`_
