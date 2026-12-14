* shows the computational time needed by each prcess until 1 sec.
option profile = 1;
option profiletol = 0.01;

$setGlobal bat ""      if "*" no battery in the model, if "" otherwise
$setGlobal hydrogen ""      if "*" no hydrogen in the model, if "" otherwise
$setGlobal DACCS ""      if "*" no CCS in the model, if "" otherwise
;

Sets

t/1*4380/
*2920
n 
l
c
p
g  
b 
h
DAC
CS 
Ren
HP
*SMR
s
ship
it/it1*it6/

;
alias (n,nn),(t,tt),(l,ll)
;
Sets
****************************nodes***************************************************
ref(n)

****************************lines***************************************************

AC_l(l)
Dc_l(l) 

****************************CO2 Infrastructure***************************************************

PCI_pipes(p)
PCI_Storages(CS)

****************************thermal************************************************
OCGT(g)
CCGT(g)
nuc(g)
lig(g)
coal(g)
oil(g)
waste(g)
biomass(g)

****************************volatil renewables**************************************
wind(ren)
wind_on(ren)
wind_off(ren)
solar_pv(ren)

****************************hydro***************************************************
ror(s)
reservoir(s)
psp(s)

*****************************mapping************************************************
Map_send_AC(l,n)
Map_res_AC(l,n)
Map_send_DC(l,n)
Map_res_DC(l,n)
Map_send_P(p,n)
Map_res_P(p,n)
Map_send_ship(ship,n)
Map_res_ship(ship,n)
Map_grid(l,n)


MapG(g,n)
Map_OCGT(OCGT,n)
Map_CCGT(g,n)
Map_Biomass(g,n)
Map_Nuclear(g,n)
*MAP_SMR(SMR,n)
MAP_HP(HP,n)

MapS(s,n)
Map_Ren_node(ren,n)
Map_PV(ren,n)
Map_wind(ren,n)
Map_Offwind(ren,n)
Map_Onwind(ren,n)

Map_Battery(b,n)
Map_hydrogen(h,n)
Map_DAC(DAC,n)
Map_CS(CS,n)
;

$include Loading_128.gms
*execute_unload "check_input_128.gdx";
*$stop

*######################################variables######################################

Variables
*********************************************Master*************************************************
O_M                         Objective var of Master Problem (total costs)
PF_AC(l,t)                 power flows derived from DC load flow equation
PF_DC(l,t)
Theta(t,n)                Angle of each node associated with DC power flow equations
CO2_Flow(p,t)


PSP_operation(s,t)
Battery_operation(b,t)
H2Stor_operation(h,t)
;
positive Variables
*********************************************MASTER*************************************************
Flow_CO2(t,n,nn)

ETA                         aux var to reconstruct obj. function of the ARO problem
PG_M_conv(g,t)            power generation level of conventional generators
*PG_M_SMR(SMR,t)
*HG_M_SMR(SMR,t)
PG_M_Ren(ren,t)           cummulative power generation level of renewable solar pv and wind generators
HG_M_HP(HP,t)


PG_M_PV(ren,t)            cummulative power generation level of renewable solar pv generators
PG_M_Wind(ren,t)          cummulative power generation level of renewable wind generators

PLS_M_1(t,n)                load shedding
PLS_M_2(t,n)
PLS_M_3(t,n)

L_Cap_exp(l)              line capacity expansion

PG_M_Hydro(s,t)           power generation from hydro reservoir and psp and ror
M_Stor_lvl(s,t)
M_charge(s,t)


PG_M_battery(b,t)
M_battery_lvl(b,t)
M_battery_charge(b,t)

PG_M_hydrogen(h,t)
GEN_DAC(DAC,t)
M_hydrogen_lvl(h,t)
M_hydrogen_charge(h,t)

Cap_DAC(DAC)

CAP_CS(CS)
Charge_CS(CS,t)
CS_Stor_Level(CS,t)
Cap_CO2_pipe(p)
Ship_trans(ship,t)

Cap_conv_M(g)
*Cap_SMR_M(SMR)
Cap_HP_M(HP)
Cap_ren_M(ren)
Cap_battery_M(b)
Cap_hydrogen_M(h)
Cap_OCGT_M(h)
;
Integer Variables
x_pipe_30(p)
x_pipe_80(p)
x_pipe_120(p)
;

Equations
*********************************************Master**************************************************
MP_Objective
Nodal_EL_Balance
MP_Heat_Dem_CCS

MP_PG_RR
MP_PG_PV
MP_PG_Wind

MP_PG_conv
MP_PG_SMR
MP_PG_ROR
MP_Reservoir_Cap
MP_Reservoir_Gen_Cap
MP_Reservoir_level

MP_EL_HG_Balance_SMR
MP_HG_SMR
MP_HG_HP

MP_PG_Stor
MP_C_Stor
MP_Cap_Stor
MP_Stor_lvl_start
MP_Stor_lvl
MP_Stor_lvl_end

MP_PG_battery
MP_C_battery
MP_Cap_battery
MP_battery_lvl_start
MP_battery_lvl

MP_PG_hydrogen
MP_C_hydrogen
MP_Cap_hydrogen
MP_hydrogen_lvl_start
MP_hydrogen_lvl
MP_Hydrogen_Prod_Target


KVL_Cycle_Constraint
MP_PF_AC_EX_Cap_UB
MP_PF_AC_EX_Cap_LB
MP_PF_DC_EX_Cap_UB
MP_PF_DC_EX_Cap_LB

MP_LS_1


MP_Demand_DAC
MP_GEN_DAC
MP_Store_Cap_CO2
Balance_CO2
MP_CO2_flow_UB
MP_CO2_flow_LB

MP_ETA

;
*#####################################################################################Master####################################################################################

MP_Objective  ..                                                         O_M  =e= sum(ren, (Exo_ren(ren) + Cap_ren_M(ren)) * IC_ren(ren) )
                                                                                + sum(g,   Cap_conv_ex(g) * FOM_conv(g))
                                                                                + sum(s,   Cap_hydro(s)  * FOM_costs_s(s))
*                                                                                + sum(SMR, Cap_SMR_M(SMR) * IC_SMR(SMR))
                                                                                + sum(hp,  Cap_HP_M(HP) * IC_HP(HP))
                                                                                + sum(b, (((Exo_battery(b) + Cap_battery_M(b)) * 6)  * IC_bs(b)  )
                                                                                +           ((Exo_battery(b) + Cap_battery_M(b)) * IC_bi(b) ))
                                                                                                                    
                                                                                + sum(h, (((Exo_elec(h) + Cap_hydrogen_M(h)) * 168) * IC_hs(h) )
                                                                                +           ((Exo_elec(h) + Cap_hydrogen_M(h)) * IC_hel(h) )
                                                                                +           ((Exo_ocgt(h) + Cap_OCGT_M(h)) * IC_hOCGT(h))
                                                                                                                          )
                                                                                                        
                                                                                + sum(l, (Exo_line(l) + L_Cap_exp(l)) * IC_Line(l))
