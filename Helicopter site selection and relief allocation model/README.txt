Helicopter Site Selection and Multimodal Relief Allocation
CEE 6410 Water Resources Systems Analysis, class project, Fall 2026

Lan Lei
Utah State University
December 15, 2026

This resource contains the GAMS model, input data, results, and Python code for a
class project. The model chooses which helicopter sites to develop after a disaster
and how to send relief by truck and helicopter, so that every community receives
its demand before a deadline at the lowest cost. It is applied to a synthetic
mountain region with 3 supply depots, 4 candidate helicopter sites, and 10
communities, under 15 cases that combine 5 delivery deadlines with 3 levels of
road damage.


Required software
1. GAMS Studio 54.4.0 (https://gams.com), with the CPLEX solver.
2. Microsoft Excel (Microsoft 365, version 16.0).
3. Python 3.12.10.


Contents
1. input.xlsx - Input data: community demand, road and flight distances, and the
   communities cut off from roads at each level of road damage.
2. model.gms - GAMS model.
3. results.xlsx - Results of the 15 cases: capacity used at each helicopter site (%),
   share of relief sent by helicopter (%), and total, site, truck, and helicopter
   costs ($).
4. model.lst - GAMS listing file with the model outputs.
5. plot.py - Python script that reads results.xlsx and draws Figure 4 of the report.
6. Final report (Word file) and presentation slides (PowerPoint file).


How to reproduce the results
1. Put model.gms and input.xlsx in the same folder.
2. Run model.gms in GAMS Studio. The run solves all 15 cases and writes
   results.xlsx and model.lst.
3. In the same folder, run: python plot.py results.xlsx
   The script saves Figure 4 as road_damage_results.png and road_damage_results.pdf.


Requested citation
Lei, L. (2026). Helicopter Site Selection and Relief Allocation Model. HydroShare. https://doi.org/10.4211/hs.ffea4053b61f40ae8da664440e0334a5
