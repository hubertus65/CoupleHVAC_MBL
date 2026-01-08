within Adapters;

model Demo_MSL_to_HVAC_Liquid
  extends .HVACLib.Fundamentals.Icons.Models.Other.ExecutableExample;

   // replaceable package Medium = HVACLib.Fundamentals.Media.Gases.MoistAir;
   replaceable package Medium =
      .HVACLib.Fundamentals.Media.Gases.MoistAirTraceCO2;

  inner .HVACLib.Basics.Globals globals annotation (Placement(transformation(extent={{-98,78},{-78,98}})));
  .Modelica.Fluid.Vessels.ClosedVolume volume(
    redeclare package Medium =
        .HVACLib.Fundamentals.Media.Liquids.StandardWaterOnePhase,
    energyDynamics=.Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=.Modelica.Fluid.Types.Dynamics.FixedInitial,
    p_start=200000,
    T_start=298.15,
    use_portsData=false,
    V=100,
    nPorts=1) annotation (Placement(transformation(extent={{-70,68},{-50,88}})));
  .HVACLib.Components.Turbomachines.IdealFlowGenerator    idealFlowGenerator1(
    redeclare package Medium =
        .HVACLib.Fundamentals.Media.Liquids.StandardWaterOnePhase,       generatesFlowInClosedLoop=false,
    V_flow_fixed=0.001)                                                                                  annotation (Placement(transformation(extent={{38,50},
            {58,70}})));
  .HVACLib.Components.Boundaries.Sink
                     sink1(redeclare package Medium =
        .HVACLib.Fundamentals.Media.Liquids.StandardWaterOnePhase)
                          annotation (Placement(transformation(extent={{72,50},{92,70}})));
  .HVACLib.Basics.Adapter.MSL_to_HVAC_liquid
                                 mSL_to_HVAC_liquid(redeclare package Medium =
        .HVACLib.Fundamentals.Media.Liquids.StandardWaterOnePhase,                   setPressure=false) annotation (Placement(transformation(extent={{0,54},{
            20,66}})));
  .HVACLib.Components.Boundaries.Sink
                     sink3(redeclare package Medium =
        .HVACLib.Fundamentals.Media.Liquids.StandardWaterOnePhase)
                          annotation (Placement(transformation(extent={{72,2},{92,22}})));
  .HVACLib.Basics.Adapter.MSL_to_HVAC_liquid
                                 mSL_to_HVAC_liquid2(redeclare package Medium
      = .HVACLib.Fundamentals.Media.Liquids.StandardWaterOnePhase, setPressure=false)                            annotation (Placement(transformation(extent={{0,6},{
            20,18}})));
  .Modelica.Fluid.Vessels.ClosedVolume volume2(
    redeclare package Medium = .HVACLib.Fundamentals.Media.Liquids.StandardWaterOnePhase,
    energyDynamics=.Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=.Modelica.Fluid.Types.Dynamics.FixedInitial,
    p_start=200000,
    T_start=298.15,
    use_portsData=false,
    V=100,
    nPorts=1) annotation (Placement(transformation(extent={{-70,22},{-50,42}})));
  .Modelica.Fluid.Pipes.StaticPipe pipe1(
    redeclare package Medium = .HVACLib.Fundamentals.Media.Liquids.StandardWaterOnePhase,
    allowFlowReversal=false,
    length=0.2,
    diameter=0.01,
    redeclare model FlowModel =
        .Modelica.Fluid.Pipes.BaseClasses.FlowModels.NominalLaminarFlow (                        dp_nominal=1000,
          m_flow_nominal=0.1),
    p_a_start=200000,
    p_b_start=100000,
    m_flow_start=0.1) annotation (Placement(transformation(extent={{-44,22},{-24,2}})));
  .HVACLib.Components.Turbomachines.IdealFlowGenerator    idealFlowGenerator(
    redeclare package Medium = .HVACLib.Fundamentals.Media.Liquids.StandardWaterOnePhase,
    generatesFlowInClosedLoop=false,
    V_flow_fixed=0.001)                                                                                  annotation (Placement(transformation(extent={{38,2},{
            58,22}})));
  .HVACLib.Components.Boundaries.Sink
                     sink2(redeclare package Medium =
        .HVACLib.Fundamentals.Media.Liquids.StandardWaterOnePhase)
                          annotation (Placement(transformation(extent={{72,-46},{92,-26}})));
  .HVACLib.Basics.Adapter.MSL_to_HVAC_liquid
                                 mSL_to_HVAC_liquid1(
    redeclare package Medium = .HVACLib.Fundamentals.Media.Liquids.StandardWaterOnePhase,
    setPressure=true,
    p=190000) annotation (Placement(transformation(extent={{0,-42},{20,-30}})));
  .Modelica.Fluid.Vessels.ClosedVolume volume1(
    redeclare package Medium = .HVACLib.Fundamentals.Media.Liquids.StandardWaterOnePhase,
    energyDynamics=.Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=.Modelica.Fluid.Types.Dynamics.FixedInitial,
    p_start=200000,
    T_start=298.15,
    use_portsData=false,
    V=100,
    nPorts=1) annotation (Placement(transformation(extent={{-70,-26},{-50,-6}})));
  .Modelica.Fluid.Pipes.StaticPipe pipe(
    redeclare package Medium = .HVACLib.Fundamentals.Media.Liquids.StandardWaterOnePhase,
    allowFlowReversal=false,
    length=0.2,
    diameter=0.01,
    redeclare model FlowModel =
        .Modelica.Fluid.Pipes.BaseClasses.FlowModels.NominalLaminarFlow (                        dp_nominal=1000,
          m_flow_nominal=0.1))
                      annotation (Placement(transformation(extent={{-44,-26},{-24,-46}})));
  .Modelica.Fluid.Sources.FixedBoundary boundary(redeclare package Medium =
        .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC, nPorts=1)
              annotation (Placement(transformation(extent={{10,-10},{-10,10}},
        rotation=90,
        origin={-60,-60})));
  .HVACLib.Basics.Adapter.MSL_to_HVAC_liquid
                                 mSL_to_HVAC_liquid3(redeclare package Medium
      = .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC, setPressure=false)                    annotation (Placement(transformation(extent={{0,-84},
            {20,-72}})));
  .HVACLib.Components.Turbomachines.IdealFlowGenerator    idealFlowGenerator2(
    redeclare package Medium =
        .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC,
    generatesFlowInClosedLoop=false,
    V_flow_fixed=0.001)                                                                                  annotation (Placement(transformation(extent={{38,-88},
            {58,-68}})));
  .HVACLib.Components.Boundaries.Sink
                     sink4(redeclare package Medium =
        .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC)
                          annotation (Placement(transformation(extent={{72,-88},{92,-68}})));
