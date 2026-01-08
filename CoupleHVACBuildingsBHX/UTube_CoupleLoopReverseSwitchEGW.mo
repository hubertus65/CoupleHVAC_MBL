within CoupleHVACBuildingsBHX;
model UTube_CoupleLoopReverseSwitchEGW

  extends CoupleHVACBuildingsBHX.UTube_CoupleLoopReverse(
    redeclare package Medium_HVAC = CoupleHVACBuildingsBHX.CompareMedia.EGW20ConstProp0degCBuildings,
    redeclare package Medium_Buildings = Buildings.Media.Antifreeze.EthyleneGlycolWater (property_T=273.15, X_a=
            0.23045562),
    flowDirection(height=-1, duration=10),
    pulse(period=1e99));

end UTube_CoupleLoopReverseSwitchEGW;
