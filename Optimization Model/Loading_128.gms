Scalars
*reliability of powerlines (simplification of n-1 criteria)
reliability  /1/
*ratio storage capacity factor
store_cpf    /7/
*base value for per unit calculation
MVABase      /5/
*500
eff_PSP      /0.75/
eff_Battery  /0.96/
eff_EL       /0.60/
eff_OCGT     /0.60/

LS_costs_1          /12000/
              
*load shedding costs load type 2
LS_costs_2          /3000/         
* load shedding costs load type 3
LS_costs_3          /12000/

psp_cpf              /8/
      
eps_c /0.0001/  
 
*in millionen tonnen CO2
CO2_capture_demand   /0/
increase_CCS_Demand  /50/

*in Kelvin
T_Heat_Dac /383.15/

Share_IND_CC /0.1/

Forces_outage_DAC/ 0.94 /
;

Parameter
Node_Demand                     upload table
Node_share                      upload table
Grid_tech                       upload table
Gen_conv                        upload table
UP_SMR                          upload table
Gen_ren                         upload table
Gen_Hydro                       upload table
priceup                         upload table
availup_hydro                   upload table
battery_up                      upload table
hydrogen_up                     upload table
Pipe_up                         upload table
DAC_up                          upload table
CC_IND_up                       upload table
CS_UP                           upload table
HP_UP                           upload table
Ship_up                         upload table

*************************************Load

load(t,n)                       electrical demand in each node in hour t
load_share(n)                   electrical demand share per node

*************************************lines & Pipes
incidence(l,n)
CycleMatrix(c,l)
*H(l,n)
B_sus(l)                        susceptance of existing lines in german Grid
x_react(l)
L_cap(l)                        max. power of each existing line (220 & 380)
L_cap_new(l)
Cap_CO2_pipe_30(p)
Cap_CO2_pipe_80(p)
Cap_CO2_pipe_120(p)



**************************************exogenious generation parameter
cap_conv_ex(g)
cap_hydro(s)
exo_ren(ren)
exo_battery(b)
exo_ocgt(h)
exo_elec(h)
Exo_line(l) 

MAX_CAP_REN(ren)
MAX_CAP_CS(cs)
Max_hours_reservoir(s)
Inflow_reservoir(s,t)
scale


**************************************tech 
Fc_conv(g,t)                    fuel costs conventional powerplants
CO2_content(g)                  Co2 content

su_fact(g)                      start-up factor conventionals
fuel_start(g)                   fuel consumption factor if start-up decision
depri_costs(g)                  deprication costs conventionals
var_costs(g)                       variable costs conventional power plants

FOM_costs_s(s)                  fix operation and maintanace costs hydropower
Fix_OM_costs_CS(cs)
Var_OM_costs_CS(cs)
EL_Dem(cs) 

Eff_conv(g)                     efficiency of conventional powerplants
Eff_hydro(s)                    efficiency of hydro powerplants

CC_Ind(t,n)
Cap_CS_IND(cs)
CAP_CO2_Pipe_IND(p)
*CC_Ind(Ind,t)                     CO2 in tons captured by Industry at time t in a sepcific node n

Dac_heat_up(t,DAC)
Dac_el_up(t,DAC)
DAC_heat_demand(DAC,t)
T_Ambient(t,HP)
COP(t,HP)
COP_HP(HP,t)
DAC_EL_need(DAC)
DAC_EL_demand(DAC,t)
Fix_OM_costs_DAC(DAC)

*************************************Costs
IC_line(l)
IC_Pipe(p)
IC_Pipe_30(p)
IC_Pipe_80(p)
IC_Pipe_120(p)

Trans_cost_ship(ship)

Fix_OM_costs_Pipe(p)

FOM_conv(g)
IC_bi(b)                        investment costs battery inverter in EUR per kW
IC_bs(b)                        investment costs battery storage in EUR per kWh
IC_ren(ren)
*IC_SMR(SMR)
*Var_SMR(SMR)

IC_hel(h)                
IC_hs(h)
IC_hOCGT(h)
IC_CS(cs)
IC_DAC(DAC)
IC_HP(HP)

scale_to_year
scale_IND
      
**************************************Availability
availup_hydro
af_hydro(t,s)                     availability of hydro potential

af_PV_up(t,ren)
af_PV(ren,t)                      upper capacity factor of solar energy

af_on_wind_up(t,ren)
af_off_wind_up(t,ren)
af_on_wind(ren,t)                 upper capacity factor of wind energy
af_off_wind(ren,t)
af_wind(ren,t)

