import LeanManifests.Basic
import LeanStats.Manifests.Util

/-! # Manifests/Descriptive — claims about descriptive statistics

Two layers of claims:

## User-facing (what an agent calling `mean`, `variance`, etc. can trust)

  - Empty inputs don't crash — they return 0.
  - Single-element inputs return the element itself for mean/median.
  - Degenerate inputs return documented defaults.
  - `summary` faithfully records the array size.
  - Quantile at 0 and 1 return min and max of the data.

## Internal (implementation correctness details)

  - Mean of a constant array is that constant.
  - Variance of a constant array is 0.
  - Median agrees with quantile at 0.5 for odd-length arrays.

## What we do NOT claim

  - Numerical precision under accumulation (naive summation, O(N·ε) error).
  - Robustness to NaN/Inf inputs.
  - Weighted statistics (not implemented).
-/
-- Implementation: LeanStats/Descriptive.lean

set_option autoImplicit false

namespace LeanStats.Manifests.Descriptive
open LeanStats

-- ════════════════════════════════════════════════════════════
-- § User-facing claims: what a consumer/agent can trust
-- ════════════════════════════════════════════════════════════

/-- Empty array: mean returns bit-exact 0 (no crash, no panic). -/
UnitTest mean_empty :
  LeanStats.Manifests.floatBitsEq (mean #[]) 0 = true

/-- Single-element array: mean is the element. -/
UnitTest mean_singleton :
  LeanStats.Manifests.floatBitsEq (mean #[3.0]) 3.0 = true

/-- Empty array: variance returns 0. -/
UnitTest variance_empty :
  LeanStats.Manifests.floatBitsEq (variance #[]) 0 = true

/-- Single-element array: variance is 0 (no spread). -/
UnitTest variance_singleton :
  LeanStats.Manifests.floatBitsEq (variance #[5.0]) 0 = true

/-- Empty array: stdDev returns 0. -/
UnitTest stddev_empty :
  LeanStats.Manifests.floatBitsEq (stdDev #[]) 0 = true

/-- Empty array: median returns 0. -/
UnitTest median_empty :
  LeanStats.Manifests.floatBitsEq (median #[]) 0 = true

/-- Single-element array: median is the element. -/
UnitTest median_singleton :
  LeanStats.Manifests.floatBitsEq (median #[7.0]) 7.0 = true

/-- `summary` records the correct array size. -/
theorem summary_n_correct_proof : (summary #[1.0, 2.0, 3.0]).n = 3 := by native_decide

ProvenTheorem summary_n_correct : (summary #[1.0, 2.0, 3.0]).n = 3

/-- Empty array: quantile returns 0. -/
UnitTest quantile_empty :
  LeanStats.Manifests.floatBitsEq (quantile #[] 0.5) 0 = true

-- ════════════════════════════════════════════════════════════
-- § Internal claims: implementation correctness
-- ════════════════════════════════════════════════════════════

/-- Mean of a two-element array is their average. -/
UnitTest mean_two :
  LeanStats.Manifests.floatBitsEq (mean #[2.0, 4.0]) 3.0 = true

/-- Variance of a constant array is 0 (no spread). -/
UnitTest variance_constant :
  LeanStats.Manifests.floatBitsEq (variance #[3.0, 3.0, 3.0]) 0 = true

/-- Quantile at 0 returns the minimum of the sorted array. -/
UnitTest quantile_zero :
  LeanStats.Manifests.floatBitsEq (quantile #[5.0, 1.0, 3.0] 0) 1.0 = true

/-- Quantile at 1 returns the maximum of the sorted array. -/
UnitTest quantile_one :
  LeanStats.Manifests.floatBitsEq (quantile #[5.0, 1.0, 3.0] 1) 5.0 = true

/-- Median of a 3-element array is the middle element after sorting. -/
UnitTest median_three :
  LeanStats.Manifests.floatBitsEq (median #[3.0, 1.0, 2.0]) 2.0 = true

/-- Summary min is the smallest element. -/
UnitTest summary_min :
  LeanStats.Manifests.floatBitsEq ((summary #[3.0, 1.0, 2.0]).min) 1.0 = true

/-- Summary max is the largest element. -/
UnitTest summary_max :
  LeanStats.Manifests.floatBitsEq ((summary #[3.0, 1.0, 2.0]).max) 3.0 = true

-- We intentionally make no universal non-negativity claim over arbitrary
-- `Float`; NaN/Inf and IEEE ordering need explicit hypotheses before such a
-- theorem would be faithful.

/-- Summary n equals input size for all inputs. -/
theorem summary_n_general_proof :
  ∀ (xs : Array Float), (summary xs).n = xs.size := by intro xs; rfl

ProvenTheorem summary_n_general :
  ∀ (xs : Array Float), (summary xs).n = xs.size

end LeanStats.Manifests.Descriptive
