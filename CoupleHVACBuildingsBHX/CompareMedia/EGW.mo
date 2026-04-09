within CoupleHVACBuildingsBHX.CompareMedia;
model EGW

  extends HVACLib.Fundamentals.Icons.Models.Other.ExecutableExample;

  constant Real volumefraction = 0.2 "Volume raction of antifreeze in water";
  constant Modelica.Units.SI.Temperature temperature=273.15;
  Modelica.Units.SI.Temperature T_var(start=temperature) "Constant temperature for property calculation";

  constant Real massFraction = volumefraction*rho_EGW / (volumefraction*rho_EGW + (1-volumefraction)*rho_water);

  // Buildings medium

  package Medium_B = Buildings.Media.Antifreeze.EthyleneGlycolWater(property_T=temperature, X_a=massFraction);
  Modelica.Units.SI.SpecificHeatCapacity cp_B=Medium_B.specificHeatCapacityCp(Medium_B.setState_pT(Medium_B.p_default,
      temperature));
  Modelica.Units.SI.Density rho_B=Medium_B.density(Medium_B.setState_pT(Medium_B.p_default, T_var));
  Modelica.Units.SI.DynamicViscosity eta_B=Medium_B.dynamicViscosity(Medium_B.setState_pT(Medium_B.p_default,
      T_var));
  Modelica.Units.SI.ThermalConductivity lambda_B=Medium_B.thermalConductivity(Medium_B.setState_pT(Medium_B.p_default,
      T_var));
  Modelica.Units.SI.MolarMass MM_B=Medium_B.molarMass(Medium_B.setState_pT(Medium_B.p_default, temperature));
  Modelica.Units.SI.VelocityOfSound a_B=Medium_B.velocityOfSound(Medium_B.setState_pT(Medium_B.p_default, T_var));

  package PureEGW = Buildings.Media.Antifreeze.EthyleneGlycolWater(property_T=temperature, X_a=1);
  constant Modelica.Units.SI.Density rho_EGW=PureEGW.density(PureEGW.setState_pT(PureEGW.p_default, temperature));

  package PureWater = Buildings.Media.Antifreeze.EthyleneGlycolWater(property_T=temperature, X_a=0);
  constant Modelica.Units.SI.Density rho_water=PureWater.density(PureWater.setState_pT(PureWater.p_default, temperature));

  // HVAC medium original

  package Medium_H_orig = HVACLib.Fundamentals.Media.Liquids.Antifreeze.EGW20ConstProp0degC;
  Modelica.Units.SI.SpecificHeatCapacity cp_H_orig=Medium_H_orig.specificHeatCapacityCp(Medium_H_orig.setState_pT(
      Medium_H_orig.p_default, T_var));
  Modelica.Units.SI.Density rho_H_orig=Medium_H_orig.density(Medium_H_orig.setState_pT(Medium_H_orig.p_default,
      T_var));

  // HVAC medium adapted

  package Medium_H_adapt = Buildings.Media.Antifreeze.EthyleneGlycolWater(property_T=temperature, X_a=massFraction);
  Modelica.Units.SI.SpecificHeatCapacity cp_H_adapt=Medium_H_adapt.specificHeatCapacityCp(Medium_H_adapt.setState_pT(
      Medium_H_adapt.p_default, T_var));
  Modelica.Units.SI.Density rho_H_adapt=Medium_H_adapt.density(Medium_H_adapt.setState_pT(Medium_H_adapt.p_default,
      temperature));
  Modelica.Units.SI.DynamicViscosity eta_H_adapt=Medium_H_adapt.dynamicViscosity(Medium_H_adapt.setState_pT(
      Medium_H_adapt.p_default, T_var));
  Modelica.Units.SI.ThermalConductivity lambda_H_adapt=Medium_H_adapt.thermalConductivity(Medium_H_adapt.setState_pT(
      Medium_H_adapt.p_default, temperature));
  Modelica.Units.SI.MolarMass MM_H_adapt=Medium_H_adapt.molarMass(Medium_H_adapt.setState_pT(Medium_H_adapt.p_default,
      temperature));
  Modelica.Units.SI.VelocityOfSound a_H_adapt=Medium_H_adapt.velocityOfSound(Medium_H_adapt.setState_pT(Medium_H_adapt.p_default,
      T_var));
equation
der(T_var) = 0.1;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(coordinateSystem(preserveAspectRatio=false)),
    experiment(StopTime=10, __Dymola_Algorithm="Dassl"));
end EGW;
