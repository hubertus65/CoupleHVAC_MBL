within Adapters;

model Demo_HVAC_to_MSL_Air
  extends .HVACLib.Fundamentals.Icons.Models.Other.ExecutableExample;

  replaceable package Medium = .HVACLib.Fundamentals.Media.Gases.MoistAir;
   //  replaceable package Medium = HVACLib.Fundamentals.Media.Gases.MoistAirTraceCO2;

  inner .HVACLib.Basics.Globals globals annotation (Placement(transformation(extent={{-96,96},{-76,116}})));
  .Modelica.Fluid.Vessels.ClosedVolume volume(
    redeclare package Medium = Medium,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    T_start=298.15,
    use_portsData=false,
    V=100,
    nPorts=1,massDynamics = Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{70,92},{90,112}})));
  .HVACLib.Components.Turbomachines.IdealAirFlowGenerator idealAirFlowGenerator1(redeclare
      package Medium =                                                                             Medium,
                                                                        generatesFlowInClosedLoop=false) annotation (Placement(transformation(extent={{-20,70},{0,90}})));
  .HVACLib.Components.Boundaries.AirSource airSource(redeclare package Medium = Medium, boundaryType=.HVACLib.Components.Boundaries.Utilities.BoundaryType.free)
    annotation (Placement(transformation(extent={{-60,70},{-40,90}})));
  .HVACLib.Basics.Adapter.HVAC_to_MSL_air hVAC_to_MSL_air(redeclare package Medium = Medium, setPressure=false) annotation (Placement(transformation(extent={{10,74},{30,86}})));
  .HVACLib.Components.Boundaries.AirSource airSource1(redeclare package Medium = Medium, boundaryType=.HVACLib.Components.Boundaries.Utilities.BoundaryType.flowRate)
    annotation (Placement(transformation(extent={{-60,10},{-40,30}})));
  .HVACLib.Basics.Adapter.HVAC_to_MSL_air hVAC_to_MSL_air1(redeclare package Medium = Medium, setPressure=false) annotation (Placement(transformation(extent={{10,14},{30,26}})));
  .HVACLib.Components.Boundaries.AirSource airSource2(redeclare package Medium = Medium, boundaryType=.HVACLib.Components.Boundaries.Utilities.BoundaryType.free)
    annotation (Placement(transformation(extent={{-60,-60},{-40,-40}})));
  .HVACLib.Basics.Adapter.HVAC_to_MSL_air hVAC_to_MSL_air2(redeclare package Medium = Medium, p=200000) annotation (Placement(transformation(extent={{10,-56},{30,-44}})));
  .Modelica.Fluid.Pipes.StaticPipe pipe(
    redeclare package Medium = Medium,
    allowFlowReversal=false,
    length=0.2,
    diameter=0.01,
    redeclare model FlowModel =
        .Modelica.Fluid.Pipes.BaseClasses.FlowModels.NominalLaminarFlow (                        dp_nominal=1000, m_flow_nominal=0.1),
    p_a_start=200000,
    p_b_start=100000,
    m_flow_start=0.1) annotation (Placement(transformation(extent={{50,-40},{70,-60}})));
  .HVACLib.Components.Boundaries.AirSource airSource3(redeclare package Medium = Medium)
                                             annotation (Placement(transformation(extent={{-60,-134},{-40,-114}})));
  .HVACLib.Basics.Adapter.HVAC_to_MSL_air hVAC_to_MSL_air3(redeclare package Medium = Medium, setPressure=false) annotation (Placement(transformation(extent={{10,-130},{30,-118}})));
  .Modelica.Fluid.Pipes.StaticPipe pipe1(
    redeclare package Medium = Medium,
    allowFlowReversal=false,
    length=0.2,
    diameter=0.01,
    redeclare model FlowModel =
        .Modelica.Fluid.Pipes.BaseClasses.FlowModels.NominalLaminarFlow (                        dp_nominal=1000, m_flow_nominal=0.1),
    p_a_start=200000,
    p_b_start=100000,
    m_flow_start=0.1) annotation (Placement(transformation(extent={{50,-114},{70,-134}})));
  .Modelica.Fluid.Vessels.ClosedVolume volume1(
    redeclare package Medium = Medium,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    T_start=298.15,
    use_portsData=false,
    V=100,
    nPorts=1) annotation (Placement(transformation(extent={{72,32},{92,52}})));
  .Modelica.Fluid.Vessels.ClosedVolume volume2(
    redeclare package Medium = Medium,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    p_start=300000,
    T_start=298.15,
    use_portsData=false,
    V=100,
    nPorts=1,massDynamics = Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{70,-30},{90,-10}})));
  .Modelica.Fluid.Vessels.ClosedVolume volume3(
    redeclare package Medium = Medium,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    T_start=298.15,
    use_portsData=false,
    V=100,
    nPorts=1,massDynamics = Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{70,-108},{90,-88}})));
