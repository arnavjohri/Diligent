# Technical Specification (TS) — Group Reporting Data Release: Venture (VNAME) CDS View Extensions

| | |
|---|---|
| **Client** | ONGC Videsh (OVL) — assumed when the work was filed; not confirmed |
| **Project** | ECC to S/4HANA |
| **Module** | FI — Group Reporting (data release ACDOCA to ACDOCU) |
| **Objects** | `ZX_JOURNALENTRYITEMVNAME`, `ZX_CNSLDTNINTEGRPTDFINVNAME` (CDS view extensions) |
| **Object type** | DDLS — `extend view` on SAP standard CDS views |
| **Reference** | SAP OSS incident replies (incident number not recorded); SAP deck "Integration with Group Reporting Preparation Ledger", slides 102–108 and page 110 |
| **Repo path** | `ovl/gr_venture_release/` |
| **Transport** | Not recorded |
| **Author** | Arnav Johri |
| **Work done** | 05.10.2026 |
| **TS date / version** | 23.11.2026 / 1.0 |
| **Status** | Both extensions built. Functional mapping and re-release not confirmed. SAP's review comment answered, reply from SAP awaited |

## 1. Purpose

After the Group Reporting data release, the Venture (joint venture) value posted in the
journal entry was blank in the ACDOCU custom field. This document records the two CDS view
extensions built so that the Venture value can be offered in the data release field mapping,
the functional steps that depend on them, and what is still open.

## 2. Background and root cause

SAP's OSS reply gave the root cause: a custom field had been created in ACDOCU, but no field
mapping was defined for it in the Data Release Task, so the release wrote it blank.

The mapping value help offers only eight standard ACDOCA fields for direct selection:
`ANKL`, `CBTTYPE`, `CLOSINGSTEP`, `RSRCE`, `BLART`, `ANLGR`, `RLDNR` and `SLALITTYPE`.
`VNAME` is not among them, so a mapping row could not be created without further work.

Two Venture fields exist on the accounting side, and the business asked for both:

| Field | Origin | State before this work |
|---|---|---|
| `ZZ1_VNAME_COB` | Custom field created with the Custom Fields app, business context "Accounting: Coding Block" | Already on `E_JournalEntryItem` through the generated append `ZZ1_DDHSAVE6EJDWDYO7JBVZNYNUNQ`; not on the Group Reporting source view |
| `VNAME` | Standard ACDOCA field (Joint Venture) | On neither view |

## 3. Solution approach

The SAP deck describes three routes. The route was chosen by elimination.

| Route (deck) | What it needs | Outcome |
|---|---|---|
| Value help, slide 103 | Field is one of the eight standard fields | Not applicable: `VNAME` is not listed |
| Custom Fields app, slide 107 (cases 4 and 5) | Enable "GR Realtime Reported Data - TAI" on the field's "UIs and Reports" tab | Not available: the option does not exist in the Custom Fields app on this system |
| CDS view extensions in ADT, slides 104–105 (case 3, on-premise only) | Extensions on `E_JournalEntryItem` and `I_CnsldtnIntegRptdFinData`, an ACDOCU custom field, and a mapping row | **Chosen** |

The business scenario "Accounting: Coding Block to Consolidation Journal Entry" was
deliberately **not** enabled. It generates a second ACDOCU field and maps it automatically,
which would leave two Venture fields in ACDOCU.

## 4. Objects

| Object | Type | New / changed | Description |
|---|---|---|---|
| `ZX_JOURNALENTRYITEMVNAME` | CDS view extension | New | Exposes ACDOCA-VNAME on `E_JournalEntryItem` as `ZZ_VNAME` |
| `ZX_CNSLDTNINTEGRPTDFINVNAME` | CDS view extension | New | Exposes `ZZ_VNAME_COB` and `ZZ_VNAME` on `I_CnsldtnIntegRptdFinData` |
| `E_JournalEntryItem` | SAP standard CDS view | Not modified | Extension include view over ACDOCA |
| `I_CnsldtnIntegRptdFinData` | SAP standard CDS view | Not modified | Group Reporting source view read by the data release |
| `ZZ1_DDHSAVE6EJDWDYO7JBVZNYNUNQ` | Generated append (Custom Fields app) | Not modified | Adds `ZZ1_VNAME_COB` to `E_JournalEntryItem` |

