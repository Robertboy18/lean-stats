import LeanManifests.Basic
import LeanStats.Manifests.Util
import LeanTab.Join
import LeanTab.Window
import LeanTab.Missing
import LeanTab.StringOps
import LeanTab.Csv
import LeanTab.Pretty
import LeanTab.Sample
import LeanTab.Sql.Eval
import LeanTab.Manifest
import LeanTab.Sql.Manifest

/-! # LeanTab.Interface — the manifest l3m reads to know what table ops it can call

Minimal trust surface for an agent wrapping LeanTab as tools.

## Tool categories

1. **Ingest**: parseCsv
2. **Inspect**: prettyPrint, nRows, nCols, colNames
3. **Transform**: filter, select, mutate, arrange, rename, distinct
4. **Reshape**: pivotLonger, pivotWider, innerJoin, leftJoin
5. **Aggregate**: groupBy, summarize, count
6. **Sample**: head, tail, slice, sampleN
7. **Clean**: dropNa, fillForward, replaceNa
8. **Query**: SQL eval
9. **Output**: renderCsv, prettyPrint
-/

set_option autoImplicit false

namespace LeanTab.Interface
open LeanTab

-- ════════════════════════════════════════════════════════════
-- § Signatures: type-checked function contracts
-- ════════════════════════════════════════════════════════════

-- Ingest / Output
Signature LeanTab.parseCsv : String → Table
Signature LeanTab.renderCsv : Table → String
Signature LeanTab.prettyPrint : Table → String

-- Core verbs
Signature LeanTab.filter : Table → (Array Cell → Bool) → Table
Signature LeanTab.select : Table → Array String → Table
Signature LeanTab.mutate : Table → String → (Array Cell → Cell) → Table
Signature LeanTab.arrange : Table → String → Table
Signature LeanTab.rename : Table → String → String → Table
Signature LeanTab.head : Table → Table
Signature LeanTab.tail : Table → Table
Signature LeanTab.distinct : Table → String → Table
Signature LeanTab.slice : Table → Nat → Nat → Table
Signature LeanTab.sampleN : Table → Nat → Table

-- Joins
Signature LeanTab.innerJoin : Table → Table → String → Table
Signature LeanTab.leftJoin : Table → Table → String → Table
Signature LeanTab.crossJoin : Table → Table → Table

-- Reshape
Signature LeanTab.pivotLonger : Table → Array String → Table
Signature LeanTab.pivotWider : Table → String → String → Table

-- Aggregate
Signature LeanTab.groupBy : Table → String → Grouped
Signature LeanTab.count : Table → String → Table

-- Missing data
Signature LeanTab.dropNa : Table → String → Table
Signature LeanTab.replaceNa : Table → String → Cell → Table

-- SQL
Signature LeanTab.Sql.eval : Sql.Query → Sql.Database → Option Table

section
set_option linter.unusedVariables false
variable (_prettyPrintExplicit : Table → Nat → String := fun t n => LeanTab.prettyPrint t n)
variable (_headExplicit : Table → Nat → Table := fun t n => LeanTab.head t n)
variable (_tailExplicit : Table → Nat → Table := fun t n => LeanTab.tail t n)
variable (_sampleNExplicit : Table → Nat → Nat → Table := fun t n seed => LeanTab.sampleN t n seed)
variable (_pivotLongerExplicit : Table → Array String → String → String → Table :=
  fun t cols namesTo valuesTo => LeanTab.pivotLonger t cols namesTo valuesTo)
end

-- ════════════════════════════════════════════════════════════
-- § Trust chain: restated from sub-manifests (transitive search)
-- ════════════════════════════════════════════════════════════

Restate filter_cols
Restate filter_none
Restate select_cols from LeanTab.Manifest
Restate mutate_adds
Restate arrange_dims
Restate pivot_longer_rows
Restate select_star_rows
Restate where_reduces
Restate unknown_table

-- This interface carries type-checked tool signatures and restates selected
-- structural table claims. Broader purity/audit claims belong in the package
-- audit modules rather than as informal manifest entries here.

end LeanTab.Interface
