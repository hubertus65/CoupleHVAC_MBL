within HVACUseCases;

model AbuDhabiOneYearPV
  extends .HVACLib.Fundamentals.Icons.Models.Other.ExecutableExample;
  // _______ Medium _______
  replaceable package MediumWater = .HVACLib.Fundamentals.Media.Liquids.StandardWaterOnePhase constrainedby .Modelica.Media.Interfaces.PartialSimpleMedium "Medium selection
      " annotation(
     Dialog(group = "Medium"));
  replaceable package MediumTCS =
      .HVACLib.Fundamentals.Media.Liquids.Antifreeze.PGW25ConstProp0degC
    constrainedby .Modelica.Media.Interfaces.PartialSimpleMedium "Medium selection
" annotation (Dialog(group="Medium"));
  replaceable package MediumAir = .HVACLib.Fundamentals.Media.Gases.MoistAir
   constrainedby .Modelica.Media.Interfaces.PartialMixtureMedium "Medium selection"
   annotation(Dialog(group="Medium"));
  inner .HVACLib.Basics.Weather.Models.Weather weather(
    useOfOverallWeatherDataFile=true,
    dataFileType=.HVACLib.Basics.Weather.Basics.DataFileType.epw,
    dataFilePath=.Modelica.Utilities.Files.loadResource("modelica://HVACLib//Resources//InputData//Examples//ARE_Abu.Dhabi.412170_IWEC.epw"),
    noEventAtDayNightSwitch=true)
    annotation (Placement(transformation(extent={{-248,90},{-228,110}})));
  inner .HVACLib.Basics.Globals globals(deactivatePressureCalculation=false)
    annotation (Placement(transformation(extent={{-218,90},{-198,110}})));

  .Modelica.Blocks.Sources.RealExpression expr_Q_flow_ITLoad(y(
      unit="W",
      displayUnit="kW") = 1000000)
    annotation (Placement(transformation(extent={{250,20},{230,40}})));
  .HVACLib.UseCases.Systems.DataCenterCooling.Utilities.Components.ITLoad         iTLoad(
    T_out_TCS_nominal=312.15,
    T_out_air_nominal=311.15,
    T_in_air_nominal=301.15,
    dp_TCS_nom=29000,
    T_in_TCS_nominal=302.15,
    ratioLiquidCooling=0.8,
    redeclare replaceable package Medium =
        MediumTCS
      "Mixture of 25vol% propylene glycol with 75vol% water (constant data at 0degC, incompressible)")
    annotation (Placement(transformation(extent={{176,10},{216,50}})));
  .HVACLib.Components.Sensors.Air.SensorAir_V_flow sensorAir_V_flow1
    annotation (Placement(transformation(extent={{194,-28},{178,-16}})));
  .HVACLib.Components.Sensors.Air.SensorAir_T sensorAir_Tin3(celsius=true)
    annotation (Placement(transformation(
        extent={{-6,8},{6,-8}},
        rotation=180,
        origin={166,-16})));
  .HVACLib.Components.Sensors.Air.SensorAir_T sensorAir_Tin2(celsius=true)
    annotation (Placement(transformation(
        extent={{6,8},{-6,-8}},
        rotation=180,
        origin={166,-70})));
  .HVACLib.Components.Sensors.Air.SensorAir_V_flow sensorAir_V_flow2
    annotation (Placement(transformation(extent={{178,-82},{194,-70}})));
  .HVACLib.UseCases.Systems.DataCenterCooling.Utilities.Components.ComputerRoomAirHandler CRAH(
    redeclare replaceable package MediumFWS = MediumWater
      "Water: Simple liquid water medium (constant data at 10 degC, incompressible)",
    T_out_air_nominal=301.15,
    T_in_air_nominal=311.15,
    T_out_FWS_nominal=308.15,
    T_in_FWS_nominal=298.15,
    Q_flow_nominal=200000,
    fan(generatesFlowInClosedLoop=true)) annotation (Placement(transformation(extent={{108,-70},{148,-30}})));
  .HVACLib.UseCases.Systems.DataCenterCooling.Utilities.Components.CoolantDistributionUnit                          CDU(
    T_out_TCS_nominal=302.15,
    T_in_TCS_nominal=312.15,
    T_in_FWS_nominal=298.15,
    T_out_FWS_nominal=308.15,
    Q_flow_nominal(displayUnit="kW") = 800000,
    redeclare replaceable package Medium_TCS =
        MediumTCS
      "Mixture of 25vol% propylene glycol with 75vol% water (constant data at 0degC, incompressible)",
    redeclare replaceable package Medium_FWS = MediumWater
      "Water: Simple liquid water medium (constant data at 10 degC, incompressible)")
    annotation (Placement(transformation(extent={{88,10},{128,50}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T         sensorLiquid_T9(redeclare package Medium =
        MediumTCS, celsius=true)
    annotation (Placement(transformation(extent={{148,38},{136,54}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T         sensorLiquid_T10(redeclare package Medium =
        MediumTCS, celsius=true)
    annotation (Placement(transformation(extent={{136,22},{148,6}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_V_flow         sensorLiquid_V_flow4(redeclare package Medium =
        MediumTCS, perHour=false)
    annotation (Placement(transformation(extent={{170,34},{154,46}})));
  .HVACLib.UseCases.Systems.DataCenterCooling.Utilities.Components.Pump pump_secondary_A1(
    redeclare replaceable package Medium = MediumWater
      "Water: Simple liquid water medium (constant data at 10 degC, incompressible)",
    generatesFlowInClosedLoop=false,
    T_start=CDU.T_in_FWS_nominal,
    use_n_fixed=false,
    n_fixed=1,
    head_map={17,16.5,16,15.5,14.5,13.5,12.5,11}*1.2) annotation (Placement(transformation(extent={{0,50},{20,30}})));
  .HVACLib.UseCases.Systems.DataCenterCooling.Utilities.Components.Pump pump_secondary_A2(
    redeclare replaceable package Medium = MediumWater
      "Water: Simple liquid water medium (constant data at 10 degC, incompressible)",
    generatesFlowInClosedLoop=false,
    T_start=CRAH.T_in_FWS_nominal,
    use_n_fixed=false,
    n_fixed=1,
    head_map={17,16.5,16,15.5,14.5,13.5,12.5,11}*1.2)
    annotation (Placement(transformation(extent={{-12,-30},{8,-50}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_V_flow         sensorLiquid_V_flow3(redeclare replaceable package Medium =
        MediumWater
      "Water: Simple liquid water medium (constant data at 10 degC, incompressible)", perHour=false)
    annotation (Placement(transformation(extent={{14,-46},{30,-34}})));
  .HVACLib.Components.Controllers.Controller CTRL_dpTCS_pumpSecondary2Speed(
    controllerType=.HVACLib.Components.Controllers.Utilities.ControllerType.I,
    k=0.001,
    invertFeedback=false,
    Ti=90,
    useConstantSetPoint=true,
    u_s_const=CRAH.dp_FWS_nominal,
    yMax=1,
    yMin=0.01,
    y_start=1,
    u_m(unit="Pa", displayUnit="kPa"),
    u_s_final(unit="Pa", displayUnit="kPa")) "Controls the available pressure on TCS by adjusting the pump speed"
    annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={-2,-66})));
  .Modelica.Blocks.Sources.RealExpression realExpression(y=-pump_secondary_A2.summary.dp)
    annotation (Placement(transformation(extent={{38,-76},{18,-56}})));
  .HVACLib.Components.Controllers.Controller CTRL_dpTCS_pumpSecondary1Speed(
    controllerType=.HVACLib.Components.Controllers.Utilities.ControllerType.I,
    k=0.001,
    invertFeedback=false,
    Ti=90,
    useConstantSetPoint=true,
    u_s_const=CDU.dp_FWS_nominal,
    yMax=1,
    yMin=0.01,
    y_start=1,
    u_m(unit="Pa", displayUnit="kPa"),
    u_s_final(unit="Pa", displayUnit="kPa")) "Controls the available pressure on TCS by adjusting the pump speed"
    annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={10,12})));
  .Modelica.Blocks.Sources.RealExpression realExpression1(y=-pump_secondary_A1.summary.dp)
    annotation (Placement(transformation(extent={{50,2},{30,22}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_V_flow         sensorLiquid_V_flow1(redeclare replaceable package Medium =
        MediumWater
      "Water: Simple liquid water medium (constant data at 10 degC, incompressible)", perHour=false)
    annotation (Placement(transformation(extent={{26,34},{42,46}})));
  .HVACLib.Components.Junctions.FlowJoin flowJoin(
    redeclare replaceable package Medium = MediumWater
      "Water: Simple liquid water medium (constant data at 10 degC, incompressible)",
    T_start=CDU.T_out_FWS_nominal,
    switchPortsPosition=true)
    annotation (Placement(transformation(
        extent={{8,10},{-8,-10}},
        rotation=270,
        origin={58,-88})));
  .HVACLib.Components.Junctions.FlowSplit flowSplit(
    redeclare replaceable package Medium = MediumWater
      "Water: Simple liquid water medium (constant data at 10 degC, incompressible)",
    T_start=CDU.T_in_FWS_nominal,
    switchPortsPosition=true,
    specifySplitRatio=true,
    use_splitRatio_fixed=true,
    splitRatio_fixed=0.2)
    annotation (Placement(transformation(
        extent={{-8.0,10.0},{8.0,-10.0}},
        rotation=90.0,
        origin={-18.0,38.0})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T         sensorLiquid_T2(redeclare replaceable package Medium =
        MediumWater
      "Water: Simple liquid water medium (constant data at 10 degC, incompressible)", celsius=true)
    annotation (Placement(transformation(extent={{68,38},{80,54}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T         sensorLiquid_T3(redeclare replaceable package Medium =
        MediumWater
      "Water: Simple liquid water medium (constant data at 10 degC, incompressible)", celsius=true)
    annotation (Placement(transformation(extent={{80,22},{68,6}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T         sensorLiquid_T5(redeclare replaceable package Medium =
        MediumWater
      "Water: Simple liquid water medium (constant data at 10 degC, incompressible)", celsius=true)
    annotation (Placement(transformation(extent={{80,-42},{92,-26}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T         sensorLiquid_T4(redeclare replaceable package Medium =
        MediumWater
      "Water: Simple liquid water medium (constant data at 10 degC, incompressible)", celsius=true)
    annotation (Placement(transformation(extent={{92,-58},{80,-74}})));
  .HVACLib.UseCases.Systems.DataCenterCooling.Utilities.Components.DistributionManifoldTank
    distributionManifold(
    redeclare replaceable package Medium = MediumWater,
    T_start=298.15,
    n_out_top=1,
    n_in_bottom=1,
    n_in_top=2,
    n_out_bottom=2)
    annotation (Placement(transformation(extent={{-60,-40},{-40,0}})));
  .HVACLib.UseCases.Systems.DataCenterCooling.Utilities.Components.FreeCoolingAirChiller recooler1(
    redeclare replaceable package Medium = MediumWater,
    Q_flow_cooling_nominal(displayUnit="MW") = 1000000,
    T_out_nominal=298.15,
    T_in_nominal=308.15,
    dp_air_nom=120,
    T_air_nominal=323.15,
    dp_nom=74000) annotation (Placement(transformation(extent={{-216,10},{-176,50}})));
  .Modelica.Blocks.Sources.BooleanExpression expr_recooler1_on(y=true)
    annotation (Placement(transformation(
        extent={{-10,10},{10,-10}},
        rotation=0,
        origin={-240,30})));
  .HVACLib.UseCases.Systems.DataCenterCooling.Utilities.Components.FreeCoolingAirChiller recooler2(
    redeclare replaceable package Medium = MediumWater,
    Q_flow_cooling_nominal(displayUnit="MW") = 1000000,
    T_out_nominal=298.15,
    T_in_nominal=308.15,
    dp_air_nom=120,
    T_air_nominal=323.15,
    dp_nom=74000) annotation (Placement(transformation(extent={{-216,-90},{-176,-50}})));
  .Modelica.Blocks.Sources.BooleanExpression expr_recooler2_on(y=true) annotation (Placement(transformation(
        extent={{-10,10},{10,-10}},
        rotation=0,
        origin={-240,-70})));
  .HVACLib.UseCases.Systems.DataCenterCooling.Utilities.Components.Pump                           pump_primary1(
    redeclare replaceable package Medium = MediumWater,
    generatesFlowInClosedLoop=true,
    T_start=298.15,
    flowChoice=.HVACLib.Components.Turbomachines.Utilities.MapBasedFlowChoice.volumeFlowRate,
    V_flow_fixed=recooler1.V_flow_nom,
    use_n_fixed=false,
    n_fixed=1,
    speedIsRelative=true)
    annotation (Placement(transformation(extent={{-90,30},{-110,10}})));
  .HVACLib.UseCases.Systems.DataCenterCooling.Utilities.Components.Pump                           pump_primary2(
    redeclare replaceable package Medium = MediumWater,
    generatesFlowInClosedLoop=false,
    T_start=298.15,
    flowChoice=.HVACLib.Components.Turbomachines.Utilities.MapBasedFlowChoice.volumeFlowRate,
    V_flow_fixed=recooler2.V_flow_nom,
    use_n_fixed=false,
    n_fixed=1,
    speedIsRelative=true)
    annotation (Placement(transformation(extent={{-90,-70},{-110,-90}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T         sensorLiquid_T7(redeclare replaceable package Medium = MediumWater,
                                                                                      celsius=true)
    annotation (Placement(transformation(extent={{-162,-62},{-150,-46}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T         sensorLiquid_T8(redeclare replaceable package Medium = MediumWater,
                                                                                      celsius=true)
    annotation (Placement(transformation(extent={{-150,-78},{-162,-94}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_V_flow         sensorLiquid_V_flow2(redeclare replaceable package Medium =
        MediumWater,                                                                  perHour=false)
    annotation (Placement(transformation(extent={{-122,-86},{-138,-74}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T         sensorLiquid_T(redeclare replaceable package Medium = MediumWater,
                                                                                      celsius=true)
    annotation (Placement(transformation(extent={{-162,38},{-150,54}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T         sensorLiquid_T1(redeclare replaceable package Medium = MediumWater,
                                                                                      celsius=true)
    annotation (Placement(transformation(extent={{-150,22},{-162,6}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_V_flow         sensorLiquid_V_flow(redeclare replaceable package Medium =
        MediumWater,                                                                  perHour=false)
    annotation (Placement(transformation(extent={{-122,14},{-138,26}})));
  .HVACLib.Components.Solar.PhotovoltaicPanel         photovoltaicPanel(
    n_parallel=700,
    A_unit=2,
    P_MPP={0,200})
    annotation (Placement(transformation(extent={{-72,68},{-32,108}})));
  .HVACLib.Basics.Blocks.Visualization.RealValueScaled Q_flow_1(
    use_numberPort=false,
    number=recooler1.summary.Q_flow_total,
    significantDigits=5,
    showUnit="kW",
    multiplier=1/1000) annotation (Placement(transformation(extent={{-216,-6},{-196,14}})));
  .HVACLib.Basics.Blocks.Visualization.RealValueScaled EER_1(use_numberPort=false, number=recooler1.summary.EER)
    annotation (Placement(transformation(extent={{-196,-6},{-176,14}})));
  .HVACLib.Basics.Blocks.Visualization.RealValueScaled Q_flow_2(
    use_numberPort=false,
    number=recooler2.summary.Q_flow_total,
    significantDigits=5,
    showUnit="kW",
    multiplier=1/1000) annotation (Placement(transformation(extent={{-216,-106},{-196,-86}})));
  .HVACLib.Basics.Blocks.Visualization.RealValueScaled EER_2(use_numberPort=false, number=recooler2.summary.EER)
    annotation (Placement(transformation(extent={{-196,-106},{-176,-86}})));
  inner .HVACLib.Basics.EnergyStatisticsModel.EnergyStats energyStats annotation(
    Placement(transformation(origin = {236, 98}, extent = {{-10, -10}, {10, 10}})));
equation
  connect(iTLoad.P_el_IT,expr_Q_flow_ITLoad. y)
    annotation (Line(points={{218,30},{229,30}}, color={0,0,127}));
  connect(sensorAir_Tin2.flowPort_out, sensorAir_V_flow2.flowPort_in)
    annotation (Line(
      points={{171.8,-76},{178,-76}},
      color={66,136,22},
      thickness=0.5));
  connect(sensorAir_V_flow2.flowPort_out, iTLoad.flowPort_air_in)
    annotation (Line(
      points={{194,-76},{206,-76},{206,10}},
      color={66,136,22},
      thickness=0.5));
  connect(iTLoad.flowPort_air_out, sensorAir_V_flow1.flowPort_in) annotation (Line(
      points={{206,50},{206,60},{224,60},{224,-22},{194,-22}},
      color={66,136,22},
      thickness=0.5));
  connect(sensorAir_Tin3.flowPort_in, sensorAir_V_flow1.flowPort_out)
    annotation (Line(
      points={{172,-22},{178,-22}},
      color={66,136,22},
      thickness=0.5));
  connect(CRAH.flowPort_air_out, sensorAir_Tin2.flowPort_in)
    annotation (Line(
      points={{138,-70},{138,-76},{160,-76}},
      color={66,136,22},
      thickness=0.5));
  connect(CRAH.flowPort_air_in, sensorAir_Tin3.flowPort_out)
    annotation (Line(
      points={{138,-30},{138,-22},{160.2,-22}},
      color={66,136,22},
      thickness=0.5));
  connect(CDU.flowPort_TCS_in, sensorLiquid_T9.flowPort_out)
    annotation (Line(
      points={{128,40},{136.2,40}},
      color={85,170,255},
      thickness=0.5));
  connect(CDU.flowPort_TCS_out, sensorLiquid_T10.flowPort_in)
    annotation (Line(
      points={{128,20},{136,20}},
      color={85,170,255},
      thickness=0.5));
  connect(sensorLiquid_T10.flowPort_out, iTLoad.flowPort_TCS_in)
    annotation (Line(
      points={{147.8,20},{176,20}},
      color={85,170,255},
      thickness=0.5));
  connect(sensorLiquid_T9.flowPort_in, sensorLiquid_V_flow4.flowPort_out)
    annotation (Line(
      points={{148,40},{154,40}},
      color={85,170,255},
      thickness=0.5));
  connect(sensorLiquid_V_flow4.flowPort_in, iTLoad.flowPort_TCS_out)
    annotation (Line(
      points={{170,40},{176,40}},
      color={85,170,255},
      thickness=0.5));
  connect(pump_secondary_A1.flowPort_out,sensorLiquid_V_flow1. flowPort_in)
    annotation (Line(
      points={{20,40},{26,40}},
      color={85,170,255},
      thickness=0.5));
  connect(pump_secondary_A2.flowPort_out,sensorLiquid_V_flow3. flowPort_in)
    annotation (Line(
      points={{8,-40},{14,-40}},
      color={85,170,255},
      thickness=0.5));
  connect(realExpression.y,CTRL_dpTCS_pumpSecondary2Speed. u_m)
    annotation (Line(points={{17,-66},{10,-66}}, color={0,0,127}));
  connect(CTRL_dpTCS_pumpSecondary2Speed.y,pump_secondary_A2. n_input)
    annotation (Line(points={{-1.8,-55},{-1.8,-52},{-2,-52}}, color={0,0,127}));
  connect(realExpression1.y,CTRL_dpTCS_pumpSecondary1Speed. u_m)
    annotation (Line(points={{29,12},{22,12}}, color={0,0,127}));
  connect(CTRL_dpTCS_pumpSecondary1Speed.y,pump_secondary_A1. n_input)
    annotation (Line(points={{10.2,23},{10,23},{10,28}}, color={0,0,127}));
  connect(flowSplit.flowPort_out_b, pump_secondary_A1.flowPort_in)
    annotation (Line(
      points={{-10,40},{0,40}},
      color={85,170,255},
      thickness=0.5));
  connect(sensorLiquid_V_flow1.flowPort_out, sensorLiquid_T2.flowPort_in)
    annotation (Line(
      points={{42,40},{68,40}},
      color={85,170,255},
      thickness=0.5));
  connect(sensorLiquid_T2.flowPort_out, CDU.flowPort_FWS_in)
    annotation (Line(
      points={{79.8,40},{88,40}},
      color={85,170,255},
      thickness=0.5));
  connect(sensorLiquid_T3.flowPort_in, CDU.flowPort_FWS_out)
    annotation (Line(
      points={{80,20},{88,20}},
      color={255,85,85},
      thickness=0.5));
  connect(sensorLiquid_V_flow3.flowPort_out, sensorLiquid_T5.flowPort_in)
    annotation (Line(
      points={{30,-40},{80,-40}},
      color={85,170,255},
      thickness=0.5));
  connect(sensorLiquid_T5.flowPort_out, CRAH.flowPort_FWS_in)
    annotation (Line(
      points={{91.8,-40},{108,-40}},
      color={85,170,255},
      thickness=0.5));
  connect(sensorLiquid_T4.flowPort_in, CRAH.flowPort_FWS_out)
    annotation (Line(
      points={{92,-60},{108,-60}},
      color={255,85,85},
      thickness=0.5));
  connect(sensorLiquid_T4.flowPort_out, flowJoin.flowPort_in_a) annotation (Line(
      points={{80.2,-60},{74,-60},{74,-90},{66,-90}},
      color={255,85,85},
      thickness=0.5));
  connect(sensorLiquid_T3.flowPort_out, flowJoin.flowPort_in_b)
    annotation (Line(
      points={{68.2,20},{58,20},{58,-81.8}},
      color={255,85,85},
      thickness=0.5));
  connect(flowSplit.flowPort_out_a, pump_secondary_A2.flowPort_in)
    annotation (Line(
      points={{-26,40},{-26,-40},{-12,-40}},
      color={85,170,255},
      thickness=0.5));
  connect(distributionManifold.flowPort_out_top[1], flowSplit.flowPort_in)
    annotation (Line(
      points={{-40,-10},{-34,-10},{-34,32},{-18,32}},
      color={85,170,255},
      thickness=0.5));
  connect(distributionManifold.flowPort_in_bottom[1], flowJoin.flowPort_out) annotation (Line(
      points={{-40,-30},{-34,-30},{-34,-90},{50,-90}},
      color={255,85,85},
      thickness=0.5));
  connect(expr_recooler1_on.y,recooler1. chiller_on)
    annotation (Line(points={{-229,30},{-224,30},{-224,40},{-218,40}},
                                                                     color={255,0,255}));
  connect(expr_recooler1_on.y,recooler1. freeCooling_on)
    annotation (Line(points={{-229,30},{-224,30},{-224,20},{-218,20}}, color={255,0,255}));
  connect(expr_recooler2_on.y, recooler2.chiller_on)
    annotation (Line(points={{-229,-70},{-224,-70},{-224,-60},{-218,-60}}, color={255,0,255}));
  connect(expr_recooler2_on.y, recooler2.freeCooling_on)
    annotation (Line(points={{-229,-70},{-224,-70},{-224,-80},{-218,-80}}, color={255,0,255}));
  connect(pump_primary1.flowPort_out,sensorLiquid_V_flow. flowPort_in)
    annotation (Line(
      points={{-110,20},{-122,20}},
      color={238,46,47},
      thickness=0.5));
  connect(sensorLiquid_V_flow.flowPort_out,sensorLiquid_T1. flowPort_in)
    annotation (Line(
      points={{-138,20},{-150,20}},
      color={238,46,47},
      thickness=0.5));
  connect(pump_primary2.flowPort_out,sensorLiquid_V_flow2. flowPort_in)
    annotation (Line(
      points={{-110,-80},{-122,-80}},
      color={238,46,47},
      thickness=0.5));
  connect(sensorLiquid_V_flow2.flowPort_out,sensorLiquid_T8. flowPort_in)
    annotation (Line(
      points={{-138,-80},{-150,-80}},
      color={238,46,47},
      thickness=0.5));
  connect(recooler1.flowPort_out, sensorLiquid_T.flowPort_in)
    annotation (Line(
      points={{-176,40},{-162,40}},
      color={85,170,255},
      thickness=0.5));
  connect(recooler1.flowPort_in, sensorLiquid_T1.flowPort_out)
    annotation (Line(
      points={{-176,20},{-161.8,20}},
      color={255,85,85},
      thickness=0.5));
  connect(recooler2.flowPort_out, sensorLiquid_T7.flowPort_in)
    annotation (Line(
      points={{-176,-60},{-162,-60}},
      color={85,170,255},
      thickness=0.5));
  connect(recooler2.flowPort_in, sensorLiquid_T8.flowPort_out)
    annotation (Line(
      points={{-176,-80},{-161.8,-80}},
      color={255,85,85},
      thickness=0.5));
  connect(sensorLiquid_T.flowPort_out, distributionManifold.flowPort_in_top[1]) annotation (Line(
      points={{-150.2,40},{-74,40},{-74,-10.25},{-60,-10.25}},
      color={85,170,255},
      thickness=0.5));
  connect(sensorLiquid_T7.flowPort_out, distributionManifold.flowPort_in_top[2]) annotation (Line(
      points={{-150.2,-60},{-74,-60},{-74,-9.75},{-60,-9.75}},
      color={85,170,255},
      thickness=0.5));
  connect(pump_primary1.flowPort_in, distributionManifold.flowPort_out_bottom[1]) annotation (Line(
      points={{-90,20},{-68,20},{-68,-30.25},{-60,-30.25}},
      color={255,85,85},
      thickness=0.5));
  connect(pump_primary2.flowPort_in, distributionManifold.flowPort_out_bottom[2]) annotation (Line(
      points={{-90,-80},{-68,-80},{-68,-29.75},{-60,-29.75}},
      color={255,85,85},
      thickness=0.5));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-260,
            -120},{260,120}}), graphics={                                                                   Rectangle(rotation = 180, lineColor = {255, 153, 0}, fillColor = {255, 255, 255}, fillPattern = FillPattern.Solid, lineThickness = 0.5, extent={{-260,
              120},{260,-120}},
          origin={0,2.84217e-14})}),
    experiment(
      StopTime=31536000,
      Interval=3600,
      Tolerance=1e-05,
      __Dymola_Algorithm="Cvode"));
end AbuDhabiOneYearPV;
