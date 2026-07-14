import LeanManifests.Basic
import LeanStats.Manifests.Util

/-! # Manifests/Regression — claims about correlation and linear regression

## User-facing (what an agent calling `correlation`/`linearRegression` can trust)

  - Degenerate inputs (empty, singleton, mismatched lengths) return
    safe defaults (0 for correlation, none for regression).
  - Zero-variance x-data returns none (slope undefined).
  - Perfect linear data yields R² = 1.

## Internal (implementation correctness)

  - Correlation of identical arrays is 1.
  - Regression on y = 2x + 1 recovers slope=2, intercept=1.
  - Regression records correct sample size.

## What we do NOT claim

  - Correlation bounded in [-1, 1] for all Float inputs (NaN/Inf break this).
  - Numerical stability for near-collinear data.
  - Multivariate regression (not implemented).
-/
-- Implementation: LeanStats/Regression.lean

set_option autoImplicit false

namespace LeanStats.Manifests.Regression
open LeanStats

-- Helper extractors for Option LinearFit fields (avoids match Decidable issues)
private def getSlope (xs ys : Array Float) : Option Float :=
  (linearRegression xs ys).map (·.slope)

private def getIntercept (xs ys : Array Float) : Option Float :=
  (linearRegression xs ys).map (·.intercept)

private def getR2 (xs ys : Array Float) : Option Float :=
  (linearRegression xs ys).map (·.r2)

private def getN (xs ys : Array Float) : Option Nat :=
  (linearRegression xs ys).map (·.n)

-- ════════════════════════════════════════════════════════════
-- § User-facing claims
-- ════════════════════════════════════════════════════════════

/-- Correlation of empty arrays is 0. -/
UnitTest correlation_empty :
  LeanStats.Manifests.floatBitsEq (correlation #[] #[]) 0 = true

/-- Correlation of singleton arrays is 0 (need ≥ 2 points). -/
UnitTest correlation_singleton :
  LeanStats.Manifests.floatBitsEq (correlation #[1.0] #[2.0]) 0 = true

/-- Mismatched-length arrays: correlation is 0. -/
UnitTest correlation_mismatched :
  LeanStats.Manifests.floatBitsEq (correlation #[1.0, 2.0] #[1.0]) 0 = true

/-- Regression on empty arrays returns none. -/
theorem regression_empty_proof : linearRegression #[] #[] = none := by native_decide

ProvenTheorem regression_empty : linearRegression #[] #[] = none

/-- Regression on mismatched lengths returns none. -/
theorem regression_mismatched_proof : linearRegression #[1.0] #[1.0, 2.0] = none := by native_decide

ProvenTheorem regression_mismatched : linearRegression #[1.0] #[1.0, 2.0] = none

/-- Regression on zero-variance x returns none (slope undefined). -/
theorem regression_zero_var_proof : linearRegression #[1.0, 1.0, 1.0] #[1.0, 2.0, 3.0] = none := by native_decide

ProvenTheorem regression_zero_var : linearRegression #[1.0, 1.0, 1.0] #[1.0, 2.0, 3.0] = none

/-- Regression on a single point returns none (need ≥ 2). -/
theorem regression_singleton_proof : linearRegression #[1.0] #[2.0] = none := by native_decide

ProvenTheorem regression_singleton : linearRegression #[1.0] #[2.0] = none

-- ════════════════════════════════════════════════════════════
-- § Internal claims
-- ════════════════════════════════════════════════════════════

/-- Correlation of perfectly linear data (y = x) is 1. -/
UnitTest correlation_perfect :
  LeanStats.Manifests.floatBitsEq (correlation #[1.0, 2.0, 3.0] #[1.0, 2.0, 3.0]) 1.0 = true

/-- Regression on y = 2x + 1 returns some (not degenerate). -/
theorem regression_isSome_proof :
  (linearRegression #[1.0, 2.0, 3.0] #[3.0, 5.0, 7.0]).isSome = true := by native_decide

ProvenTheorem regression_isSome :
  (linearRegression #[1.0, 2.0, 3.0] #[3.0, 5.0, 7.0]).isSome = true

/-- Regression on y = 2x + 1 recovers slope = 2. -/
UnitTest regression_slope :
  LeanStats.Manifests.optionFloatBitsEq (getSlope #[1.0, 2.0, 3.0] #[3.0, 5.0, 7.0]) (some 2.0) = true

/-- Regression on y = 2x + 1 recovers intercept = 1. -/
UnitTest regression_intercept :
  LeanStats.Manifests.optionFloatBitsEq (getIntercept #[1.0, 2.0, 3.0] #[3.0, 5.0, 7.0]) (some 1.0) = true

/-- Perfect linear data yields R² = 1. -/
UnitTest regression_r2_perfect :
  LeanStats.Manifests.optionFloatBitsEq (getR2 #[1.0, 2.0, 3.0] #[3.0, 5.0, 7.0]) (some 1.0) = true

/-- Regression records the correct sample size. -/
theorem regression_n_proof :
  getN #[1.0, 2.0, 3.0] #[3.0, 5.0, 7.0] = some 3 := by native_decide

ProvenTheorem regression_n :
  getN #[1.0, 2.0, 3.0] #[3.0, 5.0, 7.0] = some 3

-- We intentionally make no universal boundedness or algebraic identity claim
-- over arbitrary `Float`; those require finite/no-NaN hypotheses and a
-- rounding-aware statement.

end LeanStats.Manifests.Regression
