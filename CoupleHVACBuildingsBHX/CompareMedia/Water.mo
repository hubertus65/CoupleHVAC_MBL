within CoupleHVACBuildingsBHX.CompareMedia;
model Water

  extends HVACLib.Fundamentals.Icons.Models.Other.ExecutableExample;

  Modelica.Units.SI.Temperature temperature=ramp.y "Temperature for property calculation";

  // Buildings medium

  package Medium_B = Buildings.Media.Water;
  Modelica.Units.SI.SpecificHeatCapacity cp_B=Medium_B.specificHeatCapacityCp(Medium_B.setState_pT(Medium_B.p_default,
      temperature));
  Modelica.Units.SI.Density rho_B=Medium_B.density(Medium_B.setState_pT(Medium_B.p_default, temperature));
  Modelica.Units.SI.DynamicViscosity eta_B=Medium_B.dynamicViscosity(Medium_B.setState_pT(Medium_B.p_default,
      temperature));
  Modelica.Units.SI.ThermalConductivity lambda_B=Medium_B.thermalConductivity(Medium_B.setState_pT(Medium_B.p_default,
      temperature));
  Modelica.Units.SI.MolarMass MM_B=Medium_B.molarMass(Medium_B.setState_pT(Medium_B.p_default, temperature));
  Modelica.Units.SI.VelocityOfSound a_B=Medium_B.velocityOfSound(Medium_B.setState_pT(Medium_B.p_default, temperature));

  // HVAC medium original

  package Medium_H_orig = HVACLib.Fundamentals.Media.Liquids.StandardWaterOnePhase;

  Modelica.Units.SI.SpecificHeatCapacity cp_H_orig=Medium_H_orig.specificHeatCapacityCp(Medium_H_orig.setState_pT(
      Medium_H_orig.p_default, temperature));
  Modelica.Units.SI.Density rho_H_orig=Medium_H_orig.density(Medium_H_orig.setState_pT(Medium_H_orig.p_default,
      temperature));

  Modelica.Blocks.Sources.Ramp ramp(
    height=50,
    duration=10,
    offset=273.15 + 10,
    startTime=5) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(coordinateSystem(preserveAspectRatio=false)),
    experiment(StopTime=10, __Dymola_Algorithm="Dassl"));
end Water;
