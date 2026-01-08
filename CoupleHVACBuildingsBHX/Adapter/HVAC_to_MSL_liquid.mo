within CoupleHVACBuildingsBHX.Adapter;
model HVAC_to_MSL_liquid

  extends HVACLib.Fundamentals.Icons.Models.Adapter.MSL_to_HVAC;

  replaceable package Medium_HVAC = HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC constrainedby
    Modelica.Media.Interfaces.PartialSimpleMedium "HVAC side medium model
" annotation (Dialog(group="Medium"), choices(
      choice(redeclare replaceable package Medium_HVAC = HVACLib.Fundamentals.Media.Liquids.StandardWaterOnePhase
          "Water using the IF97 standard, explicit in p and T"),
      choice(redeclare replaceable package Medium_HVAC = HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC
          "Water: Simple liquid water medium (constant data at 10 degC, incompressible)"),
      choice(redeclare replaceable package Medium_HVAC = HVACLib.Fundamentals.Media.Liquids.WaterConstProp70degC
          "Water: Simple liquid water medium (constant data at 70 degC, incompressible)"),
      choice(redeclare replaceable package Medium_HVAC =
            HVACLib.Fundamentals.Media.Liquids.Antifreeze.EGW25ConstProp0degC
          "Mixture of 25vol% ethylene glycol with 75vol% water (constant data at 0degC, incompressible)"),
      choice(redeclare replaceable package Medium_HVAC =
            HVACLib.Fundamentals.Media.Liquids.Antifreeze.EGW30ConstProp0degC
          "Mixture of 30vol% ethylene glycol with 70vol% water (constant data at 0degC, incompressible)"),
      choice(redeclare replaceable package Medium_HVAC =
            HVACLib.Fundamentals.Media.Liquids.Antifreeze.EGW34ConstProp0degC
          "Mixture of 34vol% ethylene glycol with 66vol% water (constant data at 0degC, incompressible)"),
      choice(redeclare replaceable package Medium_HVAC =
            HVACLib.Fundamentals.Media.Liquids.Antifreeze.EGW52ConstProp0degC
          "Mixture of 52vol% ethylene glycol with 48vol% water (constant data at 0degC, incompressible)"),
      choice(redeclare replaceable package Medium_HVAC =
            HVACLib.Fundamentals.Media.Liquids.Antifreeze.PGW25ConstProp0degC
          "Mixture of 25vol% propylene glycol with 75vol% water (constant data at 0degC, incompressible)"),
      choice(redeclare replaceable package Medium_HVAC =
            HVACLib.Fundamentals.Media.Liquids.Antifreeze.PGW38ConstProp0degC
          "Mixture of 38vol% propylene glycol with 62vol% water (constant data at 0degC, incompressible)"),
      choice(redeclare replaceable package Medium_HVAC =
            HVACLib.Fundamentals.Media.Liquids.Antifreeze.PGW47ConstProp0degC
          "Mixture of 47vol% propylene glycol with 53vol% water (constant data at 0degC, incompressible)")));
  outer HVACLib.Basics.Globals globals;

  replaceable package Medium_MSL = HVACLib.Fundamentals.Media.Liquids.WaterConstProp10degC
    constrainedby Modelica.Media.Interfaces.PartialMedium                           "MSL side medium model"
                                                          annotation (Dialog(group="Medium"),
      choicesAllMatching=true);

  /* ________ Interfaces ________ */

  Modelica.Fluid.Interfaces.FluidPort_b port_b(redeclare package Medium = Medium_MSL)
    annotation (Placement(transformation(extent={{90,-10},{110,10}})));
  HVACLib.Fundamentals.Interfaces.FlowPort_in flowPort_in(redeclare package Medium = Medium_HVAC)
    annotation (Placement(transformation(extent={{-110,-10},{-90,10}})));

  /* ________ Parameter ________ */

  parameter Boolean setPressure=true "=false: mass flow rate must be set - adapter acts like flow boundary";

  parameter Modelica.Units.SI.Pressure p=globals.p
    "Fixed pressure inside adapter if it acts like MSL pressure boundary" annotation (Dialog(enable=setPressure));

  parameter Boolean checkValveBehavior=false
    "=true: reverse flow at HVAC flow port is not allowed, flow is limited to zero -> produces non-linear equation";

equation

  /* MSL port at outlet */
  if setPressure then
    port_b.p = p;
  end if;

  /* Mass balance with optional check valve behavior to avoid reverse flow in HVAC models */
  if checkValveBehavior then
    min(0, port_b.m_flow) = -flowPort_in.m_flow;
  else
    port_b.m_flow = -flowPort_in.m_flow;
  end if;

  port_b.h_outflow = Medium_MSL.specificEnthalpy(
    Medium_MSL.setState_pTX(
      port_b.p,
      flowPort_in.T,
      Medium_MSL.X_default));

  flowPort_in.overPressure = port_b.p - globals.p;

  /* Adapter have lowest priority of being a root.
  They should only be root if they are the only component in the system (practically only in testers) */
  Connections.potentialRoot(flowPort_in.overPressure, 100);

  annotation (
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-60},{100,60}})),
    Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,-60},{100,60}})),
    Documentation(info="<html>
<p>This is a model of a flow adapter to connect HVAC air components to MSL air components. </p>
<p>For more information see <a href=\"modelica://HVACLib.Basics.Adapter.Information\">HVACLib.Basics.Adapter.Information</a>.</p>
<p><img src=\"modelica://CoupleHVACBuildingsBHX/Resources/Images/Copyright.png\"/></p>
</html>"));
end HVAC_to_MSL_liquid;
