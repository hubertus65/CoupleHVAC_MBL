within CoupleHVACBuildingsBHX;
model UTube_CoupleLoopReverse

  extends HVACLib.Fundamentals.Icons.Models.Other.ExecutableExample;

  replaceable package Medium_Buildings = Buildings.Media.Water;
  replaceable package Medium_HVAC = HVACLib.Fundamentals.Media.Liquids.StandardWaterOnePhase;
  Modelica.Units.SI.Temperature T_liquid_out=if noEvent(borHol.port_a.m_flow >= 0) then
      Medium_Buildings.temperature_phX(
      borHol.port_b.p,
      borHol.port_b.h_outflow,
      Medium_Buildings.X_default) else Medium_Buildings.temperature_phX(
      borHol.port_a.p,
      borHol.port_a.h_outflow,
      Medium_Buildings.X_default);

  Modelica.Units.SI.Temperature T_filling[:]=borHol.borHol[:].pipFil.port.T;

  Modelica.Units.SI.Temperature T_soil_inner[:]=borHol.borHol[:].soi.port_a.T;

  Modelica.Units.SI.Temperature T_soil_outer[:]=borHol.borHol[:].soi.port_b.T;

  Modelica.Units.SI.PressureDifference dp=borHol.dp;

 Buildings.Fluid.Geothermal.Boreholes.UTube borHol(
    redeclare package Medium = Medium_Buildings,
    hBor=150,
    dp_nominal=10000,
    dT_dz=0.0015,
    samplePeriod=604800,
    m_flow_nominal=0.3,
    redeclare parameter Buildings.HeatTransfer.Data.BoreholeFillings.Bentonite matFil,
    redeclare parameter Buildings.HeatTransfer.Data.Soil.Sandstone matSoi,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    TExt0_start=283.15,
    TFil0_start=283.15) "Borehole heat exchanger"
    annotation (Placement(transformation(extent={{-12,-36},{20,-4}})));
  Adapter.HVAC_to_MSL_liquid        adapter_design_in(
    redeclare replaceable package Medium_HVAC = Medium_HVAC,
    redeclare package Medium_MSL = Medium_Buildings,
    setPressure=false) annotation (Placement(transformation(extent={{-58,-26},{-38,-14}})));
  Adapter.MSL_to_HVAC_liquid        adapter_design_out(redeclare replaceable package Medium_HVAC = Medium_HVAC,
      redeclare package Medium_MSL = Medium_Buildings)
                                             annotation (Placement(transformation(extent={{42,-26},{62,-14}})));
  Modelica.Blocks.Sources.Pulse pulse(
    amplitude=1,
    period=365*86400,
    offset=0.001)
    annotation (Placement(transformation(extent={{-60,64},{-40,84}})));
  HVACLib.Components.Turbomachines.Pump pump(
    redeclare replaceable package Medium = Medium_HVAC,
    flowChoice=HVACLib.Components.Turbomachines.Utilities.MapBasedFlowChoice.speed,
    use_n_fixed=false,
    speedIsRelative=true,
    V_flow_map={0,0.0003,0.0006},
    dp_map={10000,10000,7000},
    setHead=false) annotation (Placement(transformation(
        extent={{-10,10},{10,-10}},
        rotation=180,
        origin={-20,50})));
  inner HVACLib.Basics.Globals globals(deactivatePressureCalculation=false)
    annotation (Placement(transformation(extent={{-88,74},{-68,94}})));
  HVACLib.Basics.Volumes.Volume volume(redeclare replaceable package Medium = Medium_HVAC, T_start=298.15)
    annotation (Placement(transformation(extent={{50,40},{30,60}})));
  HVACLib.Components.Boundaries.Thermal.Temperature temperature(T_fixed=298.15)
    annotation (Placement(transformation(extent={{8,70},{28,90}})));
  Buildings.Fluid.MixingVolumes.MixingVolume vol(
    redeclare package Medium = Medium_Buildings,
    T_start=298.15,
    m_flow_nominal=0.3,
    V=0.001,
    nPorts=3) annotation (Placement(transformation(extent={{-34,-16},{-14,4}})));
  Buildings.Fluid.MixingVolumes.MixingVolume vol1(
    redeclare package Medium = Medium_Buildings,
    T_start=298.15,
    m_flow_nominal=0.3,
    V=0.001,
    nPorts=3) annotation (Placement(transformation(extent={{22,-16},{42,4}})));
  Adapter.MSL_to_HVAC_liquid        adapter_reverse_out(redeclare replaceable package Medium_HVAC = Medium_HVAC,
      redeclare package Medium_MSL = Medium_Buildings)
                                             annotation (Placement(transformation(extent={{-38,-42},{-58,-30}})));
  Adapter.HVAC_to_MSL_liquid        adapter_reverse_in(
    redeclare replaceable package Medium_HVAC = Medium_HVAC,
    redeclare package Medium_MSL = Medium_Buildings,
    setPressure=false) annotation (Placement(transformation(extent={{62,-40},{42,-28}})));
  HVACLib.Components.Valves.LiquidThreeWaySplitValve liquidThreeWaySplitValve(
    redeclare replaceable package Medium = Medium_HVAC,
    V=0.001,
    T_start=298.15,
    ValveCharacteristics_a(
      parametrizationType=HVACLib.Components.Valves.Utilities.ValveCharacteristics.ParametrizationType.nominalState,
      dp_nominal=1000,
      V_flow_nominal=0.003,
      T_nominal=298.15),
    ValveCharacteristics_b(
      parametrizationType=HVACLib.Components.Valves.Utilities.ValveCharacteristics.ParametrizationType.nominalState,
      dp_nominal=1000,
      V_flow_nominal=0.003,
      T_nominal=298.15))
    annotation (Placement(transformation(
        extent={{8,-10},{-8,10}},
        rotation=90,
        origin={-74,-18})));
  Modelica.Blocks.Sources.Ramp flowDirection(
    height=0,
    duration=1,
    offset=1,
    startTime=7.5e7) "=1 design flow, =0 reverse flow"
    annotation (Placement(transformation(extent={{-98,-92},{-78,-72}})));
  HVACLib.Components.Valves.LiquidThreeWayMixerValve liquidThreeWayMixerValve(
    redeclare replaceable package Medium = Medium_HVAC,
    V=0.001,
    T_start=298.15,
    switchPortsPosition=false,
    ValveCharacteristics_a(
      parametrizationType=HVACLib.Components.Valves.Utilities.ValveCharacteristics.ParametrizationType.nominalState,
      dp_nominal=1000,
      V_flow_nominal=0.003,
      T_nominal=298.15),
    ValveCharacteristics_b(
      parametrizationType=HVACLib.Components.Valves.Utilities.ValveCharacteristics.ParametrizationType.nominalState,
      dp_nominal=1000,
      V_flow_nominal=0.003,
      T_nominal=298.15))
    annotation (Placement(transformation(
        extent={{8,10},{-8,-10}},
        rotation=90,
        origin={82,-18})));
  HVACLib.Components.Pipes.Pipe pipe(
    redeclare package Medium = Medium_HVAC,
    calculateHeatTransferAmbient=false,
    redeclare model PressureDrop = HVACLib.Components.Pipes.Utilities.PressureDrop.QuadraticMassFlowPressureDrop (
          m_flow_nom=0.3, dp_nom=1000),
    T_start=298.15,
    T_wall_start=298.15)
    annotation (Placement(transformation(
        extent={{10,-6},{-10,6}},
        rotation=90,
        origin={-74,20})));
  HVACLib.Components.Pipes.Pipe pipe1(
    redeclare package Medium = Medium_HVAC,
    calculateHeatTransferAmbient=false,
    redeclare model PressureDrop = HVACLib.Components.Pipes.Utilities.PressureDrop.QuadraticMassFlowPressureDrop (
          m_flow_nom=0.3, dp_nom=1000),
    T_start=298.15,
    T_wall_start=298.15)
    annotation (Placement(transformation(
        extent={{-10,-6},{10,6}},
        rotation=90,
        origin={82,20})));
