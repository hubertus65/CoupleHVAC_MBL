within HVACUseCases;

model SolarHeatPumpSystem
  extends .HVACLib.Fundamentals.Icons.Models.Other.ExecutableExample;
  .HVACLib.Components.ThermalStorages.BivalentHotWaterStorage heatStore(redeclare record GeometryData =
        .HVACLib.Components.ThermalStorages.Utilities.Geometries.BivalentTankGeometryCylindric (                                                                                              V_storage(displayUnit = "l") = 0.489, H_storage(displayUnit = "mm") = 1.87, V_HX_top(displayUnit = "l") = 0.027, V_HX_bot(displayUnit = "l") = 0.0132, A_HX_top = 5.1, H_HX_top_start(displayUnit = "mm") = 0.818, H_HX_top_end(displayUnit = "mm") = 1.571, A_HX_bot = 1.8, H_HX_bot_start(displayUnit = "mm") = 0.274, H_HX_bot_end(displayUnit = "mm") = 0.731, D_i(displayUnit = "mm") = 0.78), Q_flow_continuous(displayUnit = "kW") = 38300, V_flow_tap_continuous(displayUnit = "l/min") = 0.00026666666666667, V_flow_supply_continuous(displayUnit = "l/h") = 0.00125, T_fresh_nominal = 283.15, T_tap_nominal = 318.15, T_supply_nominal = 333.15, Q_flow_retaining = 1440/24) annotation (
    Placement(transformation(extent = {{-172, -52}, {-142, -4}})));
  .HVACLib.Components.HeatPumps.AirLiquidHeatPump airLiquidHeatPump(P_el_heating_nominal(displayUnit = "kW") = 15000, Q_flow_heating_nominal(displayUnit = "kW") = 45000, COPCalculation_heating = .HVACLib.Components.HeatPumps.Utilities.PerformanceCalculationChoice.carnotCOP, redeclare model
                                                                                                                                                                                                        QualityGrade_heating =
        .HVACLib.Components.HeatPumps.Utilities.QualityGrades.QualityGradeConstantNominalCarnot,                                                                                                                                                                                                        T_source_in_heating_nominal = 278.15, T_sink_out_heating_nominal = 318.15, ambientAirSide = true) annotation (
    Placement(transformation(extent = {{-16, -10}, {-46, 32}})));
  inner .HVACLib.Basics.Globals globals(T_amb = weather.T_amb_degC + 273.15) annotation (
    Placement(transformation(extent = {{-188, 114}, {-168, 134}})));
  .HVACLib.Components.Solar.ThermalCollector thermalCollector(n_parallel = 2, n_series = 2, A_unit = 1.04, redeclare package Medium =
        .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC,                                                                                                                              V_unit = 0.001) annotation (
    Placement(transformation(extent = {{-40, 92}, {-16, 116}})));
  .HVACLib.Components.Junctions.FlowSplit flowSplit(specifySplitRatio=true, use_splitRatio_fixed=false)
                                                   annotation (
    Placement(transformation(extent = {{-8, -10}, {8, 10}}, rotation = 180, origin = {-90, 26})));
  .HVACLib.Components.Junctions.FlowJoin flowJoin(switchPortsPosition=true)
                                                 annotation (
    Placement(transformation(extent={{-86,-12},{-102,-32}})));
  .HVACLib.Components.Turbomachines.SimplePump simplePump1(V_flow_fixed(displayUnit = "l/h") = 0.00125, V_flow_nom(displayUnit = "l/h") = 0.00125) annotation (
    Placement(transformation(extent = {{-56, -54}, {-36, -34}})));
  .HVACLib.Components.Controllers.Controller controller(Ti = 60, controllerType = .HVACLib.Components.Controllers.Utilities.ControllerType.PI, initType = .Modelica.Blocks.Types.Init.InitialOutput, k = 100, yMax = 10e3, yMin = 0.1, y_start = 0.1) annotation (
    Placement(transformation(extent = {{104, 72}, {84, 92}})));
  .Modelica.Blocks.Sources.Constant const(k = 45) annotation (
    Placement(transformation(extent = {{136, 72}, {116, 92}})));
  .Modelica.Blocks.Sources.RealExpression splitRatio(y = 0.8) annotation (
    Placement(transformation(extent = {{-128, 16}, {-108, 36}})));
  .HVACLib.Components.Turbomachines.SimplePump simplePump(redeclare package Medium =
        .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC,                                                                             flowChoice = .HVACLib.Components.Turbomachines.Utilities.SimpleFlowChoice.volumeFlowRate, use_m_flow_fixed = false, m_flow_fixed = 1/60, use_V_flow_fixed = false, V_flow_fixed(displayUnit = "l/min") = 0.00016666666666667, speedIsRelative = false, V_flow_nom(displayUnit = "m3/s") = 0.005) annotation (
    Placement(transformation(extent = {{-20, -94}, {-40, -74}})));
  .HVACLib.Components.Boundaries.Source source(flowChoice = 1, use_m_flow_fixed = false, V_flow_fixed(displayUnit = "l/min") = 0.00026666666666667, T_fixed = 283.15) annotation (
    Placement(transformation(extent = {{-10, -10}, {10, 10}}, rotation = 180, origin = {-140, -106})));
  .HVACLib.Components.Boundaries.Sink sink annotation (
    Placement(transformation(extent = {{-164, 8}, {-184, 28}})));
  inner .HVACLib.Basics.Weather.Models.Weather weather(useOfTimeTable_dataFileAmbientTemperature = true, enableConnector_longitude_in = false, enableConnector_latitude_in = false, enableConnector_Q_dir_in = false, useOfTimeTable_dataFileDirectSolarRadiation = true, useOfTimeTable_dataFileDiffuseSolarRadiation = true, useExtraterrestrialIrradianceAsLimit = true, irradianceLimit = 1000, enableSunPositionCalculation = true, T_amb_degC = 25, Q_dir = 500, Q_dif = 500, azimuth = 0, zenith = 0) annotation (
    Placement(transformation(extent = {{-164, 114}, {-144, 134}})));
  .HVACLib.Basics.FileReader.FileReader domesticHotWaterDemand(inputDataPath = .Modelica.Utilities.Files.loadResource("modelica://HVACLib//Resources//InputData//Examples//"), inputFileName = "HeatSystem1_DomesticHotWater.txt", smoothness = .Modelica.Blocks.Types.Smoothness.LinearSegments,
    timeEvents=.Modelica.Blocks.Types.TimeEvents.NoTimeEvents)                                                                                                                                                                                                         "Mass flow rate of domestinc hot water demand" annotation (
    Placement(transformation(extent = {{-94, -122}, {-114, -102}})));
  .Modelica.Blocks.Logical.Switch switch1 annotation (
    Placement(transformation(extent = {{90, -72}, {70, -52}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T sensorLiquid_T(celsius = true) annotation (
    Placement(transformation(extent = {{-4, 108}, {8, 124}})));
  .Modelica.Blocks.Sources.RealExpression T_tank_bottom(y = heatStore.summary.T_tank_n[2] - 273.15) annotation (
    Placement(transformation(extent = {{154, -98}, {174, -78}})));
  .Modelica.Blocks.Sources.Constant flow_on(k = 5e-3) annotation (
    Placement(transformation(extent = {{122, -38}, {102, -18}})));
  .Modelica.Blocks.Sources.Constant flow_off(k=0)         annotation (
    Placement(transformation(extent = {{122, -100}, {102, -80}})));
  .Modelica.Blocks.Logical.Hysteresis hysteresis(uLow = 0.5, uHigh = 5) annotation (
    Placement(transformation(extent = {{122, -72}, {102, -52}})));
  .Modelica.Blocks.Math.Add add(k2 = -1) annotation (
    Placement(transformation(extent = {{180, -72}, {160, -52}})));
  .Modelica.Blocks.Nonlinear.Limiter limiter(uMax = 100, uMin = 0) annotation (
    Placement(transformation(extent = {{150, -72}, {130, -52}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T sensorLiquid_T1(celsius = true) annotation (
    Placement(transformation(extent = {{-60, 24}, {-72, 40}})));
  .HVACLib.Components.ThermalLoads.SimpleLoadHeating simpleLoadHeating(use_Q_flow_demand_fixed = false) annotation (
    Placement(transformation(extent = {{-11, 11}, {11, -11}}, rotation = 90, origin = {3, 11})));
  .HVACLib.Basics.FileReader.FileReader heatDemand(inputDataPath = .Modelica.Utilities.Files.loadResource("modelica://HVACLib//Resources//InputData//Examples//"), inputFileName = "HeatSystem1_EFH_1984.txt", smoothness = .Modelica.Blocks.Types.Smoothness.LinearSegments,
    timeEvents=Modelica.Blocks.Types.TimeEvents.Always)                                                                                                                                                                                                         annotation (
    Placement(transformation(extent = {{122, 10}, {102, 30}})));
  .Modelica.Blocks.Continuous.FirstOrder firstOrder(T = 60, initType = .Modelica.Blocks.Types.Init.InitialOutput, y_start = flow_off.k) annotation (
    Placement(transformation(extent = {{62, -72}, {42, -52}})));
    inner .HVACUseCases.EnergyStats energyStats(Esample = 3600.0 * 24) annotation(Placement(transformation(extent = {{-126.0,114.0},{-106.0,134.0}},origin = {0.0,0.0},rotation = 0.0)));
equation
  connect(flowSplit.flowPort_out_a, heatStore.flowPort_in_HX_top) annotation (
    Line(points = {{-92, 34}, {-92, 44}, {-138, 44}, {-138, -13}, {-142, -13}}, color = {37, 83, 157}, thickness = 0.5));
  connect(const.y, controller.u_s) annotation (
    Line(points = {{115, 82}, {106, 82}}, color = {0, 0, 127}));
  connect(splitRatio.y, flowSplit.splitRatio) annotation (
    Line(points={{-107,26},{-99,26}},      color = {0, 0, 127}));
  connect(heatStore.flowPort_in_HX_bot, simplePump.flowPort_out) annotation (
    Line(points = {{-142, -31}, {-142, -32}, {-118, -32}, {-118, -84}, {-40, -84}}, color = {37, 83, 157}, thickness = 0.5));
  connect(sink.flowPort_in, heatStore.flowPort_out) annotation (
    Line(points = {{-164, 18}, {-157, 18}, {-157, -4}}, color = {37, 83, 157}, thickness = 0.5));
  connect(source.flowPort_out, heatStore.flowPort_in) annotation (
    Line(points = {{-150, -106}, {-157, -106}, {-157, -52}}, color = {37, 83, 157}, thickness = 0.5));
  connect(domesticHotWaterDemand.y[1], source.m_flow_input) annotation (
    Line(points = {{-115, -112}, {-128, -112}}, color = {0, 0, 127}));
  connect(heatStore.flowPort_out_HX_bot, thermalCollector.flowPort_in) annotation (
    Line(points = {{-142, -40}, {-126, -40}, {-126, -60}, {-192, -60}, {-192, 98}, {-40, 98}}, color = {37, 83, 157}, thickness = 0.5));
  connect(simplePump.flowPort_in, sensorLiquid_T.flowPort_out) annotation (
    Line(points = {{-20, -84}, {26, -84}, {26, 110}, {7.8, 110}}, color = {37, 83, 157}, thickness = 0.5));
  connect(sensorLiquid_T.flowPort_in, thermalCollector.flowPort_out) annotation (
    Line(points = {{-4, 110}, {-16, 110}}, color = {37, 83, 157}, thickness = 0.5));
  connect(flow_on.y, switch1.u1) annotation (
    Line(points = {{101, -28}, {96, -28}, {96, -54}, {92, -54}}, color = {0, 0, 127}));
  connect(switch1.u3, flow_off.y) annotation (
    Line(points = {{92, -70}, {98, -70}, {98, -90}, {101, -90}}, color = {0, 0, 127}));
  connect(sensorLiquid_T.signal, add.u1) annotation (
    Line(points = {{2, 125}, {2, 130}, {186, 130}, {186, -56}, {182, -56}}, color = {0, 0, 127}, pattern = LinePattern.Dash));
  connect(add.u2, T_tank_bottom.y) annotation (
    Line(points = {{182, -68}, {186, -68}, {186, -88}, {175, -88}}, color = {0, 0, 127}, pattern = LinePattern.Dash));
  connect(limiter.u, add.y) annotation (
    Line(points = {{152, -62}, {159, -62}}, color = {0, 0, 127}));
  connect(hysteresis.u, limiter.y) annotation (
    Line(points = {{124, -62}, {129, -62}}, color = {0, 0, 127}));
  connect(flowSplit.flowPort_in, sensorLiquid_T1.flowPort_out) annotation (
    Line(points = {{-84, 26}, {-71.8, 26}}, color = {37, 83, 157}, thickness = 0.5));
  connect(sensorLiquid_T1.flowPort_in, airLiquidHeatPump.flowPort_out_a) annotation (
    Line(points = {{-60, 26}, {-46, 26}}, color = {37, 83, 157}, thickness = 0.5));
  connect(sensorLiquid_T1.signal, controller.u_m) annotation (
    Line(points = {{-66, 41}, {-66, 64}, {94, 64}, {94, 70}}, color = {0, 0, 127}, pattern = LinePattern.Dash));
  connect(simplePump1.flowPort_out, simpleLoadHeating.flowPort_in) annotation (
    Line(points = {{-36, -44}, {3, -44}, {3, 0}}, color = {37, 83, 157}, thickness = 0.5));
  connect(simpleLoadHeating.flowPort_out, airLiquidHeatPump.flowPort_in_a) annotation (
    Line(points = {{3, 22}, {3, 26}, {-16, 26}}, color = {37, 83, 157}, thickness = 0.5));
  connect(simpleLoadHeating.Q_flow_demand, heatDemand.y[1]) annotation (
    Line(points = {{16.2, 5.5}, {16.2, 6}, {62, 6}, {62, 20}, {101, 20}}, color = {0, 0, 127}, pattern = LinePattern.Dash));
  connect(hysteresis.y, switch1.u2) annotation (
    Line(points = {{101, -62}, {92, -62}}, color = {255, 0, 255}));
  connect(airLiquidHeatPump.P_el, controller.y) annotation (
    Line(points = {{-47.5, 11}, {-52, 11}, {-52, 81.8}, {83, 81.8}}, color = {0, 0, 127}, pattern = LinePattern.Dash));
  connect(simplePump.V_flow_input, firstOrder.y) annotation (
    Line(points = {{-34, -72}, {-34, -62}, {41, -62}}, color = {0, 0, 127}, pattern = LinePattern.Dash));
  connect(firstOrder.u, switch1.y) annotation (
    Line(points = {{64, -62}, {69, -62}}, color = {0, 0, 127}));
  connect(flowSplit.flowPort_out_b, flowJoin.flowPort_in_a)
    annotation (Line(
      points={{-92,18},{-92,-14}},
      color={37,83,157},
      thickness=0.5));
  connect(flowJoin.flowPort_in_b, heatStore.flowPort_out_HX_top)
    annotation (Line(
      points={{-100.2,-22},{-142,-22}},
      color={37,83,157},
      thickness=0.5));
  connect(flowJoin.flowPort_out, simplePump1.flowPort_in)
    annotation (Line(
      points={{-92,-30},{-92,-44},{-56,-44}},
      color={37,83,157},
      thickness=0.5));
  annotation (
    Icon(coordinateSystem(preserveAspectRatio = false)),
    Diagram(coordinateSystem(preserveAspectRatio = false, extent = {{-200, -140}, {200, 140}}), graphics={  Rectangle(extent = {{-200, 140}, {200, -140}}, lineColor = {255, 153, 0}, lineThickness = 0.5, fillPattern = FillPattern.Solid, fillColor = {255, 255, 255}, rotation = 180), Rectangle(extent = {{-168, -90}, {-78, -136}}, lineColor = {85, 170, 255}, pattern = LinePattern.Dash, lineThickness = 0.5), Text(extent = {{-160, -114}, {-88, -142}}, textColor = {85, 170, 255}, textString = "Hot Water Demand"), Rectangle(extent = {{32, -8}, {190, -128}}, lineColor = {255, 128, 0}, pattern = LinePattern.Dash, lineThickness = 0.5), Text(extent = {{80, -104}, {164, -132}}, textColor = {244, 125, 35}, textString = "Solar Thermal Control"), Rectangle(extent = {{74, 48}, {144, 4}}, lineColor = {238, 46, 47}, pattern = LinePattern.Dash, lineThickness = 0.5), Text(extent = {{82, 48}, {138, 28}}, textColor = {238, 46, 47}, textString = "Heating Demand"), Text(extent = {{78, 116}, {142, 94}}, textColor = {238, 46, 47}, textString = "Heat Pump Control"), Rectangle(extent = {{74, 114}, {144, 56}}, lineColor = {238, 46, 47}, pattern = LinePattern.Dash, lineThickness = 0.5)}),
    experiment(StopTime = 31536000, __Dymola_Algorithm = "Dassl"));
end SolarHeatPumpSystem;
