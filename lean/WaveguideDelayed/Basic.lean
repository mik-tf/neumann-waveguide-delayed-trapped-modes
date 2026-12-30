/-!
Shared rational definitions for exact delayed trapped-mode transitions
in a 2D Neumann acoustic waveguide with symmetric rectangular obstacle.
-/
namespace WaveguideDelayed

/-- Squared transverse trace slack d^2(1/2) = 1/2 + 1/pi - 8/pi^2. -/
def traceSlackSq (piVal : Rat) : Rat :=
  1 / 2 + 1 / piVal - 8 / (piVal * piVal)

/-- Projection coercivity factor [d / (1 + d)]^2. -/
def traceFactor (d : Rat) : Rat :=
  (d / (1 + d)) * (d / (1 + d))

/-- Rational upper bound x / (1 - x^2) for tan(x) on 0 <= x < 1. -/
def tanUpperRat (x : Rat) : Rat :=
  x / (1 - x * x)

/-- Rational hyperbolic tangent in terms of u = exp(-2 gamma_1 c). -/
def tanhRat (u : Rat) : Rat :=
  (1 - u) / (1 + u)

/-- Rational hyperbolic cotangent in terms of u = exp(-2 gamma_1 c). -/
def cothRat (u : Rat) : Rat :=
  (1 + u) / (1 - u)

/-- Exact zero-trace negative-mode count on (0, c) with Neumann condition at x = 0. -/
def zeroTraceNeumannCount (m : Nat) : Nat :=
  (m + 1) / 2

/-- Exact zero-trace negative-mode count on (0, c) with Dirichlet condition at x = 0. -/
def zeroTraceDirichletCount (m : Nat) : Nat :=
  m / 2

end WaveguideDelayed