equation
  connect(airSource.flowPort_out, idealAirFlowGenerator1.flowPort_in) annotation (Line(
      points={{-40,80},{-20,80}},
      color={66,136,22},
      thickness=0.5));
  connect(idealAirFlowGenerator1.flowPort_out, hVAC_to_MSL_air.airFlowPort_in) annotation (Line(
      points={{0,80},{10,80}},
      color={66,136,22},
      thickness=0.5));
  connect(hVAC_to_MSL_air.port_b, volume.ports[1]) annotation (Line(points={{30,80},{80,80},{80,92}},     color={0,127,255}));
  connect(airSource1.flowPort_out, hVAC_to_MSL_air1.airFlowPort_in) annotation (Line(
      points={{-40,20},{10,20}},
      color={66,136,22},
      thickness=0.5));
  connect(airSource2.flowPort_out, hVAC_to_MSL_air2.airFlowPort_in) annotation (Line(
      points={{-40,-50},{10,-50}},
      color={66,136,22},
      thickness=0.5));
  connect(hVAC_to_MSL_air2.port_b, pipe.port_a) annotation (Line(points={{30,-50},{50,-50}}, color={0,127,255}));
  connect(airSource3.flowPort_out, hVAC_to_MSL_air3.airFlowPort_in) annotation (Line(
      points={{-40,-124},{10,-124}},
      color={66,136,22},
      thickness=0.5));
  connect(hVAC_to_MSL_air3.port_b, pipe1.port_a) annotation (Line(points={{30,-124},{50,-124}},
                                                                                              color={0,127,255}));
  connect(pipe1.port_b, volume3.ports[1]) annotation (Line(points={{70,-124},{80,-124},{80,-108}},
                                                                                                color={0,127,255}));
  connect(pipe.port_b, volume2.ports[1]) annotation (Line(points={{70,-50},{80,-50},{80,-30}}, color={0,127,255}));
  connect(hVAC_to_MSL_air1.port_b, volume1.ports[1]) annotation (Line(points={{30,20},{82,20},{82,32}}, color={0,127,255}));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}})),
                                                                 Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,-140},{100,120}}),
                                                                                                                      graphics={
        Rectangle(
          extent={{-100,120},{100,-140}},
          lineColor={255,153,0},
          lineThickness=0.5,
          fillPattern=FillPattern.Solid,
          fillColor={255,255,255}),
        Bitmap(extent={{-64,86},{142,116}}, fileName=
              "modelica://HVACLib/Resources/Images/text/Adapters/Demo_HVAC_to_MSL_Air1.png"),
        Bitmap(extent={{-60,32},{50,66}}, fileName=
              "modelica://HVACLib/Resources/Images/text/Adapters/Demo_HVAC_to_MSL_Air2.png"),
        Bitmap(extent={{-72,-42},{60,10}},fileName=
              "modelica://HVACLib/Resources/Images/text/Adapters/Demo_HVAC_to_MSL_Air3.png"),
        Bitmap(extent={{-84,-106},{64,-68}},  fileName=
              "modelica://HVACLib/Resources/Images/text/Adapters/Demo_HVAC_to_MSL_Air4.png")}

),  experiment(StopTime=1, __Dymola_Algorithm="Dassl"));
end Demo_HVAC_to_MSL_Air;