%DACCS%                                                                         + sum(DAC, Cap_DAC(DAC) * (IC_DAC(DAC) + Fix_OM_costs_DAC(DAC)))
%DACCS%                                                                         + sum(p, Cap_CO2_pipe(p) * (IC_pipe(p) + Fix_OM_costs_Pipe(p)))
%DACCS%                                                                         + sum(CS, CAP_CS(CS) * (IC_CS(cs) + Fix_OM_costs_CS(cs)) * scale)
                                                                                                        

                                                                                + ETA
;


*********************************************************************************Balancing constraint************************************************************************************

Nodal_EL_Balance(t,n)..
                                                                        load(t,n)  - PLS_M_1(t,n)
*                                                                        - PLS_M_2(t,n)  - PLS_M_3(t,n)
                                                                                              
                                                                        =e= sum((g)$MapG(g,n), PG_M_conv(g,t))
                                                                        
                                                                        + sum((ren)$Map_PV(ren,n), PG_M_PV(ren,t))
                                                                        + sum((ren)$Map_Wind(ren,n), PG_M_Wind(ren,t))

                                                                        + sum((ror)$MapS(ror,n),  PG_M_Hydro(ror,t))
                                                                        + sum((reservoir)$MapS(reservoir,n),  PG_M_Hydro(reservoir,t))
                                                                        + sum((psp)$MapS(psp,n), PG_M_Hydro(psp,t)
                                                                        -                        M_charge(psp,t))
                                                                                                
%bat%                                                                   + sum((b)$Map_battery(b,n), PG_M_battery(b,t)
%bat%                                                                   -                       M_battery_charge(b,t))

%hydrogen%                                                              + sum((h)$Map_hydrogen(h,n),
%hydrogen%                                                                                      PG_M_hydrogen(h,t)
%hydrogen%                                                              -                       M_hydrogen_charge(h,t))       

                                                                        +  sum(l,PF_AC(l,t)$Map_Res_AC(l,n) 
                                                                        -                 PF_AC(l,t)$Map_Send_AC(l,n))
                                                                        +  sum(l,PF_DC(l,t)$Map_Res_DC(l,n) 
                                                                        -                 PF_DC(l,t)$Map_Send_DC(l,n))
                                                                        
*                                                                        + sum((SMR)$MAP_SMR(SMR,n), PG_M_SMR(SMR,t))
                                                                        
%DACCS%                                                                 - sum((DAC)$Map_DAC(DAC,n), GEN_DAC(DAC,t) * DAC_EL_demand(DAC,t))
%DACCS%                                                                 - sum(hp$MAP_HP(HP,n), HG_M_HP(HP,t)/COP_HP(HP,t))
                                                                        
%DACCS%                                                                 - sum(cs$Map_CS(CS,n), Charge_CS(CS,t) * EL_Dem(cs))
                                                                                                
                                                            

;
*********************************************************************************CCS Balances**************************************************************************************


MP_Heat_Dem_CCS(t,n)..                                                  sum((DAC)$Map_DAC(DAC,n), GEN_DAC(DAC,t) * DAC_heat_demand(DAC,t))
                                                                        =e=
*                                                                        =l= sum(smr$MAP_SMR(SMR,n), HG_M_SMR(SMR,t))
                                                                        + sum(hp$MAP_HP(HP,n), HG_M_HP(HP,t))
;
*********************************************************************************Volatil Generation**************************************************************************************

MP_PG_PV(ren,t)$(solar_pv(ren))..                                     PG_M_PV(ren,t)        =l= (Exo_ren(ren) + Cap_ren_M(ren)) * af_PV(ren,t) 
;
MP_PG_Wind(ren,t)$(wind(ren))..                                       PG_M_Wind(ren,t)      =l= (Exo_ren(ren) + Cap_ren_M(ren))  * af_wind(ren,t)
;

*********************************************************************************Dispatchable Generation*********************************************************************************

MP_PG_conv(g,t)..                                                     PG_M_conv(g,t)        =l= Cap_conv_ex(g) 
;
*MP_PG_SMR(SMR,t)..                                                    PG_M_SMR(SMR,t)       =l= Cap_SMR_M(SMR)
*;
MP_PG_ROR(ror,t)..                                                    PG_M_Hydro(ror,t) * 10     =l= (Cap_hydro(ror)  * Eff_hydro(ror)) *10
;

MP_Reservoir_Cap(reservoir,t)..                                       PG_M_Hydro(reservoir,t) * 10  =l= Cap_hydro(reservoir)  * 10
;
MP_Reservoir_Gen_Cap(reservoir,t)..                                   PG_M_Hydro(reservoir,t)  =l= M_Stor_lvl(Reservoir,t)
;
MP_Reservoir_level(reservoir,t)..                                     M_Stor_lvl(Reservoir,t) =e= M_Stor_lvl(Reservoir,t-1) + Inflow_reservoir(Reservoir,t) - PG_M_Hydro(reservoir,t)
;
*********************************************************************************Heat Generation********************************************************************************

*MP_EL_HG_Balance_SMR(SMR,t)..                                         HG_M_SMR(SMR,t)     =e= 2.5 * PG_M_SMR(SMR,t)
*;
*MP_HG_SMR(SMR,t)..                                                    HG_M_SMR(SMR,t)     =l= 2.5 * Cap_SMR_M(SMR)
*;
MP_HG_HP(HP,t)..                                                      HG_M_HP(HP,t)       =l= Cap_HP_M(HP)
;

*********************************************************************************Hydro Storage Generation********************************************************************************

MP_PG_Stor(psp,t)..                                                   PG_M_Hydro(psp,t) * 10   =l= Cap_hydro(psp) * 10
;
MP_C_Stor(psp,t)..                                                    M_charge(psp,t) * 10     =l= Cap_hydro(psp) * 10
;
MP_Cap_Stor(psp,t)..                                                  M_Stor_lvl(psp,t)        =l= (Cap_hydro(psp) * psp_cpf) / scale
;
MP_Stor_lvl_start(psp,t)$(ord(t) = 1)..                               M_Stor_lvl(psp,t)        =e= ((Cap_hydro(psp) * psp_cpf)/ scale)/2 + M_charge(psp,t) * eff_PSP  -  PG_M_Hydro(psp,t) 
;
MP_Stor_lvl(psp,t)$(ord(t) gt 1)..                                    M_Stor_lvl(psp,t)        =e= M_Stor_lvl(psp,t-1) + M_charge(psp,t) * eff_PSP  -  PG_M_Hydro(psp,t) 
;
MP_Stor_lvl_end(psp,t)$(ord(t)=card(t))..                             M_Stor_lvl(psp,t) =e= (Cap_hydro(psp)*psp_cpf/scale)/2
;


*********************************************************************************Battery********************************************************************************

MP_PG_Battery(b,t)..                                                  PG_M_battery(b,t)       =l= Exo_battery(b) + Cap_battery_M(b) 
;
MP_C_Battery(b,t)..                                                   M_Battery_charge(b,t)   =l=  Exo_battery(b) + Cap_battery_M(b) 
;
MP_Cap_Battery(b,t)..                                                 M_Battery_lvl(b,t)        =l= ((Exo_battery(b) + Cap_battery_M(b)) *6) / scale
;
MP_Battery_lvl_start(b)..                                             M_Battery_lvl(b,'1')       =e= 0 + M_Battery_charge(b,'1') * eff_Battery  - PG_M_Battery(b,'1') 
;
MP_Battery_lvl(b,t)$(ord(t) gt 1)..                                   M_Battery_lvl(b,t)        =e= M_Battery_lvl(b,t-1) + M_Battery_charge(b,t) * eff_Battery  -  PG_M_Battery(b,t) 
;

