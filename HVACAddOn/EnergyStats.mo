within HVACAddOn;

model EnergyStats
  extends .HVACLib.Fundamentals.Icons.Models.EnergyStatistics.EnergyStats;

  /* ______ Calculation of primary energy and CO2 emission for gas ______ */

  parameter Real PEF_gas = 1.1 "Primary Energy Factor of natural gas acc. to [2]"
  annotation (Dialog(group="Natural Gas"));

  parameter Real CO2_EF_gas(unit="kg/J") = 55.9e3 / 1e12 "Carbon dioxide emission factor of natural gas acc. to [1]"
  annotation (Dialog(group="Natural Gas"));

  parameter Real price_gas = 0.0934 "Price per kWh natural gas"
  annotation (Dialog(group="Natural Gas"));

  .Modelica.Units.SI.Energy primaryEnergyConsumptionByGas = PEF_gas * sumFuelPort_consumed.Q_gas "Primary energy consumption due to consumed natural gas";
  .Modelica.Units.SI.Mass primaryCO2EmissionByGas = CO2_EF_gas * sumFuelPort_consumed.Q_gas "CO2 emissions due to consumed natural gas";
  Real costsByGas(unit="1") = price_gas * 1e-3 / 3600 * sumFuelPort_consumed.Q_gas "Costs due to consumed natural gas";

  /* ______ Calculation of primary energy and CO2 emission for oil ______ */

  parameter Real PEF_oil = 1.1 "Primary Energy Factor of heating oil acc. to [2]"
  annotation (Dialog(group="Heating Oil"));

  parameter Real CO2_EF_oil(unit="kg/J") = 74e3 / 1e12 "Carbon dioxide emission factor of heating oil acc. to [1]"
  annotation (Dialog(group="Heating Oil"));

  parameter Real price_oil = 0.061 "Price per kWh heating oil"
  annotation (Dialog(group="Heating Oil"));

  .Modelica.Units.SI.Energy primaryEnergyConsumptionByOil = PEF_oil * sumFuelPort_consumed.Q_oil "Primary energy consumption due to consumed oil";
  .Modelica.Units.SI.Mass primaryCO2EmissionByOil = CO2_EF_oil * sumFuelPort_consumed.Q_oil "CO2 emissions due to consumed heating oil";
  Real costsByOil(unit="1") = price_oil * 1e-3 / 3600 * sumFuelPort_consumed.Q_oil "Costs due to consumed heating oil";


  /* ______ Calculation of primary energy and CO2 emission for electricity ______ */

  parameter Real PEF_el = 1.8 "Primary Energy Factor of electricity mix"
  annotation (Dialog(group="Electricity"));

  parameter Real CO2_EF_el(unit="kg/J") = 0.434 * 1e-3 / 3600 "Carbon dioxide emission factor of electricity mix"
  annotation (Dialog(group="Electricity"));

  parameter Real price_el = 0.294 "Price per kWh electrical current"
  annotation (Dialog(group="Electricity"));

  .Modelica.Units.SI.Energy primaryEnergyConsumptionByElectricity = PEF_el * sumElectricsPort_consumed.E_el "Primary energy consumption by consumed electrical current";
  .Modelica.Units.SI.Mass primaryCO2EmissionByElectricity = CO2_EF_el * sumElectricsPort_consumed.E_el "CO2 emissions due to consumed electrical current";
  Real costsByElectricity(unit="1") = price_el * 1e-3 / 3600 * sumElectricsPort_consumed.E_el "Costs due to consumed electrical current";

  /* ______ Calculation of hourly sampled Energy ______ */

  parameter Real Esample = 3600.0 "Intervall time for energy usage chunks. Default: 1 hour";

  discrete .Modelica.Units.SI.Energy E_el_consumed_last_sample(start = 0.0) "Electricity consumption for previous intervall" annotation(HideResult); 
  discrete .Modelica.Units.SI.Energy E_el_consumed_kW_chunk(start = 0.0) "Electricity consumption for previous interval in kWh"; 
  discrete .Modelica.Units.SI.Energy E_el_produced_last_sample(start = 0.0) "Electricity production for previous interval" annotation(HideResult); 
  discrete .Modelica.Units.SI.Energy E_el_produced_kW_chunk(start = 0.0) "Electricity production for previous interval in kWh"; 
  
  discrete .Modelica.Units.SI.Energy Q_heating_consumed_last_sample(start = 0.0) "Heating consumption for previous intervall" annotation(HideResult); 
  discrete .Modelica.Units.SI.Energy Q_heating_consumed_kW_chunk(start = 0.0) "Heating consumption for previous interval in kWh"; 
  discrete .Modelica.Units.SI.Energy Q_heating_produced_last_sample(start = 0.0) "Heating production for previous interval" annotation(HideResult); 
  discrete .Modelica.Units.SI.Energy Q_heating_produced_kW_chunk(start = 0.0) "Heating production for previous interval in kWh"; 

  discrete .Modelica.Units.SI.Energy Q_cooling_consumed_last_sample(start = 0.0) "Cooling consumption for previous intervall" annotation(HideResult); 
  discrete .Modelica.Units.SI.Energy Q_cooling_consumed_kW_chunk(start = 0.0) "Cooling consumption for previous interval in kWh"; 
  discrete .Modelica.Units.SI.Energy Q_cooling_produced_last_sample(start = 0.0) "Cooling production for previous interval" annotation(HideResult); 
  discrete .Modelica.Units.SI.Energy Q_cooling_produced_kW_chunk(start = 0.0) "Cooling production for previous interval in kWh"; 
  /* 
  [1]: "CO2-Emissionsfaktoren für fossile Brennstoffe", Climate Change 27/2016, Umwelt Bundesamt.
  [2]: https://gammel.de/de/lexikon/Primaerenergiefaktor/5135 
  */

  .HVACLib.Basics.EnergyStatisticsModel.Utilities.Summary summary(
    P_el_consumed=sumElectricsPort_consumed.P_el,
    E_el_consumed=sumElectricsPort_consumed.E_el,
    P_el_produced=sumElectricsPort_produced.P_el,
    E_el_produced=sumElectricsPort_produced.E_el,
    Q_flow_heating_consumed=sumHeatPort_consumed.Q_flow,
    Q_heating_consumed=sumHeatPort_consumed.Q,
    Q_flow_heating_produced=sumHeatPort_produced.Q_flow,
    Q_heating_produced=sumHeatPort_produced.Q,
    Q_flow_heating_demand=sumHeatPort_demand.Q_flow,
    Q_heating_demand=sumHeatPort_demand.Q,
    Q_flow_cooling_consumed=sumColdPort_consumed.Q_flow,
    Q_cooling_consumed=sumColdPort_consumed.Q,
    Q_flow_cooling_produced=sumColdPort_produced.Q_flow,
    Q_cooling_produced=sumColdPort_produced.Q,
    Q_flow_cooling_demand=sumColdPort_demand.Q_flow,
    Q_cooling_demand=sumColdPort_demand.Q,
    Q_flow_gas_consumed=sumFuelPort_consumed.Q_flow_gas,
    Q_gas_consumed=sumFuelPort_consumed.Q_gas,
    Q_flow_oil_consumed=sumFuelPort_consumed.Q_flow_oil,
    Q_oil_consumed=sumFuelPort_consumed.Q_oil)
    annotation (Placement(transformation(extent={{80,-100},{100,-80}})));


  /* _____________ Interfaces _____________ */

  .HVACLib.Fundamentals.Interfaces.SumElectricsPort sumElectricsPort_consumed annotation(HideResult=true);
  .HVACLib.Fundamentals.Interfaces.SumElectricsPort sumElectricsPort_produced annotation(HideResult=true);
  .HVACLib.Fundamentals.Interfaces.SumHeatPort sumHeatPort_consumed annotation(HideResult=true);
  .HVACLib.Fundamentals.Interfaces.SumHeatPort sumHeatPort_produced annotation(HideResult=true);
  .HVACLib.Fundamentals.Interfaces.SumHeatPort sumHeatPort_demand annotation(HideResult=true);
  .HVACLib.Fundamentals.Interfaces.SumHeatPort sumColdPort_consumed annotation(HideResult=true);
  .HVACLib.Fundamentals.Interfaces.SumHeatPort sumColdPort_produced annotation(HideResult=true);
  .HVACLib.Fundamentals.Interfaces.SumHeatPort sumColdPort_demand annotation(HideResult=true);
  .HVACLib.Fundamentals.Interfaces.SumFuelPort sumFuelPort_consumed annotation(HideResult=true);


