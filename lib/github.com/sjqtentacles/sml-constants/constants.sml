(* constants.sml

   CODATA physical constants implemented on top of the vendored `sml-units`
   dimensional-analysis library. Each constant is a `Units.quantity` (a real
   magnitude in SI base units tagged with its dimension). Dimensions are built
   compositionally from the catalogue of named SI units so the derived
   relations between constants check out dimensionally as well as numerically. *)

structure Constants :> CONSTANTS =
struct

  structure Units = Units

  (* Local non-infix wrappers over the dimensional arithmetic so we never
     shadow ordinary real/int operators. The refs only stop Poly/ML from
     inlining these calls: with the literals below inlined into them, versions
     5.7.1 and 5.9.2 fail with "InternalError: asGenReg" (or "asFPReg"). *)
  val times = ref Units.*
  val over  = ref Units./
  val scale = ref Units.scale
  fun mul (a, b) = !times (a, b)
  fun divq (a, b) = !over (a, b)
  fun scl (k, u) = !scale (k, u)

  (* Named units / building blocks from the vendored catalogue. *)
  val metre    = Units.Units.metre
  val second   = Units.Units.second
  val kilogram = Units.Units.kilogram
  val ampere   = Units.Units.ampere
  val kelvin   = Units.Units.kelvin
  val mole     = Units.Units.mole
  val newton   = Units.Units.newton
  val joule    = Units.Units.joule
  val watt     = Units.Units.watt
  val coulomb  = Units.Units.coulomb
  val volt     = Units.Units.volt
  val hertz    = Units.Units.hertz
  val candela  = Units.Units.candela

  val pi = 3.14159265358979323846

  (* Composite unit dimensions (each magnitude 1, carrying the right dim). *)
  val perSecond  = divq (Units.scalar 1.0, second)        (* s^-1   *)
  val velocity   = divq (metre, second)                   (* m/s    *)
  val accel      = divq (metre, mul (second, second))     (* m/s^2  *)
  val action     = mul (joule, second)                    (* J s    *)
  val perMole    = divq (Units.scalar 1.0, mole)          (* mol^-1 *)
  val jPerK      = divq (joule, kelvin)                   (* J/K    *)
  val metre3     = mul (mul (metre, metre), metre)        (* m^3    *)
  val gravUnit   = divq (metre3, mul (kilogram, mul (second, second)))
                                                          (* m^3 kg^-1 s^-2 *)
  val permUnit   = divq (newton, mul (ampere, ampere))    (* N/A^2  *)
  val permitUnit = divq (coulomb, mul (volt, metre))      (* F/m = C/(V m) *)
  val lmPerW     = divq (candela, watt)     (* lm/W = cd sr/W, sr being 1 *)
  val momentum   = mul (kilogram, velocity)               (* kg m/s *)

  (* ---- Defining (exact) constants of the 2019 SI redefinition ---- *)
  val speedOfLight     = scl (299792458.0,      velocity)
  val planck           = scl (6.62607015e~34,   action)
  val elementaryCharge = scl (1.602176634e~19,  coulomb)
  val boltzmann        = scl (1.380649e~23,     jPerK)
  val avogadro         = scl (6.02214076e23,    perMole)
  val caesiumHyperfine = scl (9192631770.0,     hertz)
  val luminousEfficacy = scl (683.0,            lmPerW)

  (* ---- Derived / measured constants ---- *)
  (* hbar defined directly from h so the relation hbar = h/(2 pi) is exact. *)
  val reducedPlanck      = divq (planck, Units.scalar (2.0 * pi))
  val gravitational      = scl (6.67430e~11,        gravUnit)
  val electronMass       = scl (9.1093837015e~31,   kilogram)
  val protonMass         = scl (1.67262192369e~27,  kilogram)
  val vacuumPermeability = scl (1.25663706212e~6,   permUnit)
  val vacuumPermittivity = scl (8.8541878128e~12,   permitUnit)
  (* R = N_A k and sigma = 2 pi^5 k^4 / (15 h^3 c^2) follow from the defining
     constants, so they are computed rather than typed in rounded. *)
  val gasConstant        = mul (avogadro, boltzmann)
  val stefanBoltzmann    =
    let
      val k2 = mul (boltzmann, boltzmann)
      val h3 = mul (planck, mul (planck, planck))
      val c2 = mul (speedOfLight, speedOfLight)
      val pi5 = pi * pi * pi * pi * pi
    in scl (2.0 * pi5 / 15.0, divq (mul (k2, k2), mul (h3, c2))) end
  val fineStructure      = Units.scalar 7.2973525693e~3
  val standardGravity    = scl (9.80665,            accel)

  (* ---- Convenience accessors ---- *)
  fun value q = Units.magnitude q
  fun valueIn (q, u) = Units.convert (q, u)

  (* ---- Derived physical relations ---- *)
  fun photonEnergy f = scl (f, mul (planck, hertz))            (* E = h f *)
  fun photonMomentum f = divq (photonEnergy f, speedOfLight)   (* p = E/c *)
  fun deBroglie (m, v) =
        divq (planck, mul (scl (m, kilogram), scl (v, velocity)))
end
