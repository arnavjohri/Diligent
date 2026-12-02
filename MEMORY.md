# MEMORY — standing recall for every session

**Written 22/09/26.** This file exists so that nothing established at cost has to be
re-derived, and so that no mistake already made gets made again.
Last addition 22/10/26: §4.3 (Fiori value help on a custom field), §5 M-22 – M-25.

`CLAUDE.md` is the rulebook — *what to do*. This file is the memory — *what we already
know, and what already went wrong*. Read `CLAUDE.md` first; read §3 and §5 of this file
before touching CDS/RAP or any object that ships.

**Why it lives in the repo.** Claude Code sessions here run in an ephemeral container
cloned fresh from GitHub. `~/.claude/projects/.../memory/` **does not survive** — it was
empty at the start of this session, so the release-constraints memory file `CLAUDE.md`
points at was not readable. Anything that must be recalled has to be committed. A file
outside the repo is a file that will be lost.

---

## 1. Identity, systems, and the facts that don't change

| Fact | Value |
|---|---|
| Who | Arnav Johri, Associate Consultant, Diligent Tech India Pvt. Ltd. |
| Live projects | **OVL** (ONGC Videsh, ECC→S/4) and **KPMG**, concurrently; plus `gail/`, `mwc/`, `rws/`, `pal/` |
| Change-marker author, repo work | `Arnav` |
| Change-marker author, OVL / ATC | `SAP_ABAP` — never `ABAP7` (cipla) or `EJX9007359` (coke/CCEJ) |
| Marker date format | `DD/MM/YY` with slashes. Object **header** blocks use `DD.MM.YYYY` with dots. Do not conflate |
| Today, as this was written | 22/09/26 |
| OVL system | **OCQ**, client 500. Older S/4 release. No ADT connection, no outbound internet |
| Transfer into SAP | abapGit standalone (offline ZIP) or copy-paste from SE80. Nothing else |
| `abap-adt` MCP | Points at `192.168.11.21` client 200 — a **different** system. Scratch syntax rig only, when explicitly asked. Never `setObjectSource` / `activateByName` / `deleteObject` against a project object |
| Mass download helper | `ZR_PROG_DOWNLOAD` — pulls a program with its full include tree (also FGs/classes, by package or name list; CDS DDL sources since 19/10/26). Source: `tools/zr_prog_download/` — the first version was never filed and had to be rewritten |
| PO Fiori app, OVL | The custom tiles on *Manage Purchase Orders* (BAS deployment) call `ZMM_PUR_PO_MAINT_V2_SRV`. That name is only a **hub registration** in `/IWFND/MAINT_SERVICE` of the standard backend service — column *External Service Name* = `MM_PUR_PO_MAINT_V2_SRV` (screenshot 22/10/26 in `ovl/zmm_purchdoc_cds_ext/original/`). **There is no Z SEGW project**; the model and entity sets are SAP's, frozen at SAP's generation. Value-help sets are added by the MPC/DPC enhancement pattern, working since 22/10/26 (§4.3) |
| Not on any machine | `DDLS_BASE_FIELDS.txt`, `ARS_API_SUCCESSOR.xlsx`. CDS element names cannot be re-verified — use only mappings already written down |

**Assume no system access.** Never propose "let me check table X in your system". Reason
from the code and SAP knowledge, or give the exact SE16/SE11/tcode navigation for Arnav.

---

## 2. Process rules that have already cost a rebuild

### 2.1 Never trust the repo copy as current

Before changing any object, ask for a fresh SE80 download unless one was supplied this
session. Diff it against the repo copy **first** and report drift before applying a fix.
Unreported drift is how a fix silently reverts someone else's change.

**And never trust `main` either.** Run `git log --all -- <object path>` before building.
Twice — 03/09/26 and 15/09/26 — work was built on a base that `main` carried but a branch
had superseded, and both times the delivered ZIP overwrote real work in the system.

### 2.2 First action of any session that will touch code

```
./scripts/sync.sh --pull-only
```

This is the drift check in git terms. It does **not** replace asking for a fresh SE80
download, which catches changes made inside SAP.

### 2.3 Every file that matters lives in the repo

Corrected objects, originals, ZIPs, patch sheets, TS documents, `ISSUES.md`, `NOTES.md` —
under `<client>/<object>/` from the repo root. Never a scratchpad or temp directory: a
file outside the repo is invisible to git, `sync.sh` reports "nothing to commit", and the
work dies with the session. The scratchpad is for a diff being inspected and nothing else.

### 2.4 Push every code update, to `main`

`./scripts/sync.sh "<what changed>"` as the last step of any reply that wrote or changed
an object file. Report the commit hash with the file path. **Single branch `main`** — if a
session starts on another branch, merge it into `main` and push that. Standing
instruction; not something to ask about each time.

### 2.5 One object at a time, then stop

Name the object so Arnav knows what to create in ADT, then wait for *activated, give the
next* or a pasted activation error. Never dump twelve objects at once. When he pastes an
error: fix that error and return the corrected object — do not explain at length first.

### 2.6 Complete objects, never fragments

`" ... existing code ..."` or "rest unchanged" is a failure. If it was 866 lines before it
is ≥866 after; state the before/after count. Chat gets the root cause, a change table and
the file path — not a 2000-line dump.

### 2.7 Line numbers drift

Line numbers in ATC worklists, patch sheets and any snapshot are snapshot-bound. Locate by
FORM / MODULE / METHOD name, never by line number. Arnav fixes things by hand between
runs, so a finding list is never assumed current — re-check before "fixing" what is fixed.

---

## 3. The ABAP coding standard, in force on every object

### 3.1 Change markers

```
*BOC By <author> on DD/MM/YY
...new or replacement code...
*EOC By <author> on DD/MM/YY
```

Single line: append `"Changes by <author> on DD/MM/YY`.

- **Comment old code out with `*`, never delete.** The commented original stays inside the
  block. New code goes **below** the commented original.
- **Never nest or double-wrap.** If a block already carries markers, extend it. Live
  defect, not hypothetical: 7 lines in the delivered OVL corrections read
  `" " Code Remediation changes S4 …BEGIN OF CHANGE…` — a marker that got re-commented.
- The date is the date the change is made — never copied from a sample file.
- ATC variant, matching the 205 existing pairs in the delivered corrections:
  `*--- BEGIN OF CHANGE BY SAP_ABAP <date> FOR ATC ---` / `*--- END OF CHANGE … ---`.
  If the file already carries ZATC-style markers, extend that style instead.

### 3.2 Open SQL — strict form, and the clause order

```abap
SELECT f1, f2 FROM src [FOR ALL ENTRIES IN @itab] [WHERE …] [GROUP BY …] [HAVING …]
       [ORDER BY f1, f2] INTO|APPENDING @tgt [UP TO n ROWS] [OFFSET n].
```

- Comma-separated field list **and** comma-separated `ORDER BY` list.
- `@`-escape every host variable, host expression and inline declaration — including
  `INTO @lt_tab`, `INTO @DATA(ls)` and `FOR ALL ENTRIES IN @itab`. All mandatory.
- **Escape the RHS only.** The column on the left of a `WHERE` stays bare:
  `WHERE vbeln = @itab-vbeln`. Never double-`@` an `@DATA( … )`.
- **`INTO` comes after `ORDER BY` but is not last** — `UP TO n ROWS` / `OFFSET` follow it.
  `… ORDER BY f1 INTO @tgt UP TO 1 ROWS.` is correct.
  `… ORDER BY f1 UP TO 1 ROWS INTO @tgt.` is invalid. "INTO last" is wrong as a flat rule.
- `%_HINTS` follows those and carries the terminating period — removing a `%_HINTS` line
  strips the `.` from the statement. Emit a lone `.` at the same indent. Remove only
  non-HANA hints (MSSQLNT / ORACLE / DB6); keep `%_HINTS HDB`.
- **`ORDER BY PRIMARY KEY` only on `SELECT *`** (or a full key in key order). On a
  projection: `ORDER BY <selected key fields>`, or drop it. This is the single most common
  defect in the delivered OVL batch — **26 sites**.
- Converting `SELECT SINGLE` to loop form: strip the **`SINGLE`** keyword. Leaving it gives
  *"ORDER is not allowed here. '.' is expected."*
- **`IS NOT INITIAL` guard before every `FOR ALL ENTRIES`.** An empty driver makes the
  kernel drop the WHERE and scan the whole table → `TSV_TNEW_PAGE_ALLOC_FAILED`.
- **`ORDER BY` is not allowed with `FOR ALL ENTRIES`** — close a NOORDER finding on an FAE
  SELECT with `"#EC CI_NOORDER`, not an ORDER BY.
