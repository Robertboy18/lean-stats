import LeanManifests.Basic
import LeanStats.Manifests.Util
import LeanStats.Transform

/-! # Manifests/Transform — claims about variable transformations

## User-facing

  - Transforms handle edge cases (log of ≤ 0, sqrt of < 0, 1/0) → 0.
  - Identity transform returns input unchanged.
  - bestResponseTransform returns a valid TransformKind.

## Internal

  - log(e) = 1 (sanity check on Float.log).
  - sqrt(4) = 2.
  - reciprocal(2) = 0.5.
-/
-- Implementation: LeanStats/Transform.lean

set_option autoImplicit false

namespace LeanStats.Manifests.Transform
open LeanStats

-- ════════════════════════════════════════════════════════════
-- § User-facing claims
-- ════════════════════════════════════════════════════════════

/-- Log of non-positive values returns 0 (no crash). -/
UnitTest log_nonpositive :
  LeanStats.Manifests.floatArrayBitsEq (logTransform #[0.0, -1.0]) #[0.0, 0.0] = true

/-- Sqrt of negative values returns 0. -/
UnitTest sqrt_negative :
  LeanStats.Manifests.floatArrayBitsEq (sqrtTransform #[-4.0]) #[0.0] = true

/-- Reciprocal of zero returns 0. -/
UnitTest recip_zero :
  LeanStats.Manifests.floatArrayBitsEq (recipTransform #[0.0]) #[0.0] = true

/-- Identity transform returns input unchanged. -/
UnitTest identity_unchanged :
  LeanStats.Manifests.floatArrayBitsEq (applyTransform #[1.0, 2.0, 3.0] .identity) #[1.0, 2.0, 3.0] = true

-- ════════════════════════════════════════════════════════════
-- § Internal claims
-- ════════════════════════════════════════════════════════════

/-- sqrt(4) = 2. -/
UnitTest sqrt_four :
  LeanStats.Manifests.floatArrayBitsEq (sqrtTransform #[4.0]) #[2.0] = true

/-- reciprocal(2) = 0.5. -/
UnitTest recip_two :
  LeanStats.Manifests.floatArrayBitsEq (recipTransform #[2.0]) #[0.5] = true

/-- square transform: 3² = 9. -/
UnitTest square_three :
  LeanStats.Manifests.floatArrayBitsEq (applyTransform #[3.0] .square) #[9.0] = true

end LeanStats.Manifests.Transform