**********************************************input Excel table*******************************************************
;

$onecho > TEP.txt
set=n                           rng=sets!C2                             rdim=1 cDim=0
set=l                           rng=sets!E2                             rdim=1 cDim=0
set=AC_l                        rng=sets!F2                             rdim=1 cDim=0
set=DC_l                        rng=sets!G2                             rdim=1 cDim=0
set=g                           rng=sets!I2                             rdim=1 cDim=0
set=Ren                         rng=sets!K2                             rdim=1 cDim=0
set=s                           rng=sets!M2                             rdim=1 cDim=0   
set=b                           rng=sets!O2                             rdim=1 cDim=0  
set=h                           rng=sets!Q2                             rdim=1 cDim=0  
set=p                           rng=sets!S2                             rdim=1 cDim=0
set=DAC                         rng=sets!U2                             rdim=1 cDim=0
set=CS                          rng=sets!W2                             rdim=1 cDim=0
set=HP                          rng=sets!AC2                            rdim=1 cDim=0
set=ship                        rng=sets!AE2                            rdim=1 cDim=0
set=c                           rng=sets!AG2                            rdim=1 cDim=0


set=Map_send_AC                 rng=Mapping!A2:B290                     rdim=2 cDim=0
set=Map_res_AC                  rng=Mapping!D2:E290                     rdim=2 cDim=0
set=Map_send_DC                 rng=Mapping!BX2:BY290                   rdim=2 cDim=0
set=Map_res_DC                  rng=Mapping!CA2:CB290                   rdim=2 cDim=0
set=Map_send_P                  rng=Mapping!G2:H275                     rdim=2 cDim=0
set=Map_res_P                   rng=Mapping!J2:K275                     rdim=2 cDim=0
set=Map_Ren_node                rng=Mapping!M2:N336                     rdim=2 cDim=0
set=MapS                        rng=Mapping!P2:Q218                     rdim=2 cDim=0
set=MapG                        rng=Mapping!S2:T108                     rdim=2 cDim=0
set=Map_battery                 rng=Mapping!V2:W130                     rdim=2 cDim=0
set=Map_Hydrogen                rng=Mapping!Y2:Z130                     rdim=2 cDim=0
set=Map_CS                      rng=Mapping!AB2:AC130                   rdim=2 cDim=0
set=Map_DAC                     rng=Mapping!AE2:AF130                   rdim=2 cDim=0
set=Map_Biomass                 rng=Mapping!AH2:AI80                    rdim=2 cDim=0
set=Map_Nuclear                 rng=Mapping!AK2:AL80                    rdim=2 cDim=0
set=Map_PV                      rng=Mapping!AN2:AO210                   rdim=2 cDim=0
set=Map_wind                    rng=Mapping!AQ2:AR210                   rdim=2 cDim=0
set=Map_Onwind                  rng=Mapping!AT2:AU210                   rdim=2 cDim=0
set=Map_Offwind                 rng=Mapping!AW2:AX210                   rdim=2 cDim=0
set=MAP_HP                      rng=Mapping!BO2:BP130                   rdim=2 cDim=0
Set=Map_send_Ship               rng=Mapping!BR2:BS30                    rdim=2 cDim=0
Set=Map_res_Ship                rng=Mapping!BU2:BV30                    rdim=2 cDim=0

par=load                        rng=Load!A1:DY8761                      rDim=1 cdim=1
par=Grid_tech                   rng=EL_Grid_tech!A1:M290                rDim=1 cdim=1
par=Gen_conv                    rng=Generators!B1:G120                  rDim=1 cdim=1
par=Gen_ren                     rng=Renewable!B1:F340                   rDim=1 cdim=1
par=battery_up                  rng=Battery!B1:E130                     rDim=1 cdim=1
par=hydrogen_up                 rng=Hydrogen!B1:E130                    rDim=1 cdim=1
par=Pipe_up                     rng=CO2_Grid_Tech!A1:H270               rDim=1 cdim=1
par=DAC_up                      rng=CCS!B1:D130                         rDim=1 cdim=1
par=CS_UP                       rng=CCS!H1:N140                         rDim=1 cdim=1
par=Gen_Hydro                   rng=Hydro!B1:H218                       rDim=1 cdim=1
par=priceup                     rng=Ressource_prices!A1:H8761           rDim=1 cdim=1
par=CC_IND_up                   rng=CO2_Emissions_IND!B1:C58            rDim=1 cdim=1
par=HP_UP                       rng=Heat_Pump!B1:C130                   rDim=1 cdim=1
par=T_Ambient                   rng=Temperature!A2:DY4382               rDim=1 cdim=1
par=Dac_heat_up                 rng=DAC_heat_dem!A2:DY4382              rDim=1 cdim=1
par=Dac_el_up                   rng=DAC_el_dem!A2:DY4382                rDim=1 cdim=1
par=ship_up                     rng=Ship_route!C1:E30                   rDim=1 cdim=1
par=CycleMatrix                 rng=Cycle_Matrix!A1:HS106               rDim=1 cdim=1

