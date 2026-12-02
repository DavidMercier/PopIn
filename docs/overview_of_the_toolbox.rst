Overview of the toolbox
========================

.. include:: includes.rst

.. figure:: ./_pictures/GUI_Main_Window_overview.png
   :width: 100%
   :align: center
   :alt: Current PopIn GUI with load-displacement curves, fitted CDF and green analysis buttons.

   *PopIn in MATLAB Online after calculations.*

* **Import:** load your (nano)indentation results with **Select file**.
  See the `example file <http://popin.readthedocs.org/en/latest/examples.html>`_.

* **Analysis settings:** set the units, detection criterion, temperature,
  depth bounds, pop-in event and critical parameter, then select the CDF model.

* **Run:** press **RUN CALCULATIONS and PLOT**.

* **Plot controls:** choose axes, grid, Hertz fit, CDF reference lines, legend
  location, and the optional PDF overlay.

* **Maps and energy:** the **2D mechanical map** and **Pop-in energy / KIc**
  buttons sit directly above **HELP** and **SAVE**. They turn green when
  calculations finish, and reset to gray on import or recalculation.
  Mapping can also be opened after import without running a statistical fit.
  Enter X/Y pixel counts and choose the mapped parameter in the new window.

* **Help, save and quit:** open the guide, save an image and fit results, or
  close the interface.

* **Left graph:** load-displacement curves with detected events and Hertz fit.

* **Right graph:** empirical pop-in distribution and selected fitted model.
  Green analysis buttons do not guarantee that the CDF solver converged;
  review any warnings before interpreting the fit.

..  note::
    You can modify the YAML configuration files directly from this interface's menu.
    
..  note::
    You can open the documentation from the **HELP** button or the menu.
