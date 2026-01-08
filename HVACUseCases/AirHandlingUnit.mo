within HVACUseCases;

model AirHandlingUnit
  extends .HVACLib.Fundamentals.Icons.Models.Other.ExecutableExample;
  inner .HVACLib.Basics.Globals globals(T_amb=ambientTemperature_degC.y[1] + 273.15)
    annotation (Placement(transformation(extent={{-292,190},{-272,210}})));
  .HVACLib.Components.Turbomachines.SimpleFan
                          returnFan(
    nParallel=2,
    dp_nom(displayUnit="Pa") = 1400,
    V_flow_nom=2.5,
    n_nom=2600,
    redeclare model PowerCharacteristic =
        .HVACLib.Components.Turbomachines.Utilities.Characteristics.Power.PowerCharacteristicPolynomial
        (                                                                                                                                 V_flow_nominal(each displayUnit="m3/h") = {0,1.7555555555556,2.5125,3.3083333333333,4.1819444444444}, P_nominal={0,5141,5250,4640,3067}),
    generatesFlowInClosedLoop=false,
    flowChoice=.HVACLib.Components.Turbomachines.Utilities.SimpleFlowChoice.massFlowRate,
    use_m_flow_fixed=false,
    use_V_flow_fixed=false) annotation (Placement(transformation(extent={{-50,114},{-70,134}})));
  .HVACLib.Components.Junctions.AirFlowSplit         airFlowJoin_ETA_EHA(specifySplitRatio=true, use_splitRatio_fixed=false)
                                                                                                      annotation (Placement(transformation(
        extent={{8,-10},{-8,10}},
        rotation=0,
        origin={-112,124})));
  .HVACLib.Components.Junctions.AirFlowJoin         airFlowJoin_ODA_ETA                                       annotation (Placement(transformation(
        extent={{-8,-10},{8,10}},
        rotation=0,
        origin={-112,40})));
  .HVACLib.Components.HeatExchangers.GenericAirLiquidHX preCoolingCoil(
    phi_start=50,
    humidityChoice=.HVACLib.Basics.Volumes.Utilities.HumidityChoice.relativeHumidity,
    V_liquid(displayUnit="l") = 0.016,
    T_start_air=288.15,
    T_start_liquid=288.15,
    redeclare replaceable package MediumLiquid =
        .HVACLib.Fundamentals.Media.Liquids.Antifreeze.EGW30ConstProp0degC,
    redeclare function effectiveness =
        .HVACLib.Components.HeatExchangers.Utilities.Effectiveness.Effectiveness_CrossflowOneUnmixed
        (                                                                                                                           mixedSide_a=false),
    V_flow_air_nominal(displayUnit="m3/h") = 2.7777777777778,
    V_flow_liquid_nominal(displayUnit="l/min") = 1.666666666666667e-05*(0.442*60),
    T_in_air_nominal=298.65,
    T_in_liquid_nominal=288.15,
    Q_flow_nominal=8480) annotation (Placement(transformation(extent={{-84,22},{-60,46}})));
  .HVACLib.Components.HeatExchangers.GenericAirLiquidHX reHeatingCoil(
    phi_start=98,
    humidityChoice=.HVACLib.Basics.Volumes.Utilities.HumidityChoice.relativeHumidity,
    V_liquid(displayUnit="l") = 0.028,
    T_start_air=288.15,
    T_start_liquid=288.15,
    redeclare replaceable package MediumLiquid =
        .HVACLib.Fundamentals.Media.Liquids.Antifreeze.EGW30ConstProp0degC,
    redeclare function effectiveness =
        .HVACLib.Components.HeatExchangers.Utilities.Effectiveness.Effectiveness_CrossflowOneUnmixed
        (                                                                                                                           mixedSide_a=false),
    V_flow_air_nominal(displayUnit="m3/h") = 2.7777777777778,
    V_flow_liquid_nominal(displayUnit="l/min") = 1.666666666666667e-05*(0.443*60),
    T_in_air_nominal=285.15,
    T_in_liquid_nominal=293.15,
    Q_flow_nominal=8500) annotation (Placement(transformation(extent={{40,22},{64,46}})));
  .HVACLib.Components.HeatPumps.AirAirHeatPump airConditioningUnit(
    nParallel=2,
    operationalMode=.HVACLib.Components.HeatPumps.Utilities.OperationalMode.variable,
    P_el_heating_nominal(displayUnit="kW") = 10280,
    Q_flow_heating_nominal(displayUnit="kW") = 44800,
    V_a=0.1,
    V_b=0.1,
    COPCalculation_heating=.HVACLib.Components.HeatPumps.Utilities.PerformanceCalculationChoice.carnotCOP,
    redeclare replaceable model QualityGrade_heating =
        .HVACLib.Components.HeatPumps.Utilities.QualityGrades.QualityGradeTableDataCarnot
        (                                                                                                                                elecricPowerTable=[0,248.15,253.15,258.15,266.15,280.15; 293.15,10280,10280,10280,10280,10280], heatFlowTable=[0,248.15,253.15,258.15,266.15,280.15; 293.15,28000,36500,42200,50400,44800]),
    T_source_in_heating_nominal(displayUnit="degC") = 280.15,
    T_sink_out_heating_nominal(displayUnit="degC") = 293.15,
    P_el_cooling_nominal(displayUnit="kW") = 10900,
    Q_flow_cooling_nominal(displayUnit="kW") = 44800,
    COPCalculation_cooling=.HVACLib.Components.HeatPumps.Utilities.PerformanceCalculationChoice.carnotCOP,
    redeclare replaceable model QualityGrade_cooling =
        .HVACLib.Components.HeatPumps.Utilities.QualityGrades.QualityGradeConstantNominalCarnot,
    T_source_in_cooling_nominal(displayUnit="degC") = 308.15,
    T_sink_out_cooling_nominal(displayUnit="degC") = 300.15,
    dT_condenser=45 - 16.9,
    dT_evaporator=23 - 6.5,
    internalDehumidification_a=true,
    ambientSide_b=true) annotation (Placement(transformation(extent={{-30,-8},{10,48}})));
  .HVACLib.Components.HeatExchangers.RotatingSorptionWheel sorptionWheel(
    use_n_fixed=false,
    V_flow_supply_partload=0.83333333333333,
    V_flow_supply_nominal=1.6666666666667,
    considerFlowDependency_temperature=true,
    temperatureEfficiency_cooling_nominal=80.0,
    humidityEfficiency_cooling_nominal=73.2,
    temperatureEfficiency_heating_nominal=80.3,
    humidityEfficiency_heating_nominal=83.9,
    temperatureEfficiency_cooling_partload=84.3,
    temperatureEfficiency_heating_partload=84.1) annotation (Placement(transformation(extent={{-160,64},{-200,104}})));
  .HVACLib.Components.Boundaries.AirSource airOutdoorSource(
    use_m_flow_fixed=true,
    use_V_flow_fixed=true,
    V_flow_fixed=18000/3600,
    use_T_fixed=false,
    T_fixed=258.15,
    degreeCelsius=true,
    humidityChoice=.HVACLib.Basics.Volumes.Utilities.HumidityChoice.relativeHumidity,
    use_Xi_fixed=true,
    use_phi_fixed=false,
    boundaryType=.HVACLib.Components.Boundaries.Utilities.BoundaryType.free) "Outside fresh air"
    annotation (Placement(transformation(extent={{-242,18},{-222,38}})));
  .HVACLib.Components.Boundaries.AirSink airOurdoorSink "Exaust air" annotation (Placement(transformation(extent={{-222,130},{-242,150}})));
  .HVACLib.Components.Turbomachines.IdealFlowGenerator         recirculationPump(
    redeclare package Medium =
        .HVACLib.Fundamentals.Media.Liquids.Antifreeze.EGW30ConstProp0degC,
    T_start=288.15,
    flowChoice=1,
    use_m_flow_fixed=false,
    use_V_flow_fixed=true)                                                                                                                                                                            annotation (Placement(transformation(extent={{-10,10},{10,-10}},
        rotation=270,
        origin={-90,2})));
  .HVACLib.Components.Turbomachines.SimpleFan supplyFan(
    nParallel=2,
    dp_nom(displayUnit="Pa") = 1400,
    V_flow_nom=2.5,
    n_nom=2600,
    redeclare model PowerCharacteristic =
        .HVACLib.Components.Turbomachines.Utilities.Characteristics.Power.PowerCharacteristicPolynomial
        (                                                                                                                         V_flow_nominal(each displayUnit="m3/h") = {0,1.7555555555556,2.5125,3.3083333333333,4.1819444444444}, P_nominal={0,5141,5250,4640,3067}),
    generatesFlowInClosedLoop=false,
    flowChoice=.HVACLib.Components.Turbomachines.Utilities.SimpleFlowChoice.massFlowRate,
    use_m_flow_fixed=false,
    use_V_flow_fixed=false) annotation (Placement(transformation(extent={{78,30},{98,50}})));
  .Modelica.Blocks.Sources.Constant speed(k=20) annotation (Placement(transformation(extent={{-208,-92},{-188,-72}})));
  .Modelica.Blocks.Sources.Constant volumeFlowRate(k=0.8*9000/3600) annotation (Placement(transformation(extent={{-264,
            -144},{-244,-124}})));
  .Modelica.Blocks.Sources.Constant coolingFlow(k=0.443) annotation (Placement(transformation(extent={{-200,-162},{-180,-142}})));
  .Modelica.Blocks.Sources.BooleanConstant heatingMode(k=true) annotation (Placement(transformation(extent={{-168,-182},{-148,-162}})));
  .HVACLib.Basics.FileReader.FileReader ambientTemperature_degC(
    inputDataPath=weatherResourcesDirectory + "//Example//",
    inputFileName="AirTemperature.txt",
    smoothness=.Modelica.Blocks.Types.Smoothness.LinearSegments,
    timeEvents=.Modelica.Blocks.Types.TimeEvents.AtDiscontinuities)
                                                                annotation (Placement(transformation(extent={{-226,-80},{-246,-60}})));
  .HVACLib.Basics.FileReader.FileReader ambientHumidity_rel(
    inputDataPath=weatherResourcesDirectory + "//Example//",
    inputFileName="RelativeHumidity.txt",
    smoothness=.Modelica.Blocks.Types.Smoothness.LinearSegments,
    timeEvents=.Modelica.Blocks.Types.TimeEvents.AtDiscontinuities) annotation (Placement(transformation(extent={{-284,-80},{-264,-60}})));
  .Modelica.Fluid.Vessels.ClosedVolume room(
    redeclare package Medium = .HVACLib.Fundamentals.Media.Gases.MoistAir,
    energyDynamics=.Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=.Modelica.Fluid.Types.Dynamics.FixedInitial,
    p_start=globals.p,
    T_start=292.15,
    X_start={0.0677592,1 - 0.0677592},
    use_portsData=false,
    use_HeatTransfer=true,
    V=1000,
    nPorts=4) annotation (Placement(transformation(extent={{192,102},{172,122}})));
  .HVACLib.Basics.Adapter.HVAC_to_MSL_air         hVAC_to_MSL_air(setPressure=false) annotation (Placement(transformation(extent={{120,34},{140,46}})));
  .HVACLib.Basics.Adapter.MSL_to_HVAC_air         mSL_to_HVAC_air annotation (Placement(transformation(extent={{140,118},{120,130}})));
  .Modelica.Thermal.HeatTransfer.Components.ThermalConductor wall(G=2*(20*3*4 + 20*20)) "Dummy wall with 20mx3m walls plus ceiling 20mx20m and U-value of 2W/m2K (brick)" annotation (Placement(transformation(extent={{220,102},{200,122}})));
  .Modelica.Fluid.Valves.ValveLinear pressureCompensation(
    redeclare package Medium = .HVACLib.Fundamentals.Media.Gases.MoistAir,
    dp_nominal(displayUnit="Pa") = 20,
    m_flow_nominal=0.03) annotation (Placement(transformation(extent={{196,36},{216,56}})));
  .Modelica.Fluid.Sources.Boundary_pT   ambientBoundary(
    redeclare package Medium = .HVACLib.Fundamentals.Media.Gases.MoistAir,
    use_T_in=true,
    p=globals.p,
    nPorts=1) annotation (Placement(transformation(extent={{244,36},{224,56}})));
  .Modelica.Blocks.Sources.Constant opening(k=1) annotation (Placement(transformation(extent={{244,70},{224,90}})));
  .HVACLib.Components.Boundaries.Thermal.Temperature temperature(use_T_fixed=false, degreeCelsius=true) annotation (Placement(transformation(extent={{248,102},{228,122}})));
  .HVACLib.Components.Controllers.Controller controller(
    k=10,
    Ti=100,
    yMax=2*12e3,
    yMin=0,
    initType=.Modelica.Blocks.Types.Init.InitialOutput,
    y_start=10e3,
    useConstantSetPoint=true,
    u_s_const=23 + 273.15)
                 annotation (Placement(transformation(extent={{-240,-180},{-220,-160}})));
  .HVACLib.Components.Sensors.Air.SensorAir_T returnTemperature annotation (Placement(transformation(extent={{106,122},{94,138}})));
  .Modelica.Fluid.Sources.MassFlowSource_T internalMoistureSource(
    redeclare package Medium = .HVACLib.Fundamentals.Media.Gases.MoistAir,
    m_flow=0.002,
    T=296.15,
    X={0.999,1 - 0.999},
    nPorts=1) annotation (Placement(transformation(extent={{244,-4},{224,16}})));
  .HVACLib.Components.Controllers.Controller controllerHumidity(
    controllerType=.HVACLib.Components.Controllers.Utilities.ControllerType.I,
    k=0.01,
    Ti=10,
    yMax=1,
    yMin=0,
    initType=.Modelica.Blocks.Types.Init.InitialOutput,
    y_start=0.5,
    useConstantSetPoint=true,
    u_s_const=0.013)
                 annotation (Placement(transformation(extent={{-238,-110},{-218,-90}})));
  .HVACLib.Components.Sensors.Air.SensorAir_x returnHumiditySensor annotation (Placement(transformation(extent={{84,122},{72,138}})));
  inner .HVACLib.Basics.EnergyStatisticsModel.EnergyStats energyStats annotation (
    Placement(visible = true, transformation(origin = {-252, 200}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
  .Modelica.Blocks.Math.UnitConversions.From_degC from_degC
    annotation (Placement(transformation(extent={{274,40},{254,60}})));
  inner .Modelica.Fluid.System system annotation(
    Placement(transformation(origin = {262, 194}, extent = {{-10, -10}, {10, 10}})));
    inner .HVACUseCases.EnergyStats energyStats2(Esample = 1800.0) annotation(Placement(transformation(extent = {{-232,192},{-212,212}},origin = {0,0},rotation = 0)));
equation
  connect(reHeatingCoil.airFlowPort_in,airConditioningUnit. flowPort_out_a) annotation (Line(
      points={{40,40},{10,40}},
      color={66,136,22},
      thickness=0.5));
  connect(preCoolingCoil.airFlowPort_out,airConditioningUnit. flowPort_in_a) annotation (Line(
      points={{-60,40},{-30,40}},
      color={66,136,22},
      thickness=0.5));
  connect(airOutdoorSource.flowPort_out, sorptionWheel.flowPort_fresh) annotation (Line(
      points={{-222,28},{-210,28},{-210,74},{-200,74}},
      color={66,136,22},
      thickness=0.5));
  connect(airOurdoorSink.flowPort_in, sorptionWheel.flowPort_exhaust) annotation (Line(
      points={{-222,140},{-210,140},{-210,94},{-200,94}},
      color={66,136,22},
      thickness=0.5));
  connect(airFlowJoin_ETA_EHA.flowPort_in, returnFan.flowPort_out) annotation (Line(
      points={{-106,124},{-70,124}},
      color={66,136,22},
      thickness=0.5));
  connect(airFlowJoin_ETA_EHA.flowPort_out_a, airFlowJoin_ODA_ETA.flowPort_in_b) annotation (Line(
      points={{-114,116},{-114,48}},
      color={66,136,22},
      thickness=0.5));
  connect(sorptionWheel.flowPort_return, airFlowJoin_ETA_EHA.flowPort_out_b) annotation (Line(
      points={{-160,94},{-148,94},{-148,142},{-114,142},{-114,132}},
      color={66,136,22},
      thickness=0.5));
  connect(sorptionWheel.flowPort_supply, airFlowJoin_ODA_ETA.flowPort_in_a) annotation (Line(
      points={{-160,74},{-148,74},{-148,24},{-114,24},{-114,32}},
      color={66,136,22},
      thickness=0.5));
  connect(airFlowJoin_ODA_ETA.flowPort_out, preCoolingCoil.airFlowPort_in) annotation (Line(
      points={{-105.8,40},{-84,40}},
      color={66,136,22},
      thickness=0.5));
  connect(reHeatingCoil.airFlowPort_out, supplyFan.flowPort_in) annotation (Line(
      points={{64,40},{78,40}},
      color={66,136,22},
      thickness=0.5));
  connect(speed.y, sorptionWheel.n_rpm_input) annotation (Line(
      points={{-187,-82},{-168,-82},{-168,61.9999}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(volumeFlowRate.y, returnFan.m_flow_input) annotation (Line(
      points={{-243,-134},{-134,-134},{-134,146},{-56,146},{-56,136}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(volumeFlowRate.y, supplyFan.m_flow_input) annotation (Line(
      points={{-243,-134},{-134,-134},{-134,58},{84,58},{84,52}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(preCoolingCoil.flowPort_out, recirculationPump.flowPort_in) annotation (Line(
      points={{-84,28},{-90,28},{-90,12}},
      color={37,83,157},
      thickness=0.5));
  connect(recirculationPump.flowPort_out, reHeatingCoil.flowPort_in) annotation (Line(
      points={{-90,-8},{-90,-24},{70,-24},{70,28},{64,28}},
      color={37,83,157},
      thickness=0.5));
  connect(reHeatingCoil.flowPort_out, preCoolingCoil.flowPort_in) annotation (Line(
      points={{40,28},{32,28},{32,-20},{-54,-20},{-54,28},{-60,28}},
      color={37,83,157},
      thickness=0.5));
  connect(coolingFlow.y, recirculationPump.m_flow_input) annotation (Line(
      points={{-179,-152},{-134,-152},{-134,6},{-102,6}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(heatingMode.y, airConditioningUnit.heatingMode) annotation (Line(
      points={{-147,-172},{-42,-172},{-42,20},{-34,20}},
      color={255,0,255},
      pattern=LinePattern.Dash));
  connect(ambientTemperature_degC.y[1], airOutdoorSource.T_input) annotation (Line(
      points={{-247,-70},{-254,-70},{-254,28},{-244,28}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(ambientHumidity_rel.y[1], airOutdoorSource.phi_input) annotation (Line(
      points={{-263,-70},{-254,-70},{-254,40},{-237,40}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(mSL_to_HVAC_air.port_a, room.ports[1]) annotation (Line(points={{140,124},{162,124},{162,92},{180,92},{180,102},{183.5,102}}, color={0,127,255}));
  connect(hVAC_to_MSL_air.port_b, room.ports[2]) annotation (Line(points={{140,40},{162,40},{162,90},{182.5,90},{182.5,102}}, color={0,127,255}));
  connect(supplyFan.flowPort_out, hVAC_to_MSL_air.airFlowPort_in) annotation (Line(
      points={{98,40},{120,40}},
      color={66,136,22},
      thickness=0.5));
  connect(room.heatPort, wall.port_b) annotation (Line(points={{192,112},{200,112}}, color={191,0,0}));
  connect(room.ports[3], pressureCompensation.port_a) annotation (Line(points={{181.5,102},{184,102},{184,46},{196,46}}, color={0,127,255}));
  connect(pressureCompensation.port_b, ambientBoundary.ports[1]) annotation (Line(points={{216,46},{224,46}}, color={0,127,255}));
  connect(opening.y, pressureCompensation.opening) annotation (Line(points={{223,80},{206,80},{206,54}}, color={0,0,127}));
  connect(wall.port_a, temperature.heatPort) annotation (Line(points={{220,112},{228,112}}, color={191,0,0}));
  connect(ambientTemperature_degC.y[1], temperature.T_input) annotation (Line(
      points={{-247,-70},{-254,-70},{-254,158},{260,158},{260,112},{250,112}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(returnTemperature.signal, controller.u_m) annotation (Line(
      points={{100,139},{100,146},{-134,146},{-134,-190},{-230,-190},{-230,-182}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(controller.y, airConditioningUnit.P_el) annotation (Line(
      points={{-219,-170.2},{-208,-170.2},{-208,-134},{-134,-134},{-134,58},{24,58},{24,20},{12,20}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(internalMoistureSource.ports[1], room.ports[4]) annotation (Line(points={{224,6},{180.5,6},{180.5,102}}, color={0,127,255}));
  connect(mSL_to_HVAC_air.airFlowPort_out, returnTemperature.flowPort_in) annotation (Line(
      points={{120,124},{106,124}},
      color={66,136,22},
      thickness=0.5));
  connect(returnTemperature.flowPort_out, returnHumiditySensor.flowPort_in) annotation (Line(
      points={{94.2,124},{84,124}},
      color={66,136,22},
      thickness=0.5));
  connect(returnHumiditySensor.flowPort_out, returnFan.flowPort_in) annotation (Line(
      points={{72.2,124},{-50,124}},
      color={66,136,22},
      thickness=0.5));
  connect(controllerHumidity.u_m, returnHumiditySensor.signal) annotation (Line(
      points={{-228,-112},{-228,-134},{-134,-134},{-134,146},{78,146},{78,139}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(controllerHumidity.y, airFlowJoin_ETA_EHA.splitRatio) annotation (Line(
      points={{-217,-100.2},{-134,-100.2},{-134,124},{-121,124}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(ambientBoundary.T_in, from_degC.y) annotation (Line(points={{246,50},{253,50}}, color={0,0,127}));
  connect(ambientTemperature_degC.y[1], from_degC.u) annotation (Line(
      points={{-247,-70},{-254,-70},{-254,158},{288,158},{288,50},{276,50}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  annotation (
    Icon(coordinateSystem(preserveAspectRatio = false)),
    Diagram(coordinateSystem(preserveAspectRatio = false, extent = {{-300, -220}, {300, 220}}), graphics={  Rectangle(rotation = 180, lineColor = {255, 153, 0}, fillColor = {255, 255, 255}, fillPattern = FillPattern.Solid, lineThickness = 0.5, extent = {{-300, 220}, {300, -220}}), Rectangle(origin = {-199, -132}, rotation = 180, lineColor = {175, 175, 175}, fillColor = {241, 241, 241}, pattern = LinePattern.None, fillPattern = FillPattern.Solid, extent = {{-97, 76}, {97, -76}}),                                                                                                         Rectangle(origin = {213, 48}, rotation = 180, lineColor = {175, 175, 175}, fillColor = {230, 244, 255}, pattern = LinePattern.None, fillPattern = FillPattern.Solid, extent = {{-61, 94}, {61, -94}}),
                             Text(textColor = {95, 95, 95}, extent = {{108, 60}, {148, 48}}, textString = "Supply"), Text(textColor = {95, 95, 95}, extent = {{108, 114}, {148, 102}}, textString = "Return"),
        Bitmap(extent={{-246,-212},{-148,-188}}, fileName=
              "modelica://HVACLib/Resources/Images/text/Systems/ConventionalHeatingSystem.png"),

        Bitmap(extent={{152,-42},{274,0}}, fileName=
              "modelica://HVACLib/Resources/Images/text/Systems/AirHandlingUnit.png")}),
    experiment(
      StopTime=31536000,
      Interval=3600,
      Tolerance=1e-05,
      __Dymola_Algorithm="Sdirk34hw"));
end AirHandlingUnit;
