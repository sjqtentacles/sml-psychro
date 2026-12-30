structure Psychro :> PSYCHRO =
struct
  (* Magnus formula: saturation vapor pressure in hPa *)
  fun satVaporPressureHPa tC =
    6.112 * Math.exp (17.62 * tC / (243.12 + tC))

  fun satVaporPressure tC = satVaporPressureHPa tC * 100.0

  fun rhToDewPoint {tC, rh} =
    let val gamma = Math.ln (rh * satVaporPressureHPa tC / 6.112)
    in 243.12 * gamma / (17.62 - gamma) end

  fun dewPointToRh {tC, dewC} =
    satVaporPressure dewC / satVaporPressure tC

  fun humidityRatio {tC, rh, pressurePa} =
    let val e = rh * satVaporPressure tC
    in if e >= pressurePa then raise Domain
       else 0.622 * e / (pressurePa - e) end

  (* Sprung psychrometric equation, e = es(wb) - A * p * (tC - wb) with
     A = 6.6e-4 * (1 + 0.00115 * wb), solved for wb by bisection. The
     coefficient A relates vapor pressures, not humidity ratios. *)
  fun wetBulb {tC, rh, pressurePa} =
    let
      val () = if Real.isFinite tC andalso Real.isFinite rh
                  andalso Real.isFinite pressurePa andalso rh >= 0.0
               then () else raise Domain
      val e = rh * satVaporPressure tC
      fun f wb =
        satVaporPressure wb
        - 6.6e~4 * (1.0 + 0.00115 * wb) * pressurePa * (tC - wb)
        - e
      (* f increases from f lo <= 0 to f hi >= 0; the step count is capped so
         that the loop ends whatever the magnitudes. *)
      fun bisect (steps, lo, hi) =
        let val mid = (lo + hi) / 2.0
        in if steps = 0 orelse hi - lo < 0.001 then mid
           else if f mid >= 0.0 then bisect (steps - 1, lo, mid)
           else bisect (steps - 1, mid, hi) end
      (* Dry air has no dew point: start just above the pole of the Magnus
         formula at -243.12 C, where the vapor pressure vanishes. *)
      val lo = if rh > 0.0 then rhToDewPoint {tC = tC, rh = rh} else ~243.0
    in bisect (60, lo, tC) end

  fun enthalpyMoist {tC, w} =
    1.006 * tC + w * (2501.0 + 1.86 * tC)
end