- Dropping `CLIENT SPECIFIED` means dropping `mandt` from the field list and the WHERE too.
  Illegal on compatibility **views** (`DBSQL_ILLEGAL_CLIENT_SPECIFIED`): MBEW, MSEG, MKPF,
  FAGLFLEXA, BSID/BSAD, KONV/PRCD_ELEMENTS. Legal on real transparent tables (INOB, KSSK,
  KLAH, BKPF, all `Z*`) — leave those alone.
- No `SELECT` inside a `LOOP` where `FOR ALL ENTRIES` or a join would do.
- `DELETE ADJACENT DUPLICATES` needs a matching `SORT` **outside** any loop, on exactly the
  fields the DELETE compares.
- Never mass-regex across SELECT bodies or whole programs. Targeted edits only.

### 3.3 Field list ↔ target type is matched by POSITION, not by name

Strict ABAP SQL assigns `INTO TABLE @itab` slot by slot. Insert a field in the SELECT
without inserting it at the same index of the `TYPES` and you silently fill the wrong
component — or, when the types differ, fail activation with
`component "X" … not compatible with "Y"`, naming two fields that look unrelated.
**Re-check both lists together after any edit.**

### 3.4 Pseudo-comments

- One `#EC` per line, maximum. A second finding on the same line → real-fix it.
- A `#EC` **must start with `"`** — it is a comment. On a line that already has a `"`
  comment the `#EC` goes *inside* that comment; never add a second `"`.
- No P1 pseudo-comments without Arnav's explicit approval. P2/P3 may be pragma'd; P1s go on
  a separate manual-review list.
- Markers are for real structural fixes. A pure P2/P3 pseudo gets an inline `#EC` and no
  BEGIN/END block.
- Tokens: `CI_FLDEXT_OK[<note>]`, `CI_NOORDER` (bare), `CI_USAGE_OK[<note>]`,
  `CI_DB_OPERATION_OK[<note>]`, `CI_EXECSQL`.

### 3.5 General

- Change only what the issue calls for. **State explicitly what was deliberately not
  touched, and why.**
- No hardcoded clients, dates or company codes unless the FS says to hardcode.
- Error paths give the user a message — no short dump, no silent skip.
- Selection texts and column headings are readable words, not technical names.
- Never modify a standard SAP object. Changes go into a `Z` copy. Create custom includes
  only where an include actually changed — never blanket-Z every include.
- Build nothing the FS or the issue did not ask for.
- Flag risky assumptions in the code as `" ASSUMPTION: …` so they are greppable, and in the
  reply — never bury them.
- **Keep source lines under ~120 characters.** SE38 wraps a long line on paste: the tail
  lands on the next line without its `"` prefix and becomes a bogus statement, reported as
  `"<WORD>" is invalid here (due to grammar)` at a line that looks innocent. Long
  `" ASSUMPTION:` notes go in a `*` block above the statement, not trailing it.

### 3.6 The auditor

`./scripts/abap-audit.py <folder|file> [--md report.md]` checks source against these rules:
`ORDER_PRIMARY`, `CLAUSE_ORDER`, `INTO_BEFORE_FROM`, `INTO_NO_AT`, `WHERE_NO_AT`,
`FAE_NO_AT`, `FAE_NO_GUARD`, `SELECT_IN_LOOP`, `SELECT_ENDSEL`, `ENDSELECT`, `DAD_NO_SORT`,
`CLIENT_MANDT`, `HARDCODED`, `DUP_INLINE_DATA`, `EC_DOUBLE`, `OFFSET`, `READ_ERROR`.
It reads source, it does not compile — findings are candidates for review.

---

## 4. Release constraints on OCQ — confirmed by activation failure

**Apply pre-emptively.** Every row below is a real error hit on this system and the fix
that worked. This table is the asset — append to it whenever a new one is found.

### 4.1 CDS / RAP