*********************************************************************************hydrogen********************************************************************************

MP_PG_hydrogen(h,t)..                                                 PG_M_hydrogen(h,t)      =l= Exo_ocgt(h) + Cap_OCGT_M(h) 
;
MP_C_hydrogen(h,t)..                                                  M_hydrogen_charge(h,t)    =l= Exo_elec(h)  + Cap_hydrogen_M(h) 
;
MP_Cap_hydrogen(h,t)..                                                M_hydrogen_lvl(h,t)        =l= ((Exo_elec(h) + Cap_hydrogen_M(h)) * 168)/ scale
;
MP_hydrogen_lvl_start(h)..                                            M_hydrogen_lvl(h,'1')       =e= 0 +   M_hydrogen_charge(h,'1') * eff_EL  - PG_M_hydrogen(h,'1') * 1/eff_OCGT
;
MP_hydrogen_lvl(h,t)$(ord(t) gt 1)..                                  M_hydrogen_lvl(h,t)        =e=  M_hydrogen_lvl(h,t-1) +   M_hydrogen_charge(h,t) * eff_EL   -   PG_M_hydrogen(h,t) * 1/eff_OCGT
;
MP_Hydrogen_Prod_Target..                                             sum((h,t), M_hydrogen_charge(h,t)) /1000 =g= 700
;
*********************************************************************************Linearized Power flow lines***********************************************************************************


KVL_Cycle_Constraint(c,t)..                                           sum(l$AC_l(l), CycleMatrix(c,l) * PF_AC(l,t) * x_react(l)) =e= 0
;
MP_PF_AC_EX_Cap_UB(l,t)$AC_l(l)..                                     PF_AC(l,t) =l= Exo_line(l) + L_cap(l) + L_Cap_exp(l) 
;
MP_PF_AC_EX_Cap_LB(l,t)$AC_l(l)..                                     PF_AC(l,t) =g= - (Exo_line(l) + L_cap(l) + L_Cap_exp(l))
;


MP_PF_DC_EX_Cap_UB(l,t)$DC_l(l)..                                     PF_DC(l,t) =l= Exo_line(l) + L_cap(l) + L_Cap_exp(l) 
;
MP_PF_DC_EX_Cap_LB(l,t)$DC_l(l)..                                     PF_DC(l,t) =g= - (Exo_line(l) + L_cap(l) + L_Cap_exp(l))
;




*********************************************************************************Load shedding*******************************************************************************************

MP_LS_1(t,n)..                                                        PLS_M_1(t,n) * 10 =l= (load(t,n) ) * 10
;

*********************************************************************************CCS technology****************************************************************************

MP_Demand_DAC..                                                       sum((DAC,t), GEN_DAC(DAC,t)) / 100 =g= (CO2_capture_demand / scale) *10
;
MP_GEN_DAC(DAC,t)..                                                   GEN_DAC(DAC,t)  =l=  Cap_DAC(DAC) * Forces_outage_DAC
;
MP_Store_Cap_CO2(Cs)..                                                sum(t,Charge_CS(CS,t)) /100 =l=  CAP_CS(CS) * 10                                     
;
Balance_CO2(t,n)..                                                    0 =e=  sum((DAC)$Map_DAC(DAC,n), GEN_DAC(DAC,t)) 
                                                                           + sum(p , CO2_Flow(p,t)$Map_Res_p(p,n) - CO2_Flow(p,t)$Map_Send_p(p,n))
*                                                                           + sum(ship, Ship_trans(ship,t)$Map_res_ship(ship,n) - Ship_trans(ship,t)$Map_send_ship(ship,n))
                                                                           - sum((CS)$Map_CS(CS,n), Charge_CS(CS,t) )
                                                                           + CC_Ind(t,n) 
;

MP_CO2_flow_UB(p,t)..                                                 CO2_Flow(p,t) =l= Cap_CO2_pipe(p) 
;
MP_CO2_flow_LB(p,t)..                                                 CO2_Flow(p,t) =g= - Cap_CO2_pipe(p) 
;

*********************************************************************************Iterative Objective function****************************************************************************


MP_ETA..                                                               ETA =g=   sum((g,t),  PG_M_conv(g,t) * (var_costs(g) * scale))
*                                                                                + sum((SMR,t), PG_M_SMR(SMR,t) * Var_SMR(SMR) *  scale)
%DACCS%                                                                         + sum((cs,t), Charge_CS(CS,t) * (Var_OM_costs_CS(cs) * scale))
                                                                                + sum((t,n),  PLS_M_1(t,n) * LS_costs_1)
                                                                                + sum((b,t),   M_battery_charge(b,t))   * eps_c * scale
                                                                                + sum((h,t),   M_hydrogen_charge(h,t))  * eps_c * scale
                                                                                + sum((psp,t), M_charge(psp,t))         * eps_c * scale
*                                                                                + sum ((ship,t), Ship_trans(ship,t) * Trans_cost_ship(ship) * scale)
*                                                                               + PLS_M_2(t,n) * LS_costs_2 + PLS_M_3(t,n) * LS_costs_3) 
;


model Master
/
MP_Objective
Nodal_EL_Balance
%DACCS%MP_Heat_Dem_CCS

MP_PG_PV
MP_PG_Wind

MP_PG_conv
*MP_PG_SMR
MP_PG_ROR
MP_Reservoir_Cap
MP_Reservoir_Gen_Cap
MP_Reservoir_level

*MP_EL_HG_Balance_SMR
*MP_HG_SMR
%DACCS%MP_HG_HP

MP_PG_Stor
MP_C_Stor
MP_Cap_Stor
MP_Stor_lvl_start
MP_Stor_lvl

%bat%MP_PG_battery
%bat%MP_C_battery
%bat%MP_Cap_battery
%bat%MP_battery_lvl_start
%bat%MP_battery_lvl

%hydrogen%MP_PG_hydrogen
%hydrogen%MP_C_hydrogen
%hydrogen%MP_Cap_hydrogen
%hydrogen%MP_hydrogen_lvl_start
%hydrogen%MP_hydrogen_lvl
*%hydrogen%MP_Hydrogen_Prod_Target


KVL_Cycle_Constraint
MP_PF_AC_EX_Cap_UB
MP_PF_AC_EX_Cap_LB
MP_PF_DC_EX_Cap_UB
MP_PF_DC_EX_Cap_LB


MP_LS_1


%DACCS%MP_Demand_DAC
%DACCS%MP_GEN_DAC
%DACCS%MP_Store_Cap_CO2
%DACCS%Balance_CO2
%DACCS%MP_CO2_flow_UB
%DACCS%MP_CO2_flow_LB

MP_ETA
/
;
Master.scaleopt = 1
;
*solve Master using MIP minimizing O_M;
*execute_unload "check_Master.gdx";
*$stop
option LP = Gurobi
;
option threads =  -1
;
option optcr = 0
;

