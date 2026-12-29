signature PSYCHRO =
sig
  (* Saturation vapor pressure in Pa, given dry-bulb temp in Celsius (Magnus formula) *)
  val satVaporPressure : real -> real

  (* Relative humidity (0..1) -> dew point in Celsius. NaN for rh <= 0:
     completely dry air has no dew point. *)
  val rhToDewPoint : {tC:real, rh:real} -> real

  (* Dew point in Celsius -> relative humidity (0..1) *)
  val dewPointToRh : {tC:real, dewC:real} -> real

  (* Humidity ratio (kg_water/kg_dry_air): tC=dry bulb, rh=0..1, pressurePa.
     Raises Domain when the vapor pressure reaches the total pressure. *)
  val humidityRatio : {tC:real, rh:real, pressurePa:real} -> real

  (* Wet-bulb temperature (Celsius) by iteration/bisection.
     tC=dry bulb, rh=relative humidity 0..1, pressurePa=total pressure.
     Raises Domain if rh is negative or any argument is not finite. *)
  val wetBulb : {tC:real, rh:real, pressurePa:real} -> real

  (* Enthalpy of moist air (kJ/kg_dry_air): tC=dry bulb, w=humidity ratio *)
  val enthalpyMoist : {tC:real, w:real} -> real
end
