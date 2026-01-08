within CoupleHVACBuildingsBHX.CompareMedia;
package EGW20ConstProp0degCBuildings
  "Mixture of 20vol% ethylene glycol with 80vol% water (constant data at 0degC, incompressible) configured to Buildings model"
/*Source: Coolpack (Technical University of Denmark)*/
import Cv = Modelica.Units.Conversions;

//extends HVACLib.Basics.Media.LiquidMedia.PartialMedium;

extends Modelica.Media.Interfaces.PartialSimpleMedium(
  mediumName="SimpleLiquidWaterEthGl20volPBuildings",
  cp_const=3802,
  cv_const=3802,
  d_const=1033.9,
  eta_const=349.554e-5,
  lambda_const=0.472332,
  a_const=1484,
  T_min=Cv.from_degC(-10),
  T_max=Cv.from_degC(125),
  T0=273.15,
  MM_const=0.021538176,
  fluidConstants=Modelica.Media.Water.ConstantPropertyLiquidWater.simpleWaterConstants);

extends HVACLib.Fundamentals.Icons.Packages.MediumLiquid;

annotation (
  Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}}), graphics={Text(
        extent={{-96,56},{84,-12}},
        textColor={0,0,0},
        textString="Eth. Glycol")}

),Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}}), graphics),
  Documentation(info="<html>
  
</html>"));
end EGW20ConstProp0degCBuildings;
