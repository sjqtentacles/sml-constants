(* demo.sml - a tour of the CODATA constants and the derived relations they
   satisfy, plus a couple of unit conversions via the vendored sml-units.
   Deterministic: reals are printed with a forced-decimal formatter so output
   is byte-identical under MLton and Poly/ML. *)

structure C = Constants
structure U = Constants.Units

(* forced-decimal formatter: always a decimal point, leading '-' not '~'. *)
fun fmtReal n r =
  let val s = Real.fmt (StringCvt.FIX (SOME n)) r
  in if String.isPrefix "~" s then "-" ^ String.extract (s, 1, NONE) else s end

(* scientific notation with a fixed mantissa precision, with both the mantissa
   sign and the exponent sign rendered as a leading '-' (never SML's '~'). *)
fun dashes s =
  String.translate (fn #"~" => "-" | c => String.str c) s
fun fmtSci n r = dashes (Real.fmt (StringCvt.SCI (SOME n)) r)

fun row (name, q, unit) =
  print ("  " ^ name ^ " = " ^ fmtSci 8 (C.value q) ^ "  " ^ unit ^ "\n")

val () = print "CODATA fundamental constants (SI base units):\n"
val () = row ("c   (speed of light)     ", C.speedOfLight, U.Dim.toString (U.dim C.speedOfLight))
val () = row ("h   (Planck)             ", C.planck, U.Dim.toString (U.dim C.planck))
val () = row ("hbar(reduced Planck)     ", C.reducedPlanck, U.Dim.toString (U.dim C.reducedPlanck))
val () = row ("e   (elementary charge)  ", C.elementaryCharge, U.Dim.toString (U.dim C.elementaryCharge))
val () = row ("k   (Boltzmann)          ", C.boltzmann, U.Dim.toString (U.dim C.boltzmann))
val () = row ("NA  (Avogadro)           ", C.avogadro, U.Dim.toString (U.dim C.avogadro))
val () = row ("G   (gravitational)      ", C.gravitational, U.Dim.toString (U.dim C.gravitational))
val () = row ("R   (molar gas)          ", C.gasConstant, U.Dim.toString (U.dim C.gasConstant))

val () = print "\nDerived relations hold:\n"
val () = print ("  h / (2 pi)      = " ^ fmtSci 8 (C.value C.planck / 6.28318530717958648)
                ^ "   vs hbar = " ^ fmtSci 8 (C.value C.reducedPlanck) ^ "\n")
val () = print ("  NA * k          = " ^ fmtSci 8 (C.value C.avogadro * C.value C.boltzmann)
                ^ "   vs R    = " ^ fmtSci 8 (C.value C.gasConstant) ^ "\n")
val () = print ("  1/sqrt(mu0 eps0)= "
                ^ fmtSci 8 (1.0 / Math.sqrt (C.value C.vacuumPermeability
                                             * C.value C.vacuumPermittivity))
                ^ "   vs c    = " ^ fmtSci 8 (C.value C.speedOfLight) ^ "\n")

val () = print "\nApplications:\n"
val f = 5.45e14
val () = print ("  photon energy at " ^ fmtSci 2 f ^ " Hz = "
                ^ fmtSci 6 (C.value (C.photonEnergy f)) ^ " J\n")
val lam = C.deBroglie (C.value C.electronMass, 1.0e6)
val () = print ("  electron de Broglie wavelength at 1.0e6 m/s = "
                ^ fmtSci 6 (C.value lam) ^ " m\n")
val () = print ("  speed of light = " ^ fmtReal 3 (C.value C.speedOfLight / 1000.0)
                ^ " km/s\n")
