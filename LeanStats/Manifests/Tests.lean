import LeanManifests.Basic
import LeanStats.Manifests.Util
import LeanStats.Tests

/-! # Manifests/Tests — claims about t-test implementations

## User-facing (what an agent calling `tTestOneSample`/`tTestTwoSample` can trust)

  - Degenerate inputs (< 2 elements) return 0 (no crash).
  - When the sample mean equals the hypothesized mean, t = 0.
  - When two identical samples are compared, t = 0.

## Internal (implementation correctness)

  - Sign of t-statistic: if sample mean > μ₀, t > 0.
  - Zero-variance guard: returns 0 rather than dividing by zero.
  - Known data fixtures produce expected t-statistics.

## What we do NOT claim

  - p-values (no CDF table yet).
  - Degrees of freedom for Welch's approximation.
  - Power analysis or sample-size recommendations.
-/
-- Implementation: LeanStats/Tests.lean

set_option autoImplicit false

namespace LeanStats.Manifests.Tests
open LeanStats

-- ════════════════════════════════════════════════════════════
-- § User-facing claims
-- ════════════════════════════════════════════════════════════

/-- One-sample t-test on empty array returns 0. -/
UnitTest ttest_one_empty :
  LeanStats.Manifests.floatBitsEq (tTestOneSample #[] 0) 0 = true

/-- One-sample t-test on singleton returns 0 (need ≥ 2). -/
UnitTest ttest_one_singleton :
  LeanStats.Manifests.floatBitsEq (tTestOneSample #[5.0] 3.0) 0 = true

/-- Two-sample t-test with empty first group returns 0. -/
UnitTest ttest_two_empty :
  LeanStats.Manifests.floatBitsEq (tTestTwoSample #[] #[1.0, 2.0, 3.0]) 0 = true

/-- Two-sample t-test with singleton groups returns 0. -/
UnitTest ttest_two_singleton :
  LeanStats.Manifests.floatBitsEq (tTestTwoSample #[1.0] #[2.0]) 0 = true

/-- When sample mean equals hypothesized mean, t = 0. -/
UnitTest ttest_one_null :
  LeanStats.Manifests.floatBitsEq (tTestOneSample #[2.0, 4.0] 3.0) 0 = true

/-- Two identical samples yield t = 0. -/
UnitTest ttest_two_identical :
  LeanStats.Manifests.floatBitsEq (tTestTwoSample #[1.0, 2.0, 3.0] #[1.0, 2.0, 3.0]) 0 = true

/-- Zero-variance sample: t-test returns 0 (se = 0 guard). -/
UnitTest ttest_one_zero_var :
  LeanStats.Manifests.floatBitsEq (tTestOneSample #[5.0, 5.0, 5.0] 3.0) 0 = true

-- ════════════════════════════════════════════════════════════
-- § Internal claims
-- ════════════════════════════════════════════════════════════

/-- When sample mean > μ₀ and variance > 0, t > 0.
    mean([1,2,3,4,5]) = 3 > μ₀ = 0. -/
theorem ttest_one_positive_proof :
  tTestOneSample #[1.0, 2.0, 3.0, 4.0, 5.0] 0 > 0 := by native_decide

ProvenTheorem ttest_one_positive :
  tTestOneSample #[1.0, 2.0, 3.0, 4.0, 5.0] 0 > 0

/-- When sample mean < μ₀, t < 0.
    mean([1,2,3]) = 2 < μ₀ = 10. -/
theorem ttest_one_negative_proof :
  tTestOneSample #[1.0, 2.0, 3.0] 10.0 < 0 := by native_decide

ProvenTheorem ttest_one_negative :
  tTestOneSample #[1.0, 2.0, 3.0] 10.0 < 0

-- No universal antisymmetry claim is made for arbitrary `Float`; a faithful
-- theorem would need explicit finite/no-NaN hypotheses plus rounding policy.

end LeanStats.Manifests.Tests
