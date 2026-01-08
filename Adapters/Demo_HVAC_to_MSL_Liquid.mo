within Adapters;

model Demo_HVAC_to_MSL_Liquid
  extends .HVACLib.Fundamentals.Icons.Models.Other.ExecutableExample;

  replaceable package Medium =
      .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC;

  inner .HVACLib.Basics.Globals globals annotation (Placement(transformation(extent={{-98,98},
            {-78,118}})));
  .HVACLib.Components.Boundaries.Source    source2(redeclare package Medium =
        .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC)
                                                               annotation (Placement(transformation(extent={{-68,6},{-48,
            26}})));
  .HVACLib.Basics.Adapter.HVAC_to_MSL_liquid
                                 hVAC_to_MSL_liquid2(redeclare package Medium
      = .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC,                     setPressure=false) annotation (Placement(transformation(extent={{4,10},{
            24,22}})));
  .HVACLib.Components.Boundaries.Source    source3(   redeclare package Medium = Medium, boundaryType=.HVACLib.Components.Boundaries.Utilities.BoundaryType.free)
                                                                annotation (Placement(transformation(extent={{-68,-62},{
            -48,-42}})));
  .HVACLib.Basics.Adapter.HVAC_to_MSL_liquid
                                 hVAC_to_MSL_liquid3(
                                                  redeclare package Medium = Medium, p=200000) annotation (Placement(transformation(extent={{2,-58},
            {22,-46}})));
  .Modelica.Fluid.Pipes.StaticPipe pipe(
    redeclare package Medium = Medium,
    allowFlowReversal=false,
    length=0.2,
    diameter=0.01,
    redeclare model FlowModel =
        .Modelica.Fluid.Pipes.BaseClasses.FlowModels.NominalLaminarFlow (                        dp_nominal=1000, m_flow_nominal=0.1),
    p_a_start=200000,
    p_b_start=100000,
    m_flow_start=0.1) annotation (Placement(transformation(extent={{42,-42},{62,-62}})));
  .HVACLib.Components.Boundaries.Source    source1(redeclare package Medium =
        .HVACLib.Fundamentals.Media.Liquids.StandardWaterOnePhase)
                                             annotation (Placement(transformation(extent={{-68,
            -138},{-48,-118}})));
  .HVACLib.Basics.Adapter.HVAC_to_MSL_liquid
                                 hVAC_to_MSL_liquid1(redeclare package Medium
      = .HVACLib.Fundamentals.Media.Liquids.StandardWaterOnePhase,                    setPressure=false) annotation (Placement(transformation(extent={{2,-134},
            {22,-122}})));
  .Modelica.Fluid.Pipes.StaticPipe pipe1(
    redeclare package Medium =
        .HVACLib.Fundamentals.Media.Liquids.StandardWaterOnePhase,
    allowFlowReversal=false,
    length=0.2,
    diameter=0.01,
    redeclare model FlowModel =
        .Modelica.Fluid.Pipes.BaseClasses.FlowModels.NominalLaminarFlow (                        dp_nominal=1000, m_flow_nominal=0.1),
    p_a_start=200000,
    p_b_start=100000,
    m_flow_start=0.1) annotation (Placement(transformation(extent={{42,-118},{
            62,-138}})));
  .Modelica.Fluid.Sources.FixedBoundary boundary1(redeclare package Medium = Medium, nPorts=1)
              annotation (Placement(transformation(extent={{-10,-10},{10,10}},
        rotation=270,
        origin={76,-22})));
  .Modelica.Fluid.Sources.FixedBoundary boundary2(redeclare package Medium =
        .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC, nPorts=1)
              annotation (Placement(transformation(extent={{-10,-10},{10,10}},
        rotation=270,
        origin={74,40})));
  .Modelica.Fluid.Vessels.ClosedVolume volume(
    redeclare package Medium =
        .HVACLib.Fundamentals.Media.Liquids.StandardWaterOnePhase,
    energyDynamics=.Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=.Modelica.Fluid.Types.Dynamics.FixedInitial,
    T_start=298.15,
    use_portsData=false,
    V=100,
    nPorts=1) annotation (Placement(transformation(extent={{64,74},{84,94}})));
  .HVACLib.Components.Boundaries.Source    source4(redeclare package Medium =
        .HVACLib.Fundamentals.Media.Liquids.StandardWaterOnePhase)
                                                               annotation (Placement(transformation(extent={{-68,56},{-48,
            76}})));
  .HVACLib.Basics.Adapter.HVAC_to_MSL_liquid
                                 hVAC_to_MSL_liquid4(redeclare package Medium
      = .HVACLib.Fundamentals.Media.Liquids.StandardWaterOnePhase, setPressure=false)                    annotation (Placement(transformation(extent={{2,60},{
            22,72}})));
  .Modelica.Fluid.Vessels.ClosedVolume volume1(
    redeclare package Medium =
        .HVACLib.Fundamentals.Media.Liquids.StandardWaterOnePhase,
    energyDynamics=.Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=.Modelica.Fluid.Types.Dynamics.FixedInitial,
    T_start=298.15,
    use_portsData=false,
    V=100,
    nPorts=1) annotation (Placement(transformation(extent={{66,-108},{86,-88}})));
