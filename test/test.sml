structure Tests =
struct
  open Harness
  fun close name (e, a, eps) = check name (Real.abs (e - a) <= eps)

  fun run () =
  let
    val () = section "saturation vapor pressure"
    val () = close "sat 20C ~2339 Pa"    (2339.0,   Psychro.satVaporPressure 20.0,  10.0)
    (* Magnus formula has ~2% error at 100C; actual = 101325 Pa, formula gives ~103500 Pa *)
    val () = close "sat 100C ~101325 Pa" (101325.0, Psychro.satVaporPressure 100.0, 3000.0)

    val () = section "rh <-> dew point"
    val dp = Psychro.rhToDewPoint {tC = 20.0, rh = 1.0}
    val () = close "RH=100% dewpoint=tC" (20.0, dp, 0.05)
    val rh2 = Psychro.dewPointToRh {tC = 20.0, dewC = dp}
    val () = close "dewPointToRh round-trip" (1.0, rh2, 0.01)

    val () = section "humidity ratio"
    val w = Psychro.humidityRatio {tC = 20.0, rh = 0.5, pressurePa = 101325.0}
    val () = check "humidity ratio > 0" (w > 0.0)
    val () = check "humidity ratio finite" (Real.isFinite w)

    val () = section "wet bulb"
    val wb = Psychro.wetBulb {tC = 30.0, rh = 0.5, pressurePa = 101325.0}
    val () = close "wet bulb 30C/50% ~22C" (22.0, wb, 2.0)
    val () = check "wet bulb <= dry bulb" (wb <= 30.0)
    val () = check "wet bulb finite" (Real.isFinite wb)

    (* Reference wet bulbs from the ASHRAE energy balance with the
       Hyland-Wexler saturation pressure; the psychrometer equation stays
       within 0.5 C of it, and closest near saturation. *)
    fun wetBulb (tC, rh) = Psychro.wetBulb {tC = tC, rh = rh, pressurePa = 101325.0}
    val () = close "wet bulb 30C/50% = 22.0C"  (22.00, wetBulb (30.0, 0.5), 0.2)
    val () = close "wet bulb 20C/50% = 13.8C"  (13.78, wetBulb (20.0, 0.5), 0.2)
    val () = close "wet bulb 40C/10% = 18.6C"  (18.57, wetBulb (40.0, 0.1), 0.5)
    val () = close "wet bulb 45C/5% = 18.9C"   (18.90, wetBulb (45.0, 0.05), 0.5)
    val () = close "wet bulb at saturation = dry bulb" (20.0, wetBulb (20.0, 1.0), 0.01)
    fun domain th = (ignore (th () : real); false) handle Domain => true
    val () = close "wet bulb of dry air 30C/0% = 10.5C" (10.53, wetBulb (30.0, 0.0), 0.5)
    val () = close "wet bulb is continuous at rh = 0" (wetBulb (30.0, 1E~9), wetBulb (30.0, 0.0), 0.01)
    val () = check "wet bulb: negative rh raises Domain" (domain (fn () => wetBulb (30.0, ~0.1)))
    val nan = 0.0 / 0.0
    val () = check "wet bulb: NaN temperature raises Domain" (domain (fn () => wetBulb (nan, 0.5)))
    val () = check "wet bulb: infinite temperature raises Domain"
               (domain (fn () => wetBulb (1.0 / 0.0, 0.5)))

    val () = section "humidity ratio near boiling"
    fun ratio tC = Psychro.humidityRatio {tC = tC, rh = 1.0, pressurePa = 101325.0}
    val () = check "saturated at 99C is positive" (ratio 99.0 > 0.0)
    val () = check "vapor pressure above total pressure raises Domain"
               (domain (fn () => ratio 99.5))
    val () = check "vapor pressure equal to total pressure raises Domain"
               (domain (fn () => Psychro.humidityRatio
                  {tC = 20.0, rh = 1.0, pressurePa = Psychro.satVaporPressure 20.0}))

    val () = section "moist enthalpy"
    val h = Psychro.enthalpyMoist {tC = 25.0, w = 0.01}
    val () = close "enthalpy 25C w=0.01" (50.6, h, 0.5)

  in Harness.run () end
end