| Problem | Fix that works |
|---|---|
| `Function YEAR is unknown` / `MONTH is unknown` | Derive from the date string: `substring(dats,1,4)`, `substring(dats,5,2)` |
| `Number of function parameters for DATS_ADD_MONTHS is not as expected: 2 <> 3` | 3rd arg is required: `dats_add_months(date, -3, 'INITIAL')` |
| `CAST of type INT4 to type NUMC is not possible` | INT↔NUMC casts are not allowed. Stay in CHAR: `cast( substring(…) as abap.numc(n) )`. Map month→fiscal period with a literal `CASE`, never arithmetic |
| `Annotation 'Semantics.calendar.date' unknown` / `Semantics.unitOfMeasure is not allowed in view entities` | Strip all `@Semantics.*` from view entities |
| `…-PRODQTY1 reference information missing or data type wrong` | Cast QUAN fields to `abap.dec(23,3)` to drop the unit-reference requirement |
| `Annotation 'Analytics.settings.maxResultSize' unknown`, `'MappingRole' used at wrong position`, `@Consumption.valueHelp` without the association | Remove them |
| `Unexpected word "-"` on a parameter / `Parameter P_X has no data type` | Parameter typing as `table-field` is not supported, and OData needs a **data element**: dates→`datum`, year→`gjahr`, asset→`oiu_dn_no`, target code→`ztar_code` |
| `Annotation 'ANALYTICS.QUERY' is not supported (Entity: …)` | `@Analytics.query: true` / `@Analytics.dataCategory: #CUBE` **cannot be exposed in an OData V4–UI service binding**. Convert to plain keyed view entities (drop `@Analytics*`, add keys, keep parameters). Don't expose cubes |
| `Entity type … has no key field assigned` / `Key must be contiguous and start at the first position` | Keys first and contiguous in the field list |
| `Unexpected keyword "case"` in GROUP BY | `CASE` is not allowed in `GROUP BY`. Add a helper view exposing the classified column and group on it (this is why `ZPRA_P_DPR_TAR_GRP` exists) |
| `Annotation 'UI.headerInfo.typeName' used at wrong position (wrong scope)` | In a DDLX, **entity-level** annotations (`@UI.headerInfo`, `@UI.chart`, `@UI.presentationVariant`) must appear **before** `annotate view`. The base view needs `@Metadata.allowExtensions: true`. Keep `@UI.dataPoint` minimal (title only) |
| `Maximum accuracy 37 at DEC exceeded by an arithmetic expression` | Cast operands down before multiplying/dividing |
| `Do not use conversion exit OIUNM for property ASSETDESCRIPTION` | `cast( field as abap.char(100) )` |
| `Type "CX_AI_SYSTEM_ERROR" is unknown` | Not available. Drop the exception, plain `RETURN` design |
| `Type "IF_XCO_XLSX_DOCUMENT" is unknown` | XCO XLSX is not available. Emit **CSV** via `cl_abap_codepage=>convert_to( )`, label it `.csv` / `text/csv` |
| `"PROD_QTY1" must be a character-like data object` with `CONCATENATE` | Build rows with string templates: `\|{ f }\|`; escape a literal pipe; dates as `DATE = RAW` |
| RAP `managed` behavior needs a persistent table | For an **action-only** entity use **`unmanaged`** (no CUD) |
| `Local classes of "CL_ABAP_BEHAVIOR_HANDLER" can only be derived in the "Local Definitions/Implementations"` | The `lhc_*` handler lives in the behavior class's **Local Types** tab, not the global source |
| `The type "C(10)" of "…-%PARAM-TARGET_CODE" is not compatible with "C(6)"` | `%param` field types must match exactly — assign through a correctly typed local variable |
| `Query not fully covered by implementation: … get_paging missing` | A custom-entity query provider **must** honour `get_paging( )` → `get_offset`/`get_page_size`, plus `get_requested_elements`, `get_sort_elements`, `is_total_numb_of_rec_requested` |
| `A RETURNING parameter must be fully typed` / `Multiple markers … ) (` / `Unable to interpret "40"` on an IMPORTING line | Method signatures cannot carry inline `LENGTH`/`DECIMALS` — RETURNING **or** IMPORTING. Declare `TYPES ty_amount TYPE p LENGTH 8 DECIMALS 2.` / `TYPES ty_name40 TYPE c LENGTH 40.` first. Hit twice (`ZCL_MM_PO_VH_MPC` v9, 22/10/26) |
| Domain fixed values in a CDS value help: `DD07T-DOMVAL_LD` / `DOMVAL_HD` come back **empty** (display-format fields, not filled on OCQ) — the F4 row shows text without values | Read the values from **DD07L** (`DOMVALUE_L`, `DOMVALUE_H`, the fields the GUI F4 shows) and join DD07T only for `DDTEXT` (`ZI_DOM_FIXVAL_VH` v4, 22/10/26) |
| `CAST 1.0 of type FLTP to type CURR is not possible` | In a classic (DDIC-based) view a literal with a decimal point is **FLTP**, which casts to neither DEC nor CURR. Use the integer literal and cast that: `cast( 1 as abap.curr(23,10) )` — activated on OCD (`ZI_BR_BANKREVAL_ITM`, 28/10/26). Only view entities type `1.0` as DEC |
| `Function CURRENCY_CONVERSION: For parameter EXCHANGE_RATE_TYPE only Expression[s of type literal]` | The rate type cannot come from a column. `CASE` on the column with one `currency_conversion( … exchange_rate_type => 'CLT' … )` per branch — activated on OCD (`ZI_BR_BANKREVAL_CUBE`, 28/10/26) |
| A custom `@Analytics.dataCategory: #CUBE` view is active, `RSRTS_ODP_DIS` builds its `2C…` provider, but *Custom Analytical Queries* does not list it | Not an annotation. The key-user apps list only **released** views: ADT → right-click the DDL source → Properties → *API State* → Add Release State → **Use in Key User Apps (C1)**. KBA 2783951 / 2668461 (28/10/26, confirmation on OCD pending) |
| A CDS view on `t012k` returns no row that SE16N shows, same system and client (`ZI_BR_HOUSEBANKACCT`, 03/11/26) | **T012K is a redirected table on OCD**: SE16N header *Proxy Object `V_T012K_BAM`, T012K Compatibility View*. ABAP SQL and SE16N are rerouted to the Bank Account Management view; CDS reads the physical table, which holds only legacy ECC rows. In CDS select from the replacement object (`V_T012K_BAM`, same field names). Check any FI table the same way before joining it in CDS: SE11 → table → Extras → Proxy Object, or the SE16N header |
| Cube warning `Association of field GLACCOUNT ignored: Association for field CHARTOFACCOUNTS is inconsistent [Analytics]` | A dimension association with a compound key (`I_GLAccountInChartOfAccounts`: ChartOfAccounts + GLAccount) is dropped by the analytic engine unless the leading key field has its own `@ObjectModel.foreignKey.association` (`_ChartOfAccounts` → `I_ChartOfAccounts`). Without it: no G/L text, no hierarchy in the query (`ZI_BR_BANKREVAL_CUBE`, 03/11/26) |
| Date arithmetic in a **classic** view: is `cast( … as abap.dats )` / `dats_add_months` accepted? | **Yes, activated on OCD 04/11/26** (`ZI_JIB_ENTRY` / `ZI_JIB_WINDOW`, the Fiori query ran on them): `cast( concat( cast( gjahr as abap.char(4) ), '0401' ) as abap.dats )`, `dats_add_months( d, n, 'INITIAL' )`, `substring( dats, 5, 2 )`, UNION ALL of `select distinct` branches with literal `cast( 'Y' as abap.char(1) )` keys, UNION ALL of GROUP BY branches with literal cast keys, `max()` on CHAR, `count( distinct )`. Month → fiscal period still a literal CASE (no arithmetic on NUMC) |
| BKPF-CPUDT on a document parked by the JIB upload and posted with FBV0 (TCODE FBVB) | Written at the **posting**: FB03 header of 1026003147 shows Entry 14.10.2026 13:07:04 against Date of Parking 14.10.2026 12:34:23 (06/11/26). CPUDT is the "uploaded on" date the OVL dashboards want |
| `Random expressions are not supported in a condition` | No function, cast or arithmetic in a classic view's `WHERE` or `ON`: only field = field / literal / parameter. Compute the value as a column one level down (with the parameter passed through) and compare two fields (`ZI_BR_BANKREVAL_ITM` v6 / cube, 10/11/26) |
| Classic view: arithmetic inside a `CASE` condition is rejected | Pre-compute the value in the underlying view and compare fields only (`ZDPR_P_PERF_AGG` → `ZDPR_Q_PROD_PERF`) |
| `@Semantics.text: true` / `@ObjectModel.text.element` wanted on a value-help view | Use a classic `define view` (with `@AbapCatalog.sqlViewName`): both activate there (`ZI_DOM_FIXVAL_VH`, 22/10/26). It is the view-entity form that fails (row above) |
| Warnings `Key Definitions of <view> and DD07T are different, VALPOS / AS4VERS is missing in key` | Expected on every value help over `DD07T` filtered to one domain, the logon language and `as4local = 'A'`: under that filter (`domname`, `domvalue_l`) is unique. Leave as is — adding `valpos` / `as4vers` to the key only widens the OData key |
| A table column of type **DF16_DEC / DF34_DEC** (decimal floating point, e.g. `ZFI_AGENDA-CRUDE_OIL1`) needed as a measure | **Table-function route activated and returning correct data, 10/11/26** (the cast itself was never tried; SAP sources): a DDIC-based view can only read these types; `cast`, arithmetic and functions are not supported before roughly release 2022 (7.51 news; no DF34_DEC source row in the 7.54 cast table). Read the table through a **CDS table function + AMDP** (`TO_DECIMAL( col, p, s )`, on HANA the column is a plain DECIMAL) and build the views on that (`ovl/per_barrel_agenda`). Create the table function first, then the class, then the views - never all in one abapGit ZIP. Also proven by it: `define table function` with `@Environment.systemField: #CLIENT` parameter, `TF( p_clnt : $session.client )` in a classic view, nested simple `CASE` with literal branches. A digit-only literal (`'05'`) is NUMC: list display shows 5 |
| Custom Analytical Queries, New Query on a released cube: *"Query cannot be created from data source … The use of Data Element DATUM is not permitted"* | A cube **parameter** typed `datum` is refused by the key-user app (ADT only warns "not released" at C1). Type parameters with a released data element: `vdm_v_key_date` works for From/To dates too (`ZI_SLDI_CUBE`, 23/11/26). The prompt then shows the data element's label ("Key Date") - set an Override Label per parameter in the query's Display tab |
| Custom Analytical Queries: *"SCHEDULE is a reserved word (choose another field name)"* on save of a query | Cube element named `Schedule` - rename it (`ScheduleType`). Renaming an element of a cube that a CAQ draft already uses fails activation with *"Field … is still being used in selection condition/join of view"*: delete the draft query first, activate, rebuild (`ZI_SLDI_CUBE`, 23/11/26) |
| DDIC activation of a classic view: *"SECTION is a reserved word; choose another word"* | Element alias `section` - rename (`line_kind`). Reserved words bite in the view's own activation, not only in CAQ. A `UNION ALL` of two parameter views activates when every element is cast to the same type in both branches (only "identical type" warnings) (`ZI_TASA_RCN_ITEM`, 24/11/26) |
| Cube with `@ObjectModel.text.element` on a characteristic pointing to another element of the same cube | The analytic query shows only the key ("1", "2") - add the text element itself as a second row characteristic in the query (`ZZ1_SLDI_*`, 23/11/26) |
| ADT on OCD: a classic CDS view (or a base view with dependants) shows *inactive, locked* after the first Ctrl+F3, Problems view empty | The activation had not finished. Wait, then Ctrl+F3 once more - it then reports active (`ZI_TASA_BAL_ITEM`, `ZI_TASA_DOCCUST`, 24/11/26). Not an error to debug |
| ADT *New ABAP Package* wizard on OCD | *Package encapsulated* comes **ticked** - untick it on the package editor and save, or objects in it may be refused to other packages / key-user queries. Software component HOME, transport layer ZOCD, *Record objects changes* ticked (`ZFI_PCX`, `ZFI_TASA`) |
| Custom Analytical Queries, Filters tab: default value of a **date** parameter | Typing a date into *Default Value* is ignored - the field opens a calendar dialog *Value for P_…*; pick month / day there and OK (`ZZ1_TASA_BALANCE`, 24/11/26) |
| Domains (with fixed values), data elements and source-based tables on OCD | **ADT wizards work** (New → Domain / Data Element / Database Table, package + TR on the wizard) - a proven alternative to abapGit when the target package already carries an unrelated offline repo (`ovl/zfi_sub_loan_sched`, 23/11/26) |

Analytical queries expose `…Results` / `…Result` in OData — not `Set` / `Type`.

### 4.2 Classic ABAP on this landscape

