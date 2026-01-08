within HVACUseCases;

model ConventionalHeatingSystem
  extends .HVACLib.Fundamentals.Icons.Models.Other.ExecutableExample;
  .HVACLib.Components.Heater.Boiler boiler(
    isFuelPower=false,
    P_nominal(displayUnit="kW") = 40000,
    redeclare model EfficiencyCharacteristic =
        .HVACLib.Components.Heater.Utilities.Characteristics.Efficiency.EfficiencyCharacteristicConstant
        (                                                                                                eta_const=0.95),
    selfControlMode=true,
    use_T_target_fixed=false,
    useExternalOnOffSwitch=true,
    T_start=333.15) annotation (Placement(transformation(
        extent={{-18,-18},{18,18}},
        rotation=90,
        origin={-116,-24})));

  .HVACLib.Basics.FileReader.FileReader ambientTemperature_degC(
    inputDataPath=weatherResourcesDirectory + "//Example//",
    inputFileName="AirTemperature.txt",
    smoothness=.Modelica.Blocks.Types.Smoothness.LinearSegments) annotation (Placement(transformation(extent={{190,-40},{170,-20}})));
  .Modelica.Blocks.Sources.Constant boilerOutletTemperature(k=70 + 273.15) annotation (Placement(transformation(extent={{140,-76},{120,-56}})));
  .Modelica.Blocks.Logical.LessThreshold lessThreshold(threshold=25)          annotation (Placement(transformation(extent={{160,-40},{140,-20}})));
  .Modelica.Blocks.Logical.Timer timer annotation (Placement(transformation(extent={{132,-40},{112,-20}})));
  .Modelica.Blocks.Logical.GreaterThreshold greaterThreshold(threshold=60*60) "60 minutes" annotation (Placement(transformation(extent={{104,-40},{84,-20}})));
  .HVACLib.Components.Junctions.FlowSplit flowSplit(specifySplitRatio=true, use_splitRatio_fixed=false)
                                           annotation (Placement(transformation(extent={{-82,48},{-66,68}})));
  .HVACLib.Components.ThermalLoads.SimpleLoadHeating consumer(use_T_secondary_fixed=false) annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=270,
        origin={28,40})));
  .HVACLib.Basics.FileReader.FileReader heatDemand(
    inputDataPath=resourcesDirectory + "//InputData//Examples//",
    inputFileName="HeatSystem1_EFH_1984.txt",
    smoothness=.Modelica.Blocks.Types.Smoothness.LinearSegments) annotation (Placement(transformation(extent={{140,44},{120,64}})));
  .Modelica.Blocks.Sources.Constant temperatureSecondary(each k=20 + 273.15) annotation (Placement(transformation(extent={{140,4},{120,24}})));
  .HVACLib.Components.Turbomachines.SimplePump simplePump(flowChoice=.HVACLib.Components.Turbomachines.Utilities.SimpleFlowChoice.massFlowRate,
    m_flow_fixed=0.1,                                                                                                                 redeclare
      model                                                                                                                                           PowerCharacteristic =
        .HVACLib.Components.Turbomachines.Utilities.Characteristics.Power.PowerCharacteristicConstant
        (                                                                                                                                                                                                        isHydraulicPower=false, P_nominal=300)) annotation (Placement(transformation(extent={{-80,-70},{-100,-50}})));
  .HVACLib.Components.Junctions.FlowJoin flowJoin annotation (Placement(transformation(extent={{-54,-70},{-70,-50}})));
  .Modelica.Blocks.Sources.Constant targetStorageTemperature(k=60 + 273.15) annotation (Placement(transformation(extent={{160,82},{140,102}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T sensorLiquid_T(celsius=true) annotation (Placement(transformation(extent={{-108,56},{-96,72}})));
  .HVACLib.Components.ThermalStorages.MonovalentHotWaterStorage heatStore(
    redeclare record GeometryData =
        .HVACLib.Components.ThermalStorages.Utilities.Geometries.MonovalentTankGeometryCylindric
        (                                                                                                                    V_storage(displayUnit="l") = 0.5, V_HX(displayUnit="l") = 0.03),
    Q_flow_continuous(displayUnit="kW") = 10000,
    V_flow_tap_continuous=0.00016666666666667,
    V_flow_supply_continuous=0.0005,
    T_fresh_nominal=283.15,
    T_tap_nominal=318.15,
    T_supply_nominal=343.15)                                     annotation (Placement(transformation(extent={{-18,-10},{-48,38}})));
  .HVACLib.Components.Boundaries.Source freshWaterSource(T_fixed=283.15, boundaryType=.HVACLib.Components.Boundaries.Utilities.BoundaryType.free)
    annotation (Placement(transformation(extent={{-120,-120},{-100,-100}})));
  .HVACLib.Components.Boundaries.Sink waterSink annotation (Placement(transformation(extent={{-178,88},{-198,108}})));
  .HVACLib.Components.Turbomachines.IdealFlowGenerator idealFlowGenerator(
    generatesFlowInClosedLoop=false,
    flowChoice=1,
    use_m_flow_fixed=false) annotation (Placement(transformation(extent={{-116,108},{-136,88}})));
  .HVACLib.Basics.FileReader.FileReader domesticHotWaterDemand(
    inputDataPath=resourcesDirectory + "//InputData//Examples//",
    inputFileName="HeatSystem1_DomesticHotWater.txt",
    smoothness=.Modelica.Blocks.Types.Smoothness.LinearSegments) "Mass flow rate of domestinc hot water demand" annotation (Placement(transformation(extent={{-160,64},{-140,84}})));
  .HVACLib.Components.Boundaries.Thermal.Temperature roomTemperature[heatStore.geometryData.n](each use_T_fixed=false) annotation (Placement(transformation(extent={{10,4},{-10,24}})));
  .HVACLib.Components.Controllers.Controller controller(
    k=1e-2,
    Ti=10,
    yMax=1,
    yMin=0,
    initType=.Modelica.Blocks.Types.Init.InitialOutput,
    y_start=0.2) annotation (Placement(transformation(extent={{120,82},{100,102}})));
  inner .HVACLib.Basics.Globals globals(T_amb=ambientTemperature_degC.y[1] + 273.15) annotation (Placement(transformation(extent={{-218,116},{-198,136}})));
  //inner .HVACLib.Basics.EnergyStatisticsModel.EnergyStats energyStats annotation (
  //  Placement(visible = true, transformation(origin = {-178, 126}, extent = {{-10, -10}, {10, 10}}, rotation = 0)));
    inner .HVACAddOn.EnergyStats energyStats(Esample = 3600.0) annotation(Placement(transformation(extent = {{-178.0,116.0},{-158.0,136.0}},origin = {0.0,0.0},rotation = 0.0)));
equation
  connect(boilerOutletTemperature.y, boiler.T_target_input) annotation (Line(points={{119,-66},{102,-66},{102,-134},{-160,-134},{-160,-9.6},{-135.8,-9.6}},
                                                                                                                               color={0,0,127},
      pattern=LinePattern.Dash));
  connect(ambientTemperature_degC.y[1], lessThreshold.u) annotation (Line(points={{169,-30},{162,-30}}, color={0,0,127}));
  connect(lessThreshold.y, timer.u) annotation (Line(points={{139,-30},{134,-30}},   color={255,0,255}));
  connect(timer.y, greaterThreshold.u) annotation (Line(points={{111,-30},{106,-30}}, color={0,0,127}));
  connect(flowSplit.flowPort_out_b, consumer.flowPort_in) annotation (Line(
      points={{-72,66},{-72,90},{28,90},{28,50}},
      color={37,83,157},
      thickness=0.5));
  connect(consumer.Q_flow_demand, heatDemand.y[1]) annotation (Line(points={{40,45},{40,44},{96,44},{96,54},{119,54}},     color={0,0,127},
      pattern=LinePattern.Dash));
  connect(consumer.T_secondary_input, temperatureSecondary.y) annotation (Line(points={{40,35},{96,35},{96,14},{119,14}},    color={0,0,127},
      pattern=LinePattern.Dash));
  connect(boiler.flowPort_in, simplePump.flowPort_out) annotation (Line(
      points={{-116,-42},{-116,-60},{-100,-60}},
      color={37,83,157},
      thickness=0.5));
  connect(simplePump.flowPort_in, flowJoin.flowPort_out) annotation (Line(
      points={{-80,-60},{-68.2,-60}},
      color={37,83,157},
      thickness=0.5));
  connect(consumer.flowPort_out, flowJoin.flowPort_in_a) annotation (Line(
      points={{28,30},{28,-90},{-60,-90},{-60,-68}},
      color={37,83,157},
      thickness=0.5));
  connect(boiler.flowPort_out, sensorLiquid_T.flowPort_in) annotation (Line(
      points={{-116,-6},{-116,58},{-108,58}},
      color={37,83,157},
      thickness=0.5));
  connect(sensorLiquid_T.flowPort_out, flowSplit.flowPort_in) annotation (Line(
      points={{-96.2,58},{-80,58}},
      color={37,83,157},
      thickness=0.5));
  connect(heatStore.flowPort_out_HX, flowJoin.flowPort_in_b) annotation (Line(
      points={{-48,2},{-60,2},{-60,-52}},
      color={37,83,157},
      thickness=0.5));
  connect(freshWaterSource.flowPort_out, heatStore.flowPort_in) annotation (Line(
      points={{-100,-110},{-33,-110},{-33,-10}},
      color={37,83,157},
      thickness=0.5));
  connect(waterSink.flowPort_in, idealFlowGenerator.flowPort_out) annotation (Line(
      points={{-178,98},{-136,98}},
      color={37,83,157},
      thickness=0.5));
  connect(idealFlowGenerator.flowPort_in, heatStore.flowPort_out) annotation (Line(
      points={{-116,98},{-33,98},{-33,38}},
      color={37,83,157},
      thickness=0.5));
  connect(domesticHotWaterDemand.y[1], idealFlowGenerator.m_flow_input) annotation (Line(points={{-139,74},{-122,74},{-122,86}},
                                                                                                                               color={0,0,127}));
  connect(roomTemperature.heatPort, heatStore.heatPort_ambient) annotation (Line(points={{-10,14},{-18,14}},
                                                                                                           color={163,28,3}));
  connect(flowSplit.flowPort_out_a, heatStore.flowPort_in_HX) annotation (Line(
      points={{-72,50},{-72,11},{-48,11}},
      color={37,83,157},
      thickness=0.5));

  for i in 1:heatStore.geometryData.n loop
    connect(roomTemperature[i].T_input, temperatureSecondary.y) annotation (Line(points={{12,14},{119,14}},                   color={0,0,127},
        pattern=LinePattern.Dash));
  end for;



  connect(controller.y, flowSplit.splitRatio) annotation (Line(points={{99,91.8},{-14,91.8},{-14,58},{-65,58}},
                                                                                                              color={0,0,127},
      pattern=LinePattern.Dash));
  connect(controller.u_m, heatStore.T_top) annotation (Line(points={{110,80},{110,70},{0,70},{0,32},{-16.5,32}},
                                                                                                 color={0,0,127},
      pattern=LinePattern.Dash));
  connect(controller.u_s, targetStorageTemperature.y) annotation (Line(points={{122,92},{139,92}},  color={0,0,127}));
  connect(boiler.onOffSwitch, greaterThreshold.y) annotation (Line(
      points={{-135.8,-34.8},{-150,-34.8},{-150,-128},{64,-128},{64,-30},{83,-30}},
      color={255,0,255},
      pattern=LinePattern.Dash));
  annotation (
    Icon(coordinateSystem(preserveAspectRatio = false, extent = {{-100, -100}, {100, 100}})),
    Diagram(coordinateSystem(preserveAspectRatio = false, extent = {{-220, -140}, {200, 140}}), graphics={  Rectangle(origin = {-9, 0}, rotation = 180, lineColor = {255, 153, 0}, fillColor = {255, 255, 255}, fillPattern = FillPattern.Solid, lineThickness = 0.5, extent = {{-211, 140}, {211, -140}}), Rectangle(origin = {125, 21}, rotation = 180, lineColor = {175, 175, 175}, fillColor = {241, 241, 241}, pattern = LinePattern.None, fillPattern = FillPattern.Solid, extent = {{-71, 109}, {71, -109}}),
        Bitmap(extent={{88,110},{170,134}}, fileName=
              "modelica://HVACLib/Resources/Images/text/Systems/ConventionalHeatingSystem.png")}),
    experiment(StopTime = 2592000, __Dymola_Algorithm = "Dassl"));
end ConventionalHeatingSystem;
