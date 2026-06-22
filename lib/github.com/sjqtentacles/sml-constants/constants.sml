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
     shadow ordinary real/int operators. *)
  fun mul (a, b) = Units.* (a, b)
  fun divq (a, b) = Units./ (a, b)
  fun scl (k, u) = Units.scale (k, u)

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

  val pi = 3.14159265358979323846

  (* Composite unit dimensions (each magnitude 1, carrying the right dim). *)
  val perSecond  = divq (Units.scalar 1.0, second)        (* s^-1   *)
  val velocity   = divq (metre, second)                   (* m/s    *)
  val accel      = divq (metre, mul (second, second))     (* m/s^2  *)
  val action     = mul (joule, second)                    (* J s    *)
  val perMole    = divq (Units.scalar 1.0, mole)          (* mol^-1 *)
  val jPerK      = divq (joule, kelvin)                   (* J/K    *)
  val jPerMolK   = divq (joule, mul (mole, kelvin))       (* J/(mol K) *)
  val metre3     = mul (mul (metre, metre), metre)        (* m^3    *)
  val gravUnit   = divq (metre3, mul (kilogram, mul (second, second)))
                                                          (* m^3 kg^-1 s^-2 *)
  val permUnit   = divq (newton, mul (ampere, ampere))    (* N/A^2  *)
  val permitUnit = divq (coulomb, mul (volt, metre))      (* F/m = C/(V m) *)
  val kelvin4    = mul (mul (kelvin, kelvin), mul (kelvin, kelvin))
  val sigmaUnit  = divq (watt, mul (mul (metre, metre), kelvin4)) (* W m^-2 K^-4 *)
  val momentum   = mul (kilogram, velocity)               (* kg m/s *)

  (* ---- Defining (exact) constants of the 2019 SI redefinition ---- *)
  val speedOfLight     = scl (299792458.0,      velocity)
  val planck           = scl (6.62607015e~34,   action)
  val elementaryCharge = scl (1.602176634e~19,  coulomb)
  val boltzmann        = scl (1.380649e~23,     jPerK)
  val avogadro         = scl (6.02214076e23,    perMole)

  (* ---- Derived / measured constants ---- *)
  (* hbar defined directly from h so the relation hbar = h/(2 pi) is exact. *)
  val reducedPlanck      = divq (planck, Units.scalar (2.0 * pi))
  val gravitational      = scl (6.67430e~11,        gravUnit)
  val electronMass       = scl (9.1093837015e~31,   kilogram)
  val protonMass         = scl (1.67262192369e~27,  kilogram)
  val vacuumPermeability = scl (1.25663706212e~6,   permUnit)
  val vacuumPermittivity = scl (8.8541878128e~12,   permitUnit)
  val gasConstant        = scl (8.314462618,        jPerMolK)
  val stefanBoltzmann    = scl (5.670374419e~8,     sigmaUnit)
  val fineStructure      = Units.scalar 7.2973525693e~3
  val standardGravity    = scl (9.80665,            accel)

  (* ---- Convenience accessors ---- *)
  fun value q = Units.magnitude q
  fun valueIn (q, u) = Units.magnitude (divq (q, u))

  (* ---- Derived physical relations ---- *)
  fun photonEnergy f = scl (f, mul (planck, hertz))            (* E = h f *)
  fun photonMomentum f = divq (photonEnergy f, speedOfLight)   (* p = E/c *)
  fun deBroglie (m, v) =
        divq (planck, mul (scl (m, kilogram), scl (v, velocity)))
end