par=availup_hydro               rng=Hydro_Inflow!A4:BU8762              rDim=1 cdim=1
par=af_PV_up                    rng=PV_CF!A2:DT8763                     rDim=1 cdim=1
par=af_on_wind_up               rng=On_Wind_CF!A2:Dy8763                rDim=1 cdim=1
par=af_off_wind_up              rng=Off_Wind_CF!A2:CD8763               rDim=1 cdim=1
$offecho

$onUNDF
$call   gdxxrw Data_2h.xlsx @TEP.txt
$GDXin  Data_2h.gdx
$load   n, l, AC_l, DC_l, g, ren, s, b, h, p, DAC, CS, HP, ship,c
$load   Map_send_AC, Map_res_AC,Map_send_DC, Map_res_DC, Map_send_P, Map_res_P
$load   Map_Ren_node, MapS, MapG, Map_battery, Map_Hydrogen, Map_CS, Map_DAC,  MAP_HP
$load   Map_Biomass, Map_Nuclear, Map_PV, Map_wind, Map_Onwind, Map_Offwind, Map_send_Ship, Map_res_Ship
$load   load, Grid_tech, Gen_conv, HP_UP, Gen_ren, battery_up, hydrogen_up
$load   DAC_up, CS_UP, Gen_Hydro, priceup, Pipe_up, CC_IND_up, T_Ambient, Dac_heat_up, Dac_el_up, CycleMatrix
$load   availup_hydro, af_PV_up, af_on_wind_up, af_off_wind_up, ship_up
$GDXin
$offUNDF
;

*set=SMR                         rng=sets!AA2                            rdim=1 cDim=0
*set=MAP_SMR                     rng=Mapping!BL2:BM130                   rdim=2 cDim=0
*par=UP_SMR                      rng=Generators!K1:M130                  rDim=1 cdim=1
*####################################subset definitions & initialization #############################


biomass(g)  =    Gen_conv(g,'tech')  = 1
;
nuc(g)      =    Gen_conv(g,'tech')  = 2
;

***************************************renewables***********************************

solar_pv(ren)   =    Gen_ren (ren,'tech')  = 1
;
wind_on(ren)    =    Gen_ren (ren,'tech')  = 2
;
wind_off(ren)   =    Gen_ren (ren,'tech')  = 3
;
wind(ren)$(wind_on(ren) or wind_off(ren)) = yes
;

***************************************hydro****************************************

reservoir(s)=    Gen_Hydro(s,'tech') = 1
;
psp(s)      =    Gen_Hydro(s,'tech') = 2
;
ror(s)      =    Gen_Hydro(s,'tech') = 3
;

*###################################loading parameter###############################

*****************************************demand*************************************
load(t,n)           = load(t,n)/1000
;
*******************************************CO2**************************************

*GWh th /1000t CO2
DAC_heat_demand(DAC,t) = Dac_heat_up(t,DAC) * 1
;
COP(t,HP) = (T_Heat_Dac/(T_Heat_Dac - T_Ambient(t,HP))) * 0.5
;
COP_HP(HP,t) = COP(t,HP)
;
*GWh /1000t CO2
DAC_EL_demand(DAC,t)  = Dac_el_up(t,DAC) * 1
;
*DAC_EL_demand(t,DAC) =  DAC_EL_need(DAC) +  DAC_heat_demand(DAC) / COP_HP(t,DAC)
*;

* CO2 emissions of industry in t/h
*CC_Ind(IND,t) = (CC_IND_up(IND, 'ETS emissions 2015') *Share_IND_CC) / 8760
*;
* in 1000t/h
*CC_Ind(IND,t) = CC_Ind(IND,t) /1000
*;
* CO2 emissions of industry in t/h
CC_Ind(t,n) = (CC_IND_up(n, 'ETS emissions 2015')) / 8760
;
* in 1000t/h
CC_Ind(t,n) = CC_Ind(t,n) /1000
;
*****************************************prices*************************************
*Fc_conv(OCGT,t)      =          priceup(t,'gas')
*;
*Fc_conv(CCGT,t)      =          priceup(t,'gas')
*;
Fc_conv(nuc,t)      =          priceup(t,'nuclear')
;
*Fc_conv(oil,t)      =          priceup(t,'oil')
*;
*Fc_conv(coal,t)     =          priceup(t,'coal')
*;
*Fc_conv(lig,t)      =          priceup(t,'lignite')
*;
*Fc_conv(biomass,t)  =          priceup(t,'biomass')
*;