algorithm
/* Energy sampling as asked for */
when sample(Esample, Esample) then
  E_el_consumed_last_sample := summary.E_el_consumed;
  E_el_consumed_kW_chunk := .Modelica.Units.Conversions.to_kWh(summary.E_el_consumed - pre(E_el_consumed_last_sample)); 
  E_el_produced_last_sample := summary.E_el_produced;
  E_el_produced_kW_chunk := .Modelica.Units.Conversions.to_kWh(summary.E_el_produced- pre(E_el_produced_last_sample)); 

  Q_heating_consumed_last_sample := summary.Q_heating_consumed;
  Q_heating_consumed_kW_chunk := .Modelica.Units.Conversions.to_kWh(summary.Q_heating_consumed - pre(Q_heating_consumed_last_sample)); 
  Q_heating_produced_last_sample := summary.Q_heating_produced;
  Q_heating_produced_kW_chunk := .Modelica.Units.Conversions.to_kWh(summary.Q_heating_produced- pre(Q_heating_produced_last_sample)); 


  Q_cooling_consumed_last_sample := summary.Q_cooling_consumed;
  Q_cooling_consumed_kW_chunk := .Modelica.Units.Conversions.to_kWh(summary.Q_cooling_consumed - pre(Q_cooling_consumed_last_sample)); 
  Q_cooling_produced_last_sample := summary.Q_heating_produced;
  Q_cooling_produced_kW_chunk := .Modelica.Units.Conversions.to_kWh(summary.Q_cooling_produced- pre(Q_cooling_produced_last_sample)); 