equation
  connect(pulse.y,pump. n_input) annotation (Line(points={{-39,74},{-20,74},{-20,62}}, color={0,0,127}));
  connect(temperature.heatPort, volume.heatPort[1])
    annotation (Line(points={{28,80},{40,80},{40,50}}, color={163,28,3}));
  connect(pump.flowPort_in, volume.flowPort_out)
    annotation (Line(
      points={{-10,50},{30,50}},
      color={85,170,255},
      thickness=1));
  connect(borHol.port_a, vol.ports[1])
    annotation (Line(
      points={{-12,-20},{-25.3333,-20},{-25.3333,-16}},
      color={85,170,255},
      thickness=1));
  connect(adapter_design_in.port_b, vol.ports[2])
    annotation (Line(
      points={{-38,-20},{-24,-20},{-24,-16}},
      color={85,170,255},
      thickness=1));
  connect(borHol.port_b, vol1.ports[1])
    annotation (Line(
      points={{20,-20},{30.6667,-20},{30.6667,-16}},
      color={85,170,255},
      thickness=1));
  connect(adapter_design_out.port_a, vol1.ports[2])
    annotation (Line(
      points={{42,-20},{32,-20},{32,-16}},
      color={85,170,255},
      thickness=1));
  connect(adapter_reverse_out.port_a, vol.ports[3])
    annotation (Line(points={{-38,-36},{-22.6667,-36},{-22.6667,-16}}, color={255,170,85}));
  connect(adapter_reverse_in.port_b, vol1.ports[3])
    annotation (Line(points={{42,-34},{33.3333,-34},{33.3333,-16}}, color={255,170,85}));
  connect(liquidThreeWaySplitValve.flowPort_out_a, adapter_design_in.flowPort_in)
    annotation (Line(
      points={{-66,-20},{-58,-20}},
      color={85,170,255},
      thickness=1));
  connect(flowDirection.y, liquidThreeWaySplitValve.opening)
    annotation (Line(
      points={{-77,-82},{-74,-82},{-74,-27}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(liquidThreeWaySplitValve.flowPort_out_b, adapter_reverse_in.flowPort_in)
    annotation (Line(points={{-82,-20},{-88,-20},{-88,-64},{80,-64},{80,-34},{62,-34}},   color={255,170,85}));
  connect(adapter_design_out.flowPort_out, liquidThreeWayMixerValve.flowPort_in_a)
    annotation (Line(
      points={{62,-20},{74,-20}},
      color={85,170,255},
      thickness=1));
  connect(liquidThreeWayMixerValve.flowPort_in_b, adapter_reverse_out.flowPort_out)
    annotation (Line(points={{90,-20},{96,-20},{96,-68},{-64,-68},{-64,-36},{-58,-36}},   color={255,170,85}));
  connect(flowDirection.y, liquidThreeWayMixerValve.opening)
    annotation (Line(
      points={{-77,-82},{82,-82},{82,-27}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(pump.flowPort_out, pipe.flowPort_in)
    annotation (Line(
      points={{-30,50},{-74,50},{-74,30}},
      color={85,170,255},
      thickness=1));
  connect(pipe.flowPort_out, liquidThreeWaySplitValve.flowPort_in)
    annotation (Line(
      points={{-74,10},{-74,-12}},
      color={85,170,255},
      thickness=1));
  connect(volume.flowPort_in, pipe1.flowPort_out)
    annotation (Line(
      points={{50,50},{82,50},{82,30}},
      color={85,170,255},
      thickness=1));
  connect(pipe1.flowPort_in, liquidThreeWayMixerValve.flowPort_out)
    annotation (Line(
      points={{82,10},{82,-12}},
      color={85,170,255},
      thickness=1));
 annotation(__Dymola_Commands(file="modelica://Buildings/Resources/Scripts/Dymola/Fluid/Geothermal/Boreholes/Examples/UTube.mos"
        "Simulate and plot"),
                  Documentation(info="<html>
<p>
This example models a borehole heat exchanger with two pipes that are
symmetrically spaced.
The simulation period is 5 years.
From the 4th to the 10th months, the mass flow source switches on the
flow rate through the borehole. The leaving
water of the mass flow source is <i>25</i>&deg;C,
and the water that returns from the borehole is between
<i>20.5</i>&deg;C
and
<i>21.5</i>&deg;C.
</p>
</html>", revisions="<html>
<ul>
<li>
December 22, 2014 by Michael Wetter:<br/>
Removed <code>Modelica.Fluid.System</code>
to address issue
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/311\">#311</a>.
</li>
<li>
September 27, 2013, by Michael Wetter:<br/>
Corrected <code>StopTime</code> annotation.
</li>
<li>
August 2011, by Pierre Vigouroux:<br/>
First implementation.
</li>
</ul>
</html>"),
    experiment(
      StopTime=157680000,
      Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"),
    Diagram(graphics={
        Line(
          points={{-28,14},{36,14}},
          color={85,170,255},
          arrow={Arrow.None,Arrow.Filled}),
        Text(
          extent={{-16,24},{20,16}},
          textColor={85,170,255},
          textString="design direction"),
        Line(
          points={{36,-58},{-28,-58}},
          color={255,170,85},
          arrow={Arrow.None,Arrow.Filled}),
        Text(
          extent={{-16,-48},{20,-56}},
          textColor={255,170,85},
          textString="reverse direction")}));
end UTube_CoupleLoopReverse;