equation
  connect(volume.ports[1], mSL_to_HVAC_liquid.port_a)
    annotation (Line(points={{-60,68},{-60,60},{0,60}}, color={0,127,255}));
  connect(mSL_to_HVAC_liquid.flowPort_out, idealFlowGenerator1.flowPort_in)
    annotation (Line(
      points={{20,60},{38,60}},
      color={37,83,157},
      thickness=0.5));
  connect(idealFlowGenerator1.flowPort_out, sink1.flowPort_in)
    annotation (Line(
      points={{58,60},{72,60}},
      color={37,83,157},
      thickness=0.5));
  connect(volume2.ports[1],pipe1. port_a) annotation (Line(points={{-60,22},{-60,12},{-44,12}},
                                                                                              color={0,127,255}));
  connect(pipe1.port_b, mSL_to_HVAC_liquid2.port_a) annotation (Line(points={{-24,12},{0,12}}, color={0,127,255}));
  connect(mSL_to_HVAC_liquid2.flowPort_out, idealFlowGenerator.flowPort_in)
    annotation (Line(
      points={{20,12},{38,12}},
      color={37,83,157},
      thickness=0.5));
  connect(idealFlowGenerator.flowPort_out, sink3.flowPort_in)
    annotation (Line(
      points={{58,12},{72,12}},
      color={37,83,157},
      thickness=0.5));
  connect(volume1.ports[1],pipe. port_a) annotation (Line(points={{-60,-26},{-60,-36},{-44,-36}}, color={0,127,255}));
  connect(pipe.port_b, mSL_to_HVAC_liquid1.port_a) annotation (Line(points={{-24,-36},{0,-36}}, color={0,127,255}));
  connect(mSL_to_HVAC_liquid1.flowPort_out, sink2.flowPort_in)
    annotation (Line(
      points={{20,-36},{72,-36}},
      color={37,83,157},
      thickness=0.5));
  connect(idealFlowGenerator2.flowPort_out, sink4.flowPort_in)
    annotation (Line(
      points={{58,-78},{72,-78}},
      color={37,83,157},
      thickness=0.5));
  connect(mSL_to_HVAC_liquid3.flowPort_out, idealFlowGenerator2.flowPort_in)
    annotation (Line(
      points={{20,-78},{38,-78}},
      color={37,83,157},
      thickness=0.5));
  connect(boundary.ports[1], mSL_to_HVAC_liquid3.port_a)
    annotation (Line(points={{-60,-70},{-60,-78},{0,-78}}, color={0,127,255}));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(coordinateSystem(preserveAspectRatio=false), graphics={
        Text(
          extent={{0,96},{96,72}},
          textColor={255,153,0},
          fontSize=7,
          textString="1st variant: Connecting to MSL volume model:
HVAC source, flow generating model in HVAC path 
-> setPressure = false 
because HVAC path defines mass flow rate
so that resulting pressure in volume can be calculated"),
        Rectangle(
          extent={{-100,100},{100,-100}},
          lineColor={255,153,0},
          lineThickness=0.5,
          fillPattern=FillPattern.Solid,
          fillColor={255,255,255}),
        Bitmap(extent={{-10,70},{88,100}}, fileName=
              "modelica://HVACLib/Resources/Images/text/Adapters/Demo_MSL_to_HVAC_Liquid1.png"),
        Bitmap(extent={{-10,-26},{94,2}}, fileName=
              "modelica://HVACLib/Resources/Images/text/Adapters/Demo_MSL_to_HVAC_Liquid3.png"),
        Bitmap(extent={{-10,22},{90,50}}, fileName=
              "modelica://HVACLib/Resources/Images/text/Adapters/Demo_MSL_to_HVAC_Liquid2.png"),
        Bitmap(extent={{-6,-74},{116,-52}},  fileName=
              "modelica://HVACLib/Resources/Images/text/Adapters/Demo_MSL_to_HVAC_Liquid4.png")}

),  experiment(StopTime=1, __Dymola_Algorithm="Dassl"));
end Demo_MSL_to_HVAC_Liquid;
