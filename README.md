# DACCS-Europe-2050
This repository entails the code of the optimization model used in the paper: Direct Air Capture in Europe - Where to Integrate, Where to Store, and What Drives Cost?
URL to the Paper: https://arxiv.org/abs/2604.05990


## To generate the node and weather specific electricity and thermal demand time series of the DAC units, follow the following steps:

1) Collect time series for Temperatur & humidity from renewable ninja
	- Temperatur in grad Celsius
		- download country vise - weighted by land
		- Use "MAP_NODE_Nuts2.xlsx" and "selection_temp_year.py" file to sort temperatur values for a specific year, Nuts2 region to each node in the model into one new .xlsx file
	- Humidity in kg/ kg - false described in downloaded .csv file (g/kg)
		- download country vise - weighted by land
		- Use "MAP_NODE_Nuts2.xlsx" and "selection_humidity_year.py" file to sort humidity vaules for a specific year, Nuts 2 region to each node in the model into one new .xlsx file
		- convert humidity data from kg/kg to % using satturation values for temperatures  - "saettigungsfeuchte_-10_bis_45.xlsx" file contains the conversion data
			- use "Convert_humidity_gkg_to_percent.py" file
		
2) Calculate EL & heat demand DAC using "DAC_Heat_EL_Demand.py" file

3) Reduce time series to x-hourly using "Gleitende Mittelwerte.ipynb" file

 -> The code files and xlsx files for the generation of the electricity and thermal demand time series is stored in the "Preprocessing" folder.


## Maps of Undividual System Configuration  
![](https://github.com/bernemax/DACCS-Europe-2050/blob/main/Figures/Isolated_North_Sea_new.svg) ![](https://github.com/bernemax/DACCS-Europe-2050/blob/main/Figures/Isolated_Europe_new.svg)