end when;
equation
  /* Dummy potential variables to make connector balanced */
  sumElectricsPort_consumed.dummyPotential1 = 0;
  sumElectricsPort_consumed.dummyPotential2 = 0;
  sumElectricsPort_produced.dummyPotential1 = 0;
  sumElectricsPort_produced.dummyPotential2 = 0;

  sumHeatPort_consumed.dummyPotential1 = 0;
  sumHeatPort_consumed.dummyPotential2 = 0;
  sumHeatPort_produced.dummyPotential1 = 0;
  sumHeatPort_produced.dummyPotential2 = 0;
  sumHeatPort_demand.dummyPotential1 = 0;
  sumHeatPort_demand.dummyPotential2 = 0;

  sumColdPort_consumed.dummyPotential1 = 0;
  sumColdPort_consumed.dummyPotential2 = 0;
  sumColdPort_produced.dummyPotential1 = 0;
  sumColdPort_produced.dummyPotential2 = 0;
  sumColdPort_demand.dummyPotential1 = 0;
  sumColdPort_demand.dummyPotential2 = 0;

  sumFuelPort_consumed.dummyPotential1 = 0;
  sumFuelPort_consumed.dummyPotential2 = 0;
  sumFuelPort_consumed.dummyPotential3 = 0;
  sumFuelPort_consumed.dummyPotential4 = 0;

  annotation (defaultComponentName="energyStats", defaultComponentPrefixes="inner",
    Documentation(info="<html>
<p>This is an inner/outer energy statistics model. This model has been udated by Hubertus Tummescheit, MBI LLC, to include integrated energy statics in bins of a user-parameterized time, e.g. hourly if setting the parameter Esample to 3600.&nbsp;</p>
<p>For more information see <a href=\"modelica://HVACLib.Basics.EnergyStatisticsModel.Information\">HVACLib.Basics.EnergyStatisticsModel.Information</a>.</p>
<p><img src=\"modelica://HVACLib/Resources/Images/Copyright.png\"></p>
</html>"));

end EnergyStats;