| Problem | Fix that works |
|---|---|
| Desktop control of the OCD remote desktop: typing a **long** text (a URL, a description) in one go | The tool sends long text **through the clipboard**, and the remote clipboard can still hold the previous content. On 24/11/26 a launchpad URL typed this way pasted the last SQL result (TASA balance totals) into Chrome's address bar, which **sent it to Google as a search**. Always type in pieces of 8 characters or fewer, and never press Enter in an address bar without zooming on it first |
| Screen-free report: grid on `CL_GUI_CONTAINER=>DEFAULT_SCREEN` + `WRITE space` shows an **empty list** (list header only) | GUI controls attach to the screen that is current when they are created. Created in START-OF-SELECTION they go to selection screen 1000. Do `WRITE space` + `SET USER-COMMAND 'ZHDR'` at the end of START-OF-SELECTION and create the container / grid in `AT USER-COMMAND` (no WRITE there - it would open a detail list). Works, editable grid included (`ZFI_PCX_ENTRY`, 24/11/26). `kpmg/zpp_forecast_v2` container mode uses the old shape - expect the same if it is switched on |
| Desktop control of an editable ALV grid in SAP GUI | Leaving a changed cell is a server round trip, and the **first click after it is swallowed**. Typing then lands in the previous cell. Per cell: click, wait, click again, Home, Shift+End, type, Enter, wait. Close the modal "Error Log" popup before anything else |
| `"'PLANT' and the row type of 'CT_HEAD' are incompatible"` ×16 | **Do not use `VALUE #( ( literal ) )` over an elementary line type.** A string template row `( \|PLANT\| )` is rejected the same way — the release will not take a constructor expression with a literal row over an elementary type at all. **Use `APPEND`**, which assigns by conversion. Structured-row `VALUE #( ( sign = 'I' … ) )` is a different shape and is fine |
| `ASSIGN COMPONENT` silently returns sy-subrc 4 | A string template **aligns LEFT by default**, so `\|M{ i WIDTH = 2 PAD = '0' }\|` gives `M10`, `M20`…`M90`. **Always `ALIGN = RIGHT` when zero-padding.** This one corrupted data silently — see §5, M-09 |
| `"<field> is unknown"` ×51 in an include | ABAP resolves declarations in **source order**. A `DATA` block at the end of an include is too late — move it ahead of the first MODULE/FORM that uses it |
| `Error during insertion into a table with a unique key` | `MODIFY itab FROM wa` inside `LOOP AT itab INTO wa` re-inserts. Use `LOOP AT … ASSIGNING FIELD-SYMBOL(<wa>)` and modify in place |
| `OBJECTS_TABLES_NOT_COMPATIBLE` at runtime | Never whole-table `MOVE-CORRESPONDING` from a dynamic / `ANY TABLE` source into a fixed DDIC table. Loop row-wise into `DATA l_row LIKE LINE OF tgt` |
| `UC_OBJECTS_NOT_CONVERTIBLE` | A bad decouple: `TYPE mbew-bwtty` → `TYPE bwtty` resolved to STRING. **A same-named data element is not guaranteed** — only decouple when the note removed the field *and* the bare data element exists |
| `DBSQL_STMNT_TOO_LARGE` | `WHERE f IN r_range` with tens of thousands of EQ lines. Use a guarded `FOR ALL ENTRIES` on a de-duplicated driver |
| `CX_SY_DYN_CALL_PARAM_MISSING` | Wrong parameter name in a dynamic `CALL FUNCTION` — these are not syntax-checked |
| RSDBGENA *"Error generating selection screen 1000"* | Fixed `SELECTION-SCREEN COMMENT 60(nn)` on the same line as a now-40-char MATNR parameter → `VISIBLE LENGTH 18`, or its own BEGIN/END OF LINE. Surfaces only on full regeneration |
| `Field "|" is unknown` at a `PERFORM … USING |…|` line | **A string template is not accepted as a PERFORM actual parameter on OCQ** (15 errors in `ZFI_ACDOCA_JVA_ALIGN`, 03/11/26). Build the text into a `string` variable first and pass the variable. Literals (`'text'`) are fine. `MESSAGE |…|` is fine |
| `Unable to load worksheet` in the status bar, blank screen, on an .xlsx upload through `CL_FDT_XL_SPREADSHEET` | **The class rejects workbooks not written by Excel** — openpyxl output has an absolute worksheet target in `xl/_rels/workbook.xml.rels` and inline strings (OCD, 03/11/26). Generate the package the way Excel does (relative targets, `sharedStrings.xml`; see `ovl/zfi_acdoca_jva_align/test/build_testfile.py`) or have the user open the file in Excel and *Save As* |
| A retype changes **only** the data element after `TYPE`/`LIKE` | `vbtyp_n TYPE vbtyp_n,` → `vbtyp_n TYPE vbtypl,` — never rename the component |
| `The type "STRING" of "…=>GC_X" is not compatible with the type "C(40)" of "IV_ENTITY_TYPE_NAME"` | An IMPORTING parameter typed `C(n)` is passed by reference and takes no STRING variable or constant. Pass a **literal** or a field of the exact type. Gateway's metadata API (`/iwbep/if_mgw_odata_*`: entity type, property, set, structure names) is CHAR; the vocabulary API (`/iwbep/if_mgw_vocan_*`) takes strings. Keep name constants as STRING only for string templates |
| SM30 / any SAP GUI text field shows a name in CAPITALS after Enter | The domain has no lower-case flag. Every free-text domain (names, descriptions) needs **Case-sensitive** (`LOWERCASE = X` in the abapGit DOMA XML) - `ZFI_PCX_CHAR60`, 23/11/26 |
| Filling an SM30 table control from the clipboard (Ctrl+V on the first cell, tab-separated rows) | Works, with three traps (OCD, 23/11/26): checkbox and dropdown columns are **skipped**, so the next value lands one column left; the **last column of every row except the last is dropped** unless each line ends with a tab; an empty value does not clear a cell, a single space does. Set checkboxes and dropdowns afterwards, row by row (the checkbox in the Change Field Contents dialog did not take a mouse click) |
| Need the customer of a P&L line in ACDOCA (OVL, OCD 500) | `KUNNR`, `GKONT` and `GKOAR` are **blank on the income lines** (G/L 230903, all 393 FY26 lines). Take the customer from the document's line with `KOART = 'D'` (join on `RBUKRS / GJAHR / BELNR`) - reproduced the TASA workbook to the cent (`ovl/zfi_tasa_recon`, 23/11/26). The offset account type field is `GKOAR`, not `GKART`. ADT SQL console results leave the remote desktop as text only via right-click → *Copy All Rows As* → CSV |
| `does not contain an interface "/IWBEP/IF_MGW_ODATA_ANNOTATABLE"` / `GET_SCHEMA_NAMESPACE does not have a RETURNING parameter` | Gateway names are cut at 30 characters: the interface is `/IWBEP/IF_MGW_ODATA_ANNOTATABL`. `get_schema_namespace` exports, so it cannot sit in an expression — use the namespace literal (`<SEGW project>_SRV`) instead. Vocabulary simple value: the enum setter is `set_enum_member_by_name`, not `set_enum_member` |
| Every request on the service dies with `MESSAGE_TYPE_X` in `/IWBEP/CL_MGW_MED_MODEL_UTIL`, `build_attrib_by_struc_name`, `x160(/iwbep/cm_mgw_rt)` "structure type … does not exist" | `bind_structure( )` in a model-provider class does **not** check the structure when called; the name is resolved when the model is built, outside any `TRY`. An entity type bound to the SQL view of a CDS view that is not active takes the whole service down (22/10/26, Manage Purchase Orders, ~10 minutes). Check with `cl_abap_structdescr=>describe_by_name` **before** creating the type, and keep the switch-off (comment the enhancement call) ready |

### 4.3 Fiori value help on a custom CDS field — confirmed by test on OCQ, 22/10/26

The PO app case: `ovl/zmm_purchdoc_cds_ext`, *Manage Purchase Orders*, field `zzinsp_typ`.
Every row below was established on the system, not read from documentation.