*CO2_costs(t)        =          priceup(t,'CO2')
*;

************************************Grid technical**********************************
* for DC links its conductance
B_sus(l)            =         Grid_tech(l,'Susceptance')
;
x_react(l)          =         Grid_tech(l,'reactance pu')
;
L_cap(l)            =         Grid_tech(l,'L_cap') 
;
*from MW to GW
L_cap(l)            =          L_cap(l)/1000
;
          
*************************************generators*************************************

Cap_conv_ex(g)      =          Gen_conv(g,'cap_nom') /1000
;
Cap_hydro(s)        =          Gen_Hydro(s,'cap') /1000
;
Max_hours_reservoir(reservoir) = Gen_Hydro(reservoir,'max_hours')
;
Eff_conv(g)         =          Gen_conv(g,'efficiency')
;
Eff_hydro(s)        =          Gen_Hydro(s,'eff_disp')
;
*Co2_content(g)      =          Gen_conv(g,'CO2')
*;
*su_fact(g)          =          Gen_conv(g,'su_fact')
*;
*depri_costs(g)      =          Gen_conv(g,'depri_costs')
*;
*fuel_start(g)       =          Gen_conv(g,'fuel_start')
*;
*From MW to GW
MAX_CAP_REN(ren)   =          Gen_ren (ren,'Max_cap') / 1000
;
MAX_CAP_CS(cs)     =           CS_UP(cs,'Max Stor in Mt/y') 
;
FOM_conv(g)        =         Gen_conv(g,'Annual costs in EUR') 
;
************************************availability************************************

*af_hydro(t,ror)                       =          round(availup_hydro(t,'ror'),2)
*;
*af_hydro(t,psp)                       =          round(availup_hydro(t,'psp'),2)
*;
Inflow_reservoir(Reservoir,t)          =          round(availup_hydro(t,reservoir),2)
;
af_PV(ren,t)                          =          round(af_PV_up(t,ren),2)
;
af_on_wind(ren,t)                     =          round(af_On_Wind_up(t,ren),2)
;
af_off_wind(ren,t)                    =          round(af_Off_Wind_up(t,ren),2)
;
af_wind(ren,t)                        =          af_on_wind(ren,t) + af_off_wind(ren,t)
;
*************************************Investments************************************
*from EUR / MW to  EUR / GW
*IC_SMR(SMR)        = Up_SMR(SMR,'Annualised Costs in EUR/MW') * 1000
*;
*Var_SMR(SMR)       = Up_SMR(SMR,'Fuel in EUR/MWHel') *1000
*;
IC_HP(HP)          = HP_UP(HP, 'Annual Costs in EUR/MWth') * 1000
;
IC_ren(ren)       =    Gen_ren(ren,'IC costs in EUR/ MW') *1000
;
IC_bi(b)          =   battery_up(b,'Cost inverter in EUR/ MW') *1000
;
IC_bs(b)          =   battery_up(b,'Cost storage in EUR/ MWh') *1000
;
IC_hel(h)          =   hydrogen_up(h,'cost Electrolysis in EUR/ MW') *1000
;
IC_hOCGT(h)        =   hydrogen_up(h,'cost OCGT in EUR/ MW')  *1000
;
IC_hs(h)           =   hydrogen_up(h,'cost storage tank in EUR/ MWh') *1000
;
*EUR  / MW & km to Eur/ GW & km
IC_line(l)         =   Grid_tech(l,'annualised investment costs') *1000
;


