# ovl/zgr_mcr_acdoca — Group Data Analysis cube with ACDOCA ledger Z1 HSL

**System:** OCD 500 · **Filed:** 30/11/26 · **Base:** standard `I_MatrixConsolidationReportC` as supplied
06/11/26 (same base as `ZI_GR_FSREMAP_CUBE`, **without** the `ZGR_FSITEM_MAP` remap)

## Objects — activate in this order (ADT → New → Data Definition, paste whole file)

| # | DDL source | SQL view | What it is |
|---|---|---|---|
| 1 | `ZI_GR_ACDCU_RPT_P` | `ZIGRACDCURPTP` | ACDOCU reported-data lines (posting level blank, ROBUKRS filled) with the join keys; RMVCT 915 folded to blank |
| 2 | `ZI_GR_ACDCU_RPT_FD` | `ZIGRACDCURPTFD` | first document per join key |
| 3 | `ZI_GR_ACDCU_RPT_FL` | `ZIGRACDCURPTFL` | first line (item) in that document per join key |
| 4 | `ZI_GR_ACDOCA_Z1_AGG` | `ZIGRACDOCAZ1AGG` | ACDOCA ledger Z1, HSL + KSL summed to the join key |
| 5 | `ZI_GR_MCR_ACDOCA_CUBE` | `ZIGRMCRACDOCACUB` | copy of the standard cube + left outer join to 3 (by ACDOCU line key) then to 4 (by join key) + 4 ACDOCA columns |

Why 5 and not fewer: 1 = the 915→blank key (no CASE in a classic ON); 2 + 3 = "first line per key"
(two MIN steps, one GROUP BY each) so ACDOCA HSL is never repeated; 4 = ACDOCA must be summed before
the join. A 2-view variant (4 + cube joining 4 twice, exact and 915→blank, with coalesce) activates
too but repeats HSL on ACDOCU lines sharing a key — only usable with MAX exception aggregation in
the query.

Then, as for the remap cube: key-user release C1 in ADT (API State) and the CAQ query.

## Join keys (verified in OCD 500, 2025 / period 2, version A10)

| Functional's field | ACDOCA | ACDOCU | Note |
|---|---|---|---|
| RLDNR = Z1 | `rldnr` | — | filter on ACDOCA only (ACDOCU ledger is 1G) |
| RBUKRS | `rbukrs` | **`robukrs`** | ACDOCU has no RBUKRS |
| RASSC | `rassc` | `rassc` | |
| RMVCT | `rmvct` | `rmvct` | ACDOCU **915 or blank** = ACDOCA blank (default subitem); folded in #1 |
| GSBER | `rbusa` | `rbusa` | |
| PRCTR | `prctr` | `prctr` | |
| SEGMENT | `segment` | `segment` | blank on both sides in the sample |
| KOSTL | `rcntr` | `rcntr` | |
| added | `ryear`, `poper`, `racct` | same | without them every line gets the all-period, all-account total |

Evidence: OSL — ACDOCU HSL = ACDOCA HSL account by account (8/8). OVL — ACDOCU HSL (unit local
currency **USD**) = ACDOCA **KSL** (USD) on all 30 business area / partner / transaction type groups;
ACDOCA HSL is INR for OVL. Both HSL and KSL are carried with their currency keys.

## Why the "first line" step

ACDOCU reported data is **not unique** at the join grain — OVL 2025/02: 1,425 lines, 1,310 keys, up to
13 lines per key; adding functional area, partner PC, customer, supplier, material, order, WBS and
assignment still leaves 1,389. A plain join would repeat the ACDOCA amount on every line of the key.
So the amount sits on the first line of each key (lowest document, then lowest item) and is NULL on
the others; any SUM is right. Drilling below the join grain (e.g. by functional area) shows the whole
ACDOCA amount against that first line's value.

## Test (ADT SQL Console — always with ledger / dimension / version / year / period filters)

1. ACDOCA side complete: `SUM(AcdocaAmountInGlobalCrcy)` from the cube for 1G / Y1 / A10 / 2025 / 002
   and CompanyCode OVL vs `SUM(ksl)` from ACDOCA where `rldnr = 'Z1' and rbukrs = 'OVL' and ryear =
   '2025' and poper = '002'`. Expected equal except keys netting to zero / with no ACDOCU line.
2. No doubling: the same SUM on the cube must not change when FS item or document number is added
   to the grouping.
3. Like with like: per company, cube `SUM(AmountInLocalCurrency)` for posting level blank vs the
   ACDOCA column in the same currency (OVL: `AcdocaAmountInGlobalCrcy`; OSL:
   `AcdocaAmountInCoCodeCrcy`).

## Built and tested — OCD 500, 30/11/26, package `ZFI_OTH`, TR `OCDK920565`