| Finding | Consequence |
|---|---|
| A `C_…TP` consumption view with `transactionalProcessingDelegated: true` and `BOPF:` actions (`C_PurchaseOrderTP`) | BOPF-based → served by a **SEGW project with referenced data source**, not a RAP service binding. There is no service definition extension route |
| Entity sets of a referenced-data-source SEGW project are **fixed when the project is generated**; the *properties* of the referenced view are read at runtime | Extension fields (`zz*`) show in the app with no regeneration. A new value-help view does **not** enter the service through `@Consumption.valueHelpDefinition`, nor through an association exposed as a navigation in the extension (tested: `_ZzInspTypVH` activated cleanly, service document still without the collection after cache cleanup). **Not tested:** that association plus `@ObjectModel.foreignKey.association: '_ZzInspTypVH'` on the element — the form SAP's own fields carry (`PurchasingGroup` → `_PurchasingGrpValueHelp`, `IncotermsVersion` → `_IncotermsVersion`). The test also ran on the standard service, not the Z one. If a test is wanted it is one object; the SEGW route does not depend on it |
| F4 opens the bare *Define Conditions* dialog with no value list | The VH entity is not in the service document, or a cache is stale. Not a CDS defect. **Fix that worked, 22/10/26:** add the set to SAP's model by enhancement — `ZCL_MM_PO_VH_MPC` (entity type + set bound to the view's SQL view, `sap:text` on the key, `set_value_list` fixed-values, hand-written `Common.ValueList` with InOut / DisplayOnly / Constant parameters, `UI.TextArrangement`), called from an implicit enhancement at the **END** of `DEFINE` in the `_MPC_EXT`; rows served by an implicit enhancement at the **START** of `GET_ENTITYSET` in the `_DPC_EXT` (`SELECT` from the view, `/iwbep/cl_mgw_data_util` filtering / orderby / paging, `copy_data_to_ref`, `RETURN`). Then Load Metadata, `/IWBEP/CACHE_CLEANUP`, `/IWFND/CACHE_CLEANUP`, `/UI2/INVALIDATE_CLIENT_CACHES`. Pattern in `ovl/zmm_purchdoc_cds_ext/`. The alternative, a real Z SEGW project by redefinition plus app repoint, was not needed; a hub alias of the standard service (`ZMM_PUR_PO_MAINT_V2_SRV`) has nothing to add to |
| Value-help sets already in `MM_PUR_PO_MAINT_V2_SRV`: plant, supplier, customer, business user, cost centre, WBS, country, region, material group, currency, unit, G/L account, profit centre … | A custom field whose values are one of these gets its F4 from `@Consumption.valueHelpDefinition` alone, no exposure work. Full list: `ovl/zmm_purchdoc_cds_ext/original/MM_PUR_PO_MAINT_V2_SRV_entity_sets_2026-10-22.txt` |
| Only 12 of 84 extension elements visible in the app | An element without `@UI.identification` (`@UI.lineItem` for the list) reaches `$metadata` but no section. `@UI.facet` is entity-level: an `extend view` cannot add it, and a DDLX needs `@Metadata.allowExtensions: true` on the base view |
| `@ObjectModel.resultSet.sizeCategory: #XS` on the VH view | Fiori renders a dropdown instead of the value help dialog. Drop the line for a dialog |
| Reading `$metadata` after the MPC enhancement (23/10/26): one `ZVT_`/`ZVH_` set missing **together with its entity type** while the sibling sets are present | The block's pre-check (`structure_exists`) returned false — the view behind it is not active (SE11 has no SQL view of that name). Not a cache, not the DPC, not the annotation code. A set that is present but whose F4 shows no rows is the DPC's. Check the entity type first; it is created before anything in the block can raise |

Order of work for any further F4 on a custom field, **before** any CDS is written:

1. Which service does the app call? `manifest.json` → `sap.app.dataSources.mainService.uri`,
   then `/IWFND/MAINT_SERVICE` on that name and read the **External Service Name** column. A
   Z technical name over a standard external name is an alias: SEGW shows no Z project, and
   the entity sets are the standard project's. A standard app name on the tile proves
   nothing, and neither does a Z service name.
2. Is the VH target already an entity set of *that* service? Service document first, then
   `$metadata` for `Common.ValueList` / `CollectionPath` on the element. Present → annotation
   only. Absent → SEGW exposure first, in the Z project, never the standard one.
3. Fixed-value domain → check `$metadata` for `sap:value-list="fixed-values"` on the element
   first (not yet verified on OCQ); otherwise one `DD07T` view per domain (`ZI_DOM_FIXVAL_VH`
   is the pattern). Check table or Z table → one view each (`ZI_NAT_PROC_VH` is the pattern).
4. After every reactivation: `/IWBEP/CACHE_CLEANUP`, `/IWFND/CACHE_CLEANUP`,
   `/UI2/INVALIDATE_CLIENT_CACHES`, then `$metadata` — before the UI is judged.

---

## 5. Mistakes already made. Each one is now a rule.

Sourced from the `ISSUES.md` logs. The rule in bold is the thing to carry forward.

**M-01 — Built on a stale base, twice.** (03/09/26, 15/09/26 · `kpmg/zpp_forecast_v2`)
A session forked from a commit that predated an unmerged branch, so every file edited
started from a version missing the real XLSX upload, legacy fallback, month-name headings,
MTS/MTO, Net Weight, Price and CSV templates. The ZIP built from it **overwrote all of
that in the system**. Recovered from git; nothing was lost, but the whole CR was rebuilt.
It happened a second time on 15/09 — 28 commits sat unmerged on a branch and the build
failed activation with `Unknown column name "BUS_FCST_ADD"`.
→ **`git log --all -- <path>` before trusting `main`, and ask for the SE80 download.**

**M-02 — Gave a DDIC instruction off the wrong file.** Following M-01, the advice was to
add `BUS_FCST_ADD` back to `ZPPT_FCST_QT` in SE11. The table was right; the source file was
wrong. The advice was withdrawn.
→ **Before telling Arnav to change DDIC to match code, prove which source is running.**

**M-03 — Contradicted Arnav from a stale copy.** Claimed `PRICE` did not exist; it did, on
the correct branch. Also called the CSV download a regression; it was deliberate.
→ **Arnav's report of what is on his screen outranks the repo copy. Reconcile, don't
overrule.**

**M-04 — abapGit `PROGDIR` element order.** Three `.prog.xml` files listed `SUBC` before
`VARCL`. abapGit deserialises with `CALL TRANSFORMATION id`, which walks the target
structure component by component, so `SUBC` never reached the program directory and SE38
reported *"REPORT/PROGRAM statement is missing, or the program type is INCLUDE"*. The shape
had been copied from `ovl/ztest_t001`, which was advertised as the working pilot and
carried the same defect unnoticed.
→ **Order is `NAME, VARCL, SUBC, FIXPT, UCCHECK` (components 5, 11, 23, 30 of
`zif_abapgit_sap_report=>ty_progdir`); `TPOOL` items are `ID, KEY, ENTRY, LENGTH`. Check
hand-written XML against the real structure order. Never copy a shape on the assumption it
imported.**

**M-05 — Changed a FORM signature, updated only some call sites.** `CV_ADD` was dropped
from `FORM final_qty`; the two quarterly `PERFORM`s were updated, the two monthly ones were
not. *"Different number of parameters in FORM and PERFORM"*. The compiler stops at the
first, so only one error showed.
→ **After any FORM signature change, sweep every `PERFORM` against its `FORM` (quote-aware,
so literals with spaces are not miscounted). 0 mismatches before delivery.**

**M-06 — Pasted one include's content into another.** *"A FORM already exists with the name
BDC_DYNPRO"*, reported against `MZAAIMPF01` line 26.
→ **That message names the *other*, earlier definition — include order puts `I01` before
`F01`. The error is not necessarily in the include the message names.**

**M-07 — Assumed a screen's implicit work carries over to a BAPI.** Replacing BDC with
`BAPI_ASSET_*`, every row failed `Asset 104008114 0 not in company code OVL`: the program
strips leading zeros for display, and the *screen field* used to re-pad them through its
ALPHA conversion exit. A BAPI performs no conversion. The currency field was the same
story, and so was depreciation-area derivation — `ABAAL` scopes areas from configuration,
the BAPI applies the amount to every area and drives 20/30/31/40 negative.
→ **Anything the old code relied on a screen to do — conversion exits, defaulting,
derivation — must be done explicitly once the screen is gone. A BDC→BAPI swap is never
like-for-like; enumerate what the screen was doing first.**

**M-08 — Double-counted BAPI messages.** Appended both `RETURN` and `RETURN_ALL`; every
asset appeared twice in the run log.
→ **`RETURN_ALL` already contains what `RETURN` repeats. Use `RETURN_ALL` when filled, fall
back to `RETURN` only when it is not.**

**M-09 — Silent data corruption from a left-aligned string template.** `do_history` built
the field name as `\|M{ lv_i WIDTH = 2 PAD = '0' }\|`, giving `M10`, `M20`…`M90`. Months 2–9
were lost, month 1 landed in January's column. A file with one month filled summed to zero
and was refused; a file with all twelve was **accepted and stored wrong**. Every legacy
history row loaded before the fix is wrong or missing.
→ **`ALIGN = RIGHT`. And when `ASSIGN COMPONENT` / `READ TABLE` can fail silently, check
`sy-subrc` and make the failure loud.**

**M-10 — Long lines wrapped on paste.** SE38 wraps at paste time; the tail becomes a bogus
statement reported at an innocent-looking line. `ZMM_RM07MLBD` already carries five lines
over 120 characters, so a whole-file paste of it is unsafe.
→ **≤120 characters. Where the running program already has long lines, deliver a
unit/block paste sheet naming each FORM and the line above the insertion, not the whole
file.** (`kpmg/zmm_rm07mlbd/ZMM_RM07MLBD_units.abap` is the pattern.)

**M-11 — A comment stripper ate a continuation line.** A continuation line starting with
`*` was treated as a comment and dropped from the paste copy.
→ **A full-line comment needs `*` in column 1. Any tool that strips comments must use the
column-1 rule, must `rstrip()` before `endswith('.')`, and any literal-masking helper must
be length-preserving.**

