.. Matlab documentation master file, created by
   sphinx-quickstart on Fri Apr 04 20:28:37 2014.
   You can adapt this file completely to your liking, but it should at least
   contain the root `toctree` directive.
   
.. include:: includes.rst

PopIn |matlab| toolbox
=======================

This toolbox was developed to plot (nano)indentation data and analyze the distribution of pop-in events.

With this Matlab toolbox, it is possible to:
    
   * plot load-displacement curves;
   * fit load-displacement curves with the Hertz model;
   * plot cumulative distributions (Weibull or time- and temperature-dependent) of the first or second pop-in, with an optional
     probability-density histogram;
   * calculate pop-in work and, when the required inputs are available,
     dissipation and a conditional fracture-toughness estimate;
   * display square-pixel 2D maps of pop-in presence, count, first-peak
     displacement jump, critical load or critical displacement, with selectable
     X/Y dimensions and raster or serpentine acquisition order.

.. figure:: ./_pictures/GUI_Main_Window_overview.png
   :width: 100%
   :align: center
   :alt: PopIn GUI with completed calculations and green mapping and energy buttons.
   
   *Screenshot of the main window of the PopIn toolbox.*

Contents
=========
   
.. toctree::
   :maxdepth: 3
   
   getting_started
   overview_of_the_toolbox
   models
   popin_detection
   examples.rst
   links_ref
   
Contact
=======
:Author: `David Mercier <david9684@gmail.com>`_ [1,2,3]

[1] `CEA, 17 Avenue des Martyrs, 38000 Grenoble, France <http://www.cea.fr/Pages/le-cea/les-centres-cea/grenoble.aspx>`_

[2] `Max-Planck-Institut für Eisenforschung, 40237 Düsseldorf, Germany <http://www.mpie.de/>`_

[3] `CRM Group, Avenue du Bois Saint-Jean 21, B27 – Quartier Polytech 4, 4000 Liège, Belgium <http://www.crmgroup.be/>`_

Keywords
========
|matlab| toolbox; Graphical User Interface (GUI); nanoindentation; pop-in; cumulative distribution; Weibull;
statistics; load-displacement curve; survival probability; critical load; critical displacement; Hertz model.