L_Cap_exp.up(l)$AC_l(l)  = L_cap(l) * 0.2
;
L_Cap_exp.up(l)$DC_l(l)  = 2
;
Cap_ren_M.up(ren) = MAX_CAP_REN(ren) 
;




Parameter
inv_cost_master(it)
Saldo_PSP(*)
Gen_PSP(*)
Saldo_battery(*)
Gen_battery(*)
Saldo_Hydrogen(*)
Gen_Hydrogen(*)
Report_cap_final(it,n,*,*)
Report_cost_ren(it,ren,*)
Report_cost_battery(it,b,*)
Report_cost_hydrogen(it,h,*)
Report_cost(it,*)
Report_total_Gen(it,*)
Report_Cap_Dac(it,Dac,n,*)
Report_Gen_DAC(it,t,*)
Report_Gen_DAC_Indi(it,DAC,t,*)
Report_Cap_CS(it,CS,n,*)
Report_Gen_share(it,*)
Report_line_exp_total(it,l)
Report_line_exp_new(it,l)
Report_pipe_exp(it,p,*)
Report_Avg_CO2_Flow(it,p)
Report_gen_tech(it,*)
Report_Curtailment(it,ren,t)
Report_Curtailment_share(it,*)
Report_total_costs(it)
Report_CCS_COST(it,*)
Report_total(it,*)

Report_ren_no_CCS(ren)
Report_battery_no_CCS(b)
Report_ocgt_no_CCS(h) 
Report_elec_no_CCS(h) 
Report_line_no_CCS(l)
Report_Energy_Demand(*,*)
Report_Electricity_price_nodal(*,*,*)
Report_Electricity_price_Average(*,*)

Report_cap_No_CCS(n,*,*)
Report_difference(it,n,*,*)

Bilanz(it,*)
;


*********************************************Loading Parameter from no CCS********************************************
*$ontext
$gdxin Result_No_DACCS_2h.gdx
$load  Report_cap_final, Report_ren_no_CCS, Report_battery_no_CCS
$load  Report_ocgt_no_CCS, Report_elec_no_CCS, Report_line_no_CCS


;
Report_cap_No_CCS(n,g,'Nuclear') = sum(it, Report_cap_final(it,n,g,'Nuclear'))
;
Report_cap_No_CCS(n,g,'Biomass') = sum(it,  Report_cap_final(it,n,g,'Biomass'))
;
*Report_cap_No_CCS(n,SMR,'SMR') = sum(it,  Report_cap_final(it,n,SMR,'SMR'))
*;
*Report_cap_No_CCS(n,HP,'HP') =  sum(it, Report_cap_final(it,n,HP,'HP'))
*;
Report_cap_No_CCS(n,ren,'On_Wind') =  round(sum(it, Report_cap_final(it,n,ren,'On_Wind')),3)
;
Report_cap_No_CCS(n,ren,'Off_Wind') =  round(sum(it, Report_cap_final(it,n,ren,'Off_Wind')),3)
;
Report_cap_No_CCS(n,ren,'PV') = round(sum(it, Report_cap_final(it,n,ren,'PV')),3)
;
Report_cap_No_CCS(n,b,'battery storage') = round(sum(it, Report_cap_final(it,n,b,'battery storage')),3)
;
Report_cap_No_CCS(n,b,'battery inverter') = round(sum(it, Report_cap_final(it,n,b,'battery inverter')),3)
;
Report_cap_No_CCS(n,h,'hydrogen storage') = round(sum(it, Report_cap_final(it,n,h,'hydrogen storage')),3)
;
Report_cap_No_CCS(n,h,'Electrolysis') = round(sum(it, Report_cap_final(it,n,h,'Electrolysis')),3)
;
Report_cap_No_CCS(n,h,'OCGT') = round(sum(it, Report_cap_final(it,n,h,'OCGT')),3)
;
*Report_cap_No_CCS(n,DAC,'DAC_modul_Cap in t/h') = sum(it, Report_cap_final(it,n,DAC,'DAC_modul_Cap in t/h'))
*;
*Report_cap_No_CCS(n,CS,'CS Stor in Mt/y ') = sum(it, Report_cap_final(it,n,CS,'CS Stor in Mt/y '))
*;
*$offtext

*execute_unload "Check_CCS.gdx"
*;
*$stop