**M-12 — An ATC "fix" that made things worse.** Closing a NOORDER finding by rewriting
`SELECT SINGLE` as `SELECT … UP TO 1 ROWS … ORDER BY PRIMARY KEY.` + `ENDSELECT.` traded
one finding for two: it created a `SELECT…ENDSELECT` loop (itself a finding — 13 added) and
the `ORDER BY PRIMARY KEY` is invalid on a field list (26 sites). The same batch also added
2 unguarded `FOR ALL ENTRIES`.
→ **`SELECT SINGLE … ORDER BY PRIMARY KEY.` — no ENDSELECT, no rewrite — closes NOORDER
without either side effect. Syntax-check one instance on this release before applying a
pattern to 26 sites.**

**M-13 — Checked the wrong field's data element.** The batch-key truncation hypothesis for
`ZBNK_APP2` rested on `BNK_COM_BTCH_NO` (NUMC 10) — which is the data element on
`ty_final-batch_no`, **not** on `ZFI_BATCH_SIGN-BATCH_NO`, which is what the variable
actually inherits. Two SE16 checks and a reading of the code disproved it.
→ **Trace the type to the declaration that the variable actually inherits. And disproving a
hypothesis is worth writing down — record the checks that killed it.**

**M-14 — Promised a hand-written abapGit ZIP would import.** `kpmg/zfi_tds_cl34/` is
screen-free with a complete `src/` + `.abapgit.xml` + ZIP; four import attempts all
short-dumped `XML_FORMAT_ERROR` / `CX_XSLT_FORMAT_ERROR` in `FROM_XML`. It shipped by
paste. Ruled out and not worth redoing: well-formedness, UTF-8/no-BOM/LF,
`package.devc.xml`, `TPOOL` items carrying a `KEY`, `PROGDIR` element order.
→ **Never promise a hand-written ZIP will import. Generate it by serialising from a system
that has abapGit, or plan on paste from the start. `ovl/ztest_t001` has never imported
successfully — do not cite it as proof.**

**M-15 — Applied one client's disposition to another.** Cipla-labelled ATC dispositions
(`J_1IMOCUST`→`KNA1`, `VAKEY`→`VAKEY_LONG`, the KALKS P1 pseudo) are **not** OVL rules. The
KB in `ovl/atc/kb/` mixes cipla, Coca-Cola-CCEJ and ONGC and contradicts itself in places.
→ **Read the slice, never quote the KB as OVL policy. HR/EHS/HSE findings were out of scope
on OVL specifically — confirm scope rather than assuming everything is in scope.**

**M-16 — Matched a code pattern and assumed it was flagged.** Of 11 BDC calls in one
folder, only 3 were on the worklist.
→ **Cross-check the worklist by object name before rewriting anything.**

**M-17 — Applied a change to the modes the request happened to name.** The FERT/HAWA
material-type restriction was built for quarterly and monthly "as the request was headed",
and annual was left unfiltered.
→ **When a change is a data-scope rule rather than a display tweak, check every mode/branch
and say which ones it was applied to.**

**M-18 — Missed that the running release takes a different code path.** `ZMM_RM07MLBD`
amounts came out blank on HANA: the BAdI `RM07MLBD_DBSYS_OPT` sets `gv_newdb = 'X'`, stocks
come from `FORM new_db_run`, and the whole classic aggregation block is skipped. The donor
program (`ZRM07MLBD`, copied from the current standard) forces `gv_newdb = abap_false`, so
it never hit this.
→ **On a Z copy of a standard program, check for a HANA / BAdI / optimisation branch that
bypasses the code you are changing — a port that works in the donor can be dead in the
target.**

**M-19 — A run-level flag treated as batch-level.** `ZFI_PAYM_FILE` is keyed per run
(`LAUFD`+`LAUFI`), `REGUT` is per batch. Every `READ TABLE` dropped the batch component, so
one approval marked the whole run sent and made the other batches unreachable. Origin: the
ECC→S/4 BCM→REGUT port, where one-batch-per-run used to hold.
→ **After an ECC→S/4 port, re-check every "there is only one of these" assumption. Someone
had already patched the same collision in `ZFI_BATCH_SIGN` and nobody patched it here.**

**M-20 — Wrote a file outside the repo.** `sync: nothing new to commit` means the file went
to a scratchpad, not that the sync failed.
→ See §2.3. Ask for and give paths from the repo root.

**M-21 — Reported a parameter problem as a code problem.** The failing impairment run used
posting date 31.03.2026 with asset value date 12.08.2026 and period 3 — different fiscal
years on an Apr–Mar variant, and 31.03 is period 12, not 3. It would have been rejected
independently of the bug being fixed.
→ **Sanity-check the input values against the fiscal calendar before attributing a failure
to the code.**

**M-22 — Diagnosed a Fiori F4 against the wrong service.** (22/10/26 ·
`ovl/zmm_purchdoc_cds_ext`) The Gateway Client test ran on standard `MM_PUR_PO_MAINT_V2_SRV`,
found no `ZI_DOM_FIXVAL_VH` collection, and the day went into "the standard project is
closed": an association test, the BOPF/SEGW-versus-RAP analysis, three redefinition routes.
Then came "the tiles run on a Z service", and the plan shrank to one step in "the existing
Z project". The `/IWFND/MAINT_SERVICE` screenshot the same evening showed
`ZMM_PUR_PO_MAINT_V2_SRV` with *External Service Name* `MM_PUR_PO_MAINT_V2_SRV`: a hub alias
of the standard service, no Z project at all. The standard-service test had been the right
test; the second turn was the wrong one, taken on a service name alone.
→ **First question on any Fiori/OData symptom: which service does the app call, and what
is it? `manifest.json` → `sap.app.dataSources.mainService.uri`, then `/IWFND/MAINT_SERVICE`
and the External Service Name column, then SEGW for the project. A name proves nothing in
either direction.**

**M-23 — Abandoned a method on an undiagnosed symptom.** The single generic `DD07T` value
help (one view for every fixed-value domain, `additionalBinding` / `localConstant` per
element) was dropped and the view hard-restricted to `ZINSP_TYP` because F4 opened the bare
*Define Conditions* dialog. The dialog had nothing to do with the annotation: the view was
not an entity set of the service, so no form of the annotation could have reached the UI.
The one-view-per-domain fallback is now on the system, and `localConstant` was never proven
either way on this release.
→ **"Define Conditions" with no value list means exposure or cache, never CDS. Read the
service document and `$metadata` before changing a line of CDS. Keep "annotation rejected
at activation" (a §4.1 row) apart from "annotation not reaching the UI" (§4.3).**

**M-24 — A delivered-but-not-pasted change was dropped by the next hand edit.** The 19/10
`@UI.identification` 230–260 change on `ZC_PURCHASEORDERTP_EXT` was delivered. The copy
pasted on 21/10 still lacked it; on 22/10 the value-help annotation was inserted by hand in
ADT, so the system now carries the 22/10 change without the 19/10 one. Two deliveries, one
object, only the later one active — and the repo root file is the only place both exist.
→ **When a second fix lands on an object whose earlier fix is not yet active, say so in one
line of the delivery ("this file also carries X, which is not in the system yet"), and diff
the next system copy against the repo root file before anything else. Every hand edit in
ADT re-opens the drift of §2.1.**

**M-26 — Took a productive Fiori app down with a value-help block whose view was not active.**
(22/10/26 · `ovl/zmm_purchdoc_cds_ext`) Class v9 bound four new entity types to SQL views, two of
which were not pasted yet and one never activated. `bind_structure` accepted the names; the model
build dumped on the first of them, and every request on the PO service answered 500 until the
enhancement call was commented out. The `TRY` around the block caught nothing, because nothing
was raised where the code ran.
→ **A model-provider enhancement is live for every user of the service the moment it is active.
Never bind to a structure you have not checked exists, never ship blocks for views that are not
active yet, and know the one-line switch-off before pasting. A `TRY` proves nothing about what
the framework does later with what you built.**

**M-25 — Over-claimed a negative test.** The association test was logged as "exposed
exactly like `_IncotermsVersion`" and the route marked closed. `IncotermsVersion` gets its
value list from `@ObjectModel.foreignKey.association: '_IncotermsVersion'` on the element;
the test put the association in the extension and exposed it, but never set
`@ObjectModel.foreignKey.association: '_ZzInspTypVH'` on `zzinsp_typ`. It also ran on the
standard service. Arnav caught it: "we did not use this annotation".
→ **A negative test rules out only the exact variant that was run. Before writing "ruled
out", list every annotation and object the reference mechanism uses and tick each one
against what was actually pasted. Record the variants that remain untested by name.**

**M-27 — Asked for `$metadata` and got it pasted into chat.** (23/10/26 · `ovl/zmm_purchdoc_cds_ext`)
The reply asked Arnav to "search the same `$metadata` for `ZI_NAT_PROC_VH`". He pasted the whole
document, 2 MB, and the session ended on `Prompt is too long` before a line of it was read; the
finding had to be dug out of the transcript by a new session. His own answer was in the last ten
characters of the paste.
→ **Never ask for a `$metadata`, a service document, a dump or a log in chat. Ask for the yes/no
of a Ctrl+F on a named string, a screenshot of the hit, or the file saved under `incoming/` and
committed. When a paste cannot be avoided, name the exact lines wanted.**

