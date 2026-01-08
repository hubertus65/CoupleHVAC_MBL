within HVACUseCases.HVACToBuildings;

model Buildings_to_HVAC_liquid

  extends .HVACLib.Fundamentals.Icons.Models.Adapter.MSL_to_HVAC;

  replaceable package Medium = .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC constrainedby .Modelica.Media.Interfaces.PartialSimpleMedium
                                                            "Medium selection
" annotation (Dialog(group="Medium"), choices(
    choice(redeclare replaceable package Medium = .HVACLib.Fundamentals.Media.Liquids.StandardWaterOnePhase "Water using the IF97 standard, explicit in p and T"),
    choice(redeclare replaceable package Medium = .HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC "Water: Simple liquid water medium (constant data at 10 degC, incompressible)"),
    choice(redeclare replaceable package Medium = .HVACLib.Fundamentals.Media.Liquids.WaterConstProp70degC "Water: Simple liquid water medium (constant data at 70 degC, incompressible)"),
    choice(redeclare replaceable package Medium = .HVACLib.Fundamentals.Media.Liquids.Antifreeze.EGW25ConstProp0degC "Mixture of 25vol% ethylene glycol with 75vol% water (constant data at 0degC, incompressible)"),
      choice(redeclare replaceable package Medium = .HVACLib.Fundamentals.Media.Liquids.Antifreeze.EGW30ConstProp0degC "Mixture of 30vol% ethylene glycol with 70vol% water (constant data at 0degC, incompressible)"),
    choice(redeclare replaceable package Medium = .HVACLib.Fundamentals.Media.Liquids.Antifreeze.EGW34ConstProp0degC "Mixture of 34vol% ethylene glycol with 66vol% water (constant data at 0degC, incompressible)"),
    choice(redeclare replaceable package Medium = .HVACLib.Fundamentals.Media.Liquids.Antifreeze.EGW52ConstProp0degC "Mixture of 52vol% ethylene glycol with 48vol% water (constant data at 0degC, incompressible)"),
    choice(redeclare replaceable package Medium = .HVACLib.Fundamentals.Media.Liquids.Antifreeze.PGW25ConstProp0degC "Mixture of 25vol% propylene glycol with 75vol% water (constant data at 0degC, incompressible)"),
    choice(redeclare replaceable package Medium = .HVACLib.Fundamentals.Media.Liquids.Antifreeze.PGW38ConstProp0degC "Mixture of 38vol% propylene glycol with 62vol% water (constant data at 0degC, incompressible)"),
    choice(redeclare replaceable package Medium = .HVACLib.Fundamentals.Media.Liquids.Antifreeze.PGW47ConstProp0degC "Mixture of 47vol% propylene glycol with 53vol% water (constant data at 0degC, incompressible)")));

 replaceable package MediumB = Buildings.Media.Water  annotation (Dialog(group="Medium"), choicesAllMatching);

  outer .HVACLib.Basics.Globals globals;

  /* ________ Interfaces ________ */

  .Modelica.Fluid.Interfaces.FluidPort_a port_a(redeclare package Medium = MediumB)
  annotation (Placement(transformation(extent={{-110,-10},{-90,10}})));
  .HVACLib.Fundamentals.Interfaces.FlowPort_out    flowPort_out(   redeclare package Medium = Medium)
  annotation (Placement(transformation(extent={{90,-10},{110,10}})));

  parameter Boolean setPressure = false "=false: mass flow rate must be set - adapter acts like flow boundary"
  annotation(Dialog);

  parameter .Modelica.Units.SI.Pressure p = globals.p "Fixed pressure inside adapter if it acts like MSL pressure boundary"
  annotation(Dialog(enable=setPressure));

  parameter Boolean checkValveBehavior = false "=true: reverse flow at HVAC flow port is not allowed, flow is limited to zero -> produces non-linear equation";

equation

  if checkValveBehavior then
    max(0, port_a.m_flow) =-flowPort_out.m_flow;
  else
    port_a.m_flow =-flowPort_out.m_flow;
  end if;

  if setPressure then
    port_a.p = p;
  end if;

  /* Dummy equations because reverse flow is not possible */
  port_a.h_outflow = Medium.h_default;

  // HVAC
  /* Mass balance with check valve behavior to avoid reverse flow in HVAC models */
//   airFlowPort_out.m_flow = min(0, - port_a.m_flow);
  flowPort_out.T = Medium.temperature(Medium.setState_ph(
    port_a.p,
    inStream(port_a.h_outflow)));

  if not globals.deactivatePressureCalculation then
    flowPort_out.overPressure = port_a.p - globals.p;
  end if;

  /* Adapter have lowest priority of being a root.
  They should only be root if they are the only component in the system (practically only in testers) */
  Connections.potentialRoot(flowPort_out.overPressure, 100);

  annotation (Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-60},{100,60}})),
                                                                 Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,-60},{100,60}})),
    Documentation(info="<html>
<p>This is a model of a flow adapter to connect MSL air components to HVAC air components. </p>
<p>For more information see <a href=\"modelica://HVACLib.Basics.Adapter.Information\">HVACLib.Basics.Adapter.Information</a>.</p>
<p><img src=\"modelica://HVACLib/Resources/Images/Copyright.png\"/></p>
</html>"));
end Buildings_to_HVAC_liquid;
