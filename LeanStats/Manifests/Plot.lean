import LeanManifests.Basic
import LeanStats.Manifests.Util
import LeanStats.Plot.Scatter
import LeanStats.Plot.Histogram

/-! # Manifests/Plot — claims about chart rendering

## User-facing (what an agent calling `scatterPlot`/`histogram` can trust)

  - `svgDoc` output starts with `<svg xmlns=` (valid SVG root).
  - Scale maps domain endpoints to range endpoints correctly.
  - Scale of constant data doesn't crash (returns rangeMin).

## Internal (implementation correctness)

  - `Scale.apply` maps domainMin → rangeMin and domainMax → rangeMax.
  - `Scale.fromData` spans the input data (domainMin/Max correct).
  - `Svg.render` on basic shapes produces expected strings.
  - Attr renders to ` key='value'` format.

## What we do NOT claim

  - SVG spec conformance (no DTD validation).
  - Attribute-value escaping (known gap).
  - Visual correctness ("looks right") — human judgment.
  - Full SVG spec conformance or visual correctness.
-/
-- Implementation: LeanStats/Plot/Svg.lean

set_option autoImplicit false

namespace LeanStats.Manifests.Plot
open LeanStats.Plot

-- ════════════════════════════════════════════════════════════
-- § User-facing claims
-- ════════════════════════════════════════════════════════════

/-- svgDoc output starts with the SVG namespace declaration. -/
theorem svgdoc_prefix_proof :
  (svgDoc 600 400 (Svg.group [] [])).startsWith "<svg xmlns=" = true := by native_decide

ProvenTheorem svgdoc_prefix :
  (svgDoc 600 400 (Svg.group [] [])).startsWith "<svg xmlns=" = true

/-- Scale of constant data maps any input to rangeMin (degenerate case). -/
UnitTest scale_constant :
  LeanStats.Manifests.floatBitsEq ((Scale.fromData #[5.0] 10 200).apply 5.0) 10 = true

/-- Scale maps domainMin to rangeMin. -/
UnitTest scale_min :
  LeanStats.Manifests.floatBitsEq ((Scale.fromData #[1.0, 5.0] 0 100).apply 1.0) 0 = true

/-- Scale maps domainMax to rangeMax. -/
UnitTest scale_max :
  LeanStats.Manifests.floatBitsEq ((Scale.fromData #[1.0, 5.0] 0 100).apply 5.0) 100 = true

/-- Scale midpoint maps to range midpoint (linearity). -/
UnitTest scale_mid :
  LeanStats.Manifests.floatBitsEq ((Scale.fromData #[0.0, 10.0] 0 100).apply 5.0) 50 = true

-- ════════════════════════════════════════════════════════════
-- § Internal claims
-- ════════════════════════════════════════════════════════════

/-- Empty group renders to `<g>\n</g>`. -/
theorem empty_group_proof :
  (Svg.group [] []).render = "<g>\n</g>" := by native_decide

ProvenTheorem empty_group :
  (Svg.group [] []).render = "<g>\n</g>"

/-- Scale.fromData captures the min of the input. -/
UnitTest scale_domain_min :
  LeanStats.Manifests.floatBitsEq ((Scale.fromData #[3.0, 1.0, 5.0] 0 100).domainMin) 1.0 = true

/-- Scale.fromData captures the max of the input. -/
UnitTest scale_domain_max :
  LeanStats.Manifests.floatBitsEq ((Scale.fromData #[3.0, 1.0, 5.0] 0 100).domainMax) 5.0 = true

/-- Attr renders to key='value' format. -/
theorem attr_render_proof :
  (attr "fill" "red").render = " fill='red'" := by native_decide

ProvenTheorem attr_render :
  (attr "fill" "red").render = " fill='red'"

-- Known gaps, not manifest claims:
-- * Attribute values are concatenated without escaping quotes, `<`, `>`, or `&`.

end LeanStats.Manifests.Plot
