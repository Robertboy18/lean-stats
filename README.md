# lean-stats

Pure Lean 4 statistics, tables, plotting, and HTML reporting. The
library is meant to be wrapped by capability-bounded agents such as
L3M: agents handle files, networks, and user workflows; this package
keeps the statistical and tabular core pure and kernel-checkable.

## Status

Current cleanup baseline:

- Lean toolchain: `leanprover/lean4:v4.32.0`
- Manifest surface: 110 `ProvenTheorem`, 56 `UnitTest`, 1 `ConformanceFixture`
- Placeholder manifest debt: zero `TestedConjecture`, `UnprovenConjecture`,
  `Sketch`, `ManifestAxiom`, or source `sorry` entries under `LeanStats` and
  `LeanTab`
- Source `partial def` entries under `LeanStats` and `LeanTab`: zero
- Float-valued fixture claims use explicit bit-level equality helpers rather
  than propositional `Float` equality
- Interface signatures are type checks against implemented constants, not
  spec-before-implementation axioms

## Layout

```text
LeanStats/
  Descriptive.lean      -- mean, variance, quantiles, summary
  Regression.lean       -- Pearson correlation, OLS linear regression
  Tests.lean            -- t-statistic helpers
  Diagnostics.lean      -- regression diagnostics
  Transform.lean        -- response transforms
  Plot/                 -- SVG, scale, scatter, histogram, descriptions
  Report/               -- HTML reports and interactive assets
  Manifest.lean         -- headline trust inventory
  Manifests/            -- per-area manifest claims

LeanTab/
  Table.lean            -- column-oriented table core
  Verbs.lean            -- filter/select/mutate/arrange/head/tail
  Csv.lean              -- CSV parser/renderer
  Sql/                  -- SQL AST, parser, evaluator
  Manifests/            -- table-operation manifest claims
```

## Building

```bash
lake build LeanStats
lake build LeanTab
```

The package has a path dependency on `../lean-manifests`, which provides the
manifest macros.

## Trust Model

The trusted claims are Lean declarations in `LeanStats/Manifests` and
`LeanTab/Manifests`.

- Use `ProvenTheorem` for real kernel-checked propositions.
- Use `UnitTest` for concrete executable fixtures.
- Use bit-level helpers such as `LeanStats.Manifests.floatBitsEq` for concrete
  `Float` outputs.
- Keep external reference checks as `ConformanceFixture`; they are regression
  evidence, not universal theorems.

Known non-claims:

- No numerical-stability theorem beyond IEEE-754 `Float` execution.
- No universal NaN/Inf robustness claim.
- No p-value/CDF tables for t-tests.
- No HTML or SVG attribute escaping guarantee yet.
- Source definitions under `LeanStats` and `LeanTab` are total Lean
  definitions; no source `partial def` remains in the cleaned tree.

## Usage

```lean
import LeanStats

open LeanStats
open LeanStats.Plot

def example : IO Unit := do
  let xs := #[1.0, 2.0, 3.0, 4.0, 5.0]
  let ys := #[2.1, 4.0, 5.9, 8.1, 10.0]
  IO.println s!"mean(xs) = {mean xs}"
  IO.println s!"correlation = {correlation xs ys}"
  match linearRegression xs ys with
  | some fit => IO.println s!"slope = {fit.slope}, R2 = {fit.r2}"
  | none => IO.println "(degenerate input)"
```

## Roadmap

- Add escaping for HTML/SVG output and then prove the relevant string
  invariants.
- Add stronger finite/no-NaN hypotheses for Float-heavy statistical theorems
  before stating universal properties.
- Expand conformance fixtures against R, numpy, and SQL engines without
  treating those fixtures as kernel facts.
