# Claims

Human-readable index for the lean-stats trust surface. Source of truth is the
Lean code under `LeanStats/Manifests`, `LeanTab/Manifests`, and the headline
`LeanStats/Manifest.lean`.

## Status Snapshot

- `ProvenTheorem`: 110
- `UnitTest`: 56
- `ConformanceFixture`: 1
- `TestedConjecture`: 0
- `UnprovenConjecture`: 0
- `Sketch`: 0
- `ManifestAxiom`: 0
- Source `sorry` under `LeanStats`/`LeanTab`: 0
- Source `partial def` under `LeanStats`/`LeanTab`: 0

Concrete Float outputs are stated with bit-level equality helpers. Unsupported
universal Float claims, such as correlation bounds over arbitrary `Float`, are
not present as theorem-shaped obligations.

## Headline Claims

| Area | Evidence | Notes |
| --- | --- | --- |
| Degenerate statistics inputs | `UnitTest` | Empty/singleton/mismatched fixtures return documented defaults. |
| Descriptive statistics fixtures | `UnitTest`, `ProvenTheorem` | Mean, variance, quantile, median, and summary-size claims. |
| Regression fixtures | `UnitTest`, `ProvenTheorem` | Degenerate inputs return `none`; concrete slope/intercept/R2 fixtures use bit equality. |
| T-tests | `UnitTest`, `ProvenTheorem` | Degenerate fixtures and sign checks for known samples. |
| Transforms | `UnitTest` | Log/sqrt/reciprocal edge fixtures and simple transform outputs. |
| Plot/report structure | `ProvenTheorem`, `UnitTest` | SVG prefix, scale fixtures, report strings, interactive data-id structure. |
| Table operations | `ProvenTheorem`, `UnitTest` | Filter/select/mutate/joins/windows/missing-data fixtures. |
| External reference behavior | `ConformanceFixture` | VIF regression fixture against R; useful evidence, not a universal theorem. |

## Non-Claims

- No universal theorem over arbitrary `Float` values unless finite/no-NaN
  hypotheses and rounding behavior are explicit.
- No HTML/SVG escaping guarantee yet.
- No visual correctness or browser JavaScript execution theorem.
- No statistical-consulting theorem about which test is appropriate.
- No p-value/CDF implementation claim for t-tests.
- No source `partial def` remains under `LeanStats` or `LeanTab`.

## Audit Commands

```bash
rg "\\bsorry\\b|TestedConjecture|UnprovenConjecture|Sketch|ManifestAxiom|\\baxiom\\b" \
  LeanStats LeanTab -g '*.lean' --hidden --no-messages

lake build LeanStats
lake build LeanTab
git diff --check
```