**M-28 — Trusted a message where-used list as complete.** (21-23/10/26 · `kpmg/zfi_fb70_cm_apprv`)
SE91 where-used of `FDC_POSTING_001` 092 showed one method, `IS_DOC_VALID_FOR_NEW_WORKFLOW`, and
an enhancement there was built and activated twice. The Verify app's 092 came from a second,
identical check in `CL_FAC_FINANCIALS_POST_DPC_EXT->ACCDOC_FUNC_PARKD_DOC_READ_UPD`; an external
breakpoint in the first method never stopped. Two activation cycles lost.
→ **A where-used list is a lead, not proof. Before enhancing the place a message is raised,
prove the path: external breakpoint on that method for the real user, or the call stack of a
message breakpoint. No stop = wrong place, whatever the where-used says.**
Confirmed 23/10/26: where-used of `CL_FDC_ACCDOC_PARK_ACCESS=>CO_ALLOWED_ACCT_TY_FOR_PARKING`
on the KPMG system lists one hit, yet the debugger showed it in two more methods
(`ACCDOC_FUNC_PARKD_DOC_READ_UPD`, `ACCDOC_HEADER_READ_DOCUMENT`). The where-used index for SAP
standard code there is incomplete. For a full-text search over standard code use
`RS_ABAP_SOURCE_SCAN` (SE38), which reads the source itself.

**M-29 - Recommended a control run of a transaction that writes.** (10/11/26 · `ovl/per_barrel_agenda`)
To see what ZFI_PL fetches, the reply proposed running Profitability Analysis for CL1202 "in dev
only". That function does `MODIFY zfi_agenda` + `COMMIT WORK` for every output line as soon as the
list is displayed - no save button. The run was made in production: finance's saved rows for the
project were replaced, the previous-year column was lost, and the only copy of the old values is
the SE16 paste filed that morning. The tables pasted all session had been production data; that
was never asked.
→ **Before proposing any test run, read whether the transaction writes. If it does, say so in the
first line, ask which system the session's data comes from, and offer a read-only route (SE16N,
a display list) instead. "In dev only" buried in a paragraph is not a safeguard. Take an SE16
before-image of the target table as a file first, every time.**

**M-30 - Shipped a view whose one unproven construct was only flagged, not resolved.** (10/11/26 · `ovl/per_barrel_agenda`)
`ZI_PBA_LINE` cast the DF34_DEC columns of `ZFI_AGENDA` to DEC and carried an ASSUMPTION line
saying the cast was untested. Checked properly only when Arnav asked for all views with no
correction rounds: older releases do not allow any cast on that type in a CDS view. The object
would have failed its first activation.
→ **Read the DDIC type of every column before writing CDS on a Z table. An assumption that can
stop activation is resolved before delivery - by documentation, a proven precedent in the repo
or a different construct - not written into the header and shipped. If it cannot be resolved,
say so and build around it.**

**M-31 - Gave a preview's temporary query name as the published query.** (12/11/26 · `ovl/per_barrel_agenda`)
The header of a query export read `2CZZ9_NKE76O91E4N5`; it went into the tile's target URL and
the launchpad answered `Query ... is unknown`. The export had been made from the *Preview* of
Custom Analytical Queries, which runs a temporary `ZZ9_<random>` copy - a new name per preview.
→ **A `2CZZ9_...` query name is a preview, never the published query. For a tile, Analysis for
Office or a target mapping use the published one: `2C` + the `sqlViewName` of the `ZZ1_...`
view (bank reval: `2CZZ1_BZHO1M6TDK65`). Two exports with different `ZZ9_` names are one query
previewed twice, not two queries.**

**M-32 - `type` pasted a stale clipboard into a mail draft.** (01/12/26 · desktop control, bank reval reply)
The computer-use `type` action reports "Typed (via clipboard)", but without the clipboard-write grant it
only presses paste: whatever was copied last goes in. A URL copied inside the remote desktop landed in an
Outlook reply (the remote clipboard is shared with the laptop), and earlier the same thing left a file-name
box empty.
→ **Ask for clipboard write in the first `request_access`, look at the field after the first `type`, and
inside the remote desktop type with single `key` actions. A copy made there replaces the laptop's clipboard.**

**M-33 - Put a tile in a catalog and group, but OCD shows tiles through spaces and pages.** (01/12/26 ·
`ovl/zfi_tasa_recon`, `ovl/zfi_sub_loan_sched`)
The Launchpad Designer group "Bank Reports" looked like the place the Bank Revaluation tile is shown. It is
not: users see it on page `Z_FI_S_GR` (space "BANK REPORT", Manage Launchpad Pages), created by SAP_GRC3 on
their request OCDK920462. A tile in catalog + group only is reachable from the App Finder.
→ **For a new tile on OCD, open the launchpad home first and see where the model tile is shown. Catalog
`ZZ1_BANKREVAL_REPORT` is ours to edit (client 500, no transport prompt); the `Z_*` pages are SAP_GRC3's -
ask before editing one.**

---

## 6. Shipping — what can and cannot go back through abapGit

**ZIP works for:** reports, classes, DDIC (domains, data elements, tables, structures),
message classes, CDS/RAP source, and text pools (TPOOL — the real saving; ~107 lines of
text symbols and selection texts per program that would otherwise be typed by hand).

**PASTE-ONLY, always:** module pools and anything needing an SE51 screen or SE41 status;
modifications to standard SAP objects; Z copies of standard programs (they include SAP
standard includes under standard names, which a serialised pull would put at risk); BAdI
method bodies inside an existing implementation; SE54 event routines; and patch sheets that
are fragments rather than whole objects.

**Never serialised by abapGit, in any case:** SE51 screens, SE41 GUI status, SE54
maintenance views/TMG, SNRO number ranges, SU21 auth objects, SCDO change documents.

**In this repo:**

