within HVACUseCases;

model RegenerativeBoreholeSystem

  extends .HVACLib.Fundamentals.Icons.Models.Other.ExecutableExample;

  /*______ Additional energy evaluation variables _______*/

record Parameters

  extends .HVACLib.Fundamentals.Icons.Models.Other.Record;

  /*______ Parameters _______*/

  // Heatpump parameters

  parameter .Modelica.Units.SI.Power P_el_HP_max=20000   "Maximum electric power of one heat pump"
  annotation(Dialog(group="Heat Pumps"));
  parameter .Modelica.Units.SI.Power P_el_HP_min = 0 "Minimum electric power of one heat pump"
  annotation(Dialog(group="Heat Pumps"));

  parameter .Modelica.Units.NonSI.Temperature_degC T_target_heating_HP_degC=40   "Target warm outlet temperature of heat pumps in heating mode"
  annotation(Dialog(group="Heat Pumps"));
  parameter .Modelica.Units.NonSI.Temperature_degC T_target_cooling_HP_degC=16   "Target warm outlet temperature of heat pumps in cooling mode"
  annotation(Dialog(group="Heat Pumps"));

  parameter .Modelica.Units.SI.MassFlowRate m_flow_max_warm_HP = 1.8 "Maximum mass flow rate of warm side heat pumps"
  annotation(Dialog(group="Heat Pumps"));
  parameter .Modelica.Units.SI.MassFlowRate m_flow_max_cold_HP = 3.3 "Maximum mass flow rate of cold side heat pumps"
  annotation(Dialog(group="Heat Pumps"));

  parameter .Modelica.Units.NonSI.Temperature_degC T_target_heating_degC=30   "Target warm outlet temperature of heating loads in heating mode"
  annotation(Dialog(group="Loads"));
  parameter .Modelica.Units.NonSI.Temperature_degC T_target_cooling_degC=20   "Target cold outlet temperature of cooling loads in heating mode"
  annotation(Dialog(group="Loads"));

  parameter .Modelica.Units.SI.VolumeFlowRate V_flow_BHXs = 40.7/3600 "Volume flow rate into BHX field"
  annotation(Dialog(group="Heat Pumps"));

  // Borhole parameters

  parameter Integer n_BHXs_B1 = 8 "number of Borholes summed up in Model"
                                                                         annotation(Dialog(group="Boreholes"));
  parameter Integer n_BHXs_B2 = 6 "number of Borholes summed up in Model"
                                                                         annotation(Dialog(group="Boreholes"));
  parameter Integer n_BHXs_B3 = 8 "number of Borholes summed up in Model"
                                                                         annotation(Dialog(group="Boreholes"));
  parameter Integer n_BHXs_B4 = 5 "number of Borholes summed up in Model"
                                                                         annotation(Dialog(group="Boreholes"));

  final parameter Integer n_BHXs = n_BHXs_B1 + n_BHXs_B2 + n_BHXs_B3 + n_BHXs_B4;
  final parameter Integer n_BHX = 4 "number of borhole models";
  final parameter Integer [:] n_BHXs_array = {n_BHXs_B1,n_BHXs_B2,n_BHXs_B3,n_BHXs_B4};

  parameter .Modelica.Units.SI.Temperature T_initial_fluid=273.15 + 13.8 annotation(Dialog(group="Initialization"));

  annotation (Icon(graphics={Text(
          extent={{-100,-86},{100,-104}},
          textColor={0,0,0},
          textString="%name")}));
end Parameters;

record Summary

  extends .HVACLib.Fundamentals.Icons.Models.Other.Record;

  Real Q_flow_heating_demand_kW "Heating flow demand of consumers in kW";
  Real Q_flow_cooling_demand_kW "Cooling flow demand of consumers in kW";

  Real Q_heating_demand_MWh "Heating demand of consumers in MWh";
  Real Q_cooling_demand_MWh "Cooling demand of consumers in MWh";

  Real Q_flow_BHXs_kW "Total heat flow rate transferred to fluid by all borehole heat exchangers in kW";
  Real Q_BHXs_MWh "Total energy from fluid to borehole heat exchanger in MWh";

  Real T_BHXs_in_degC "Fluid temperature at borehole heat exchanger inlet in °C";
  Real T_BHXs_out_degC "Fluid temperature at borehole heat exchanger outlet in °C";

  Real Q_heating_HP_MWh "Heating energy supplied by heat pumps in MWh";
  Real Q_cooling_HP_MWh "Cooling energy supplied by heat pumps in MWh";

  Real P_el_HP_kW "Electric power of heat pumps in kW";
  Real E_el_HP_MWh "Electric energy of heat pumps in MWh";

  annotation (Icon(graphics={Text(
          extent={{-100,-86},{100,-104}},
          textColor={0,0,0},
          textString="%name")}));
