within Adapters;

model Demo_MSL_to_HVAC_Air
  extends .HVACLib.Fundamentals.Icons.Models.Other.ExecutableExample;

   // replaceable package Medium = HVACLib.Fundamentals.Media.Gases.MoistAir;
   replaceable package Medium =
      .HVACLib.Fundamentals.Media.Gases.MoistAirTraceCO2;

  inner .HVACLib.Basics.Globals globals annotation (Placement(transformation(extent={{-98,78},{-78,98}})));
  .Modelica.Fluid.Vessels.ClosedVolume volume(
    redeclare package Medium = Medium,
    energyDynamics=.Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=.Modelica.Fluid.Types.Dynamics.FixedInitial,
    T_start=298.15,
    use_portsData=false,
    V=100,
    nPorts=1) annotation (Placement(transformation(extent={{-70,72},{-50,92}})));
  .HVACLib.Components.Turbomachines.IdealAirFlowGenerator idealAirFlowGenerator1(redeclare
      package Medium =                                                                             Medium,
                                                                        generatesFlowInClosedLoop=false) annotation (Placement(transformation(extent={{40,50},{60,70}})));
  .HVACLib.Components.Boundaries.AirSink
                     sink1(redeclare package Medium = Medium)
                          annotation (Placement(transformation(extent={{72,50},{92,70}})));
  .HVACLib.Basics.Adapter.MSL_to_HVAC_air mSL_to_HVAC_air(redeclare package Medium = Medium, setPressure=false) annotation (Placement(transformation(extent={{0,54},{20,66}})));
  .HVACLib.Components.Boundaries.AirSink
                     sink2(redeclare package Medium = Medium)
                          annotation (Placement(transformation(extent={{70,-84},{90,-64}})));
  .HVACLib.Basics.Adapter.MSL_to_HVAC_air mSL_to_HVAC_air1(
    redeclare package Medium = Medium,
    setPressure=true,
    p=200000) annotation (Placement(transformation(extent={{-2,-80},{18,-68}})));
  .Modelica.Fluid.Vessels.ClosedVolume volume1(
    redeclare package Medium = Medium,
    energyDynamics=.Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=.Modelica.Fluid.Types.Dynamics.FixedInitial,
    T_start=298.15,
    use_portsData=false,
    V=100,
    nPorts=1) annotation (Placement(transformation(extent={{-72,-54},{-52,-34}})));
  .Modelica.Fluid.Pipes.StaticPipe pipe(
    redeclare package Medium = Medium,
    allowFlowReversal=false,
    length=0.2,
    diameter=0.01,
    redeclare model FlowModel =
        .Modelica.Fluid.Pipes.BaseClasses.FlowModels.NominalLaminarFlow (                        dp_nominal=1000, m_flow_nominal=0.1))
                      annotation (Placement(transformation(extent={{-46,-64},{-26,-84}})));
  .HVACLib.Components.Boundaries.AirSink
                     sink3(redeclare package Medium = Medium)
                          annotation (Placement(transformation(extent={{72,-14},{92,6}})));
  .HVACLib.Basics.Adapter.MSL_to_HVAC_air mSL_to_HVAC_air2(redeclare package Medium = Medium, setPressure=false) annotation (Placement(transformation(extent={{0,-10},
            {20,2}})));
  .Modelica.Fluid.Vessels.ClosedVolume volume2(
    redeclare package Medium = Medium,
    energyDynamics=.Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=.Modelica.Fluid.Types.Dynamics.FixedInitial,
    T_start=298.15,
    use_portsData=false,
    V=100,
    nPorts=1) annotation (Placement(transformation(extent={{-70,16},{-50,36}})));
  .Modelica.Fluid.Pipes.StaticPipe pipe1(
    redeclare package Medium = Medium,
    allowFlowReversal=false,
    length=0.2,
    diameter=0.01,
    redeclare model FlowModel =
        .Modelica.Fluid.Pipes.BaseClasses.FlowModels.NominalLaminarFlow (                        dp_nominal=1000, m_flow_nominal=0.1),
    p_a_start=200000,
    p_b_start=100000,
    m_flow_start=0.1) annotation (Placement(transformation(extent={{-44,6},{-24,-14}})));
  .HVACLib.Components.Turbomachines.IdealAirFlowGenerator idealAirFlowGenerator2(redeclare
      package Medium =                                                                             Medium,
                                                                        generatesFlowInClosedLoop=false) annotation (Placement(transformation(extent={{40,-14},
            {60,6}})));
equation
  connect(idealAirFlowGenerator1.flowPort_out, sink1.flowPort_in) annotation (Line(
      points={{60,60},{72,60}},
      color={66,136,22},
      thickness=0.5));
  connect(mSL_to_HVAC_air.airFlowPort_out, idealAirFlowGenerator1.flowPort_in) annotation (Line(
      points={{20,60},{40,60}},
      color={66,136,22},
      thickness=0.5));
  connect(volume.ports[1], mSL_to_HVAC_air.port_a) annotation (Line(points={{-60,72},{-60,60},{0,60}}, color={0,127,255}));
  connect(mSL_to_HVAC_air1.airFlowPort_out, sink2.flowPort_in) annotation (Line(
      points={{18,-74},{70,-74}},
      color={66,136,22},
      thickness=0.5));
  connect(volume1.ports[1], pipe.port_a) annotation (Line(points={{-62,-54},{-62,-74},{-46,-74}}, color={0,127,255}));
  connect(pipe.port_b, mSL_to_HVAC_air1.port_a) annotation (Line(points={{-26,-74},{-2,-74}},color={0,127,255}));
  connect(volume2.ports[1], pipe1.port_a) annotation (Line(points={{-60,16},{-60,-4},{-44,-4}},
                                                                                              color={0,127,255}));
  connect(pipe1.port_b, mSL_to_HVAC_air2.port_a) annotation (Line(points={{-24,-4},{0,-4}},
                                                                                          color={0,127,255}));
  connect(mSL_to_HVAC_air2.airFlowPort_out, idealAirFlowGenerator2.flowPort_in) annotation (Line(
      points={{20,-4},{40,-4}},
      color={66,136,22},
      thickness=0.5));
  connect(idealAirFlowGenerator2.flowPort_out, sink3.flowPort_in) annotation (Line(
      points={{60,-4},{72,-4}},
      color={66,136,22},
      thickness=0.5));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(coordinateSystem(preserveAspectRatio=false), graphics={
        Rectangle(
          extent={{-100,100},{100,-100}},
          lineColor={255,153,0},
          lineThickness=0.5,
          fillPattern=FillPattern.Solid,
          fillColor={255,255,255}),
        Bitmap(extent={{-24,70},{80,98}},  fileName=
              "modelica://HVACLib/Resources/Images/text/Adapters/Demo_MSL_to_HVAC_Air1.png"),
        Bitmap(extent={{-26,10},{90,42}}, fileName=
              "modelica://HVACLib/Resources/Images/text/Adapters/Demo_MSL_to_HVAC_Air2.png"),
        Bitmap(extent={{-36,-56},{92,-26}}, fileName=
              "modelica://HVACLib/Resources/Images/text/Adapters/Demo_MSL_to_HVAC_Air3.png")}

),  experiment(StopTime=1, __Dymola_Algorithm="Dassl"));
end Demo_MSL_to_HVAC_Air;
