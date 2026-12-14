*###########################################################################
* Exakte Strombilanz je Lauf (GWh/a).
*###########################################################################

Bilanz(it,'Erzeugung ohne LS') =
      sum((g,t), PG_M_conv.l(g,t))
    + sum((ren,t), PG_M_PV.l(ren,t) + PG_M_Wind.l(ren,t))
    + sum((ror,t), PG_M_Hydro.l(ror,t))
    + sum((reservoir,t), PG_M_Hydro.l(reservoir,t));
Bilanz(it,'Load Shedding')        = sum((t,n), PLS_M_1.l(t,n));
Bilanz(it,'Last exogen')          = sum((t,n), load(t,n));

* Netto-Speicher: negativ = Verluste (bzw. Nettoentnahme bei Endfüllstand)
Bilanz(it,'PSP netto')            = sum((psp,t), PG_M_Hydro.l(psp,t)    - M_charge.l(psp,t));
Bilanz(it,'Batterie netto')       = sum((b,t),   PG_M_battery.l(b,t)    - M_battery_charge.l(b,t));
Bilanz(it,'H2 netto')             = sum((h,t),   PG_M_hydrogen.l(h,t)   - M_hydrogen_charge.l(h,t));

* Bruttoumsätze -> zeigen gleichzeitiges Laden/Entladen (Degenerierung)
Bilanz(it,'PSP Laden brutto')     = sum((psp,t), M_charge.l(psp,t));
Bilanz(it,'Batterie Laden brutto')= sum((b,t),   M_battery_charge.l(b,t));
Bilanz(it,'H2 Laden brutto')      = sum((h,t),   M_hydrogen_charge.l(h,t));
Bilanz(it,'Std gleichz. Bat')     = sum((b,t)$(M_battery_charge.l(b,t) gt 1e-4 and PG_M_battery.l(b,t) gt 1e-4), 1);
Bilanz(it,'Std gleichz. H2')      = sum((h,t)$(M_hydrogen_charge.l(h,t) gt 1e-4 and PG_M_hydrogen.l(h,t) gt 1e-4), 1);

%DACCS%Bilanz(it,'DAC Strom direkt') = sum((DAC,t), GEN_DAC.l(DAC,t) * DAC_EL_demand(DAC,t));
%DACCS%Bilanz(it,'WP Strom')         = sum((HP,t),  HG_M_HP.l(HP,t) / COP_HP(HP,t));
%DACCS%Bilanz(it,'WP Waerme')        = sum((HP,t),  HG_M_HP.l(HP,t));
%DACCS%Bilanz(it,'DAC Waermebedarf') = sum((DAC,t), GEN_DAC.l(DAC,t) * DAC_heat_demand(DAC,t));
%DACCS%Bilanz(it,'CS Strom')         = sum((CS,t),  Charge_CS.l(CS,t) * EL_Dem(CS));
%DACCS%Bilanz(it,'CO2 gesamt kt')    = sum((DAC,t), GEN_DAC.l(DAC,t));

* Residuum muss ~0 sein:
* Erzeugung + LS + Speicher netto = Last + DAC + WP + CS
Bilanz(it,'Residuum') = Bilanz(it,'Erzeugung ohne LS') + Bilanz(it,'Load Shedding')
                      + Bilanz(it,'PSP netto') + Bilanz(it,'Batterie netto') + Bilanz(it,'H2 netto')
                      - Bilanz(it,'Last exogen')
%DACCS%               - Bilanz(it,'DAC Strom direkt') - Bilanz(it,'WP Strom') - Bilanz(it,'CS Strom')
;

* Energiegrößen auf GWh/a hochrechnen (Zeitschritt 2 h -> scale = 2);
* Stundenzähler ("Std ...") bleiben unskaliert
Bilanz(it,'Erzeugung ohne LS')     = Bilanz(it,'Erzeugung ohne LS')     * scale;
Bilanz(it,'Load Shedding')         = Bilanz(it,'Load Shedding')         * scale;
Bilanz(it,'Last exogen')           = Bilanz(it,'Last exogen')           * scale;
Bilanz(it,'PSP netto')             = Bilanz(it,'PSP netto')             * scale;
Bilanz(it,'Batterie netto')        = Bilanz(it,'Batterie netto')        * scale;
Bilanz(it,'H2 netto')              = Bilanz(it,'H2 netto')              * scale;
Bilanz(it,'PSP Laden brutto')      = Bilanz(it,'PSP Laden brutto')      * scale;
Bilanz(it,'Batterie Laden brutto') = Bilanz(it,'Batterie Laden brutto') * scale;
Bilanz(it,'H2 Laden brutto')       = Bilanz(it,'H2 Laden brutto')       * scale;
%DACCS%Bilanz(it,'DAC Strom direkt') = Bilanz(it,'DAC Strom direkt') * scale;
%DACCS%Bilanz(it,'WP Strom')         = Bilanz(it,'WP Strom')         * scale;
%DACCS%Bilanz(it,'WP Waerme')        = Bilanz(it,'WP Waerme')        * scale;
%DACCS%Bilanz(it,'DAC Waermebedarf') = Bilanz(it,'DAC Waermebedarf') * scale;
%DACCS%Bilanz(it,'CS Strom')         = Bilanz(it,'CS Strom')         * scale;
%DACCS%Bilanz(it,'CO2 gesamt kt')    = Bilanz(it,'CO2 gesamt kt')    * scale;
Bilanz(it,'Residuum')              = Bilanz(it,'Residuum')              * scale;