loop(it,

if((ord(it) le 1),

*#################################### Net zero EU with integrated DAC - Offshore ###############################
CC_Ind(t,n) = 0
;
*L_cap(l) = 0
*;
*Cap_SMR_M.fx(SMR) = 0
*;
*Cap_conv_ex(g) = 0
*;
*Cap_hydro(s) = 0
*;
*load(t,n) = 0
*;
exo_ren(ren) = 0
;
exo_battery(b) = 0
;
exo_ocgt(h) = 0
;
exo_elec(h) = 0
;
Exo_line(l) = 0
;

%DACCS%CO2_capture_demand  =  100
%DACCS%;
%DACCS%CAP_CS.up(CS)$(ord(cs) le 14) = (MAX_CAP_CS(cs)) /scale
%DACCS%;
%DACCS%CAP_CS.fx(CS)$(ord(cs) gt 14) = 0
%DACCS%;

*$ontext
elseif((ord(it) eq 2)),

*#################################### Net zero EU with integrated DAC - Offshore and projects Onshore ###############################
CC_Ind(t,n) = 0
;
*L_cap(l) = 0
*;
*Cap_SMR_M.fx(SMR) = 0
*;
*Cap_conv_ex(g) = 0
*;
*Cap_hydro(s) = 0
*;
*load(t,n) = 0
*;
exo_ren(ren) = 0
;
exo_battery(b) = 0
;
exo_ocgt(h) = 0
;
exo_elec(h) = 0
;
Exo_line(l) = 0
;
CO2_capture_demand  = 100 
;
CAP_CS.up(CS)$(ord(cs) le 39) = (MAX_CAP_CS(cs)) /scale
;
*CAP_CS.up(CS)$(ord(cs) le 14) = MAX_CAP_CS(cs) /scale
*;
CAP_CS.fx(CS)$(ord(cs) gt 39) = 0
;

elseif((ord(it) eq 3)),
*#################################### Net zero EU with additional expansion of DAC - Offshore ###############################
CC_Ind(t,n) = 0
;
*Cap_SMR_M.fx(SMR) = 0
*;
Exo_line(l) = Report_line_no_CCS(l)
;
exo_ren(ren) = Report_ren_no_CCS(ren)
;
exo_battery(b) = round(Report_battery_no_CCS(b),3)
;
exo_ocgt(h) = round(Report_ocgt_no_CCS(h),3)
;
exo_elec(h) = round(Report_elec_no_CCS(h),3)
;

*Cap_ren_M.up(ren) = round((MAX_CAP_REN(ren) - exo_ren(ren)),2)
*;
L_Cap_exp.up(l)$AC_l(l)   = round(L_cap(l)  * 0.2 - Exo_line(l),2)
;
L_Cap_exp.up(l)$DC_l(l)  = round(2 - Exo_line(l),2)
;

CO2_capture_demand  = 100 
;
CAP_CS.up(CS)$(ord(cs) le 14) = MAX_CAP_CS(cs) /scale
;
CAP_CS.fx(CS)$(ord(cs) gt 14) = 0
;
elseif((ord(it) eq 4)),
*#################################### Net zero EU with additional expansion of DAC - Offshore & projects Onshore###############################
CC_Ind(t,n) = 0
;
*Cap_SMR_M.fx(SMR) = 0
*;
Exo_line(l) = Report_line_no_CCS(l)
;
exo_ren(ren) = Report_ren_no_CCS(ren)
;
exo_battery(b) = round(Report_battery_no_CCS(b),3)
;
exo_ocgt(h) = round(Report_ocgt_no_CCS(h),3)
;
exo_elec(h) = round(Report_elec_no_CCS(h),3)
;

*Cap_ren_M.up(ren) = round((MAX_CAP_REN(ren) - exo_ren(ren)),2)
*;
L_Cap_exp.up(l)$AC_l(l)   = round((L_cap(l) * 0.2 ) - Exo_line(l),2)
;
L_Cap_exp.up(l)$DC_l(l)  = round(2 - Exo_line(l),2)
;

CO2_capture_demand  = 100 
;
CAP_CS.up(CS)$(ord(cs) le 39) = (MAX_CAP_CS(cs)) /scale
;
*CAP_CS.up(CS)$(ord(cs) le 14) = MAX_CAP_CS(cs) /scale
*;
CAP_CS.fx(CS)$(ord(cs) gt 39) = 0
;

elseif((ord(it) eq 5)),
*#################################### Isolated DAC - Offshore ###############################
CC_Ind(t,n) = 0
;
L_cap(l) = 0
;

*Cap_SMR_M.fx(SMR) = 0
*;
Cap_conv_ex(g) = 0
;
Cap_hydro(s) = 0
;
load(t,n) = 0
;
exo_ren(ren) = 0
;
exo_battery(b) = 0
;
exo_ocgt(h) = 0
;
exo_elec(h) = 0
;
Exo_line(l) = 0
;
CO2_capture_demand  = 100
;
L_Cap_exp.up(l)$DC_l(l)  = 2
;
CAP_CS.up(CS)$(ord(cs) le 14) = MAX_CAP_CS(cs) /scale
;
CAP_CS.fx(CS)$(ord(cs) gt 14) = 0
;
else
*#################################### Isolated DAC - Offshore & projects Onshore ###############################
CC_Ind(t,n) = 0
;
L_cap(l) = 0
;

*Cap_SMR_M.fx(SMR) = 0
*;
Cap_conv_ex(g) = 0
;
Cap_hydro(s) = 0
;
load(t,n) = 0
;
exo_ren(ren) = 0
;
exo_battery(b) = 0
;
exo_ocgt(h) = 0
;
exo_elec(h) = 0
;
Exo_line(l) = 0
;
CO2_capture_demand  = 100
;
L_Cap_exp.up(l)$DC_l(l)  = 2
;
CAP_CS.up(CS)$(ord(cs) le 39) = (MAX_CAP_CS(cs)) /scale
;
*CAP_CS.up(CS)$(ord(cs) le 14) = MAX_CAP_CS(cs) /scale
*;
CAP_CS.fx(CS)$(ord(cs) gt 39) = 0
;
)
;
*$ontext
Master.OptFile =1
;

$onecho > Gurobi.opt

Presolve = 2
Method=2
crossover=0
BarConvTol =  0.0

$offEcho
*$offtext
*barhomogeneous = 1
*BarConvTol =  0.0
*UseBasis = 0
*LPwarmstart = 0
*Method=2
*crossover=0
;
solve Master using LP minimizing O_M
;

$include Bilanz_Check.gms
;
*********************************************report parameters********************************************************

inv_cost_master(it) = sum(ren, (exo_ren(ren)  + Cap_ren_M.l(ren)) * IC_ren(ren))
                    + sum((g), Cap_conv_ex(g) * FOM_conv(g))
*                    + sum(SMR, Cap_SMR_M.l(SMR) * IC_SMR(SMR))
                    + sum(hp,  Cap_HP_M.l(HP) * IC_HP(HP))
                    + sum((b), (((exo_battery(b) + Cap_battery_M.l(b)) * 6))  * (IC_bs(b)))
                    + sum((b), (exo_battery(b) + Cap_battery_M.l(b)) * IC_bi(b) )
                    + sum((h), (((exo_elec(h) + Cap_hydrogen_M.l(h))* 168))* (IC_hs(h)) )
                    + sum((h), (exo_elec(h) + Cap_hydrogen_M.l(h)) * IC_hel(h) )
                    + sum((h), (exo_ocgt(h) + Cap_OCGT_M.l(h)) * IC_hOCGT(h) )
%DACCS%             + sum(DAC, Cap_DAC.l(DAC) * IC_DAC(DAC))
%DACCS%             + sum(p,   Cap_CO2_pipe.l(p) * IC_pipe(p))
%DACCS%             + sum(CS,  CAP_CS.l(CS) * IC_CS(cs) * scale)
                    + sum(l,   (Exo_line(l) + L_Cap_exp.l(l)) * IC_Line(l))


;
Report_cap_final(it,n,g,'Nuclear') = round((Cap_conv_ex(g))$Map_Nuclear(g,n), 3)
;
Report_cap_final(it,n,g,'Biomass') = round(Cap_conv_ex(g)$Map_Biomass(g,n), 3)
;
*Report_cap_final(it,n,SMR,'SMR') =  round(Cap_SMR_M.l(SMR)$Map_SMR(SMR,n), 3)
*;
%DACCS%Report_cap_final(it,n,HP,'HP') =  round(Cap_HP_M.l(HP)$Map_HP(HP,n), 3)
%DACCS%;
Report_cap_final(it,n,ren,'On_Wind') = round((exo_ren(ren) + Cap_ren_M.l(ren))$Map_Onwind(ren,n), 3)
;
Report_cap_final(it,n,ren,'Off_Wind') = round((exo_ren(ren) + Cap_ren_M.l(ren))$Map_Offwind(ren,n), 3)
;
Report_cap_final(it,n,ren,'PV') = round((exo_ren(ren) + Cap_ren_M.l(ren))$Map_PV(ren,n), 3)
;
Report_cap_final(it,n,b,'battery storage') = round(((exo_battery(b) + Cap_battery_M.l(b)) * 6)$Map_Battery(b,n), 3)
;
Report_cap_final(it,n,b,'battery inverter') = round((exo_battery(b) + Cap_battery_M.l(b))$Map_Battery(b,n), 3)
;
Report_cap_final(it,n,h,'hydrogen storage') = round(((exo_elec(h) + Cap_hydrogen_M.l(h)) * 168)$Map_hydrogen(h,n), 3)
;
Report_cap_final(it,n,h,'Electrolysis') = round((exo_elec(h) + Cap_hydrogen_M.l(h))$Map_hydrogen(h,n), 3)
;
Report_cap_final(it,n,h,'OCGT') = round((exo_ocgt(h) + Cap_OCGT_M.l(h))$Map_hydrogen(h,n), 3)
;
%DACCS%Report_cap_final(it,n,DAC,'DAC_modul_Cap in t/h') = round(Cap_DAC.l(DAC)$Map_DAC(DAC,n) * 1000, 3)
%DACCS%;
%DACCS%Report_cap_final(it,n,CS,'CS Stor in Mt/y ') = round(CAP_CS.l(CS)$Map_CS(CS,n) * scale, 3)
%DACCS%;

%DACCS%Report_Energy_Demand(it,'DAC') = (sum((DAC,t), GEN_DAC.l(DAC,t) * DAC_EL_demand(DAC,t) ) + sum((hp,t), HG_M_HP.l(HP,t)/COP_HP(HP,t))) * scale
%DACCS%;
%DACCS%Report_Energy_Demand(it,'CS') =sum((cs,t), Charge_CS.l(CS,t) * EL_Dem(cs)) * scale
%DACCS%;
    

Report_line_exp_total(it,l) = round( Exo_line(l)+  L_Cap_exp.l(l),3)
;
Report_line_exp_new(it,l) = L_Cap_exp.l(l)
;
%DACCS%Report_pipe_exp(it,p,'in t/h') = Cap_CO2_pipe.l(p) *1000
%DACCS%;
Report_cost_ren(it,ren,'On_Wind') = sum(n, Report_cap_final(it,n,ren,'On_Wind')) * IC_ren(ren)$wind_on(ren) * 1000000
;
Report_cost_ren(it,ren,'Off_Wind') = sum(n, Report_cap_final(it,n,ren,'Off_Wind')) * IC_ren(ren)$wind_off(ren) * 1000000
;
Report_cost_ren(it,ren,'PV') = sum(n, Report_cap_final(it,n,ren,'PV')) * IC_ren(ren)$solar_pv(ren) * 1000000
;
Report_cost_battery(it,b,'battery storage') = sum(n, Report_cap_final(it,n,b,'battery storage')) * IC_bs(b) * 1000000
;
Report_cost_battery(it,b,'battery inverter') = sum(n, Report_cap_final(it,n,b,'battery inverter')) * IC_bi(b) * 1000000
;
Report_cost_hydrogen(it,h,'OCGT') = sum(n,Report_cap_final(it,n,h,'OCGT')) * IC_hOCGT(h) * 1000000
;
Report_cost_hydrogen(it,h,'hydrogen storage') = sum(n,Report_cap_final(it,n,h,'hydrogen storage')) * IC_hs(h) * 1000000
;
Report_cost_hydrogen(it,h,'Electrolysis') = sum(n,Report_cap_final(it,n,h,'Electrolysis')) * IC_hel(h) * 1000000
;


Report_cost(it,'FOM Nuclear') = sum(g$nuc(g), Cap_conv_ex(g) * FOM_conv(g)* 1000000)
;
Report_cost(it,'FOM Biomass') = sum(g$biomass(g), Cap_conv_ex(g) * FOM_conv(g)* 1000000)
;
Report_cost(it,'Cvar Nuclear') = sum((g,t)$nuc(g), (PG_M_conv.l(g,t) * (var_costs(g) * scale))* 1000000)
;
Report_cost(it,'Cvar Biomass') = sum((g,t)$biomass(g), (PG_M_conv.l(g,t) * (var_costs(g) * scale))* 1000000)
;
*Report_cost(it,'Capex SMR') = sum(SMR, Cap_SMR_M.l(SMR) * IC_SMR(SMR)) * 1000000
*;
*Report_cost(it,'Cvar SMR') = sum((SMR,t),  PG_M_SMR.l(SMR,t) * Var_SMR(SMR) *  scale) * 1000000
*;
%DACCS%Report_cost(it,'Capex HP') = sum(HP, Cap_HP_M.l(HP) * IC_HP(HP)) * 1000000
%DACCS%;
Report_cost(it,'Capex On_Wind') = sum(ren, Report_cost_ren(it,ren,'On_Wind'))
;
Report_cost(it,'Capex Off_Wind') = sum(ren, Report_cost_ren(it,ren,'Off_Wind'))
;
Report_cost(it,'Capex PV') = sum(ren, Report_cost_ren(it,ren,'PV'))
;
Report_cost(it,'Capex battery storage') = sum(b, Report_cost_battery(it,b,'battery storage'))
;
Report_cost(it,'Capex battery inverter') =  sum(b, Report_cost_battery(it,b,'battery inverter'))
;
Report_cost(it,'Capex OCGT') = sum(h, Report_cost_hydrogen(it,h,'OCGT'))
;
Report_cost(it,'Capex hydrogen storage') = sum(h, Report_cost_hydrogen(it,h,'hydrogen storage'))
;
Report_cost(it,'Capex Electrolysis') = sum(h, Report_cost_hydrogen(it,h,'Electrolysis'))
;
Report_cost(it,'Capex line') = sum(l, Report_line_exp_total(it,l) * IC_Line(l)) * 1000000
;
%DACCS%Report_cost(it,'Capex DAC') = sum(DAC, Cap_DAC.l(DAC) * IC_DAC(DAC) ) * 1000000
%DACCS%;
%DACCS%Report_cost(it,'Opex DAC') = sum(DAC, Cap_DAC.l(DAC) * Fix_OM_costs_DAC(DAC) ) * 1000000
%DACCS%;
%DACCS%Report_cost(it,'Capex CO2_Pipe') = sum(p, Cap_CO2_pipe.l(p) * IC_pipe(p)) * 1000000
%DACCS%;
*Report_cost(it,'CO2 Ship') =  sum ((ship,t), Ship_trans.l(ship,t) * Trans_cost_ship(ship) * scale) * 1000000
*;
%DACCS%Report_cost(it,'Capex Carbon Storage') =  sum(CS, CAP_CS.l(CS) * IC_CS(cs) * scale) * 1000000
%DACCS%;
%DACCS%Report_cost(it,'FOM Carbon Storage') =  sum((cs), CAP_CS.l(CS)  * (Fix_OM_costs_CS(cs) * scale)) * 1000000
%DACCS%;
%DACCS%Report_cost(it,'VAROM Carbon Storage') =  sum((cs,t), Charge_CS.l(CS,t) * (Var_OM_costs_CS(cs) * scale)) * 1000000
%DACCS%;
Report_cost(it,'Capex line Offshore Storage') = sum(l$(ord(l) gt 273), Report_line_exp_total(it,l) * IC_Line(l)) * 1000000
;
Report_cost(it,'Load Shedding') = sum((t,n), PLS_M_1.l(t,n) * LS_costs_1) * 1000000
;


%DACCS%Report_Cap_Dac(it,Dac,n,'DAC_modul_Cap in t/h') = Cap_DAC.l(DAC)$Map_DAC(DAC,n) * 1000
%DACCS%;
%DACCS%Report_Cap_CS(it,CS,n,'CS Stor in Mt/y') = CAP_CS.l(CS)$Map_CS(CS,n) * scale
%DACCS%;

Saldo_PSP(t) = sum(psp, PG_M_Hydro.l(psp,t)) - sum(psp, M_charge.l(psp,t))
;
Gen_PSP(t) = Saldo_PSP(t)$(Saldo_PSP(t) gt 0)
;

Saldo_battery(t) = sum((b), PG_M_battery.l(b,t)) - sum(b, M_Battery_charge.l(b,t))
;
Gen_battery(t) = Saldo_battery(t)$(Saldo_battery(t) gt 0)
;

Saldo_Hydrogen(t) = sum(h,  PG_M_hydrogen.l(h,t)) - sum(h, M_hydrogen_charge.l(h,t) )
;
Gen_Hydrogen(t) = Saldo_Hydrogen(t)$(Saldo_Hydrogen(t) gt 0)
;


Report_total_Gen(it,'GWh') =  round( sum((g,t), PG_M_conv.l(g,t) * scale)
*                  + sum((SMR,t), PG_M_SMR.l(SMR,t) *scale)
                  + sum((ren,t), PG_M_PV.l(ren,t) * scale)
                  + sum((ren,t), PG_M_Wind.l(ren,t) * scale)
                  + sum((ror,t), PG_M_Hydro.l(ror,t) * scale)
                  + sum((reservoir,t), PG_M_Hydro.l(reservoir,t) * scale)
*                  + sum(t, Gen_PSP(t) * scale)
*                  + sum((t),   Gen_battery(t) * scale)
*                  + sum((t),   Gen_Hydrogen(t) * scale)
                  + sum((n,t), PLS_M_1.l(t,n) * scale)
*                  + sum((n,t), PLS_M_2.l(t,n))
*                  + sum((n,t), PLS_M_3.l(t,n))
                  ,2)

;

Report_gen_tech(it,'Nuclear in GWh') = sum((g,t)$nuc(g), PG_M_conv.l(g,t)) * scale
;
*Report_gen_tech(it,'SMR in GWh') =    sum((SMR,t), PG_M_SMR.l(SMR,t)) * scale 
*;
Report_gen_tech(it,'Biomass in GWh') = sum((g,t)$biomass(g), PG_M_conv.l(g,t)) * scale 
;
Report_gen_tech(it,'On_Wind in GWh') = sum((ren,t)$wind_on(ren), PG_M_Wind.l(ren,t)) * scale 
;
Report_gen_tech(it,'Off_Wind in GWh') = sum((ren,t)$wind_off(ren), PG_M_Wind.l(ren,t)) * scale 
;
Report_gen_tech(it,'PV in GWh')      = sum((ren,t)$solar_pv(ren), PG_M_PV.l(ren,t)) * scale 
;
Report_gen_tech(it,'OCGT in GWh')    = sum(t, Gen_Hydrogen(t) * scale)
;
Report_gen_tech(it,'Battery in GWh') = sum(t, Gen_battery(t) * scale )
;
Report_gen_tech(it,'ROR in GWh')     = sum((ror,t), PG_M_Hydro.l(ror,t)) * scale 
;
Report_gen_tech(it,'Reservoir in GWh') = sum((reservoir,t), PG_M_Hydro.l(reservoir,t)) * scale
;
Report_gen_tech(it,'PSP in GWh')     =  sum((psp,t), PG_M_Hydro.l(psp,t)) * scale
;
Report_gen_tech(it,'Load Shedding in GWh') = sum((n,t), PLS_M_1.l(t,n)) * scale
;
%DACCS%Report_Gen_DAC(it,t,'Summed DAC in t/h') = sum(DAC, GEN_DAC.l(DAC,t)) 
%DACCS%;
%DACCS%Report_Gen_DAC_Indi(it,DAC,t,'Individual DAC in t/h') = GEN_DAC.l(DAC,t) 
%DACCS%;

Report_Gen_share(it,'Nuclear') = round(sum((g,t)$nuc(g), PG_M_conv.l(g,t)) * scale ,2)/ Report_total_Gen(it,'GWh')
;
*Report_Gen_share(it,'SMR') = round(sum((SMR,t), PG_M_SMR.l(SMR,t)) * scale ,2)/ Report_total_Gen(it,'GWh')
*;
Report_Gen_share(it,'Biomass') = round(sum((g,t)$biomass(g), PG_M_conv.l(g,t)) * scale ,2)/ Report_total_Gen(it,'GWh')
;
Report_Gen_share(it,'On_Wind') = round(sum((ren,t)$wind_on(ren), PG_M_Wind.l(ren,t)) * scale ,2)/ Report_total_Gen(it,'GWh')
;
Report_Gen_share(it,'Off_Wind') = round(sum((ren,t)$wind_off(ren), PG_M_Wind.l(ren,t)) * scale ,2)/ Report_total_Gen(it,'GWh')
;
Report_Gen_share(it,'PV') = round(sum((ren,t)$solar_pv(ren), PG_M_PV.l(ren,t)) * scale ,2)/ Report_total_Gen(it,'GWh')
;
Report_Gen_share(it,'OCGT') = round(sum((t), Gen_Hydrogen(t)) * scale ,2)/ Report_total_Gen(it,'GWh')
;
*Report_Gen_share(it,'Battery') = round(sum((t), Gen_battery(t)) * scale ,2)/ Report_total_Gen(it,'GWh')
*;
Report_Gen_share(it,'ROR') = round(sum((ror,t), PG_M_Hydro.l(ror,t)) * scale ,2)/ Report_total_Gen(it,'GWh')
;
Report_Gen_share(it,'Reservoir') = round(sum((reservoir,t), PG_M_Hydro.l(reservoir,t)) * scale ,2)/ Report_total_Gen(it,'GWh')
;
*Report_Gen_share(it,'PSP') = sum(t, Gen_PSP(t) * scale)/ Report_total_Gen(it,'GWh')
*;
Report_Gen_share(it,'LS1') = round(sum((n,t), PLS_M_1.l(t,n)) * scale ,2)/ Report_total_Gen(it,'GWh')
;
*Report_Gen_share(it,'LS2') = round(sum((n,t), PLS_M_2.l(t,n)),2)/ Report_total_Gen(it,'TWh')
*;
*Report_Gen_share(it,'LS3') = round( sum((n,t), PLS_M_3.l(t,n)),2)/ Report_total_Gen(it,'TWh')
*;
%DACCS%Report_Avg_CO2_Flow(it,p) = sum(t, CO2_Flow.l(p,t))/card(t)
%DACCS%;
Report_Curtailment(it,ren,t)$wind_on(ren) = round(exo_ren(ren) + Cap_ren_M.l(ren),2) * af_wind(ren,t) - round(PG_M_Wind.l(ren,t) ,2)
;
Report_Curtailment(it,ren,t)$wind_off(ren) = round(exo_ren(ren) + Cap_ren_M.l(ren),2) * af_wind(ren,t) - round(PG_M_Wind.l(ren,t),2)
;
Report_Curtailment(it,ren,t)$solar_pv(ren) = round(exo_ren(ren) + Cap_ren_M.l(ren),2) * af_PV(ren,t) - round(PG_M_PV.l(ren,t),2)
;

if(sum((ren,t)$wind_on(ren), round(Cap_ren_M.l(ren),2) * af_wind(ren,t)) gt 0,
Report_Curtailment_share(it,'Onshore Wind') = sum((ren,t)$wind_on(ren), Report_Curtailment(it,ren,t))/ sum((ren,t)$wind_on(ren), round(exo_ren(ren) + Cap_ren_M.l(ren),2) * af_wind(ren,t))
;
)
;
if(sum((ren,t)$wind_off(ren), round(Cap_ren_M.l(ren),2) * af_wind(ren,t)) gt 0,
Report_Curtailment_share(it,'Offshore Wind') = sum((ren,t)$wind_off(ren), Report_Curtailment(it,ren,t))/ sum((ren,t)$wind_off(ren), round(exo_ren(ren) + Cap_ren_M.l(ren),2) * af_wind(ren,t))
;
)
;
if(sum((ren,t)$solar_pv(ren), round(Cap_ren_M.l(ren),2) * af_PV(ren,t)) gt 0,
Report_Curtailment_share(it,'Solar PV') = sum((ren,t)$solar_pv(ren), Report_Curtailment(it,ren,t))/ sum((ren,t)$solar_pv(ren), round(exo_ren(ren) + Cap_ren_M.l(ren),2) * af_PV(ren,t))
;
)
;

*Report_Curtailment_share(it,'Total') = round( sum((ren,t), Report_Curtailment(it,ren,t)),2) /sum((ren,t), round(Cap_ren_M.l(ren),2) * af_wind(ren,t) + round(Cap_ren_M.l(ren),2) * af_PV(ren,t))
*;

Report_total_costs(it) = O_M.l
;
$ontext
Report_ren_no_CCS(ren) = Cap_ren_M.l(ren)
;
Report_battery_no_CCS(b) = Cap_battery_M.l(b)
;
Report_ocgt_no_CCS(h) = Cap_OCGT_M.l(h)
;
Report_elec_no_CCS(h) = Cap_hydrogen_M.l(h)
;
Report_line_no_CCS(l) = L_Cap_exp.l(l)
;
$offtext

Report_total(it,'Wind_onshore in GW') =round( sum(ren$wind_on(ren), exo_ren(ren) + Cap_ren_M.l(ren)),2)
;
Report_total(it,'Wind_offshore in GW') =round( sum(ren$wind_off(ren), exo_ren(ren) + Cap_ren_M.l(ren)),2)
;
Report_total(it,'solar PV in GW') = round( sum(ren$solar_pv(ren), exo_ren(ren) + Cap_ren_M.l(ren)),2)
;
Report_total(it,'Nuclear in GW') = round( sum(g$nuc(g),Cap_conv_ex(g)),2)
;
*Report_total(it,'SMR in GW') = round( sum(SMR,Cap_SMR_M.l(SMR)),2)
*;
Report_total(it,'Biomass in GW') = round( sum(g$biomass(g),Cap_conv_ex(g)),2)
;
Report_total(it,'Battery Storage in GWh') = round( sum(b, (exo_battery(b) + Cap_battery_M.l(b)) * 6),2)
;
Report_total(it,'Battery Inverter in GW') = round( sum(b,exo_battery(b) + Cap_battery_M.l(b)),2)
;
Report_total(it,'Hydrogen Storage in GWh') = round( sum(h,(exo_elec(h) + Cap_hydrogen_M.l(h))* 168),2)
;
Report_total(it,'OCGT in GW') = round( sum(h, exo_ocgt(h) + Cap_OCGT_M.l(h)),2)
;
Report_total(it,'Electrolyzer in GW') = round( sum(h,exo_elec(h) + Cap_hydrogen_M.l(h)),2)
;
%DACCS%Report_total(it,'DAC in Mt/y') = round( sum(DAC,Cap_DAC.l(DAC)/ 1000), 4) * 8760
%DACCS%;
%DACCS%Report_total(it,'CO2 Storage in Mt/y') = round( sum(CS, CAP_CS.l(CS)), 4) * scale
%DACCS%;
Report_total(it,'EUR/MWh') = (Report_total_costs(it)*1000000) / (Report_total_Gen(it,'GWh') * 1000)
*(sum((t,n), load(t,n)) * 1000 * scale)
;


Report_CCS_COST(it,'EUR/tCO2') = (Report_total_costs(it) - 254274)*1000000 / (CO2_capture_demand*1000000)
;

*$ontext

Report_difference(it,n,g,'Nuclear') = Report_cap_final(it,n,g,'Nuclear') - Report_cap_No_CCS(n,g,'Nuclear')
;
Report_difference(it,n,g,'Biomass') = Report_cap_final(it,n,g,'Biomass') - Report_cap_No_CCS(n,g,'Biomass')
;
*Report_difference(it,n,SMR,'SMR') = Report_cap_final(it,n,SMR,'SMR') - Report_cap_No_CCS(n,SMR,'SMR')
*;
Report_difference(it,n,HP,'HP') = Report_cap_final(it,n,HP,'HP') - Report_cap_No_CCS(n,HP,'HP')
;
Report_difference(it,n,ren,'On_Wind') = Report_cap_final(it,n,ren,'On_Wind') - Report_cap_No_CCS(n,ren,'On_Wind')
;
Report_difference(it,n,ren,'Off_Wind') = Report_cap_final(it,n,ren,'Off_Wind') - Report_cap_No_CCS(n,ren,'Off_Wind')
;
Report_difference(it,n,ren,'PV') = Report_cap_final(it,n,ren,'PV') - Report_cap_No_CCS(n,ren,'PV')
;
Report_difference(it,n,b,'battery storage') = Report_cap_final(it,n,b,'battery storage') - Report_cap_No_CCS(n,b,'battery storage')
;
Report_difference(it,n,b,'battery inverter') = Report_cap_final(it,n,b,'battery inverter')- Report_cap_No_CCS(n,b,'battery inverter')
;
Report_difference(it,n,h,'hydrogen storage') = Report_cap_final(it,n,h,'hydrogen storage') - Report_cap_No_CCS(n,h,'hydrogen storage')
;
Report_difference(it,n,h,'Electrolysis') = Report_cap_final(it,n,h,'Electrolysis') - Report_cap_No_CCS(n,h,'Electrolysis')
;
Report_difference(it,n,h,'OCGT') = Report_cap_final(it,n,h,'OCGT')- Report_cap_No_CCS(n,h,'OCGT')
;
Report_difference(it,n,DAC,'DAC_modul_Cap in t/h') = Report_cap_final(it,n,DAC,'DAC_modul_Cap in t/h') - Report_cap_No_CCS(n,DAC,'DAC_modul_Cap in t/h')
;
Report_difference(it,n,CS,'CS Stor in Mt/y ') = Report_cap_final(it,n,CS,'CS Stor in Mt/y ') - Report_cap_No_CCS(n,CS,'CS Stor in Mt/y ')
;

Report_Electricity_price_nodal(it,n,t) = Nodal_EL_Balance.m(t,n) * (-1)
;
Report_Electricity_price_Average(it,t) = sum(n, Report_Electricity_price_nodal(it,n,t)) / 128
;
*$offtext                                                

execute_unload "Check_CCS.gdx"
;
*Loop End
)
;
execute_unload "Result_DACCS_100_Mt_2h_ACDC_Additional_no_Res_Limit.gdx";
*Result_No_CCS
*Result_CCS_100_Mt.gdx