TR text "SAP: FI: GR Matrix Cube with ACDOCA Z1 HSL". Built in `$TMP`, moved to `ZFI_OTH` (first two by
ADT Change Package Assignment, the rest by the user). **The view to report from is
`ZI_GR_MCR_ACDOCA_CUBE`**; the other four are its helpers. All 5 active (ADT, project SUPPORT_OCD_6). Only warning: `CAST '' to identical type CHAR` in #1.
SQL Console, 1G / Y1 / A10 / 2025 / 002, posting level blank:

| Check | Result |
|---|---|
| OVL, per account: ACDOCU local crcy ≠ ACDOCA KSL | 0 accounts |
| OVL, accounts with no ACDOCA amount | 0 accounts |
| OVL, PeriodMode PER, group blank: lines / lines with ACDOCA | 1,425 / 1,310 (= 1,310 join keys in SE16H → no doubling) |
| OVL, JV + partner ONGC: ACDOCU LC vs ACDOCA KSL | -135,042.73 = -135,042.73 (PER); -95,727.45 both (YTD) |
| CompanyCode OSL (cons unit **OVSL**), PER: 8 accounts ACDOCU LC vs ACDOCA HSL | 8 of 8 equal |

The standard cube repeats each line per **PeriodMode** (PER / YTD) and per **consolidation group**
(blank + each group the unit is in) — always filter both in a query; the ACDOCA columns repeat the
same way, so they stay consistent with the ACDOCU amounts. Cube `CompanyCode` = ACDOCU `ROBUKRS`
(confirmed: CompanyCode OSL returns unit OVSL).

## Opening balance (added 30/11/26, same package / TR, all active)

GR's balance carryforward in ACDOCU is **period 000, posting level 00, document type 00** and keeps
only the consolidation unit, FS item and subitem — no company code, ROBUKRS, G/L account, partner,
business area, profit center, segment or cost center (checked: OVL 2025, 1,659 lines on 434 FS
items). It binds to ACDOCA Z1 period 000 by **unit → company code** and **FS item = G/L account**:

| Object | Change |
|---|---|
| `ZI_GR_CNSUNIT_CC` (new, SQL view `ZIGRCNSUNITCC`) | distinct unit → ROBUKRS from reported data (OVL→OVL, OVSL→OSL) |
| `ZI_GR_ACDCU_RPT_P` | `UNION ALL` branch 2: carryforward lines, company code via the unit, account = FS item, other keys blank; account cast to CHAR 10 in both branches |
| `ZI_GR_ACDOCA_Z1_AGG` | branch 1 now periods ≠ 000; `UNION ALL` branch 2: period 000 summed per company code + account, other keys blank (CHAR casts in both branches) |
| FD, FL, cube | unchanged — the opening balance gets the same "first line per key" treatment |

Test, OVL 2025 period 000, PER, group blank, posting level 00: 1,659 lines, 434 FS items, 427 lines
with ACDOCA (one per FS item with a matching account). 425 FS items tie ACDOCU LC = ACDOCA KSL; 2 differ
by cents (0000100121: 247,500.04 vs 247,500.00; 0000160208: -0.02 vs 0.02); 7 are GR-only items with
zero LC and no account (DTAX_FCTR, FCTR_AVG, FCTR_DTAX, FCTR_HIST, FCTR_NT, FCTR_NTPL, SGL_1).

Report `ZGR_MCR_ACDOCA_READ` (user's copy runs as `ZGR_FSITEM_REMAP`): the checkbox now takes posting
level blank **and** the carryforward (PL 00 + doc type 00); new columns Line Type (Reported data /
Opening balance), Posting Level, Document Type.

## Per FS item summary (added 30/11/26, same package / TR, active)

`ZI_GR_MCR_ACDOCA_FSITEM` (SQL view `ZIGRMCRACDOCAFSI`, cube parameters passed through): the cube
summed to one row per ledger / dimension / version / year / period / period mode / group / unit /
FS item / currency pair, **reported data + opening balance only** (posting level blank, or posting
level 00 with document type 00) — no G/L account, posting level or document type split.
OVL 2025 PER, group blank: period 000 434 FS items (425 tie, 7 no ACDOCA, 2 by cents), 001 398 (397
tie, 1 no ACDOCA), 002 367 (all tie).

Report `ZGR_MCR_ACDOCA_READ` (runs as `ZGR_FSITEM_REMAP`) now reads this view: one row per unit /
FS item / period, Line Type = Opening balance (period 000) / Reported data / Cumulative (YTD);
S_RACCT and the posting level checkbox are gone.

## Gotchas

- '915' is the default subitem in this GR configuration; if ACDOCA ever carries a real RMVCT 915 for a
  P&L account those ledger lines will not bind (they join to ACDOCU's blank key).
- Standardizing entries, eliminations and other posting levels get no ACDOCA amount (no ROBUKRS).
- Never preview the cube without filters (`NOTES` of `zgr_fsitem_remap`: HANA memory dump on IMCRPTC).
