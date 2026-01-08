within HVACUseCases;

model WeatherStandard "Example for the use of the standard Weather model"
  extends .HVACLib.Fundamentals.Icons.Models.Other.ExecutableExample;
  inner .HVACLib.Basics.Weather.Models.Weather weather(
    useOfTimeTable_dataFileAmbientTemperature=true,
    useOfTimeTable_dataFileDirectSolarRadiation=true,
    useOfTimeTable_dataFileDiffuseSolarRadiation=true,
    useOfTimeTable_dataFileLatitude=false,
    useOfTimeTable_dataFileLongitude=false,
    useExtraterrestrialIrradianceAsLimit=true,
    locationLongitude=-87,
    locationLatitude=42,useOfOverallWeatherDataFile = true) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  annotation (
    experiment(StopTime=86400, Interval=6),
    __Dymola_experimentSetupOutput,
    Documentation(info="<html>
<p><span style=\"font-family: MS Shell Dlg 2;\">This example describes the use of the standard Weather model.</span></p>
</html>", revisions="<html>
<p><img src=\"modelica://HVACLib/Resources/Images/Copyright.png\"/></p>
</html>"));
end WeatherStandard;