equation
  connect(hVAC_to_MSL_liquid3.port_b, pipe.port_a) annotation (Line(points={{22,-52},{42,-52}}, color={0,127,255}));
  connect(hVAC_to_MSL_liquid1.port_b, pipe1.port_a) annotation (Line(points={{22,-128},
          {42,-128}},                                                                              color={0,127,255}));
  connect(source2.flowPort_out, hVAC_to_MSL_liquid2.flowPort_in)
    annotation (Line(
      points={{-48,16},{4,16}},
      color={37,83,157},
      thickness=0.5));
  connect(source3.flowPort_out, hVAC_to_MSL_liquid3.flowPort_in)
    annotation (Line(
      points={{-48,-52},{2,-52}},
      color={37,83,157},
      thickness=0.5));
  connect(source1.flowPort_out, hVAC_to_MSL_liquid1.flowPort_in)
    annotation (Line(
      points={{-48,-128},{2,-128}},
      color={37,83,157},
      thickness=0.5));
  connect(boundary1.ports[1], pipe.port_b) annotation (Line(points={{76,-32},{76,-52},{62,-52}}, color={0,127,255}));
  connect(hVAC_to_MSL_liquid2.port_b, boundary2.ports[1])
    annotation (Line(points={{24,16},{74,16},{74,30}}, color={0,127,255}));
  connect(source4.flowPort_out,hVAC_to_MSL_liquid4. flowPort_in)
    annotation (Line(
      points={{-48,66},{2,66}},
      color={37,83,157},
      thickness=0.5));
  connect(hVAC_to_MSL_liquid4.port_b, volume.ports[1])
    annotation (Line(points={{22,66},{74,66},{74,74}}, color={0,127,255}));
  connect(volume1.ports[1], pipe1.port_b) annotation (Line(points={{76,-108},{
          76,-128},{62,-128}},                                                                     color={0,127,255}));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}})),
                                                                 Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,-140},{100,120}}),
                                                                                                                      graphics={
        Rectangle(
          extent={{-100,120},{100,-140}},
          lineColor={255,153,0},
          lineThickness=0.5,
          fillPattern=FillPattern.Solid,
          fillColor={255,255,255}),
        Bitmap(extent={{-54,76},{50,88}}, fileName=
              "modelica://HVACLib/Resources/Images/text/Adapters/Demo_HVAC_to_MSL_Liquid2.png"),
        Text(
          extent={{4,128},{100,104}},
          textColor={0,0,0},
          fontSize=9,
          textString="See documentation tab for more information."),
        Bitmap(extent={{-70,90},{14,114}}, fileName=
              "modelica://HVACLib/Resources/Images/text/Adapters/Demo_HVAC_to_MSL_Liquid1.png"),
        Bitmap(extent={{-84,-30},{66,2}},  fileName=
              "modelica://HVACLib/Resources/Images/text/Adapters/Demo_HVAC_to_MSL_Liquid4.png"),
        Bitmap(extent={{-54,28},{52,38}}, fileName=
              "modelica://HVACLib/Resources/Images/text/Adapters/Demo_HVAC_to_MSL_Liquid3.png"),
        Bitmap(extent={{-68,-44},{40,-30}}, fileName=
              "modelica://HVACLib/Resources/Images/text/Adapters/Demo_HVAC_to_MSL_Liquid5.png"),
        Bitmap(extent={{-54,-112},{32,-58}}, fileName=
              "modelica://HVACLib/Resources/Images/text/Adapters/Demo_HVAC_to_MSL_Liquid6.png"),
        Bitmap(extent={{-78,-118},{38,-104}}, fileName=
              "modelica://HVACLib/Resources/Images/text/Adapters/Demo_HVAC_to_MSL_Liquid7.png")}

),  experiment(StopTime=1, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>In general, the connection of HVAC liquid models with MSL models works similar as the connection of air models as shown in <a href=\"modelica://HVACLib.UseCases.HowTo.Adapters.Demo_HVAC_to_MSL_Air\">Demo_HVAC_to_MSL_Air</a>.</p>
<p><br>There is one big difference:</p>
<p>A MSL volume model can only be connected to HVAC models if a water medium model with variable fluid properties is used, as HVACLib.Fundamentals.Media.Liquids.StandardWaterOnePhase.</p>
<p><br>If a constant property water medium model, like WaterConstProp10degC is used, the pressure inside the volume would be undefined, because there is no relation between pressure and volume (density).</p>
<p>Then a MSL pressure boundary instead of a volume has to be used.</p>
</html>"));
end Demo_HVAC_to_MSL_Liquid;
