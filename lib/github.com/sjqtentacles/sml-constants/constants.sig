(* constants.sig

   CODATA fundamental physical constants as dimensioned quantities, built on
   top of the vendored `sml-units` library (`structure Units : UNITS`).

   Every constant is a `Units.quantity`: a real magnitude expressed in SI base
   units, tagged with its physical dimension. Because the dimension is carried
   at runtime, the derived relations between constants (e.g. `hbar = h/(2*pi)`,
   `R = NA*k`, `c = 1/sqrt(mu0*eps0)`) can be checked dimensionally as well as
   numerically.

   The seven constants fixed exactly by the 2019 SI redefinition
   (speedOfLight, planck, elementaryCharge, boltzmann, avogadro,
   caesiumHyperfine, luminousEfficacy) carry their exact defining values, and
   gasConstant and stefanBoltzmann are computed from them; the measured
   constants (gravitational, electronMass, ...) use the CODATA 2018 recommended
   values. No FFI, threads, clock or randomness: identical
   results under MLton and Poly/ML. *)

signature CONSTANTS =
sig
  (* The vendored dimensional-analysis library, re-exported for convenience so
     callers can do quantity arithmetic and inspect dimensions/magnitudes. Its
     types are those of the top-level `Units`, so the two mix freely. *)
  structure Units : UNITS
    where type quantity = Units.quantity
    where type Dim.t = Units.Dim.t

  (* ---- Defining (exact) constants of the 2019 SI redefinition ---- *)
  val speedOfLight     : Units.quantity   (* c    = 299792458 m/s        (exact) *)
  val planck           : Units.quantity   (* h    = 6.62607015e-34 J s   (exact) *)
  val elementaryCharge : Units.quantity   (* e    = 1.602176634e-19 C    (exact) *)
  val boltzmann        : Units.quantity   (* k    = 1.380649e-23 J/K     (exact) *)
  val avogadro         : Units.quantity   (* N_A  = 6.02214076e23 /mol   (exact) *)
  val caesiumHyperfine : Units.quantity   (* dnu  = 9192631770 Hz        (exact) *)
  val luminousEfficacy : Units.quantity   (* K_cd = 683 lm/W             (exact) *)

  (* ---- Derived / measured constants (CODATA 2018) ---- *)
  val reducedPlanck       : Units.quantity   (* hbar = h/(2 pi) J s *)
  val gravitational       : Units.quantity   (* G    = 6.67430e-11  m^3 kg^-1 s^-2 *)
  val electronMass        : Units.quantity   (* m_e  = 9.1093837015e-31 kg *)
  val protonMass          : Units.quantity   (* m_p  = 1.67262192369e-27 kg *)
  val vacuumPermeability  : Units.quantity   (* mu_0 = 1.25663706212e-6  N/A^2 *)
  val vacuumPermittivity  : Units.quantity   (* eps_0= 8.8541878128e-12  F/m *)
  val gasConstant         : Units.quantity   (* R    = N_A k = 8.314462618... J/(mol K) *)
  val stefanBoltzmann     : Units.quantity   (* sigma= 2 pi^5 k^4/(15 h^3 c^2) = 5.670374419...e-8 W m^-2 K^-4 *)
  val fineStructure       : Units.quantity   (* alpha ~ 7.2973525693e-3 (dimensionless) *)
  val standardGravity     : Units.quantity   (* g_0  = 9.80665 m/s^2 (exact, conventional) *)

  (* ---- Convenience accessors ---- *)
  (* Numeric magnitude of a quantity in SI base units. *)
  val value : Units.quantity -> real
  (* Magnitude of `q` measured in the unit `u` (must share `q`'s dimension;
     raises `Units.Dimension` otherwise). E.g. speedOfLight in km/h:
     `valueIn (speedOfLight, Units./ (Units.Prefix.kilo Units.Units.metre,
                                      Units.Units.hour))`. *)
  val valueIn : Units.quantity * Units.quantity -> real

  (* ---- Derived physical relations ---- *)
  (* Photon energy E = h f for a frequency f given in hertz; result in joules. *)
  val photonEnergy : real -> Units.quantity
  (* Photon momentum p = h f / c for a frequency f in hertz; result in kg m/s. *)
  val photonMomentum : real -> Units.quantity
  (* de Broglie wavelength lambda = h / (m v); mass in kg, speed in m/s;
     result in metres. *)
  val deBroglie : real * real -> Units.quantity
end