No program, class, table or message class was created.

## 5. Technical design

### 5.1 Base views as found on the system

`E_JournalEntryItem` (SQL view `EFIJOURNALENTIT`) selects from ACDOCA under an alias and
exposes only the keys:

```
define view E_JournalEntryItem
  as select from acdoca as Persistence
{
  key Persistence.rldnr  as SourceLedger,
  key Persistence.rbukrs as CompanyCode,
  key Persistence.gjahr  as FiscalYear,
  key Persistence.belnr  as AccountingDocument,
  key Persistence.docln  as LedgerGLLineItem
}
```

`I_CnsldtnIntegRptdFinData` (SQL view `IINTFINDATA`, label "GR Realtime Reported Data TAI",
`@Metadata.allowExtensions: true`) selects from `P_CNSLDTNINTEGRPTDFINDATA` and already
carries the association the extension uses:

```
association [1..1] to E_JournalEntryItem as _Extension
  on  _Source.SourceLedger        = _Extension.SourceLedger
  and _Source.CompanyCode         = _Extension.CompanyCode
  and _Source.ReferenceFiscalYear = _Extension.FiscalYear
  and _Source.AccountingDocument  = _Extension.AccountingDocument
  and _Source.LedgerGLLineItem    = _Extension.LedgerGLLineItem
```

### 5.2 Extension 1 — `ZX_JOURNALENTRYITEMVNAME`

Create first. The second extension cannot activate until `ZZ_VNAME` exists on
`E_JournalEntryItem`.

```
@AbapCatalog.sqlViewAppendName: 'ZXEFIJEIVNAME'
@EndUserText.label: 'Journal entry item ext: Joint Venture'
extend view E_JournalEntryItem with ZX_JOURNALENTRYITEMVNAME
{
  Persistence.vname as ZZ_VNAME
}
```

`Persistence` is the alias the base view gives ACDOCA, so no join is needed.

### 5.3 Extension 2 — `ZX_CNSLDTNINTEGRPTDFINVNAME`

```
@AbapCatalog.sqlViewAppendName: 'ZXINTFINVNAME'
@EndUserText.label: 'GR data release: Venture (ZZ1_VNAME_COB)'
extend view I_CnsldtnIntegRptdFinData with ZX_CNSLDTNINTEGRPTDFINVNAME
{
  _Extension.ZZ1_VNAME_COB as ZZ_VNAME_COB,
  _Extension.ZZ_VNAME      as ZZ_VNAME
}
```

Version 1 of this object carried only `ZZ_VNAME_COB`. The second field was added once the
business asked for the standard Venture field as well.

### 5.4 Design decisions

- **Field names use `ZZ_`, not `ZZ1_`.** If the key-user option is enabled later, the field
  it generates cannot clash with these.
- **Standard objects are extended, not modified.** `extend view` is the route the SAP deck
  gives for on-premise systems.
- **The code blocks above are the functional source.** The files in the repo carry the
  object header as well; all comment lines there use `//`, so each file pastes into ADT whole.

## 6. Functional configuration (outside ABAP)

These steps belong to the Group Reporting functional consultant and need a customizing
transport.

1. Open the mapping table "DRT: Mapping for Jrnl Entry to Group Jrnl Entry Ext Fields"
   (IMG activity "Data Release Task: Define Mapping for Jrnl Entry to Group Jrnl Entry Fields").
2. Confirm that the value help lists `ZZ_VNAME_COB` and `ZZ_VNAME` below the eight standard fields.
3. Map `ZZ_VNAME_COB` to the existing ACDOCU Venture field.
4. Create a second ACDOCU custom field, business context "Group Reporting: Journal Entry Item",
   with the same type and length as ACDOCA-VNAME, and map `ZZ_VNAME` to it.
5. Save both rows and run the data release again for the affected periods.

One ACDOCU field takes one mapping source, which is why the standard field needs a second
ACDOCU field. The mapping does not fill ACDOCU rows that were already released.

The transaction code of the mapping table was not established. The screen title starts
`FINCS_DRT_TRAN_U` and is cut off. The exact view name is on the "Maint. Objects" tab of
the IMG activity.

## 7. Preconditions, assumptions and risks

