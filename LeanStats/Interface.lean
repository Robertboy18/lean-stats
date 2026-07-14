import LeanManifests.Basic
import LeanStats.Manifests.Util
import LeanStats.Diagnostics
import LeanStats.Tests
import LeanStats.Transform

/-! # LeanStats.Interface — the manifest l3m reads to know what it can call

This is the MINIMAL trust surface for an agent wrapping LeanStats as tools.

## What l3m gets

1. **Signatures** — type-checked function signatures (if the function
   changes type, this file breaks the build)
2. **Safety/correctness pointers** — names of the manifest modules that
   carry the tested/proven claims
3. **Purity pointer** — the separate audit module that checks the combined
   LeanStats+LeanTab surface

## How l3m uses this

The agent reads this file to populate its tool registry. Each Signature
line becomes a tool. The full proof/test inventory is intentionally kept
in `LeanStats.Manifest` and `LeanStats.Audit` so this core interface does
not pull LeanTab back into LeanStats' shared library.
-/
-- API contract for l3m. See also: LeanStats/Manifest.lean

set_option autoImplicit false

namespace LeanStats.Interface
open LeanStats

-- ════════════════════════════════════════════════════════════
-- § Signatures: type-checked function contracts
-- ════════════════════════════════════════════════════════════

Signature LeanStats.mean : Array Float → Float
Signature LeanStats.variance : Array Float → Float
Signature LeanStats.stdDev : Array Float → Float
Signature LeanStats.median : Array Float → Float
Signature LeanStats.quantile : Array Float → Float → Float
Signature LeanStats.summary : Array Float → Summary
Signature LeanStats.correlation : Array Float → Array Float → Float
Signature LeanStats.linearRegression : Array Float → Array Float → Option LinearFit
Signature LeanStats.regressionDiag : Array Float → Array Float → Option RegressionDiag
Signature LeanStats.tTestOneSample : Array Float → Float → Float
Signature LeanStats.tTestTwoSample : Array Float → Array Float → Float
Signature LeanStats.logTransform : Array Float → Array Float
Signature LeanStats.sqrtTransform : Array Float → Array Float
Signature LeanStats.recipTransform : Array Float → Array Float
Signature LeanStats.bestResponseTransform : Array Float → Array Float → TransformKind × Float

-- ════════════════════════════════════════════════════════════
-- § Safety + Correctness: restated from sub-manifests
-- ════════════════════════════════════════════════════════════

-- These are tracked in LeanStats.Manifest (import it separately when the
-- full combined LeanStats+LeanTab trust inventory is needed).
-- The agent can reference them by name:
--   LeanStats.Manifest.degenerate_safe
--   LeanStats.Manifests.Descriptive.mean_empty
--   LeanStats.Manifests.Regression.regression_slope
--   etc.
--
-- We don't import or re-prove them here; this module stays on the
-- LeanStats-only side of the package boundary.

-- The complete trust chain is available via `import LeanStats.Manifest`.
-- This interface keeps only type-checked signatures so it does not pull
-- LeanTab back into the LeanStats-only package boundary.

end LeanStats.Interface
