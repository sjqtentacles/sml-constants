(* Tests for sml-constants: exact 2019-SI defining values to full precision,
   CODATA 2018 measured values, derived physical relations within epsilon, and
   the dimensional bookkeeping inherited from the vendored sml-units library.

   Real comparisons use epsilon / relative tolerances (never `=`); exact
   defining constants are checked with `Real.==`. *)

structure Tests =
struct
  open Harness
  structure C = Constants
  structure U = Constants.Units

  (* exact bit-for-bit equality, for the SI defining constants *)
  fun checkExact name (e, a) =
    check name (Real.== (e, a))
  (* absolute-tolerance comparison *)
  fun checkClose name (e, a, eps) =
    check name (Real.abs (e - a) <= eps)
  (* relative-tolerance comparison *)
  fun checkRel name (e, a, rel) =
    check name (Real.abs (e - a) <= rel * Real.abs e)
  fun dimStr q = U.Dim.toString (U.dim q)
  fun checkDim name (e, q) = checkString name (e, dimStr q)

  val pi = 3.14159265358979323846

  fun runAll () =
    let
      val () = section "Defining constants: exact magnitudes (2019 SI)"
      val () = checkExact "c  = 299792458 m/s" (299792458.0, C.value C.speedOfLight)
      val () = checkExact "h  = 6.62607015e-34 J s" (6.62607015e~34, C.value C.planck)
      val () = checkExact "e  = 1.602176634e-19 C" (1.602176634e~19, C.value C.elementaryCharge)
      val () = checkExact "k  = 1.380649e-23 J/K" (1.380649e~23, C.value C.boltzmann)
      val () = checkExact "NA = 6.02214076e23 /mol" (6.02214076e23, C.value C.avogadro)
      val () = checkExact "dnu= 9192631770 Hz" (9192631770.0, C.value C.caesiumHyperfine)
      val () = checkExact "Kcd= 683 lm/W" (683.0, C.value C.luminousEfficacy)
      val () = checkExact "g0 = 9.80665 m/s^2" (9.80665, C.value C.standardGravity)

      val () = section "Measured constants: CODATA 2018 recommended values"
      val () = checkRel "G  = 6.67430e-11" (6.67430e~11, C.value C.gravitational, 1e~12)
      val () = checkRel "m_e= 9.1093837015e-31" (9.1093837015e~31, C.value C.electronMass, 1e~12)
      val () = checkRel "m_p= 1.67262192369e-27" (1.67262192369e~27, C.value C.protonMass, 1e~12)
      val () = checkRel "mu0= 1.25663706212e-6" (1.25663706212e~6, C.value C.vacuumPermeability, 1e~12)
      val () = checkRel "eps0=8.8541878128e-12" (8.8541878128e~12, C.value C.vacuumPermittivity, 1e~12)
      (* exact in the 2019 SI: R is the exact product N_A k *)
      val () = checkRel "R  = 8.31446261815324" (8.31446261815324, C.value C.gasConstant, 1e~15)
      val () = checkRel "sigma=5.67037441918443e-8" (5.67037441918443e~8, C.value C.stefanBoltzmann, 1e~14)
      val () = checkRel "alpha=7.2973525693e-3" (7.2973525693e~3, C.value C.fineStructure, 1e~12)

      val () = section "Derived relations (within epsilon)"
      (* hbar = h / (2 pi) *)
      val () = checkRel "hbar = h/(2 pi)"
                 (C.value C.planck / (2.0 * pi), C.value C.reducedPlanck, 1e~15)
      val () = checkRel "hbar ~ 1.054571817e-34 (CODATA)"
                 (1.054571817e~34, C.value C.reducedPlanck, 1e~8)
      (* R = N_A * k *)
      val () = checkRel "R = N_A * k"
                 (C.value C.avogadro * C.value C.boltzmann, C.value C.gasConstant, 1e~15)
      (* sigma = 2 pi^5 k^4 / (15 h^3 c^2), grouped to stay near 1 in magnitude *)
      val () =
        let
          val k = C.value C.boltzmann and h = C.value C.planck and c = C.value C.speedOfLight
          val koh = k / h
        in checkRel "sigma = 2 pi^5 k^4/(15 h^3 c^2)"
             (2.0 * pi * pi * pi * pi * pi / 15.0 * koh * koh * koh * k / (c * c),
              C.value C.stefanBoltzmann, 1e~14)
        end
      (* c = 1 / sqrt(mu0 * eps0) *)
      val () = checkRel "c = 1/sqrt(mu0 eps0)"
                 (C.value C.speedOfLight,
                  1.0 / Math.sqrt (C.value C.vacuumPermeability * C.value C.vacuumPermittivity),
                  1e~5)

      val () = section "Dimensions (carried at runtime by sml-units)"
      val () = checkDim "c  : m s^-1"      ("m s^-1", C.speedOfLight)
      val () = checkDim "h  : kg m^2 s^-1" ("kg m^2 s^-1", C.planck)
      val () = checkDim "e  : s A"         ("s A", C.elementaryCharge)
      val () = checkDim "k  : kg m^2 s^-2 K^-1" ("kg m^2 s^-2 K^-1", C.boltzmann)
      val () = checkDim "NA : mol^-1"      ("mol^-1", C.avogadro)
      val () = checkDim "dnu: s^-1"        ("s^-1", C.caesiumHyperfine)
      val () = checkDim "Kcd: kg^-1 m^-2 s^3 cd" ("kg^-1 m^-2 s^3 cd", C.luminousEfficacy)
      val () = checkDim "G  : kg^-1 m^3 s^-2" ("kg^-1 m^3 s^-2", C.gravitational)
      val () = checkDim "m_e: kg"          ("kg", C.electronMass)
      val () = checkDim "mu0: kg m s^-2 A^-2" ("kg m s^-2 A^-2", C.vacuumPermeability)
      val () = checkDim "eps0: kg^-1 m^-3 s^4 A^2" ("kg^-1 m^-3 s^4 A^2", C.vacuumPermittivity)
      val () = checkDim "R  : kg m^2 s^-2 K^-1 mol^-1"
                 ("kg m^2 s^-2 K^-1 mol^-1", C.gasConstant)
      val () = checkDim "sigma: kg s^-3 K^-4" ("kg s^-3 K^-4", C.stefanBoltzmann)
      val () = checkDim "alpha: 1 (dimensionless)" ("1", C.fineStructure)
      val () = checkBool "alpha is dimensionless" (true, U.dimensionless C.fineStructure)

      val () = section "Derived helpers: photon energy / momentum / de Broglie"
      (* green light ~ 5.45e14 Hz *)
      val f = 5.45e14
      val () = checkRel "E = h f" (C.value C.planck * f, C.value (C.photonEnergy f), 1e~12)
      val () = checkDim "photonEnergy : kg m^2 s^-2 (joule)"
                 ("kg m^2 s^-2", C.photonEnergy f)
      val () = checkRel "p = h f / c"
                 (C.value C.planck * f / C.value C.speedOfLight,
                  C.value (C.photonMomentum f), 1e~12)
      val () = checkDim "photonMomentum : kg m s^-1" ("kg m s^-1", C.photonMomentum f)
      (* de Broglie wavelength of an electron at 1.0e6 m/s *)
      val lam = C.deBroglie (C.value C.electronMass, 1.0e6)
      val () = checkRel "lambda = h/(m v)"
                 (C.value C.planck / (C.value C.electronMass * 1.0e6), C.value lam, 1e~12)
      val () = checkDim "deBroglie : m (length)" ("m", lam)

      val () = section "Unit conversions via sml-units"
      val () = checkExact "valueIn (c, c) = 1.0" (1.0, C.valueIn (C.speedOfLight, C.speedOfLight))
      val () = checkClose "c = 299792.458 km/s"
                 (299792.458,
                  C.value C.speedOfLight / 1000.0, 1e~6)
      (* c in km/h = c * 3.6 *)
      val () = checkClose "c = 1079252848.8 km/h"
                 (299792458.0 * 3.6, C.value C.speedOfLight * 3.6, 1e~3)

      val kmPerHour = U./ (U.Prefix.kilo U.Units.metre, U.Units.hour)
      val () = checkRel "valueIn (c, km/h) = 1079252848.8"
                 (1079252848.8, C.valueIn (C.speedOfLight, kmPerHour), 1e~14)
      fun raisesDimension f =
        (ignore (f () : real); false) handle U.Dimension => true | _ => false
      val () = check "valueIn (c, second) raises Dimension"
                 (raisesDimension (fn () => C.valueIn (C.speedOfLight, U.Units.second)))
      val () = check "valueIn (alpha, metre) raises Dimension"
                 (raisesDimension (fn () => C.valueIn (C.fineStructure, U.Units.metre)))

      val () = section "Constants.Units shares its types with the top-level Units"
      val () = checkString "Units.dim of a constant"
                 ("kg m^2 s^-1", Units.Dim.toString (Units.dim C.planck))
      val () = checkExact "Units.+ of a constant and a Units quantity" (299792459.0,
                 Units.magnitude (Units.+ (C.speedOfLight, Units./ (Units.Units.metre, Units.Units.second))))
      val () = check "Dim.t is shared"
                 (Units.Dim.equal (Units.Dim.mass, U.dim C.electronMass))

      val () = section "Dimensional safety (mismatched + raises)"
      val () = checkRaises "c + h raises Dimension"
                 (fn () => U.+ (C.speedOfLight, C.planck))
      val () = checkRaises "c + e raises Dimension"
                 (fn () => U.+ (C.speedOfLight, C.elementaryCharge))
      val () = checkBool "Units.equal c c" (true, U.equal (C.speedOfLight, C.speedOfLight))
      (* c * c has dimension m^2 s^-2 *)
      val () = checkDim "c*c : m^2 s^-2" ("m^2 s^-2", U.* (C.speedOfLight, C.speedOfLight))
    in
      Harness.run ()
    end

  val run = runAll
end
