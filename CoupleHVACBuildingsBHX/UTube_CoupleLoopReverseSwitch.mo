within CoupleHVACBuildingsBHX;
model UTube_CoupleLoopReverseSwitch
  extends CoupleHVACBuildingsBHX.UTube_CoupleLoopReverse(flowDirection(height=-1, duration=10), pulse(period=1e99));
end UTube_CoupleLoopReverseSwitch;