| Path | Ships as |
|---|---|
| `kpmg/zpp_forecast_v2/` | ZIP — screen-free **by design**; adding `CALL SCREEN` or `cl_gui_custom_container` reverts it to paste-only |
| `kpmg/zpp_forecast_paints/` | ZIP — **imported in DEV on 19/10/26**, the first hand-written abapGit ZIP that pulled on this landscape. Its `src/` XML shapes (DOMA, DTEL, TABL, CLAS, PROG with PROGDIR `NAME, VARCL, SUBC, FIXPT, UCCHECK`, DEVC) are the proven ones to copy |
| `kpmg/abapgit_pilot/`, `kpmg/zmm_po_budget/` (DDIC + message class) | ZIP |
| `ovl/ztest_t001/` | pilot — **never actually imported successfully** |
| `ovl/zfi_bank_reval/` | ZIP `ZFI_BANK_REVAL.zip` **pulled 28/10/26** on OCD (package `SUPPORT_OCD`): DOMA, DTEL, TABL and the **first two DDLS** through abapGit on this landscape all deserialised — the DDLS shape `DDLNAME, DDLANGUAGE, DDTEXT, SOURCE_TYPE = V` is proven. The pull stopped on a CDS activation error (FLTP literal, §4.1), fixed by ADT paste |
| `ovl/zfi_tr_bankacct/` | ZIP `ZFI_TR_BANKACCT.zip` built 03/11/26 (DEVC, 3 DOMA, 7 DTEL, TABL, 2 DDLS — basic view + CAQ cube) from the same shapes as `zfi_bank_reval` (values blanked and diffed, element for element). **Not yet imported.** Foreign keys deliberately left out of the XML — SE11 step after import; the cube's key-user release (ADT, C1) is manual too |
| `ovl/zfi_jib_status/` | ZIP `ZFI_JIB_STATUS.zip` built 03/11/26: 4 DDLS only, into existing package `ZFI_OTH`, so no DEVC file (no DDIC on purpose — the treasury import created both DDLS and not the table). DDLS shape = the one that pulled on 28/10 and 03/11. **Not yet imported.** Cube key-user release (ADT, C1) manual |
| `ovl/zgr_fsitem_remap/` | ZIP `ZGR_FSITEM_REMAP.zip` built 06/11/26 (2 DOMA, 3 DTEL, TABL, DDLS cube on `I_MatrixConsolidationReportC`; **no DEVC**, package chosen at import) from the bank reval / forecast-paints shapes. **Not yet imported.** TMG and C1 release manual |
| `ovl/per_barrel_agenda/` | hybrid, built 10/11/26: table function `ZI_PBA_AGENDA_TF` and AMDP class `ZCL_PBA_AGENDA_TF` by ADT paste first (a view on a table function will not activate before its class, and abapGit activates DDLS before CLAS), then ZIP `ZFI_PBA.zip` with 2 DDLS in the JIB shape. Package without an existing offline repo. **All four created by paste in ADT and active, 10/11/26; the ZIP was not used.** C1 release manual |
| `ovl/zfi_sub_loan_sched/` | **All built in OCD 500 by ADT on 23/11/26, TR OCDK920552, package `ZFI_OTH`** - ZIPs in the folder not used and stale. DDIC by ADT wizards, TF → class → cube by paste, SE54 FG `ZFI_SLDI`, C1 release, three CAQ queries published (`2CZZ1_200HYYH5R7ZM` loan, `2CZZ1_14IFEG0E06GT` interest, `2CZZ1_GZ22O2H113GC` deemed). SM30 entries are client data, not on the TR |
| `ovl/zfi_tasa_recon/` | **Built in OCD 500 on 24/11/26, TR OCDK920558, new package `ZFI_TASA`.** DDIC by ADT wizards (`ZFI_TASA_DDIC.zip` built, not used), 6 classic CDS views by ADT paste, both cubes C1, three CAQ queries published (`2CZZ1_MV4AETHIWQTD` income, `2CZZ1_ZAS7W42BS1ZW` balance, `2CZZ1_5FJ6YJM19FAS` aging). SE54 FG `ZFI_TASA` + 58 SM30 entries done; income, balance, aging tie to the workbook. Tile created 01/12/26 in catalog and group `ZZ1_BANKREVAL_REPORT`, tested; not yet on page `Z_FI_S_GR` |
| `ovl/capex_provisional/` | ZIP `ZFI_PCX.zip` built 20/11/26 (10 DOMA, 27 DTEL, 6 TABL, 3 PROG with TPOOL; no DEVC, no lock object, no message class). Screen-free: editable `CL_GUI_ALV_GRID` on `DEFAULT_SCREEN`, Save in the grid toolbar. **Imported and active on OCD 500, 23/11/26, new package `ZFI_PCX`, TR OCDK920554** - the first PROG + TPOOL and fixed-value domains (`DD07V_TAB`) through abapGit on OCD. Program changes after the import went in by ADT paste. SE54 FG `ZFI_PCX`, SE93 `ZFI_PCX01/02/03` by hand. **Still unproven:** the editable grid at runtime (no `ZFI_PCX` authorisation yet) |
| `kpmg/zfi_tds_cl34/` | complete ZIP that **failed four imports**; shipped by paste |
| `kpmg/zmm_po_budget/` overall | hybrid — DDIC + message class by ZIP; BAdI insert, SE54 event, screen module, TMG, SE93 by hand |
| `kpmg/zmb5b/`, `kpmg/zmmims/`, `kpmg/zmm_me35k_release/`, `kpmg/zsd_scheme/`, `kpmg/zpp_forecast/`, `kpmg/zmm_po_budget_deferred/` | paste-only |

Re-zip from `src/` rather than trusting an existing archive, and check the object names do
not already exist in the target before importing. For the ATC batch the route is different
and safer: **export the package to ZIP with abapGit standalone → overlay our `.prog.abap`
files → re-import → review the diff → pull.** The export already carries correct metadata
and only source is ever replaced. Keep the untouched export ZIP — it is the rollback.

**Always manual, never automated:** transport release; anything touching QA or production;
sending mail; ATC exemption requests; object deletion.

---

## 7. Repository layout — where things go

```
<client>/<object>/ISSUES.md     running log: date | issue | root cause | files | commit | TR
<client>/<object>/NOTES.md      what it is, how it ships, gotchas, dependencies
<client>/<object>/original/     the SE80 download exactly as supplied — written once, never edited
<client>/<object>/src/          corrected source, for abapGit objects
<client>/<object>/<NAME>.abap   corrected source, for paste-only objects
<client>/<object>/docs/         BRD / FSD / TS, object lists, screen layouts
<client>/<object>/drafts/       baselines, SE38 print listings, superseded deltas
incoming/                       drop folder for fresh SE80 downloads awaiting triage
```

Clients: `kpmg/`, `ovl/`, `gail/`, `mwc/`, `rws/`, `pal/`. Give paths from the repo root in
chat so they stay clickable.

- File a supplied download with `./scripts/save-original.sh <client/object> <file>`. It
  never overwrites: a later differing download is kept beside the baseline as
  `<NAME>.<YYYY-MM-DD>.abap` with the drift printed.
- **Original and corrected are both kept, in different places.** `original/` is the
  as-supplied baseline. The corrected object is overwritten by each new fix — git history
  holds every earlier version (`git log -p -- <path>`).
- SE38 *print listings* (`drafts/*.TXT`) are not compilable source — tokens run together
  and page headers are embedded. Baseline record only; reconstructed copies go in
  `drafts/parsed/`.
- Never assume `<object>/src/` exists. Check.

---

## 8. Longer-form references, and when to read them

| File | Read it when |
|---|---|
| `CLAUDE.md` | Always — it loads automatically and is the rulebook |
| This file | Before CDS/RAP, before shipping, before repeating anything |
| `ovl/atc/ATC_HANDOVER.md` | Before **any** ATC work — 31 rules with the failure behind each, finding routing, verified table→CDS and DB-write→API maps, note dispositions, state of the 51-object OVL batch |
| `ovl/atc/kb/*` | Only for a mapping the handover does not spell out. Third-party, mixed-client, self-contradicting. Read named line ranges — reading whole blows the token cap |
| `COPILOT_CONTEXT_HANDOFF.md` | For the reusable ABAP pattern library (§6), object-header and program skeletons (§8.2–8.6), the TS document template (§8.7), project history (§5). **§4.1 is superseded by §4 of this file.** Its Copilot-specific parts (§8.9, §9) do not apply |
| `ovl/atc/AUDIT-2026-08-23.md` | The rule audit of the 51 corrected objects — 433 findings, 46 expected activation failures |
| `ovl/zmm_purchdoc_cds_ext/NOTES.md` | Before any custom field or F4 on the purchasing documents (PO / PR / contract): the five-level view chain per document, the two value-help view patterns, the SEGW Z-redefinition + BAS repoint route, the entity sets the PO service already has |
| `README.md` | Repo layout and the sync/save-original scripts |
| `INBOX.md` | Current work queue (rebuilt by `/triage`) |

Skills: `/triage` mail → ranked queue · `/fix-issue` issue → corrected object · `/ship-fix`
approved fix → commit + package · `/from-fs` FS → new object · `/atc-fix` ATC findings ·
`/status` where everything stands · `/solve` program in `~/Downloads` → fix → draft reply ·
`/sync` commit, pull, push.

---

## 9. Answering and writing

- Be concise. No preamble, no restating the question, no essay of options he didn't ask for.
  If there is a decision, recommend one.
- Don't guess field, table or CDS element names. A wrong name costs an activation cycle; if
  a mapping isn't confirmed, say so.
- Mail drafts to functional consultants and client leads: 3–6 lines, professional, no
  flourish. Sign off exactly:

```
Thanks & Regards,
Arnav Johri | Associate Consultant | Diligent Global
```

  Drafting is fine; **sending stays manual.**

---

## 10. Definition of done — check before handing over an object

1. Complete code, first line to last. Before/after line count stated.
2. Every §4 release constraint pre-applied (if the release is unknown, assume they all do).
3. Old code commented with `*`, not deleted; `*BOC/*EOC By <author> on DD/MM/YY` with the
   correct author tag for the client; no double-wrapping; new code below the original.
4. Strict Open SQL; clause order right; `IS NOT INITIAL` before every `FOR ALL ENTRIES`; no
   `SELECT` in a `LOOP` where FAE or a join would do; `SORT` outside the loop for every
   `DELETE ADJACENT DUPLICATES`.
5. SELECT field list re-checked against its `TYPES` **by position**.
6. Every `PERFORM` checked against its `FORM` signature.
7. Block balance on active lines only: `IF==ENDIF`, `LOOP==ENDLOOP`, `FORM==ENDFORM`,
   `CASE==ENDCASE`, `TRY==ENDTRY`, `SELECT(non-single) >= ENDSELECT`, markers `BOC==EOC`.
8. No line over 120 characters.
9. No hardcoded clients, dates or company codes unless the FS says so.
10. Error path: message to the user, no short dump, no silent skip.
11. Selection texts and column headings are readable words.
12. Assumptions in the code as `" ASSUMPTION: …` and repeated in the reply.
13. What was deliberately **not** touched, and why, stated explicitly.
14. Object named, so Arnav knows what to create in ADT. Then stop.
15. `./scripts/sync.sh "<what changed>"` run, on `main`, commit hash and path reported.
16. For a CDS object meant for a Fiori app: the service the app calls named from its
    `manifest.json`, and whether that service already exposes every value-help target as an
    entity set stated (§4.3). If it does not, the SEGW step is part of the delivery.