* EUR/ t CO2 / h/a 
IC_Pipe(p)          = Pipe_up(p,'71 mio t CO2/a') 
;
*IC_Pipe_30(p)       = Pipe_up(p,'30t Co2/h')
*;
*IC_Pipe_80(p)       = Pipe_up(p,'80t Co2/h')
*;
*IC_Pipe_120(p)      = Pipe_up(p,'120t Co2/h')
*;
Fix_OM_costs_Pipe(p)=  Pipe_up(p,'Fixed O&M Costs')
;
Trans_cost_ship(ship) = ship_up(ship,'transport cost in EUR/t')
;
* EUR/ t CO2 / a
IC_DAC(DAC)         =   DAC_up(Dac,'cost DAC EUR/tCO2/h') 
;
Fix_OM_costs_DAC(DAC) =   DAC_up(Dac,'Fixed O&M EUR/tCO2/h')
;
*EUR/t CO2 / a
IC_CS(cs)            =   CS_UP(cs,'Annual CAPEX EUR/ t CO2')
;
*in EUR/t CO2
Fix_OM_costs_CS(cs)  =   CS_UP(cs,'FIX O&M costs EUR/ t CO2')
;
*in EUR/t CO2 Injected
Var_OM_costs_CS(cs)  =   CS_UP(cs,'Var O&M costs EUR/ t CO2')
;
EL_Dem(cs)           =   CS_UP(cs,'Energy Demand in kWH/t CO2')
;
*in GWh / 1000 t CO2
EL_Dem(cs)            = EL_Dem(cs) /1000
;
******************************scaling from EUR / GW to Million EUR / GW
*/10 to scale  costs below 10^3
IC_line(l)         =   round(IC_line(l) /1000000,2) 
;
*IC_SMR(SMR)        =   round(IC_SMR(SMR) /1000000,2)
*;
IC_HP(HP)          =   round(IC_HP(HP) /1000000,2)
;
*Var_SMR(SMR)       =   round(Var_SMR(SMR) /1000000,2)
*;
FOM_conv(g)        =   round(FOM_conv(g)/ 1000000,2)
;
IC_ren(ren)        =   round(IC_ren(ren)/ 1000000,2)
;
IC_bi(b)           =   round(IC_bi(b) / 1000000,2)
;
IC_bs(b)           =   round(IC_bs(b) / 1000000,2)
;
IC_hel(h)          =   round(IC_hel(h) / 1000000,2)
;
IC_hOCGT(h)        =   round(IC_hOCGT(h) / 1000000,2)
;
IC_hs(h)           =   round(IC_hs(h) / 1000000,2)
;

*million EUR / 1000 t CO2/h/a
IC_Pipe(p)      = IC_Pipe(p)/1000
;
Fix_OM_costs_Pipe(p) = Fix_OM_costs_Pipe(p)/1000
;
Trans_cost_ship(ship) = Trans_cost_ship(ship)/1000
;
*IC_Pipe_30(p)       = IC_Pipe_30(p)/1000
*;
*IC_Pipe_80(p)       = IC_Pipe_80(p)/1000
*;
*IC_Pipe_120(p)      = IC_Pipe_120(p)/1000
*;

Cap_CO2_pipe_30(p)  = 30/1000
;
Cap_CO2_pipe_80(p)  = 80/1000
;
Cap_CO2_pipe_120(p) = 120/1000
;
*million EUR / 1000 t CO2/h/a
IC_DAC(DAC)     = IC_DAC(DAC)/1000
;
Fix_OM_costs_DAC(DAC) = Fix_OM_costs_DAC(DAC)/1000
;
*million EUR / million t CO2/a
IC_CS(cs)       =    IC_CS(cs)
;
Fix_OM_costs_CS(cs) = Fix_OM_costs_CS(cs)
;
*in million EUR/1000t CO2
Var_OM_costs_CS(cs) = Var_OM_costs_CS(cs)/1000
;
*************************************scaling************************************
scale               = 8760/card(t)
;
scale_to_year       = 8760/card(t)
;
scale_IND           = 8760
;
*************************************Variable and OM Costs**********************
*in EUR/ MWh
LS_costs_1             =     LS_costs_1    
;
LS_costs_2             =     LS_costs_2    
;
LS_costs_3             =     LS_costs_3  
;
var_costs(biomass)     =     4.5 / 0.47   
;
var_costs(nuc)         =     3 / 0.33  
;

* in EUR/MW/y
FOM_costs_s(reservoir)   =    40000  
;
FOM_costs_s(ror)         =    35000  
;
FOM_costs_s(psp)         =    45000  
;
******************************from EUR / MWh to Million EUR / GWh

LS_costs_1             =     ((LS_costs_1   * 1000) / 1000000) * scale
;
LS_costs_2             =     ((LS_costs_2   * 1000) / 1000000) * scale
;
LS_costs_3             =     ((LS_costs_3   * 1000) / 1000000) * scale
;
*from Mw to GW
FOM_costs_s(s)       =        FOM_costs_s(s) * 1000 / 1000000
;
var_costs(g)        =         var_costs(g) * 1000 / 1000000
;