| # | Item | Status |
|---|---|---|
| A1 | The system uses Group Reporting **preparation ledger** integration. Under classic accounting integration the release does not read this view, and the extensions would activate but change nothing | Not confirmed. The missing "TAI" option in the Custom Fields app is a warning sign; the mapping table itself points to the preparation ledger |
| A2 | Release is OP 2022 FPS1 or later (needed for the field mapping) | Not confirmed |
| A3 | Only actuals from ACDOCA are covered; plan data (ACDOCP) is out of scope | By design |
| A4 | ACDOCA-VNAME is CHAR 6 | Believed, not verified — check in SE11 |
| A5 | `ZZ1_VNAME_COB` is actually filled on the JV line items. If it is blank in ACDOCA, the release carries blanks across | Not checked — SE16H on ACDOCA |
| A6 | The work belongs to the OVL client | Assumed when filed under `ovl/` |

## 8. SAP review and response

SAP reviewed both extensions:

| Extension on | SAP verdict |
|---|---|
| `I_CnsldtnIntegRptdFinData` | Correct |
| `E_JournalEntryItem` | "Has some issues" — the guide (page 110) writes the field as `acdoca.XXXX as ZZ_XXXX` |

No code was changed in response. The reasons:

- The base view on this system reads `select from acdoca as Persistence`. Once a data source
  has an alias, only the alias can be used, so `acdoca.vname` would not activate.
- SAP's own generated append on the same view uses `Persistence.ZZ1_VNAME_COB`.
- `Persistence.vname` reads the same ACDOCA column, and the extension is active.
- The page 110 example probably comes from a release without the alias. This is an
  inference, not something checked.

A reply to SAP stating this was drafted for Arnav to send. Whether it was sent, and SAP's
answer, are not recorded.

## 9. Testing and verification

| ID | Test | Expected result | Status |
|---|---|---|---|
| UT-01 | Activate `ZX_JOURNALENTRYITEMVNAME` in ADT | Activates without error | Passed — confirmed "activated" |
| UT-02 | Activate `ZX_CNSLDTNINTEGRPTDFINVNAME` with both fields | Activates without error | Not explicitly confirmed. SAP reviewed the view on the system and rated it correct |
| UT-03 | In ADT, change the line to `acdoca.vname as ZZ_VNAME`, run the check (Ctrl+F2), undo without saving | Check fails, proving the alias is mandatory | Pending |
| UT-04 | Open the mapping value help | `ZZ_VNAME_COB` and `ZZ_VNAME` are listed | Pending |
| UT-05 | SE16H on ACDOCA for a posted JV document: compare `VNAME` and `ZZ1_VNAME_COB` | Shows which column holds the value | Pending |
| UT-06 | Map both fields, re-run the data release, read ACDOCU | Venture fields are filled | Pending |

UT-06 is the test that decides whether the development works. If UT-04 fails after
activation, the release task is not reading this view (see A1) and the case goes back to SAP.

## 10. Deployment

- Created directly in ADT by paste, one object at a time, in the order of section 5.
- Transport request: not recorded.
- The mapping rows travel in a separate customizing transport.

## 11. Open points

| # | Open point | Owner |
|---|---|---|
| O1 | SAP to confirm that `Persistence.vname` is acceptable, or say what must change | SAP / Arnav |
| O2 | Run UT-03 and attach the screenshot to the SAP reply | Arnav |
| O3 | Confirm preparation-ledger integration (A1) and the release level (A2) | GR functional consultant |
| O4 | Create the second ACDOCU field, maintain both mapping rows, re-run the release (UT-04, UT-06) | GR functional consultant |
| O5 | Confirm the client this belongs to (A6) and record the transport request | Arnav |

## 12. Change log

| Date | Change | Repo commit |
|---|---|---|
| 05.10.2026 | `ZX_CNSLDTNINTEGRPTDFINVNAME` version 1: `ZZ_VNAME_COB` only | `610e275` |
| 05.10.2026 | `ZX_JOURNALENTRYITEMVNAME` created: `ZZ_VNAME` | `49aea77` |
| 05.10.2026 | `ZX_CNSLDTNINTEGRPTDFINVNAME` version 2: `ZZ_VNAME` added | `4be4cea` |
| 05.10.2026 | SAP review and reasoning logged in `ISSUES.md`; no code change | `912a765` |
| 05.10.2026 | Supplied base view and generated append saved under `original/` | `32012cf` |
| 23.11.2026 | TS written from the session record | — |