end Summary;


  parameter Parameters parameters
     annotation (Placement(transformation(extent={{-522,-86},{-464,-28}})));

  Summary summary(
    Q_flow_heating_demand_kW = heatingConsumer.summary.Q_flow_demand*1e-3,
    Q_flow_cooling_demand_kW = coolingConsumer.summary.Q_flow_demand*1e-3,
    Q_heating_demand_MWh = .Modelica.Units.Conversions.to_kWh(heatingConsumer.summary.Q_demand)*1e-3,
    Q_cooling_demand_MWh = .Modelica.Units.Conversions.to_kWh(coolingConsumer.summary.Q_demand)*1e-3,
    Q_flow_BHXs_kW=energyMeter_BHX.Q_flow_kW,
    Q_BHXs_MWh=energyMeter_BHX.Q_kWh*1e-3,
    T_BHXs_in_degC=sensorLiquid_T_BHXsupply.signal,
    T_BHXs_out_degC=sensorLiquid_T_BHXreturn.signal,
    Q_heating_HP_MWh=-energyMeter_warm_heatPumps.Q_kWh*1e-3,
    Q_cooling_HP_MWh=energyMeter_cold_heatPumps.Q_kWh*1e-3,
    P_el_HP_kW=HP1.summary.P_el_kW_tot + HP2.summary.P_el_kW_tot,
    E_el_HP_MWh=(HP1.summary.E_el_kWh_tot + HP2.summary.E_el_kWh_tot)*1e-3)
  annotation (Placement(transformation(extent={{-444,-84},{-386,-26}})));

  /*______ Submodels _______*/

  .Modelica.Blocks.Logical.Hysteresis hysteresis_shutDown[parameters.n_BHX](each uLow=0,each uHigh=0.5)
    "check if return temperature of section i is above supply temperature"
    annotation (Placement(transformation(extent={{-384,-260},{-404,-240}})));
  .Modelica.Blocks.Logical.Switch switchBetweenOnAndOff[parameters.n_BHX]
    annotation (Placement(transformation(extent={{-484,-258},{-504,-238}})));
  .Modelica.Blocks.Sources.RealExpression exp_n_BHX_BPs[parameters.n_BHX](y={parameters.n_BHXs_array[i] for i in 1:
        parameters.n_BHX})                                                                                               annotation (Placement(transformation(
        extent={{10,-10},{-10,10}},
        rotation=180,
        origin={-502,-196})));
  .Modelica.Blocks.Math.Product product3[parameters.n_BHX] "reduce flow to each section by f[i]" annotation (Placement(transformation(extent={{-478,
            -212},{-458,-192}})));
  .Modelica.Blocks.Math.Sum sumActiveBoreholes(nin=parameters.n_BHX)
    annotation (Placement(transformation(extent={{-444,-218},{-436,-210}})));
  .Modelica.Blocks.Math.Division division[parameters.n_BHX] "split ratio of each section = (n_BP[i]*f[i])/sum(n_BP*f)" annotation (Placement(transformation(extent={{-404,
            -218},{-384,-198}})));
  .Modelica.Blocks.Math.Division division1 annotation (Placement(transformation(extent={{-404,-178},{-384,-158}})));
  .Modelica.Blocks.Math.Sum sumBoreholes(nin=parameters.n_BHX)
    annotation (Placement(transformation(extent={{-422,-178},{-414,-170}})));
  .Modelica.Blocks.Math.Gain V_flow_BHE_supply(k=parameters.V_flow_BHXs)
    "Input: Flow scaling between 0 and 1. Output: Total borehole field volume flow rate in m3/s"
                                                             annotation (Placement(transformation(extent={{-364,-178},{
            -344,-158}})));
  .Modelica.Blocks.MathBoolean.And flowOffIfTrue[parameters.n_BHX](each nu=2)
    annotation (Placement(transformation(extent={{-424,-254},{-436,-242}})));
  .Modelica.Blocks.Sources.RealExpression minimumFlow[parameters.n_BHX](each y=0.05) annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=180,
        origin={-458,-232})));
  .HVACLib.Components.Junctions.MultiFlowSplit multiFlowSplit1(
    T_start=parameters.T_initial_fluid,
    n=parameters.n_BHX,
    specifySplitRatios=true,
    use_splitRatios_fixed=false) annotation (Placement(transformation(
        extent={{-8,10},{8,-10}},
        rotation=270,
        origin={-296,-90})));
  .HVACLib.Components.Junctions.MultiFlowJoin  multiFlowJoin1(
  T_start=parameters.T_initial_fluid,
  n=parameters.n_BHX)
    annotation (Placement(transformation(
        extent={{-8,-10},{8,10}},
        rotation=90,
        origin={2,-92})));
  .HVACLib.Components.Sensors.Liquid.EnergyMeter energyMeter_BHX1(redeclare replaceable package Medium =
        .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC)                                                                                                 annotation (Placement(transformation(
        extent={{8,-6},{-8,6}},
        rotation=90,
        origin={-236,-142})));
  .HVACLib.Basics.GeneralPhysics.FlowScaling.IdealFlowScaling idealFlowScaling_in_BP1(atInlet=true, nParallel=parameters.n_BHXs_B1)
                                                                                     annotation (Placement(
        transformation(
        extent={{-10,-10},{10,10}},
        rotation=270,
        origin={-256,-176})));
  .HVACLib.Basics.GeneralPhysics.FlowScaling.IdealFlowScaling idealFlowScaling_out_BP2(atInlet=false, nParallel=
        parameters.n_BHXs_B1)                                                                        annotation (
      Placement(transformation(
        extent={{10,-10},{-10,10}},
        rotation=270,
        origin={-216,-176})));
  .HVACLib.Components.Geothermal.BoreholeHXDoubleU borehole_BP1(
    redeclare record MediumGrout =
        .HVACLib.Fundamentals.Media.Solids.Geothermal.Grout,
    n_layers=5,
    height_1=5.1,
    n_vertical_1=1,
    redeclare replaceable record GroundMaterialLayer_1 =
        .HVACLib.Fundamentals.Media.Solids.Geothermal.Soil (
        cp=833.3,
        lambda=2.4,
        rho(displayUnit="kg/m3") = 3000),
    height_2=7.7,
    n_vertical_2=1,
    redeclare record GroundMaterialLayer_2 =
        .HVACLib.Fundamentals.Media.Solids.Geothermal.Soil (
        cp=771,
        lambda=1.652,
        rho(displayUnit="kg/m3") = 3000),
    height_3=19.95,
    n_vertical_3=2,
    redeclare record GroundMaterialLayer_3 =
        .HVACLib.Fundamentals.Media.Solids.Geothermal.Soil (
        cp=782.6,
        lambda=2.764,
        rho(displayUnit="kg/m3") = 3000),
    height_4=40.05,
    n_vertical_4=4,
    redeclare record GroundMaterialLayer_4 =
        .HVACLib.Fundamentals.Media.Solids.Geothermal.Soil (
        cp=666.7,
        lambda=1.6,
        rho(displayUnit="kg/m3") = 3000),
    height_5=26.9,
    n_vertical_5=1,
    redeclare record GroundMaterialLayer_5 =
        .HVACLib.Fundamentals.Media.Solids.Geothermal.Soil (
        cp=666.7,
        lambda=1.6,
        rho(displayUnit="kg/m3") = 3000),
    T_ground_start=285.152,
    redeclare replaceable package Medium =
        .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC,
    lambda_pipe=0.42*0.31,
    n_horizontal_ground=5,
    d_ground=15,
    activateVerticalHeatFlowInGround=false,
    activateAmbientHeatFlow=false,
    groundBoundaryCondition=.HVACLib.Components.Geothermal.Utilities.GroundBoundaryConditionType.heatPort,
    T_fluid_start=parameters.T_initial_fluid)
                 annotation (Placement(transformation(extent={{-256,-246},{-216,-206}})));
  .HVACLib.Components.Geothermal.BoreholeHXDoubleU borehole_BP2(
    n_layers=5,
    height_1=5.1,
    n_vertical_1=1,
    redeclare replaceable record GroundMaterialLayer_1 =
        .HVACLib.Fundamentals.Media.Solids.Geothermal.Soil (
        cp=833.3,
        lambda=2.4,
        rho(displayUnit="kg/m3") = 3000),
    height_2=7.7,
    n_vertical_2=1,
    redeclare record GroundMaterialLayer_2 =
        .HVACLib.Fundamentals.Media.Solids.Geothermal.Soil (
        cp=771,
        lambda=1.652,
        rho(displayUnit="kg/m3") = 3000),
    height_3=19.95,
    n_vertical_3=2,
    redeclare record GroundMaterialLayer_3 =
        .HVACLib.Fundamentals.Media.Solids.Geothermal.Soil (
        cp=782.6,
        lambda=2.764,
        rho(displayUnit="kg/m3") = 3000),
    height_4=40.05,
    n_vertical_4=4,
    redeclare record GroundMaterialLayer_4 =
        .HVACLib.Fundamentals.Media.Solids.Geothermal.Soil (
        cp=666.7,
        lambda=1.6,
        rho(displayUnit="kg/m3") = 3000),
    height_5=26.9,
    n_vertical_5=1,
    redeclare record GroundMaterialLayer_5 =
        .HVACLib.Fundamentals.Media.Solids.Geothermal.Soil (
        cp=666.7,
        lambda=1.6,
        rho(displayUnit="kg/m3") = 3000),
    T_ground_start=285.53,
    redeclare replaceable package Medium =
        .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC,
    lambda_pipe=0.42*0.31,
    n_horizontal_ground=5,
    d_ground=15,
    activateVerticalHeatFlowInGround=false,
    activateAmbientHeatFlow=false,
    groundBoundaryCondition=.HVACLib.Components.Geothermal.Utilities.GroundBoundaryConditionType.heatPort,
    T_fluid_start=parameters.T_initial_fluid)
                 annotation (Placement(transformation(extent={{-196,-246},{-156,-206}})));
  .HVACLib.Components.Geothermal.BoreholeHXDoubleU borehole_BP3(
    n_layers=5,
    height_1=5.1,
    n_vertical_1=1,
    redeclare replaceable record GroundMaterialLayer_1 =
        .HVACLib.Fundamentals.Media.Solids.Geothermal.Soil (
        cp=833.3,
        lambda=2.4,
        rho(displayUnit="kg/m3") = 3000),
    height_2=7.7,
    n_vertical_2=1,
    redeclare record GroundMaterialLayer_2 =
        .HVACLib.Fundamentals.Media.Solids.Geothermal.Soil (
        cp=771,
        lambda=1.652,
        rho(displayUnit="kg/m3") = 3000),
    height_3=19.95,
    n_vertical_3=2,
    redeclare record GroundMaterialLayer_3 =
        .HVACLib.Fundamentals.Media.Solids.Geothermal.Soil (
        cp=782.6,
        lambda=2.764,
        rho(displayUnit="kg/m3") = 3000),
    height_4=40.05,
    n_vertical_4=4,
    redeclare record GroundMaterialLayer_4 =
        .HVACLib.Fundamentals.Media.Solids.Geothermal.Soil (
        cp=666.7,
        lambda=1.6,
        rho(displayUnit="kg/m3") = 3000),
    height_5=26.9,
    n_vertical_5=1,
    redeclare record GroundMaterialLayer_5 =
        .HVACLib.Fundamentals.Media.Solids.Geothermal.Soil (
        cp=666.7,
        lambda=1.6,
        rho(displayUnit="kg/m3") = 3000),
    T_ground_start=286.15,
    redeclare replaceable package Medium =
        .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC,
    lambda_pipe=0.42*0.31,
    n_horizontal_ground=5,
    d_ground=15,
    activateVerticalHeatFlowInGround=false,
    activateAmbientHeatFlow=false,
    groundBoundaryCondition=.HVACLib.Components.Geothermal.Utilities.GroundBoundaryConditionType.heatPort,
    T_fluid_start=parameters.T_initial_fluid)
                 annotation (Placement(transformation(extent={{-136,-246},{-96,-206}})));
  .HVACLib.Components.Sensors.Liquid.EnergyMeter energyMeter_BHX2(redeclare replaceable package Medium =
        .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC)                                                                                                 annotation (Placement(transformation(
        extent={{8,-6},{-8,6}},
        rotation=90,
        origin={-176,-142})));
  .HVACLib.Components.Sensors.Liquid.EnergyMeter energyMeter_BHX3(redeclare replaceable package Medium =
        .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC)                                                                                                 annotation (Placement(transformation(
        extent={{8,-6},{-8,6}},
        rotation=90,
        origin={-116,-142})));
  .HVACLib.Basics.GeneralPhysics.FlowScaling.IdealFlowScaling idealFlowScaling_in_BP2(atInlet=true, nParallel=parameters.n_BHXs_B2)
                                                                                     annotation (Placement(
        transformation(
        extent={{-10,-10},{10,10}},
        rotation=270,
        origin={-196,-176})));
  .HVACLib.Basics.GeneralPhysics.FlowScaling.IdealFlowScaling idealFlowScaling_out_BP1(atInlet=false, nParallel=
        parameters.n_BHXs_B2)                                                                        annotation (
      Placement(transformation(
        extent={{10,-10},{-10,10}},
        rotation=270,
        origin={-156,-176})));
  .HVACLib.Basics.GeneralPhysics.FlowScaling.IdealFlowScaling idealFlowScaling_in_BP3(atInlet=true, nParallel=parameters.n_BHXs_B3)
                                                                                     annotation (Placement(
        transformation(
        extent={{-10,-10},{10,10}},
        rotation=270,
        origin={-136,-176})));
  .HVACLib.Basics.GeneralPhysics.FlowScaling.IdealFlowScaling idealFlowScaling_out_BP3(atInlet=false, nParallel=
        parameters.n_BHXs_B3)                                                                        annotation (
      Placement(transformation(
        extent={{10,-10},{-10,10}},
        rotation=270,
        origin={-96,-176})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T sensorLiquid_T_in1(redeclare replaceable package Medium =
        .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC,                                                                                                      celsius=true)
                                                                                                                          annotation (Placement(transformation(extent={{-254,
            -130},{-242,-114}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T sensorLiquid_T_out1(redeclare replaceable package Medium =
        .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC,                                                                                                       celsius=true)
                                                                                                                           annotation (Placement(transformation(extent={{-230,
            -130},{-218,-114}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T sensorLiquid_T_in2(redeclare replaceable package Medium =
        .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC,                                                                                                      celsius=true)
                                                                                                                          annotation (Placement(transformation(extent={{-194,
            -130},{-182,-114}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T sensorLiquid_T_out2(redeclare replaceable package Medium =
        .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC,                                                                                                       celsius=true)
                                                                                                                           annotation (Placement(transformation(extent={{-170,
            -130},{-158,-114}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T sensorLiquid_T_in3(redeclare replaceable package Medium =
        .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC,                                                                                                      celsius=true)
                                                                                                                          annotation (Placement(transformation(extent={{-134,
            -130},{-122,-114}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T sensorLiquid_T_out3(redeclare replaceable package Medium =
        .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC,                                                                                                       celsius=true)
                                                                                                                           annotation (Placement(transformation(extent={{-110,
            -130},{-98,-114}})));
  .HVACLib.Components.Boundaries.Thermal.Temperature temperature_BP1[borehole_BP1.ground.n_vertical](T_fixed={284.35,284.75,
        285.05,285.25,285.35,285.45,285.35,285.25,285.05})
    annotation (Placement(transformation(extent={{10,-10},{-10,10}},
        rotation=180,
        origin={-252,-276})));
  .HVACLib.Components.Boundaries.Thermal.Temperature temperature_BP2[borehole_BP2.ground.n_vertical](T_fixed={284.35,284.75,
        285.05,285.25,285.35,285.45,285.35,285.25,285.05})
    annotation (Placement(transformation(extent={{10,-10},{-10,10}},
        rotation=180,
        origin={-252,-296})));
  .HVACLib.Components.Boundaries.Thermal.Temperature temperature_BP3[borehole_BP2.ground.n_vertical](T_fixed={284.35,284.75,
        285.05,285.25,285.35,285.45,285.35,285.25,285.05})
    annotation (Placement(transformation(extent={{10,-10},{-10,10}},
        rotation=180,
        origin={-252,-316})));
  .Modelica.Blocks.Routing.ExtractSignal splitRatios(nin=parameters.n_BHX, nout=parameters.n_BHX - 1) "use only values 1-4"
    annotation (Placement(transformation(extent={{-364,-218},{-344,-198}})));
  .HVACLib.Components.Sensors.Liquid.EnergyMeter energyMeter_BHX annotation (Placement(transformation(
        extent={{-8,6},{8,-6}},
        rotation=90,
        origin={-146,-44})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T sensorLiquid_T_BHXreturn(celsius=true) annotation (Placement(transformation(extent={{-6,8},{6,-8}},
        rotation=90,
        origin={8,-66})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T sensorLiquid_T_BHXsupply(celsius=true) annotation (Placement(transformation(extent={{6,8},{-6,-8}},
        rotation=90,
        origin={-290,-68})));
  .HVACLib.Components.Junctions.FlowSplit split_warm_HP1_HP2(switchPortsPosition=true) annotation (Placement(transformation(
        extent={{-8,10},{8,-10}},
        rotation=90,
        origin={-166,274})));
  .HVACLib.Components.ThermalStorages.BufferTank HotTank(
    redeclare record GeometryData =
        .HVACLib.Components.ThermalStorages.Utilities.Geometries.BufferStorageGeometryCylindric (
        n=6,
        addInletPortAtTop=true,
        addOutletPortAtTop=true,
        addInletPortAtMidTop=true,
        addOutletPortAtMidTop=false,
        addInletPortAtMid=false,
        addOutletPortAtMid=false,
        addInletPortAtMidBottom=false,
        addOutletPortAtMidBottom=false,
        addInletPortAtBottom=true,
        addOutletPortAtBottom=true,
        V_storage(displayUnit="l") = .Modelica.Constants.pi/4*HotTank.geometryData.D_i^2*HotTank.geometryData.H_storage,
        H_storage=0.92*2.1,
        D_i=1.0),
    Q_flow_retaining=100,
    dT_amb_mean_nominal=12,
    T_start=318.15)               annotation (Placement(transformation(
        extent={{20,-32},{-20,32}},
        rotation=0,
        origin={-346,148})));
  .HVACLib.Components.Boundaries.Thermal.Temperature temperature1[HotTank.geometryData.n](each T_fixed=291.15) annotation (Placement(transformation(
        extent={{-8,-8},{8,8}},
        rotation=180,
        origin={-312,144})));
  .HVACLib.Components.Junctions.FlowJoin join_warm_HP1_HP2(switchPortsPosition=true) annotation (Placement(transformation(
        extent={{-8,10},{8,-10}},
        origin={-192,308},
        rotation=270)));
  .HVACLib.Components.ThermalLoads.SimpleLoadHeating heatingConsumer(use_Q_flow_demand_fixed=false,
      use_T_secondary_fixed=true) annotation (Placement(transformation(
        extent={{-10,10},{10,-10}},
        rotation=270,
        origin={-486,244})));
  .HVACLib.Components.Boundaries.Thermal.Temperature temperature2[ColdTank.geometryData.n](each T_fixed=291.15) annotation (Placement(transformation(
        extent={{-8,-8},{8,8}},
        rotation=180,
        origin={152,142})));
  .HVACLib.Components.Junctions.FlowJoin flowJoin7(switchPortsPosition=true)
                                                 annotation (Placement(transformation(extent={{-8,10},{8,-10}},
                                                                                                              origin={-254,82},
        rotation=0)));
  .HVACLib.Components.Junctions.FlowSplit flowSplit2(specifySplitRatio=false)
                                                                            annotation (Placement(transformation(extent={{210,112},
            {226,132}})));
  .HVACLib.Components.Junctions.FlowJoin flowJoin9(steadyStateMassBalance=false, switchPortsPosition=true)
                                                 annotation (Placement(transformation(extent={{-8,-10},{8,10}},
                                                                                                              origin={-258,22},
        rotation=180)));
  .HVACLib.Components.ThermalLoads.SimpleLoadCooling coolingConsumer(
    use_Q_flow_demand_fixed=false,
    Q_flow_demand_fixed(displayUnit="W") = 8911,
    use_T_secondary_fixed=true,
    T_secondary_fixed=297.15)
    annotation (Placement(transformation(
        extent={{10,-10},{-10,10}},
        rotation=0,
        origin={214,272})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T tempSensor_cooling_return(celsius=true) annotation (Placement(transformation(extent={{188,220},
            {200,236}})));
  .HVACLib.Components.Turbomachines.SimplePump pump_hot_HP1(
    generatesFlowInClosedLoop=false,
    setFlowAtOutlet=true,
    flowChoice=.HVACLib.Components.Turbomachines.Utilities.SimpleFlowChoice.massFlowRate,
    use_m_flow_fixed=false,
    use_V_flow_fixed=false,
    V=0.001,
    eta_el=0.75,
    rho_nom(displayUnit="kg/m3") = 999.9,
    V_flow_nom=23.5/3600,
    dp_nom(displayUnit="Pa") = 22561,
    redeclare replaceable model EfficiencyCharacteristic =
        .HVACLib.Components.Turbomachines.Utilities.Characteristics.Efficiency.EfficiencyCharacteristicQuadratic (                                                   eta_BEP=0.77, V_flow_BEP=16.4/3600))   annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=270,
        origin={-166,232})));
  .HVACLib.Components.Junctions.FlowSplit flowSplit_RLTBorehole1(
    steadyStateMassBalance=true,
    splitRatio_fixed=0,
    switchPortsPosition=true,
    specifySplitRatio=true,
    use_splitRatio_fixed=false) annotation (Placement(transformation(
        extent={{-8,10},{8,-10}},
        rotation=180,
        origin={-34,22})));
  .HVACLib.Components.Junctions.FlowSplit flowSplit_RLTBorehole2(
    steadyStateMassBalance=true,
    splitRatio_fixed=0,
    switchPortsPosition=true,
    specifySplitRatio=true,
    use_splitRatio_fixed=false) annotation (Placement(transformation(
        extent={{8,10},{-8,-10}},
        rotation=180,
        origin={-38,62})));
  .HVACLib.Components.ThermalStorages.BufferTank ColdTank(
    redeclare record GeometryData =
        .HVACLib.Components.ThermalStorages.Utilities.Geometries.BufferStorageGeometryCylindric (
        n=5,
        addInletPortAtTop=true,
        addOutletPortAtTop=true,
        addInletPortAtMid=true,
        addOutletPortAtMid=true,
        addInletPortAtBottom=true,
        addOutletPortAtBottom=true,
        V_storage(displayUnit="l") = .Modelica.Constants.pi/4*ColdTank.geometryData.D_i^2*ColdTank.geometryData.H_storage,
        H_storage=0.934*3.250,
        D_i=1.3),
    Q_flow_retaining=100,
    dT_amb_mean_nominal=12,
    T_start=293.15)               annotation (Placement(transformation(
        extent={{20,-32},{-20,32}},
        rotation=0,
        origin={114,148})));
  .HVACLib.Components.Turbomachines.SimplePump pump_cooling_consumer(
    generatesFlowInClosedLoop=false,
    setFlowAtOutlet=true,
    flowChoice=.HVACLib.Components.Turbomachines.Utilities.SimpleFlowChoice.massFlowRate,
    use_m_flow_fixed=false,
    m_flow_fixed=6.52,
    use_V_flow_fixed=false,
    V=0.001,
    eta_el=0.75,
    rho_nom(displayUnit="kg/m3") = 999.9,
    V_flow_nom=23.5/3600,
    dp_nom(displayUnit="Pa") = 22561,
    redeclare replaceable model EfficiencyCharacteristic =
        .HVACLib.Components.Turbomachines.Utilities.Characteristics.Efficiency.EfficiencyCharacteristicQuadratic (                                                   eta_BEP=0.77, V_flow_BEP=16.4/3600))   annotation (Placement(transformation(
        extent={{-10,10},{10,-10}},
        rotation=0,
        origin={242,222})));
  .HVACLib.Components.Turbomachines.SimplePump pump_heating_consumer(
    generatesFlowInClosedLoop=true,
    setFlowAtOutlet=true,
    flowChoice=.HVACLib.Components.Turbomachines.Utilities.SimpleFlowChoice.massFlowRate,
    use_m_flow_fixed=false,
    m_flow_fixed=6.52,
    use_V_flow_fixed=false,
    V=0.001,
    eta_el=0.75,
    rho_nom(displayUnit="kg/m3") = 999.9,
    V_flow_nom=23.5/3600,
    dp_nom(displayUnit="Pa") = 22561,
    redeclare replaceable model EfficiencyCharacteristic =
        .HVACLib.Components.Turbomachines.Utilities.Characteristics.Efficiency.EfficiencyCharacteristicQuadratic (                                                   eta_BEP=0.77, V_flow_BEP=16.4/3600))   annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={-428,244})));
  .HVACLib.Components.Junctions.FlowSplit split_cold_HP1_HP2(switchPortsPosition=true, specifySplitRatio=false)
                                                                                                              annotation (Placement(transformation(
        extent={{-8,10},{8,-10}},
        rotation=270,
        origin={-66,184})));
  .HVACLib.Components.Turbomachines.SimplePump pump_cold_HP2(
    generatesFlowInClosedLoop=false,
    setFlowAtOutlet=true,
    flowChoice=.HVACLib.Components.Turbomachines.Utilities.SimpleFlowChoice.massFlowRate,
    use_m_flow_fixed=false,
    use_V_flow_fixed=false,
    V=0.001,
    eta_el=0.9,
    rho_nom(displayUnit="kg/m3") = 999.9,
    V_flow_nom=(1*50.5 + 0*11.88)/3600,
    dp_nom(displayUnit="Pa") = 1*60816 + 0*18783,
    redeclare replaceable model EfficiencyCharacteristic =
        .HVACLib.Components.Turbomachines.Utilities.Characteristics.Efficiency.EfficiencyCharacteristicQuadratic (                                                   eta_BEP=0.83, V_flow_BEP=67/3600))   annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={-66,212})));
  .HVACLib.Components.HeatPumps.LiquidLiquidHeatPump HP2(
    redeclare package Medium_b =
        .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC,
    redeclare package Medium_a =
        .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC,
    V_a=0.3,
    V_b=0.3,
    consumerSide_a=true,
    useControlBus=true,
    operationalMode=.HVACLib.Components.HeatPumps.Utilities.OperationalMode.heating,
    P_el_heating_nominal(displayUnit="kW") = 15000,
    Q_flow_heating_nominal(displayUnit="kW") = 75000,
    COPCalculation_heating=.HVACLib.Components.HeatPumps.Utilities.PerformanceCalculationChoice.carnotCOP,
    T_source_in_heating_nominal=283.15,
    T_sink_out_heating_nominal=313.15,
    T_b_start=278.15,
    T_a_start=313.15) annotation (Placement(transformation(
        extent={{13.9999,-20},{-13.9999,20}},
        rotation=270,
        origin={-26,234})));
  .HVACLib.Components.HeatPumps.LiquidLiquidHeatPump HP1(
    redeclare package Medium_b =
        .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC,
    redeclare package Medium_a =
        .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC,
    V_a=0.3,
    V_b=0.3,
    consumerSide_a=true,
    useControlBus=true,
    operationalMode=.HVACLib.Components.HeatPumps.Utilities.OperationalMode.heating,
    P_el_heating_nominal(displayUnit="kW") = 15000,
    Q_flow_heating_nominal(displayUnit="kW") = 75000,
    COPCalculation_heating=.HVACLib.Components.HeatPumps.Utilities.PerformanceCalculationChoice.carnotCOP,
    redeclare model QualityGrade_heating =
        .HVACLib.Components.HeatPumps.Utilities.QualityGrades.QualityGradeConstantNominalCarnot,
    T_source_in_heating_nominal=283.15,
    T_sink_out_heating_nominal=313.15,
    T_b_start=278.15,
    T_a_start=313.15) annotation (Placement(transformation(
        extent={{14,-20},{-14,20}},
        rotation=270,
        origin={-206,232})));
  .HVACLib.Components.Turbomachines.SimplePump pump_cold_HP1(
    generatesFlowInClosedLoop=false,
    setFlowAtOutlet=true,
    flowChoice=.HVACLib.Components.Turbomachines.Utilities.SimpleFlowChoice.massFlowRate,
    use_m_flow_fixed=false,
    use_V_flow_fixed=false,
    V=0.001,
    eta_el=0.9,
    rho_nom(displayUnit="kg/m3") = 999.9,
    V_flow_nom=(1*50.5 + 0*11.88)/3600,
    dp_nom(displayUnit="Pa") = 1*60816 + 0*18783,
    redeclare replaceable model EfficiencyCharacteristic =
        .HVACLib.Components.Turbomachines.Utilities.Characteristics.Efficiency.EfficiencyCharacteristicQuadratic (                                                   eta_BEP=0.83, V_flow_BEP=67/3600))   annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={-246,212})));
  .HVACLib.Components.Junctions.FlowJoin join_cold_HP1_HP2(switchPortsPosition=true) annotation (Placement(transformation(
        extent={{-8,10},{8,-10}},
        origin={-40,156},
        rotation=90)));
  .HVACLib.Components.Junctions.FlowJoin flowJoin10
                                                 annotation (Placement(transformation(extent={{-8,-10},{8,10}},
                                                                                                              origin={198,174},
        rotation=180)));
  .HVACLib.Components.Turbomachines.SimplePump pump_hot_HP2(
    generatesFlowInClosedLoop=false,
    setFlowAtOutlet=true,
    flowChoice=.HVACLib.Components.Turbomachines.Utilities.SimpleFlowChoice.massFlowRate,
    use_m_flow_fixed=false,
    use_V_flow_fixed=false,
    V=0.001,
    eta_el=0.75,
    rho_nom(displayUnit="kg/m3") = 999.9,
    V_flow_nom=23.5/3600,
    dp_nom(displayUnit="Pa") = 22561,
    redeclare replaceable model EfficiencyCharacteristic =
        .HVACLib.Components.Turbomachines.Utilities.Characteristics.Efficiency.EfficiencyCharacteristicQuadratic (                                                   eta_BEP=0.77, V_flow_BEP=16.4/3600))   annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=270,
        origin={14,232})));
  .HVACLib.Components.Junctions.FlowSplit      flowSplit           annotation (Placement(transformation(extent={{-8,10},{
            8,-10}},
        rotation=180,
        origin={-434,174})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T tempSensor_heating_return(celsius=true) annotation (Placement(transformation(extent={{-472,
            208},{-460,224}})));
  .HVACLib.Components.Turbomachines.SimplePump pump_BHXs(
    generatesFlowInClosedLoop=false,
    setFlowAtOutlet=true,
    flowChoice=.HVACLib.Components.Turbomachines.Utilities.SimpleFlowChoice.volumeFlowRate,
    use_m_flow_fixed=false,
    m_flow_fixed=10,
    use_V_flow_fixed=false,
    V=0.001,
    eta_el=0.795,
    rho_nom(displayUnit="kg/m3") = 999.9,
    V_flow_nom=40.7/3600,
    dp_nom(displayUnit="Pa") = 36686,
    redeclare replaceable model EfficiencyCharacteristic =
        .HVACLib.Components.Turbomachines.Utilities.Characteristics.Efficiency.EfficiencyCharacteristicQuadratic (                                                   eta_BEP=0.8, V_flow_BEP=50/3600))   annotation (Placement(transformation(
        extent={{-10,10},{10,-10}},
        rotation=270,
        origin={-256,-8})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T tempSensor_warm_out_HP1(celsius=true) annotation (Placement(transformation(
        extent={{6,-8},{-6,8}},
        rotation=270,
        origin={-186,288})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T tempSensor_warm_out_HP2(celsius=true) annotation (Placement(transformation(
        extent={{6,-8},{-6,8}},
        rotation=270,
        origin={-6,290})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T tempSensor_hot_tank_top_in(celsius=true) annotation (Placement(transformation(extent={{-290,
            172},{-302,188}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T tempSensor_warm_in_HP1(celsius=true) annotation (Placement(transformation(
        extent={{-6,-8},{6,8}},
        rotation=270,
        origin={-160,206})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T tempSensor_warm_in_HP2(celsius=true) annotation (Placement(transformation(
        extent={{-6,-8},{6,8}},
        rotation=270,
        origin={20,206})));
  .HVACLib.Components.Turbomachines.IdealFlowGenerator idealFlowGenerator(
    generatesFlowInClosedLoop=false,
    flowChoice=1,
    use_m_flow_fixed=false) annotation (Placement(transformation(extent={{168,112},{188,132}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_m_flow sensorLiquid_m_flow annotation (Placement(transformation(extent={{182,180},
            {166,168}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T tempSensor_hot_tank_top_in1(celsius=true)
                                                                                            annotation (Placement(transformation(extent={{-300,
            120},{-288,136}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_m_flow sensorLiquid_m_flow1 annotation (Placement(transformation(extent={{-378,
            168},{-394,180}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T tempSensor_warm_out_HP4(celsius=true) annotation (Placement(transformation(
        extent={{-6,-8},{6,8}},
        rotation=270,
        origin={-214,200})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T tempSensor_warm_out_HP5(celsius=true) annotation (Placement(transformation(
        extent={{-6,-8},{6,8}},
        rotation=270,
        origin={-34,200})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T tempSensor_warm_out_HP7(celsius=true) annotation (Placement(transformation(
        extent={{6,8},{-6,-8}},
        rotation=270,
        origin={-252,240})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T tempSensor_warm_out_HP8(celsius=true) annotation (Placement(transformation(
        extent={{6,8},{-6,-8}},
        rotation=270,
        origin={-72,240})));
  .HVACLib.Components.Sensors.Liquid.EnergyMeter energyMeter_warm_consumers annotation (Placement(transformation(
        extent={{-8,6},{8,-6}},
        rotation=90,
        origin={-448,202})));
  .HVACLib.Components.Sensors.Liquid.EnergyMeter energyMeter_warm_heatPumps annotation (Placement(transformation(
        extent={{-8,6},{8,-6}},
        rotation=90,
        origin={-278,210})));
  .HVACLib.Components.Sensors.Liquid.EnergyMeter energyMeter_warm_boreholeHeatExchangers annotation (Placement(transformation(
        extent={{-8,6},{8,-6}},
        rotation=270,
        origin={-410,90})));
  .HVACLib.Components.Sensors.Liquid.EnergyMeter energyMeter_cold_consumers annotation (Placement(transformation(
        extent={{8,-6},{-8,6}},
        rotation=270,
        origin={216,200})));
  .HVACLib.Components.Sensors.Liquid.EnergyMeter energyMeter_cold_heatPumps annotation (Placement(transformation(
        extent={{8,-6},{-8,6}},
        rotation=0,
        origin={14,178})));
  .HVACLib.Components.Sensors.Liquid.EnergyMeter energyMeter_cold_boreholeHeatExchangers annotation (Placement(transformation(
        extent={{-8,-6},{8,6}},
        rotation=270,
        origin={204,96})));
  .HVACLib.Components.Sensors.Liquid.EnergyMeter energyMeter_cold_freeCooling annotation (Placement(transformation(
        extent={{-8,6},{8,-6}},
        rotation=180,
        origin={-12,104})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T tempSensor_cold_tank_top_out(celsius=true) annotation (Placement(transformation(extent={{82,172},
            {70,188}})));
  .HVACLib.Components.Controllers.Controller controller_cooling_consumer(
    controllerType=.HVACLib.Components.Controllers.Utilities.ControllerType.PI,
    invertFeedback=true,
    yMax=9.52,
    yMin=controller_cooling_consumer.yMax*0.001,
    initType=.Modelica.Blocks.Types.Init.InitialOutput,
    y_start=controller_cooling_consumer.yMin,
    useConstantSetPoint=true,
    u_s_const=parameters.T_target_cooling_degC)          annotation (Placement(transformation(extent={{272,200},{252,180}})));
  .HVACLib.Components.Controllers.Controller controller_heating_consumer(
    controllerType=.HVACLib.Components.Controllers.Utilities.ControllerType.PI,
    invertFeedback=false,
    yMax=5.24,
    yMin=controller_heating_consumer.yMax*0.001,
    initType=.Modelica.Blocks.Types.Init.InitialOutput,
    y_start=controller_heating_consumer.yMin,
    alwaysOn=true,
    keepPrevious=false,
    useConstantSetPoint=true,
    u_s_const=parameters.T_target_heating_degC)          annotation (Placement(transformation(extent={{-476,282},{-456,302}})));
  .HVACLib.Basics.Blocks.Logical.SwitchConstants
                                 splitRatio_borehole_return1(u1=0.999, u3=0)
                                                             "1: total flow to cooling tank top, 0: flow to cooling tank bottom or heating tank bottom" annotation (Placement(transformation(extent={{102,
            -292},{82,-272}})));
  .HVACLib.Basics.Blocks.Logical.SwitchConstants
                                 splitRatio_borehole_return2(u1=0.999, u3=0)
                                                             "1: total flow to cooling tank bottom, 0: total flow to heating tank bottom" annotation (Placement(transformation(extent={{146,
            -226},{126,-206}})));
  .Modelica.Blocks.Continuous.FirstOrder firstOrder_split(
    k=1,
    T=80,
    initType=.Modelica.Blocks.Types.Init.InitialOutput,
    y_start=0.5,
    y(nominal=0.01))
                 annotation (Placement(transformation(extent={{114,-226},{94,-206}})));
  .Modelica.Blocks.Logical.Hysteresis hotTankTempHyst(uLow=40, uHigh=50)
    "True if hot tank bottom temperature is cold enough"
    annotation (Placement(transformation(extent={{216,-226},{196,-206}})));
  .Modelica.Blocks.Math.Gain m_flow_cold_target(k=2*parameters.m_flow_max_cold_HP) annotation (Placement(transformation(extent={{408,-70},
            {388,-50}})));
  .Modelica.Blocks.Math.Gain m_flow_hot_target(k=2*parameters.m_flow_max_warm_HP) annotation (Placement(transformation(extent={{408,
            -130},{388,-110}})));
  .Modelica.Blocks.Nonlinear.Limiter limiter_warm_HP1(uMax=parameters.m_flow_max_warm_HP,
      uMin=0.01)                                                                         annotation (Placement(transformation(extent={{364,
            -110},{344,-90}})));
  .Modelica.Blocks.Nonlinear.Limiter limiter_warm_HP2(uMax=parameters.m_flow_max_warm_HP,
      uMin=0)                                                                         annotation (Placement(transformation(extent={{314,
            -140},{294,-120}})));
  .Modelica.Blocks.Math.Feedback diffHotFlow annotation (Placement(transformation(extent={{342,-120},{322,-140}})));
  .Modelica.Blocks.Nonlinear.Limiter limiter_cold_HP1(uMax=parameters.m_flow_max_cold_HP,
      uMin=0.05)                                                                         annotation (Placement(transformation(extent={{364,-50},
            {344,-30}})));
  .Modelica.Blocks.Nonlinear.Limiter limiter_cold_HP2(uMax=parameters.m_flow_max_cold_HP,
      uMin=0)                                                                         annotation (Placement(transformation(extent={{314,-80},
            {294,-60}})));
  .Modelica.Blocks.Math.Feedback diffColdFlow annotation (Placement(transformation(extent={{342,-60},{322,-80}})));
  .Modelica.Blocks.Math.Feedback difference[parameters.n_BHX]
    annotation (Placement(transformation(extent={{-354,-260},{-374,-240}})));
  .HVACLib.Components.Controllers.Controller controller_HotTank_TopTemperature(
    controllerType=.HVACLib.Components.Controllers.Utilities.ControllerType.PI,
    Ti=60,
    yMax=1,
    yMin=0,
    initType=.Modelica.Blocks.Types.Init.InitialOutput,
    y_start=controller_heating_consumer.yMin,
    alwaysOn=true,
    keepPrevious=false,
    useConstantSetPoint=true,
    u_s_const=parameters.T_target_heating_HP_degC)
                        annotation (Placement(transformation(extent={{500,-76},{480,-56}})));
  .HVACLib.Components.Controllers.Controller controller_ColdTank_BottomTemperature(
    controllerType=.HVACLib.Components.Controllers.Utilities.ControllerType.PI,
    invertFeedback=true,
    Ti=60,
    yMax=1,
    yMin=0,
    initType=.Modelica.Blocks.Types.Init.InitialOutput,
    y_start=controller_heating_consumer.yMin,
    alwaysOn=true,
    keepPrevious=false,
    useConstantSetPoint=true,
    u_s_const=parameters.T_target_cooling_HP_degC)
                        annotation (Placement(transformation(extent={{500,-126},{480,-106}})));
  .Modelica.Blocks.Math.Max max1 annotation (Placement(transformation(extent={{452,-100},{432,-80}})));
  .Modelica.Blocks.Logical.Greater activeHeating annotation (Placement(transformation(extent={{494,110},{474,130}})));
  .Modelica.Blocks.Logical.Hysteresis coldTankTempHyst_reheatingColdTank_BHXcompare(uLow=0, uHigh=1) "True if cold tank bottom temperature is colder than T_BHX_return" annotation (Placement(transformation(extent={{218,
            -282},{198,-262}})));
  .Modelica.Blocks.Math.Feedback feedback annotation (Placement(transformation(extent={{248,-282},{228,-262}})));
  .Modelica.Blocks.MathBoolean.And
                              and1(nu=3)
                                   annotation (Placement(transformation(extent={{146,-292},{126,-272}})));
  .Modelica.Blocks.Logical.Hysteresis coldTankTempHyst_reheatingColdTank(
    uLow=14,
    uHigh=16,
    pre_y_start=true) "True if cold tank bottom temperature is colder than set temperature" annotation (Placement(transformation(extent={{218,
            -322},{198,-302}})));
  .Modelica.Blocks.Logical.Not not1 annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=180,
        origin={178,-312})));
  .Modelica.Blocks.Logical.Not not2 annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=180,
        origin={176,-236})));
  .HVACLib.Basics.Blocks.Logical.SwitchConstants switchBetweenHighAndMediumFlow[parameters.n_BHX](each u1=1, each u3=0.5)
    "factor of flow reduction f[i] for each section i"
    annotation (Placement(transformation(extent={{-444,-290},{-464,-270}})));
  .Modelica.Blocks.Logical.Not not4
    annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=180,
        origin={-360,-294})));
  .Modelica.Blocks.Logical.And noFlowForHeatingAndCooling
    annotation (Placement(transformation(extent={{-390,-290},{-410,-270}})));
  .HVACLib.Basics.FileReader.FileReader heatingDemand(
    inputDataPath=.Modelica.Utilities.Files.loadResource("modelica://HVACLib//Resources//InputData//Examples//"),
    inputFileName="ExampleBHX_HeatingDemand.txt",
    smoothness=.Modelica.Blocks.Types.Smoothness.LinearSegments,
    timeEvents=.Modelica.Blocks.Types.TimeEvents.NoTimeEvents)
    annotation (Placement(transformation(extent={{-530,242},{-510,262}})));
  .HVACLib.Basics.FileReader.FileReader coolingDemand(
    inputDataPath=.Modelica.Utilities.Files.loadResource("modelica://HVACLib//Resources//InputData//Examples//"),
    inputFileName="ExampleBHX_CoolingDemand.txt",
    smoothness=.Modelica.Blocks.Types.Smoothness.LinearSegments,
    timeEvents=.Modelica.Blocks.Types.TimeEvents.NoTimeEvents)
    annotation (Placement(transformation(extent={{184,284},{204,304}})));
  .HVACLib.Components.Controllers.HeatPumpControl.ContinuousTempControl heatPumpTempControl1(
    T_target=if heatPumpTempControl1.condenserOutletTempIsControlled then parameters.T_target_heating_HP_degC + 273.15 else
        parameters.T_target_cooling_HP_degC + 273.15,
    P_el_min=parameters.P_el_HP_min,
    P_el_max=parameters.P_el_HP_max,
    alwaysOn=false,
    alwaysControlCondeserOutletTemp=false)
                          annotation (Placement(transformation(extent={{364,98},{344,110}})));
  .HVACLib.Components.Controllers.HeatPumpControl.ContinuousTempControl heatPumpTempControl2(
    T_target=if heatPumpTempControl1.condenserOutletTempIsControlled then parameters.T_target_heating_HP_degC + 273.15 else
        parameters.T_target_cooling_HP_degC + 273.15,
    P_el_min=parameters.P_el_HP_min,
    P_el_max=parameters.P_el_HP_max,
    alwaysOn=false,
    alwaysControlCondeserOutletTemp=false)
                          annotation (Placement(transformation(extent={{364,48},{344,60}})));
  .Modelica.Blocks.Logical.And and2 annotation (Placement(transformation(extent={{404,90},{384,110}})));
  .Modelica.Blocks.Logical.GreaterThreshold and3[2] annotation (Placement(transformation(extent={{442,90},{422,110}})));
  .Modelica.Blocks.Logical.And and4 annotation (Placement(transformation(extent={{404,40},{384,60}})));
  .Modelica.Blocks.Logical.GreaterThreshold and5[2] annotation (Placement(transformation(extent={{442,40},{422,60}})));
  inner .HVACLib.Basics.EnergyStatisticsModel.EnergyStats energyStats
    annotation (Placement(transformation(extent={{-552,338},{-532,358}})));
  .HVACLib.Components.Geothermal.BoreholeHXDoubleU         borehole_BP4(
    n_layers=5,
    height_1=5.1,
    n_vertical_1=1,
    redeclare replaceable record GroundMaterialLayer_1 = .HVACLib.Fundamentals.Media.Solids.Geothermal.Soil (
        cp=833.3,
        lambda=2.4,
        rho(displayUnit="kg/m3") = 3000),
    height_2=7.7,
    n_vertical_2=1,
    redeclare record GroundMaterialLayer_2 = .HVACLib.Fundamentals.Media.Solids.Geothermal.Soil (
        cp=771,
        lambda=1.652,
        rho(displayUnit="kg/m3") = 3000),
    height_3=19.95,
    n_vertical_3=2,
    redeclare record GroundMaterialLayer_3 = .HVACLib.Fundamentals.Media.Solids.Geothermal.Soil (
        cp=782.6,
        lambda=2.764,
        rho(displayUnit="kg/m3") = 3000),
    height_4=40.05,
    n_vertical_4=4,
    redeclare record GroundMaterialLayer_4 = .HVACLib.Fundamentals.Media.Solids.Geothermal.Soil (
        cp=666.7,
        lambda=1.6,
        rho(displayUnit="kg/m3") = 3000),
    height_5=26.9,
    n_vertical_5=1,
    redeclare record GroundMaterialLayer_5 = .HVACLib.Fundamentals.Media.Solids.Geothermal.Soil (
        cp=666.7,
        lambda=1.6,
        rho(displayUnit="kg/m3") = 3000),
    T_ground_start=286.53,
    redeclare replaceable package Medium = .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC,
    lambda_pipe=0.42*0.31,
    n_horizontal_ground=5,
    d_ground=15,
    activateVerticalHeatFlowInGround=false,
    activateAmbientHeatFlow=false,
    groundBoundaryCondition=.HVACLib.Components.Geothermal.Utilities.GroundBoundaryConditionType.heatPort,
    T_fluid_start=parameters.T_initial_fluid)
                 annotation (Placement(transformation(extent={{-76,-246},{-36,-206}})));
  .HVACLib.Components.Sensors.Liquid.EnergyMeter         energyMeter_BHX4(redeclare replaceable package Medium =
        .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC)                                                                                                         annotation (Placement(transformation(
        extent={{8,-6},{-8,6}},
        rotation=90,
        origin={-56,-142})));
  .HVACLib.Basics.GeneralPhysics.FlowScaling.IdealFlowScaling         idealFlowScaling_in_BP4(atInlet=true, nParallel=parameters.n_BHXs_B4)
                                                                                     annotation (Placement(
        transformation(
        extent={{-10,-10},{10,10}},
        rotation=270,
        origin={-76,-176})));
  .HVACLib.Basics.GeneralPhysics.FlowScaling.IdealFlowScaling         idealFlowScaling_out_BP4(atInlet=false, nParallel=
        parameters.n_BHXs_B4)                                                                        annotation (
      Placement(transformation(
        extent={{10,-10},{-10,10}},
        rotation=270,
        origin={-36,-176})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T         sensorLiquid_T_in4(redeclare replaceable package Medium =
        .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC, celsius=true)                                                    annotation (Placement(transformation(extent={{-74,
            -130},{-62,-114}})));
  .HVACLib.Components.Sensors.Liquid.SensorLiquid_T         sensorLiquid_T_out4(redeclare replaceable package Medium =
        .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC, celsius=true)                                                     annotation (Placement(transformation(extent={{-50,
            -130},{-38,-114}})));
  .HVACLib.Components.Boundaries.Thermal.Temperature         temperature_BP4[borehole_BP2.ground.n_vertical](T_fixed={284.35,284.75,
        285.05,285.25,285.35,285.45,285.35,285.25,285.05})
    annotation (Placement(transformation(extent={{10,-10},{-10,10}},
        rotation=180,
        origin={-252,-336})));
  inner .HVACLib.Basics.Globals globals annotation (Placement(transformation(extent={{-518,338},{-498,358}})));
equation

  connect(product3.y, sumActiveBoreholes.u)
    annotation (Line(points={{-457,-202},{-450,-202},{-450,-214},{-444.8,-214}},
                                                                             color={0,0,127}));
  connect(product3.y,division. u1) annotation (Line(points={{-457,-202},{-406,-202}},                                 color={0,0,127}));
  connect(exp_n_BHX_BPs.y, sumBoreholes.u)
    annotation (Line(points={{-491,-196},{-486.2,-196},{-486.2,-174},{-422.8,-174}},
                                                                             color={0,0,127}));
  connect(sumBoreholes.y, division1.u2) annotation (Line(points={{-413.6,-174},{-406,-174}},
                                                                                           color={0,0,127}));
  connect(sumActiveBoreholes.y, division1.u1)
    annotation (Line(points={{-435.6,-214},{-428,-214},{-428,-162},{-406,-162}},
                                                                             color={0,0,127}));
  connect(division1.y,V_flow_BHE_supply. u) annotation (Line(points={{-383,-168},{-366,-168}},   color={0,0,127}));

  for i in 1:parameters.n_BHX loop
    connect(hysteresis_shutDown[i].y, flowOffIfTrue[i].u[1])
      annotation (Line(points={{-405,-250},{-424,-250},{-424,-249.05}},
                                                                     color={255,0,255}));
  connect(noFlowForHeatingAndCooling.y, flowOffIfTrue[i].u[2])
    annotation (Line(points={{-411,-280},{-418,-280},{-418,-246.95},{-424,-246.95}},
                                                                                   color={255,0,255}));

  connect(noFlowForHeatingAndCooling.y, switchBetweenHighAndMediumFlow[i].u2)
    annotation (Line(points={{-411,-280},{-442,-280}},                       color={255,0,255}));

      connect(sensorLiquid_T_out1.signal, difference[i].u2)
    annotation (Line(points={{-224,-113},{-224,-100},{-326,-100},{-326,-266},{-364,-266},{-364,-258}},
                                                                                                     color={0,0,127},
      pattern=LinePattern.Dash));

  connect(sensorLiquid_T_in1.signal, difference[i].u1)
    annotation (Line(points={{-248,-113},{-248,-100},{-326,-100},{-326,-250},{-356,-250}},color={0,0,127},
      pattern=LinePattern.Dash));
    connect(sumActiveBoreholes.y, division[i].u2) annotation (Line(points={{-435.6,-214},{-406,-214}},
                                                                                                   color={0,0,127}));

  end for;
  connect(energyMeter_BHX1.flowPort_supply_out,idealFlowScaling_in_BP1. flowPort_in) annotation (Line(
      points={{-240,-150},{-240,-158},{-256,-158},{-256,-166}},
      color={37,83,157},
      thickness=0.5));
  connect(energyMeter_BHX1.flowPort_return_in,idealFlowScaling_out_BP2. flowPort_out) annotation (Line(
      points={{-232,-150},{-232,-158},{-216,-158},{-216,-166}},
      color={37,83,157},
      thickness=0.5));
  connect(idealFlowScaling_in_BP1.flowPort_out,borehole_BP1. flowPort_in) annotation (Line(
      points={{-256,-186},{-256,-198},{-240,-198},{-240,-206}},
      color={37,83,157},
      thickness=0.5));
  connect(borehole_BP1.flowPort_out,idealFlowScaling_out_BP2. flowPort_in) annotation (Line(
      points={{-232,-206},{-232,-198},{-216,-198},{-216,-186}},
      color={37,83,157},
      thickness=0.5));
  connect(energyMeter_BHX2.flowPort_supply_out,idealFlowScaling_in_BP2. flowPort_in) annotation (Line(
      points={{-180,-150},{-180,-158},{-196,-158},{-196,-166}},
      color={37,83,157},
      thickness=0.5));
  connect(energyMeter_BHX2.flowPort_return_in,idealFlowScaling_out_BP1. flowPort_out) annotation (Line(
      points={{-172,-150},{-172,-158},{-156,-158},{-156,-166}},
      color={37,83,157},
      thickness=0.5));
  connect(energyMeter_BHX3.flowPort_supply_out,idealFlowScaling_in_BP3. flowPort_in) annotation (Line(
      points={{-120,-150},{-120,-158},{-136,-158},{-136,-166}},
      color={37,83,157},
      thickness=0.5));
  connect(energyMeter_BHX3.flowPort_return_in,idealFlowScaling_out_BP3. flowPort_out) annotation (Line(
      points={{-112,-150},{-112,-158},{-96,-158},{-96,-166}},
      color={37,83,157},
      thickness=0.5));
  connect(idealFlowScaling_in_BP2.flowPort_out,borehole_BP2. flowPort_in) annotation (Line(
      points={{-196,-186},{-196,-198},{-180,-198},{-180,-206}},
      color={37,83,157},
      thickness=0.5));
  connect(borehole_BP2.flowPort_out,idealFlowScaling_out_BP1. flowPort_in) annotation (Line(
      points={{-172,-206},{-172,-198},{-156,-198},{-156,-186}},
      color={37,83,157},
      thickness=0.5));
  connect(idealFlowScaling_in_BP3.flowPort_out,borehole_BP3. flowPort_in) annotation (Line(
      points={{-136,-186},{-136,-198},{-120,-198},{-120,-206}},
      color={37,83,157},
      thickness=0.5));
  connect(idealFlowScaling_out_BP3.flowPort_in,borehole_BP3. flowPort_out) annotation (Line(
      points={{-96,-186},{-96,-198},{-112,-198},{-112,-206}},
      color={37,83,157},
      thickness=0.5));
  connect(temperature_BP1.heatPort,borehole_BP1. heatPort_outside) annotation (Line(points={{-242,-276},{-208,-276},{
          -208,-226},{-216,-226}},                                                                                                        color={163,28,3}));
  connect(temperature_BP2.heatPort,borehole_BP2. heatPort_outside) annotation (Line(points={{-242,-296},{-148,-296},{
          -148,-226},{-156,-226}},                                                                                                     color={163,28,3}));
  connect(temperature_BP3.heatPort,borehole_BP3. heatPort_outside) annotation (Line(points={{-242,-316},{-86,-316},{-86,
          -226},{-96,-226}},                                                                                                           color={163,28,3}));
  connect(sensorLiquid_T_out3.flowPort_in,energyMeter_BHX3. flowPort_return_out) annotation (Line(
      points={{-110,-128},{-112,-128},{-112,-134}},
      color={37,83,157},
      thickness=0.5));
  connect(sensorLiquid_T_in3.flowPort_out,energyMeter_BHX3. flowPort_supply_in) annotation (Line(
      points={{-122.2,-128},{-120,-128},{-120,-134}},
      color={37,83,157},
      thickness=0.5));
  connect(sensorLiquid_T_out2.flowPort_in,energyMeter_BHX2. flowPort_return_out) annotation (Line(
      points={{-170,-128},{-172,-128},{-172,-134}},
      color={37,83,157},
      thickness=0.5));
  connect(sensorLiquid_T_in2.flowPort_out,energyMeter_BHX2. flowPort_supply_in) annotation (Line(
      points={{-182.2,-128},{-180,-128},{-180,-134}},
      color={37,83,157},
      thickness=0.5));
  connect(sensorLiquid_T_out1.flowPort_in,energyMeter_BHX1. flowPort_return_out) annotation (Line(
      points={{-230,-128},{-232,-128},{-232,-134}},
      color={37,83,157},
      thickness=0.5));
  connect(multiFlowSplit1.flowPort_out[1],sensorLiquid_T_in1. flowPort_in) annotation (Line(
      points={{-296,-98},{-296,-128},{-254,-128}},
      color={37,83,157},
      thickness=0.5));
  connect(multiFlowSplit1.flowPort_out[2],sensorLiquid_T_in2. flowPort_in) annotation (Line(
      points={{-296,-98},{-296,-106},{-198,-106},{-198,-128},{-194,-128}},
      color={37,83,157},
      thickness=0.5));
  connect(multiFlowSplit1.flowPort_out[3],sensorLiquid_T_in3. flowPort_in) annotation (Line(
      points={{-296,-98},{-296,-106},{-142,-106},{-142,-128},{-134,-128}},
      color={37,83,157},
      thickness=0.5));
  connect(multiFlowJoin1.flowPort_in[1],sensorLiquid_T_out1. flowPort_out) annotation (Line(
      points={{2,-100},{2,-106},{-208,-106},{-208,-128},{-218.2,-128}},
      color={37,83,157},
      thickness=0.5));
  connect(multiFlowJoin1.flowPort_in[2],sensorLiquid_T_out2. flowPort_out) annotation (Line(
      points={{2,-100},{2,-106},{-148,-106},{-148,-128},{-158.2,-128}},
      color={37,83,157},
      thickness=0.5));
  connect(multiFlowJoin1.flowPort_in[3],sensorLiquid_T_out3. flowPort_out) annotation (Line(
      points={{2,-100},{2,-106},{-90,-106},{-90,-128},{-98.2,-128}},
      color={37,83,157},
      thickness=0.5));
  connect(sensorLiquid_T_in1.flowPort_out,energyMeter_BHX1. flowPort_supply_in) annotation (Line(
      points={{-242.2,-128},{-240,-128},{-240,-134}},
      color={37,83,157},
      thickness=0.5));
  connect(flowOffIfTrue.y, switchBetweenOnAndOff.u2)
    annotation (Line(points={{-436.9,-248},{-482,-248}},
                                                       color={255,0,255}));
  connect(energyMeter_BHX.flowPort_return_out, sensorLiquid_T_BHXsupply.flowPort_in) annotation (Line(
      points={{-150,-52},{-296,-52},{-296,-62}},
      color={37,83,157},
      thickness=0.5));
  connect(energyMeter_BHX.flowPort_supply_in, sensorLiquid_T_BHXreturn.flowPort_out) annotation (Line(
      points={{-142,-52},{2,-52},{2,-60.2}},
      color={37,83,157},
      thickness=0.5));
  connect(sensorLiquid_T_BHXreturn.flowPort_in, multiFlowJoin1.flowPort_out) annotation (Line(
      points={{2,-72},{2,-84}},
      color={37,83,157},
      thickness=0.5));
  connect(sensorLiquid_T_BHXsupply.flowPort_out, multiFlowSplit1.flowPort_in) annotation (Line(
      points={{-296,-73.8},{-296,-82}},
      color={37,83,157},
      thickness=0.5));

  connect(flowJoin7.flowPort_out,flowJoin9. flowPort_in_a) annotation (Line(
      points={{-256,74},{-256,30}},
      color={37,83,157},
      thickness=0.5));
  connect(temperature2.heatPort,ColdTank. heatPort_ambient) annotation (Line(points={{144,142},{128,142},{128,148}},
                                                                                                             color={163,28,3}));
  connect(pump_cold_HP2.flowPort_in,split_cold_HP1_HP2. flowPort_out_a) annotation (Line(
      points={{-66,202},{-66,190}},
      color={37,83,157},
      thickness=0.5));
  connect(pump_cold_HP1.flowPort_in,split_cold_HP1_HP2. flowPort_out_b) annotation (Line(
      points={{-246,202},{-246,182},{-74,182}},
      color={37,83,157},
      thickness=0.5));
  connect(flowSplit_RLTBorehole2.flowPort_in,flowSplit_RLTBorehole1. flowPort_out_b) annotation (Line(
      points={{-36,54},{-36,30}},
      color={37,83,157},
      thickness=0.5));
  connect(split_warm_HP1_HP2.flowPort_out_a,pump_hot_HP1. flowPort_in) annotation (Line(
      points={{-166,268},{-166,242}},
      color={37,83,157},
      thickness=0.5));
  connect(HotTank.heatPort_ambient,temperature1. heatPort) annotation (Line(points={{-332,148},{-326,148},{-326,144},{
          -320,144}},                                                                                         color={191,0,0}));
  connect(coolingConsumer.flowPort_out, tempSensor_cooling_return.flowPort_in)
    annotation (Line(
      points={{204,272},{182,272},{182,222},{188,222}},
      color={37,83,157},
      thickness=0.5));
  connect(tempSensor_heating_return.flowPort_in, heatingConsumer.flowPort_out)
    annotation (Line(
      points={{-472,210},{-486,210},{-486,234}},
      color={37,83,157},
      thickness=0.5));
  connect(pump_heating_consumer.flowPort_out, heatingConsumer.flowPort_in) annotation (Line(
      points={{-428,254},{-428,272},{-486,272},{-486,254}},
      color={37,83,157},
      thickness=0.5));
  connect(flowJoin9.flowPort_out,pump_BHXs. flowPort_in) annotation (Line(
      points={{-256,14},{-256,2}},
      color={37,83,157},
      thickness=0.5));
  connect(join_warm_HP1_HP2.flowPort_in_b,tempSensor_warm_out_HP1. flowPort_out) annotation (Line(
      points={{-192,301.8},{-192,293.8}},
      color={37,83,157},
      thickness=0.5));
  connect(tempSensor_warm_out_HP1.flowPort_in,HP1. flowPort_out_a) annotation (Line(
      points={{-192,282},{-191.714,282},{-191.714,246}},
      color={37,83,157},
      thickness=0.5));
  connect(tempSensor_warm_out_HP2.flowPort_in,HP2. flowPort_out_a) annotation (Line(
      points={{-12,284},{-12,248},{-11.7143,248}},
      color={37,83,157},
      thickness=0.5));
  connect(tempSensor_hot_tank_top_in.flowPort_out,HotTank. flowPort_top_in) annotation (Line(
      points={{-301.8,174},{-326,174}},
      color={37,83,157},
      thickness=0.5));
  connect(pump_hot_HP1.flowPort_out,tempSensor_warm_in_HP1. flowPort_in) annotation (Line(
      points={{-166,222},{-166,212}},
      color={37,83,157},
      thickness=0.5));
  connect(tempSensor_warm_in_HP1.flowPort_out,HP1. flowPort_in_a) annotation (Line(
      points={{-166,200.2},{-166,194},{-191.714,194},{-191.714,218}},
      color={37,83,157},
      thickness=0.5));
  connect(pump_hot_HP2.flowPort_out,tempSensor_warm_in_HP2. flowPort_in) annotation (Line(
      points={{14,222},{14,212}},
      color={37,83,157},
      thickness=0.5));
  connect(tempSensor_warm_in_HP2.flowPort_out,HP2. flowPort_in_a) annotation (Line(
      points={{14,200.2},{14,194},{-12,194},{-12,220},{-11.7143,220}},
      color={37,83,157},
      thickness=0.5));
  connect(ColdTank.flowPort_bottom_out,idealFlowGenerator. flowPort_in) annotation (Line(
      points={{134,122},{168,122}},
      color={37,83,157},
      thickness=0.5));
  connect(idealFlowGenerator.flowPort_out,flowSplit2. flowPort_in) annotation (Line(
      points={{188,122},{212,122}},
      color={37,83,157},
      thickness=0.5));
  connect(ColdTank.flowPort_top_in,sensorLiquid_m_flow. flowPort_out) annotation (Line(
      points={{134,174},{166,174}},
      color={37,83,157},
      thickness=0.5));
  connect(sensorLiquid_m_flow.flowPort_in,flowJoin10. flowPort_out) annotation (Line(
      points={{182,174},{191.8,174}},
      color={37,83,157},
      thickness=0.5));
  connect(sensorLiquid_m_flow.signal,idealFlowGenerator. m_flow_input) annotation (Line(points={{174,167},{174,134}},                                        color={0,0,127}));
  connect(tempSensor_hot_tank_top_in1.flowPort_in,HotTank. flowPort_bottom_out) annotation (Line(
      points={{-300,122},{-326,122}},
      color={37,83,157},
      thickness=0.5));
  connect(flowSplit.flowPort_in, sensorLiquid_m_flow1.flowPort_out) annotation (Line(
      points={{-428,174},{-394,174}},
      color={37,83,157},
      thickness=0.5));
  connect(sensorLiquid_m_flow1.flowPort_in,HotTank. flowPort_top_out) annotation (Line(
      points={{-378,174},{-366,174}},
      color={37,83,157},
      thickness=0.5));
  connect(HP1.flowPort_out_b,tempSensor_warm_out_HP4. flowPort_in) annotation (Line(
      points={{-220.286,218},{-220.286,219},{-220,219},{-220,206}},
      color={37,83,157},
      thickness=0.5));
  connect(tempSensor_warm_out_HP4.flowPort_out,join_cold_HP1_HP2. flowPort_in_a) annotation (Line(
      points={{-220,194.2},{-220,154},{-48,154}},
      color={37,83,157},
      thickness=0.5));
  connect(HP2.flowPort_out_b,tempSensor_warm_out_HP5. flowPort_in) annotation (Line(
      points={{-40.2857,220},{-40,220},{-40,206}},
      color={37,83,157},
      thickness=0.5));
  connect(tempSensor_warm_out_HP5.flowPort_out,join_cold_HP1_HP2. flowPort_in_b) annotation (Line(
      points={{-40,194.2},{-40,162.2}},
      color={37,83,157},
      thickness=0.5));
  connect(pump_cold_HP1.flowPort_out,tempSensor_warm_out_HP7. flowPort_in) annotation (Line(
      points={{-246,222},{-246,234}},
      color={37,83,157},
      thickness=0.5));
  connect(tempSensor_warm_out_HP7.flowPort_out,HP1. flowPort_in_b) annotation (Line(
      points={{-246,245.8},{-246,256},{-220.286,256},{-220.286,246}},
      color={37,83,157},
      thickness=0.5));
  connect(pump_cold_HP2.flowPort_out,tempSensor_warm_out_HP8. flowPort_in) annotation (Line(
      points={{-66,222},{-66,234}},
      color={37,83,157},
      thickness=0.5));
  connect(tempSensor_warm_out_HP8.flowPort_out,HP2. flowPort_in_b) annotation (Line(
      points={{-66,245.8},{-66,256},{-40.2857,256},{-40.2857,248}},
      color={37,83,157},
      thickness=0.5));
  connect(energyMeter_warm_consumers.flowPort_supply_out,pump_heating_consumer. flowPort_in) annotation (Line(
      points={{-444,210},{-428,210},{-428,234}},
      color={37,83,157},
      thickness=0.5));
  connect(tempSensor_heating_return.flowPort_out,energyMeter_warm_consumers. flowPort_return_in) annotation (Line(
      points={{-460.2,210},{-452,210}},
      color={37,83,157},
      thickness=0.5));
  connect(energyMeter_warm_boreholeHeatExchangers.flowPort_supply_out,flowJoin9. flowPort_in_b) annotation (Line(
      points={{-414,82},{-414,22},{-264.2,22}},
      color={37,83,157},
      thickness=0.5));
  connect(flowSplit_RLTBorehole2.flowPort_out_a,energyMeter_warm_boreholeHeatExchangers. flowPort_return_in) annotation (Line(
      points={{-44,62},{-406,62},{-406,82}},
      color={37,83,157},
      thickness=0.5));
  connect(flowSplit_RLTBorehole2.flowPort_out_b,energyMeter_cold_freeCooling. flowPort_return_in) annotation (Line(
      points={{-36,70},{-36,100},{-20,100}},
      color={37,83,157},
      thickness=0.5));
  connect(energyMeter_cold_freeCooling.flowPort_supply_out,flowJoin7. flowPort_in_a) annotation (Line(
      points={{-20,108},{-256,108},{-256,90}},
      color={37,83,157},
      thickness=0.5));
  connect(tempSensor_hot_tank_top_in1.flowPort_out,energyMeter_warm_heatPumps. flowPort_supply_in) annotation (Line(
      points={{-288.2,122},{-274,122},{-274,202}},
      color={37,83,157},
      thickness=0.5));
  connect(energyMeter_warm_heatPumps.flowPort_supply_out,split_warm_HP1_HP2. flowPort_in) annotation (Line(
      points={{-274,218},{-274,276},{-174,276}},
      color={37,83,157},
      thickness=0.5));
  connect(join_warm_HP1_HP2.flowPort_out,energyMeter_warm_heatPumps. flowPort_return_in) annotation (Line(
      points={{-200,310},{-282,310},{-282,218}},
      color={37,83,157},
      thickness=0.5));
  connect(energyMeter_warm_heatPumps.flowPort_return_out,tempSensor_hot_tank_top_in. flowPort_in) annotation (Line(
      points={{-282,202},{-282,174},{-290,174}},
      color={37,83,157},
      thickness=0.5));
  connect(flowSplit2.flowPort_out_a,energyMeter_cold_boreholeHeatExchangers. flowPort_supply_in) annotation (Line(
      points={{220,114},{220,108},{208,108},{208,104}},
      color={37,83,157},
      thickness=0.5));
  connect(energyMeter_cold_boreholeHeatExchangers.flowPort_supply_out,flowJoin7. flowPort_in_b) annotation (Line(
      points={{208,88},{208,82},{-247.8,82}},
      color={37,83,157},
      thickness=0.5));
  connect(energyMeter_cold_boreholeHeatExchangers.flowPort_return_in,flowSplit_RLTBorehole1. flowPort_out_a) annotation (Line(
      points={{200,88},{200,22},{-28,22}},
      color={37,83,157},
      thickness=0.5));
  connect(energyMeter_cold_boreholeHeatExchangers.flowPort_return_out,flowJoin10. flowPort_in_b) annotation (Line(
      points={{200,104},{200,166}},
      color={37,83,157},
      thickness=0.5));
  connect(energyMeter_cold_consumers.flowPort_return_out,flowJoin10. flowPort_in_a) annotation (Line(
      points={{212,192},{212,188},{200,188},{200,182}},
      color={37,83,157},
      thickness=0.5));
  connect(energyMeter_cold_consumers.flowPort_return_in,tempSensor_cooling_return. flowPort_out) annotation (Line(
      points={{212,208},{206,208},{206,222},{199.8,222}},
      color={37,83,157},
      thickness=0.5));
  connect(flowSplit2.flowPort_out_b,energyMeter_cold_consumers. flowPort_supply_in) annotation (Line(
      points={{220,130},{220,192}},
      color={37,83,157},
      thickness=0.5));
  connect(energyMeter_cold_consumers.flowPort_supply_out,pump_cooling_consumer. flowPort_in) annotation (Line(
      points={{220,208},{226,208},{226,222},{232,222}},
      color={37,83,157},
      thickness=0.5));
  connect(ColdTank.flowPort_top_out,tempSensor_cold_tank_top_out. flowPort_in) annotation (Line(
      points={{94,174},{82,174}},
      color={37,83,157},
      thickness=0.5));
  connect(tempSensor_cold_tank_top_out.flowPort_out,energyMeter_cold_freeCooling. flowPort_supply_in) annotation (Line(
      points={{70.2,174},{60,174},{60,108},{-4,108}},
      color={37,83,157},
      thickness=0.5));
  connect(energyMeter_cold_heatPumps.flowPort_return_out,ColdTank. flowPort_bottom_in) annotation (Line(
      points={{22,174},{48,174},{48,122},{94,122}},
      color={37,83,157},
      thickness=0.5));
  connect(energyMeter_cold_heatPumps.flowPort_supply_in,ColdTank. flowPort_mid_out) annotation (Line(
      points={{22,182},{42,182},{42,148},{94,148}},
      color={37,83,157},
      thickness=0.5));
  connect(energyMeter_cold_freeCooling.flowPort_return_out,ColdTank. flowPort_mid_in) annotation (Line(
      points={{-4,100},{140,100},{140,148},{134,148}},
      color={37,83,157},
      thickness=0.5));
  connect(pump_BHXs.flowPort_out, energyMeter_BHX.flowPort_return_in) annotation (Line(
      points={{-256,-18},{-256,-26},{-150,-26},{-150,-36}},
      color={37,83,157},
      thickness=0.5));
  connect(flowSplit_RLTBorehole1.flowPort_in, energyMeter_BHX.flowPort_supply_out) annotation (Line(
      points={{-36,14},{-36,-26},{-142,-26},{-142,-36}},
      color={37,83,157},
      thickness=0.5));
  connect(flowSplit.flowPort_out_b, energyMeter_warm_consumers.flowPort_supply_in) annotation (Line(
      points={{-436,182},{-436,188},{-444,188},{-444,194}},
      color={37,83,157},
      thickness=0.5));
  connect(firstOrder_split.u,splitRatio_borehole_return2. y) annotation (Line(points={{116,-216},{125,-216}},
                                                                                                          color={0,0,127}));
  connect(firstOrder_split.y, flowSplit_RLTBorehole2.splitRatio) annotation (Line(
      points={{93,-216},{54,-216},{54,62},{-29,62}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(splitRatio_borehole_return1.y, flowSplit_RLTBorehole1.splitRatio) annotation (Line(
      points={{81,-282},{54,-282},{54,-6},{-52,-6},{-52,22},{-43,22}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(diffHotFlow.y, limiter_warm_HP2.u) annotation (Line(points={{323,-130},{316,-130}}, color={0,0,127}));
  connect(diffColdFlow.y, limiter_cold_HP2.u) annotation (Line(points={{323,-70},{316,-70}},   color={0,0,127}));
  connect(difference.y, hysteresis_shutDown.u)
    annotation (Line(points={{-373,-250},{-382,-250}},   color={0,0,127}));
  connect(energyMeter_cold_heatPumps.flowPort_return_in,join_cold_HP1_HP2. flowPort_out)
    annotation (Line(
      points={{6,174},{-6,174},{-6,154},{-32,154}},
      color={37,83,157},
      thickness=0.5));
  connect(split_cold_HP1_HP2.flowPort_in,energyMeter_cold_heatPumps. flowPort_supply_out)
    annotation (Line(
      points={{-58,182},{6,182}},
      color={37,83,157},
      thickness=0.5));
  connect(join_warm_HP1_HP2.flowPort_in_a,tempSensor_warm_out_HP2. flowPort_out)
    annotation (Line(
      points={{-184,310},{-12,310},{-12,295.8}},
      color={37,83,157},
      thickness=0.5));
  connect(pump_hot_HP2.flowPort_in, split_warm_HP1_HP2.flowPort_out_b)
    annotation (Line(
      points={{14,242},{14,276},{-158,276}},
      color={37,83,157},
      thickness=0.5));
  connect(controller_HotTank_TopTemperature.y, max1.u1) annotation (Line(points={{479,-66.2},{462,-66.2},{462,-66},{460,
          -66},{460,-84},{454,-84}},                                                                                           color={0,0,127},
      pattern=LinePattern.Dash));
  connect(controller_ColdTank_BottomTemperature.y, max1.u2) annotation (Line(points={{479,-116.2},{482,-116.2},{482,
          -116},{460,-116},{460,-96},{454,-96}},                                                                       color={0,0,127},
      pattern=LinePattern.Dash));
  connect(controller_HotTank_TopTemperature.y, activeHeating.u1) annotation (Line(
      points={{479,-66.2},{479,-66},{470,-66},{470,86},{508,86},{508,120},{496,120}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(controller_ColdTank_BottomTemperature.y, activeHeating.u2) annotation (Line(
      points={{479,-116.2},{474,-116.2},{474,-116},{468,-116},{468,-100},{528,-100},{528,112},{496,112}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(feedback.y, coldTankTempHyst_reheatingColdTank_BHXcompare.u) annotation (Line(points={{229,-272},{220,-272}}, color={0,0,127}));
  connect(coldTankTempHyst_reheatingColdTank_BHXcompare.y, and1.u[1]) annotation (Line(points={{197,-272},{146,-272},{
          146,-284.333}},                                                                                                                                   color={255,0,255}));
  connect(feedback.u1, sensorLiquid_T_BHXreturn.signal) annotation (Line(
      points={{246,-272},{274,-272},{274,-158},{54,-158},{54,-66},{17,-66}},
      color={0,140,72},
      pattern=LinePattern.Dash));
  connect(not1.u, coldTankTempHyst_reheatingColdTank.y) annotation (Line(points={{190,-312},{197,-312}},              color={255,0,255}));
  connect(not1.y, and1.u[2]) annotation (Line(points={{167,-312},{162,-312},{162,-282},{146,-282}},
                                                                                           color={255,0,255}));
  connect(not2.u, hotTankTempHyst.y) annotation (Line(points={{188,-236},{194,-236},
          {194,-216},{195,-216}}, color={255,0,255}));
  connect(not2.y, and1.u[3]) annotation (Line(points={{165,-236},{146,-236},{146,-279.667}},                         color={255,0,255}));
  connect(switchBetweenHighAndMediumFlow.y, switchBetweenOnAndOff.u3)
    annotation (Line(points={{-465,-280},{-474,-280},{-474,-256},{-482,-256}},
                                                                           color={0,0,127}));

  connect(energyMeter_warm_consumers.flowPort_return_out, HotTank.flowPort_bottom_in)
    annotation (Line(
      points={{-452,194},{-452,122},{-366,122}},
      color={37,83,157},
      thickness=0.5));
  connect(energyMeter_warm_boreholeHeatExchangers.flowPort_return_out, HotTank.flowPort_mid_top_in)
    annotation (Line(
      points={{-406,98},{-406,192},{-316,192},{-316,162},{-326,162}},
      color={37,83,157},
      thickness=0.5));
  connect(flowSplit.flowPort_out_a, energyMeter_warm_boreholeHeatExchangers.flowPort_supply_in) annotation (Line(
      points={{-436,166},{-436,142},{-414,142},{-414,98}},
      color={37,83,157},
      thickness=0.5));
  connect(pump_cooling_consumer.flowPort_out, coolingConsumer.flowPort_in)
    annotation (Line(
      points={{252,222},{258,222},{258,272},{224,272}},
      color={37,83,157},
      thickness=0.5));

  connect(switchBetweenOnAndOff.u1, minimumFlow.y)
    annotation (Line(points={{-482,-240},{-478,-240},{-478,-232},{-469,-232}},
                                                                           color={0,0,127}));
  connect(exp_n_BHX_BPs.y, product3.u1)
    annotation (Line(points={{-491,-196},{-480,-196}},                     color={0,0,127}));
  connect(splitRatios.u, division.y) annotation (Line(points={{-366,-208},{-383,-208}},
                                                                                      color={0,0,127}));

  connect(ColdTank.T_out_degC[1], coldTankTempHyst_reheatingColdTank.u)
    annotation (Line(points={{136,154.8},{154,154.8},{154,334},{528,334},{528,-312},{220,-312}},
                                                                               color={0,0,127},
      pattern=LinePattern.Dash));
  connect(ColdTank.T_out_degC[1], feedback.u2)
    annotation (Line(points={{136,154.8},{154,154.8},{154,334},{528,334},{528,-292},{238,-292},{238,-280}},
                                                                                          color={0,0,127},
      pattern=LinePattern.Dash));
  connect(HotTank.T_out_degC[HotTank.geometryData.n], hotTankTempHyst.u) annotation (Line(
      points={{-324,154.8},{-310,154.8},{-310,334},{528,334},{528,-312},{274,-312},
          {274,-216},{218,-216}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(noFlowForHeatingAndCooling.u2, not4.y)
    annotation (Line(points={{-388,-288},{-376,-288},{-376,-294},{-371,-294}},     color={255,0,255}));
  connect(splitRatio_borehole_return1.u2, and1.y)
    annotation (Line(points={{104,-282},{124.5,-282}}, color={255,0,255}));
  connect(not4.u, and1.y) annotation (Line(points={{-348,-294},{-330,-294},{-330,-362},{116,-362},{116,-282},{124.5,
          -282}},
        color={255,0,255},
      pattern=LinePattern.Dash));

  connect(hotTankTempHyst.y, splitRatio_borehole_return2.u2)
    annotation (Line(points={{195,-216},{148,-216}}, color={255,0,255}));
  connect(not2.y, noFlowForHeatingAndCooling.u1)
    annotation (Line(points={{165,-236},{116,-236},{116,-362},{-330,-362},{-330,-280},{-388,-280}},color={255,0,255},
      pattern=LinePattern.Dash));
  connect(controller_heating_consumer.y, pump_heating_consumer.m_flow_input)
    annotation (Line(points={{-455,291.8},{-450,291.8},{-450,292},{-448,292},{-448,240},{-440,240}},
                                                                    color={0,0,127},
      pattern=LinePattern.Dash));
  connect(tempSensor_heating_return.signal, controller_heating_consumer.u_m)
    annotation (Line(points={{-466,225},{-466,280}},                        color={0,0,127},
      pattern=LinePattern.Dash));
  connect(heatingDemand.y[1], heatingConsumer.Q_flow_demand)
    annotation (Line(points={{-509,252},{-504,252},{-504,249},{-498,249}}, color={0,0,127}));
  connect(coolingDemand.y[1], coolingConsumer.Q_flow_demand) annotation (Line(
      points={{205,294},{220,294},{220,284},{219,284}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(pump_cold_HP1.m_flow_input, limiter_cold_HP1.y) annotation (Line(
      points={{-258,208},{-264,208},{-264,334},{278,334},{278,-40},{343,-40}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(pump_cold_HP2.m_flow_input, limiter_cold_HP2.y) annotation (Line(
      points={{-78,208},{-88,208},{-88,334},{278,334},{278,-70},{293,-70}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(pump_hot_HP1.m_flow_input, limiter_warm_HP1.y) annotation (Line(
      points={{-154,236},{-144,236},{-144,334},{278,334},{278,-100},{343,-100}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(pump_hot_HP2.m_flow_input, limiter_warm_HP2.y) annotation (Line(
      points={{26,236},{40,236},{40,334},{278,334},{278,-130},{293,-130}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(limiter_cold_HP1.u, m_flow_cold_target.y)
    annotation (Line(points={{366,-40},{380,-40},{380,-60},{387,-60}},     color={0,0,127}));
  connect(m_flow_hot_target.y, limiter_warm_HP1.u)
    annotation (Line(points={{387,-120},{380,-120},{380,-100},{366,-100}}, color={0,0,127}));
  connect(limiter_cold_HP1.y, diffColdFlow.u2)
    annotation (Line(points={{343,-40},{332,-40},{332,-62}},    color={0,0,127}));
  connect(diffColdFlow.u1, m_flow_cold_target.y)
    annotation (Line(points={{340,-70},{380,-70},{380,-60},{387,-60}},     color={0,0,127}));
  connect(diffHotFlow.u1, m_flow_hot_target.y)
    annotation (Line(points={{340,-130},{380,-130},{380,-120},{387,-120}}, color={0,0,127}));
  connect(limiter_warm_HP1.y, diffHotFlow.u2)
    annotation (Line(points={{343,-100},{332,-100},{332,-122}}, color={0,0,127}));
  connect(max1.y, m_flow_cold_target.u)
    annotation (Line(points={{431,-90},{418,-90},{418,-60},{410,-60}},     color={0,0,127}));
  connect(max1.y, m_flow_hot_target.u)
    annotation (Line(points={{431,-90},{418,-90},{418,-120},{410,-120}},   color={0,0,127}));
  connect(HotTank.T_out_degC[HotTank.geometryData.n], controller_HotTank_TopTemperature.u_m) annotation (Line(
      points={{-324,154.8},{-310,154.8},{-310,334},{528,334},{528,-86},{490,-86},{490,-78}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(controller_ColdTank_BottomTemperature.u_m, ColdTank.T_out_degC[1]) annotation (Line(
      points={{490,-128},{490,-138},{528,-138},{528,334},{154,334},{154,154.8},{136,154.8}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(heatPumpTempControl2.heatPumpControlBus,HP2. controlBus) annotation (Line(
      points={{344,54},{324,54},{324,334},{-26,334},{-26,248.28}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(HP1.controlBus, heatPumpTempControl1.heatPumpControlBus) annotation (Line(
      points={{-206,246.28},{-206,334},{324,334},{324,104},{344,104}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(and3[1].y, and2.u1) annotation (Line(points={{421,100},{406,100}}, color={255,0,255}));
  connect(and3[2].y, and2.u2) annotation (Line(points={{421,100},{414.5,100},{414.5,92},{406,92}}, color={255,0,255}));
  connect(limiter_cold_HP1.y, and3[1].u) annotation (Line(
      points={{343,-40},{278,-40},{278,32},{456,32},{456,100},{444,100}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(limiter_warm_HP1.y, and3[2].u) annotation (Line(
      points={{343,-100},{278,-100},{278,32},{456,32},{456,100},{444,100}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(and5[1].y, and4.u1) annotation (Line(points={{421,50},{406,50}}, color={255,0,255}));
  connect(and5[2].y, and4.u2) annotation (Line(points={{421,50},{414.5,50},{414.5,42},{406,42}}, color={255,0,255}));
  connect(limiter_cold_HP2.y, and5[1].u) annotation (Line(
      points={{293,-70},{278,-70},{278,32},{456,32},{456,50},{444,50}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(limiter_warm_HP2.y, and5[2].u) annotation (Line(
      points={{293,-130},{278,-130},{278,32},{456,32},{456,50},{444,50}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(controller_cooling_consumer.y, pump_cooling_consumer.m_flow_input) annotation (Line(
      points={{251,190.2},{238,190.2},{238,210}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(controller_cooling_consumer.u_m, tempSensor_cooling_return.signal) annotation (Line(
      points={{262,202},{262,248},{194,248},{194,237}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(switchBetweenOnAndOff.y, product3.u2)
    annotation (Line(points={{-505,-248},{-514,-248},{-514,-208},{-480,-208}}, color={0,0,127}));
  connect(splitRatios.y, multiFlowSplit1.splitRatios) annotation (Line(
      points={{-343,-208},{-334,-208},{-334,-90},{-307,-90}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(V_flow_BHE_supply.y, pump_BHXs.V_flow_input) annotation (Line(
      points={{-343,-168},{-334,-168},{-334,-12},{-268,-12}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(heatPumpTempControl1.controlCondenserOutletTemp, activeHeating.y)
    annotation (Line(points={{348,112},{348,120},{473,120}}, color={255,0,255}));
  connect(activeHeating.y, heatPumpTempControl2.controlCondenserOutletTemp)
    annotation (Line(points={{473,120},{372,120},{372,72},{348,72},{348,62}}, color={255,0,255}));
  connect(and2.y, heatPumpTempControl1.on)
    annotation (Line(points={{383,100},{372,100},{372,120},{360,120},{360,112}}, color={255,0,255}));
  connect(and4.y, heatPumpTempControl2.on)
    annotation (Line(points={{383,50},{372,50},{372,72},{360,72},{360,62}}, color={255,0,255}));
  connect(energyMeter_BHX4.flowPort_supply_out,idealFlowScaling_in_BP4. flowPort_in) annotation (Line(
      points={{-60,-150},{-60,-158},{-76,-158},{-76,-166}},
      color={37,83,157},
      thickness=0.5));
  connect(energyMeter_BHX4.flowPort_return_in,idealFlowScaling_out_BP4. flowPort_out) annotation (Line(
      points={{-52,-150},{-52,-158},{-36,-158},{-36,-166}},
      color={37,83,157},
      thickness=0.5));
  connect(idealFlowScaling_in_BP4.flowPort_out,borehole_BP4. flowPort_in) annotation (Line(
      points={{-76,-186},{-76,-198},{-60,-198},{-60,-206}},
      color={37,83,157},
      thickness=0.5));
  connect(idealFlowScaling_out_BP4.flowPort_in,borehole_BP4. flowPort_out) annotation (Line(
      points={{-36,-186},{-36,-198},{-52,-198},{-52,-206}},
      color={37,83,157},
      thickness=0.5));
  connect(temperature_BP4.heatPort,borehole_BP4. heatPort_outside) annotation (Line(points={{-242,-336},{-24,-336},{-24,
          -226},{-36,-226}},                                                                                                              color={163,28,3}));
  connect(sensorLiquid_T_out4.flowPort_in,energyMeter_BHX4. flowPort_return_out) annotation (Line(
      points={{-50,-128},{-52,-128},{-52,-134}},
      color={37,83,157},
      thickness=0.5));
  connect(sensorLiquid_T_in4.flowPort_out,energyMeter_BHX4. flowPort_supply_in) annotation (Line(
      points={{-62.2,-128},{-60,-128},{-60,-134}},
      color={37,83,157},
      thickness=0.5));
  connect(multiFlowSplit1.flowPort_out[4],sensorLiquid_T_in4. flowPort_in) annotation (Line(
      points={{-296,-98},{-296,-106},{-84,-106},{-84,-128},{-74,-128}},
      color={37,83,157},
      thickness=0.5));
  connect(multiFlowJoin1.flowPort_in[4],sensorLiquid_T_out4. flowPort_out) annotation (Line(
      points={{2,-100},{2,-128},{-38.2,-128}},
      color={37,83,157},
      thickness=0.5));
  annotation (                                                           Diagram(
        coordinateSystem(extent={{-580,-380},{580,380}}),                        graphics={                 Rectangle(rotation = 180, lineColor = {255, 153, 0}, fillColor = {255, 255, 255}, fillPattern = FillPattern.Solid, lineThickness = 0.5, extent={{-581,
              381},{581,-381}},
          origin={1,-1}),
        Rectangle(
          extent={{-316,-134},{-534,-324}},
          lineColor={191,188,185},
          pattern=LinePattern.Dash,
          lineThickness=0.5,
          fillColor={243,235,232},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-464,-138},{-528,-172}},
          textColor={127,0,0},
          textString="BHX Flow
Control"),
        Rectangle(
          extent={{268,-172},{38,-332}},
          lineColor={2,79,95},
          pattern=LinePattern.Dash,
          lineThickness=0.5,
          fillColor={231,252,255},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{174,-162},{66,-212}},
          textColor={25,114,138},
          textString="Flow Split Control"),
        Rectangle(
          extent={{514,-6},{284,-154}},
          lineColor={255,85,85},
          pattern=LinePattern.Dash,
          lineThickness=0.5,
          fillColor={255,234,222},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{460,-10},{396,-44}},
          textColor={255,85,85},
          textString="Heat Pump 
Flow Control"),
        Rectangle(
          extent={{518,158},{284,10}},
          lineColor={255,85,85},
          pattern=LinePattern.Dash,
          lineThickness=0.5,
          fillColor={255,234,222},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{442,158},{378,124}},
          textColor={255,85,85},
          textString="Heat Pump 
Power Control")}),
    Icon(coordinateSystem(preserveAspectRatio = false, extent={{-100, -100}, {100, 100}})),
    experiment(
      StopTime=31536000,
      Interval=3600,
      Tolerance=1e-05,
      __Dymola_Algorithm="Cvode"),
    Documentation(info="<html>
<p>This is an example model of a regenerative heating and cooling system model. </p>
<p>The heating and cooling requirements are covered by two heat pumps and multiple geothermal borehole heat exchangers.</p>
<h4>Modeling</h4>
<p>The cooling and heating demands are modeled by SimpleLoadHeating and SimpleLoadCooling with table based data for heating and cooling demand of one whole year.</p>
<p>Each consumer loop includes one pump model.</p>
<p>There is a hot water buffer tank and a cold water buffer tank that are supplied by hot or cold water from the heat pumps, depending on the demand.</p>
<p>Each heat pump has one hot side pump and one cold side pump.</p>
<p>There are 27 borehole heat exchangers, that are grouped into 4 BHX model instances to reduce the computational effort without loosing the option to have different underground temperatues.</p>
<p><b>Heat Pump Flow Control</b> </p>
<p>There are two heat pumps each with one pump on the cold and on the hot supply side. &nbsp; </p>
<p>The evaporator side (cold side) is supplied by water from the cold tank (mid height) and returned to it (bottom) with lower temperature. &nbsp; </p>
<p>The condenser side (hot side) is supplied by water from the hot tank (bottom) and returned to it (top) with higher temperature. &nbsp; </p>
<p>The flow of the pumps is regulated to keep the water temperature inside the tanks whithin certain limits. </p>
<p>The cold tank bottom temperature must be below 16&deg;C, especially in summer. </p>
<p>The hot tank top temperature must be above 40&deg;C, especially in winter. &nbsp; </p>
<p>If one of these requirements is not fullfilled (e.g. one of the tank temperatures runs the risk to exceed its limit), the heat pumps are operated. </p>
<p>Therefore the 1st heat pump flow is controlled first to regulate the temperature in the tanks. </p>
<p>E.g. if the hot tank top temperature falls below 40&deg;C in winter, because of the heating demand, the flow of the first heat pump is increased, until the heat pump power increased the tank top temperature to 40&deg;C again. </p>
<p>If the pump is operated at its maximum, the second heat pump is activated as well. </p>
<p>The maximum flow of the cold side pump is 3.3kg/s for each heat pump. </p>
<p>The maximum flow of the hot side pump is 1.8kg/s for each heat pump. &nbsp; </p>
<p><b>Heat Pump Power Control</b> </p>
<p>Each heat pump is controlled by the electric power of its compressor. It is only operated, if there is a flow supplied by the pumps on both (hot and cold) side. </p>
<p>If the demand for re-heating the hot tank with heated water is above the demand of cooling the cold tank, the heat pumps power is adjusted to meet the required return temperature to the hot tank of 40&deg;C. </p>
<p>If the demand for re-cooling the cold tank with cooled water is above the demand of heating the hot tank, the heat pumps power is adjusted to meet the required return temperature to the cold tank of 16&deg;C. </p>
<h4>Results</h4>
<p>There is a summary in which some of the most relevant output variables are collected. </p>
<p><img src=\"modelica://HVACLib//Resources//Images//Copyright.png\"/></p>
</html>"));
end RegenerativeBoreholeSystem;
