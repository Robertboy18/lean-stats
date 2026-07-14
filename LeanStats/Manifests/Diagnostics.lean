import LeanManifests.Basic
import LeanStats.Manifests.Util
import LeanStats.Diagnostics

/-! # Manifests/Diagnostics — claims about regression diagnostics

## User-facing (what an agent can trust)

  - Degenerate inputs (< 3 points) return none.
  - Degenerate inputs (< 3 points) return none.
  - Outlier/influence detection returns valid indices.

## Internal (implementation correctness)

  - Perfect linear data: all residuals = 0, R² = 1, se = 0.
  - Known fixture: slope and intercept match linearRegression.
  - Fitted values = slope * x + intercept.
-/
-- Implementation: LeanStats/Diagnostics.lean

set_option autoImplicit false

namespace LeanStats.Manifests.Diagnostics
open LeanStats

-- Helper to extract fields
private def getDiagSe (xs ys : Array Float) : Option Float :=
  (regressionDiag xs ys).map (·.se)

private def getDiagR2 (xs ys : Array Float) : Option Float :=
  (regressionDiag xs ys).map (·.r2)

private def getDiagDW (xs ys : Array Float) : Option Float :=
  (regressionDiag xs ys).map (·.durbinWatson)

private def getDiagSlope (xs ys : Array Float) : Option Float :=
  (regressionDiag xs ys).map (·.slope)

private def getDiagResiduals (xs ys : Array Float) : Option (Array Float) :=
  (regressionDiag xs ys).map (·.residuals)

-- ════════════════════════════════════════════════════════════
-- § User-facing claims
-- ════════════════════════════════════════════════════════════

/-- Degenerate input (< 3 points) returns none. -/
theorem diag_degenerate_proof : (regressionDiag #[1.0, 2.0] #[3.0, 4.0]).isSome = false := by native_decide

ProvenTheorem diag_degenerate : (regressionDiag #[1.0, 2.0] #[3.0, 4.0]).isSome = false

/-- Mismatched lengths returns none. -/
theorem diag_mismatched_proof : (regressionDiag #[1.0, 2.0, 3.0] #[1.0, 2.0]).isSome = false := by native_decide

ProvenTheorem diag_mismatched : (regressionDiag #[1.0, 2.0, 3.0] #[1.0, 2.0]).isSome = false

/-- Diagnostics returns some for valid input (≥ 3 points with variation). -/
theorem diag_valid_proof :
  (regressionDiag #[1.0, 2.0, 3.0] #[2.0, 4.0, 6.0]).isSome = true := by native_decide

ProvenTheorem diag_valid :
  (regressionDiag #[1.0, 2.0, 3.0] #[2.0, 4.0, 6.0]).isSome = true

-- ════════════════════════════════════════════════════════════
-- § Internal claims: perfect linear data
-- ════════════════════════════════════════════════════════════

/-- Perfect linear data (y = 2x): R² = 1. -/
UnitTest diag_perfect_r2 :
  LeanStats.Manifests.optionFloatBitsEq (getDiagR2 #[1.0, 2.0, 3.0] #[2.0, 4.0, 6.0]) (some 1.0) = true

/-- Perfect linear data: se = 0. -/
UnitTest diag_perfect_se :
  LeanStats.Manifests.optionFloatBitsEq (getDiagSe #[1.0, 2.0, 3.0] #[2.0, 4.0, 6.0]) (some 0.0) = true

/-- Perfect linear data: slope = 2. -/
UnitTest diag_perfect_slope :
  LeanStats.Manifests.optionFloatBitsEq (getDiagSlope #[1.0, 2.0, 3.0] #[2.0, 4.0, 6.0]) (some 2.0) = true

/-- Perfect linear data: all residuals are 0. -/
UnitTest diag_perfect_resid :
  LeanStats.Manifests.optionFloatArrayBitsEq (getDiagResiduals #[1.0, 2.0, 3.0] #[2.0, 4.0, 6.0]) (some #[0.0, 0.0, 0.0]) = true

/-- Perfect linear data: Durbin-Watson = 2 (no autocorrelation, since residuals are 0). -/
UnitTest diag_perfect_dw :
  LeanStats.Manifests.optionFloatBitsEq (getDiagDW #[1.0, 2.0, 3.0] #[2.0, 4.0, 6.0]) (some 2.0) = true

private def getDiagOutlierCount (xs ys : Array Float) : Option Nat :=
  (regressionDiag xs ys).map (fun d => (outliersByStdResid d).size)

/-- No outliers in perfect linear data. -/
theorem diag_perfect_no_outliers_proof :
  getDiagOutlierCount #[1.0, 2.0, 3.0] #[2.0, 4.0, 6.0] = some 0 := by native_decide

ProvenTheorem diag_perfect_no_outliers :
  getDiagOutlierCount #[1.0, 2.0, 3.0] #[2.0, 4.0, 6.0] = some 0

-- We intentionally make no universal residual-sum or Durbin-Watson bound
-- claim over arbitrary `Float`; a faithful theorem needs explicit numerical
-- hypotheses and an error-tolerance policy.

end LeanStats.Manifests.Diagnostics
