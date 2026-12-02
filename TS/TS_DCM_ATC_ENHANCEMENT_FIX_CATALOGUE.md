# Technical Specification (TS) — DCM ATC Remediation: Enhancement Implementations Fix Catalogue

| | |
|---|---|
| **Client / project** | DCM — S/4HANA conversion, ATC remediation |
| **Module** | Cross-module: FI, MM, SD, GST, MDG, VIM and others |
| **Objects** | 301 ATC findings on 87 enhancement implementations (object type ENHO) |
| **Source** | ATC export `EXPORT_20261121_194405.xlsx` |
| **Deliverable** | The same workbook with a fix on every finding (columns U–W) and a "Fix Types" sheet |
| **Reference** | Decisions of 21.11.2026 and 22.11.2026 from the Adobe forms work; knowledge base `ovl/atc/ATC_HANDOVER.md` and `ovl/atc/kb/` |
| **Author** | Arnav Johri |
| **Work done** | 23.11.2026 |
| **TS date / version** | 23.11.2026 / 1.0 |
| **Status** | **Proposals only.** No code was written or changed, nothing was applied in SAP. 12 findings wait for a decision |

## 1. Purpose

After the Adobe forms, the next block of ATC findings is on enhancement implementations. This
document records how the 301 findings were grouped into types and the fix proposed for each
type, so the corrections can be coded consistently with the earlier work.

## 2. Scope and status

- **In scope:** the 301 findings in the export, all on enhancement implementations.
- **Not done:** no enhancement was changed. The workbook is a work plan, not a correction log.
- **Line numbers:** the export carries none; messages read "... at ... line ...". The include and line per finding have to come from the ATC "Generate report" route, as for the Adobe forms.

## 3. Workbook

| File (in Downloads) | Contents |
|---|---|
| `EXPORT_20261121_194405.xlsx` | Final version, checked against the knowledge base. Sheets "Data" and "Fix Types" |
| `EXPORT_20261121_194405_original.xlsx` | The raw SAP export, untouched. Sheet "Data" only |

**Sheet "Data"** — header plus 301 findings. Columns A–T are the export, unchanged (verified
cell by cell against the original). Three columns were added:

| Column | Name | Content |
|---|---|---|
| U | Issue Type | Family number and type, e.g. `4 Field length extension - WT_WT` |
| V | Fix Source | Where the fix comes from (section 6) |
| W | Fix To Apply | The fix text for this finding |

**Sheet "Fix Types"** — one row per distinct type, 45 rows, plus a total row. Column A counts
the findings of the type with a COUNTIFS formula over the Data sheet; the total is 301. Every
finding is counted exactly once.

## 4. Findings baseline

| Check | Findings |
|---|---|
| SELECT/OPEN CURSOR without ORDER BY | 115 |
| S/4HANA: Field Length Extensions | 102 |
| S/4HANA: Search for Usages of Simplified Objects | 38 |
| S/4HANA: Search for Simplified Transactions in Literals | 23 |
| S/4HANA: Search for Database Operations | 16 |
| Prerequisites for the test | 7 |
| **Total** | **301** |

Priority: P1 40, P2 21, P3 240.

Packages: ZFI 69, ZMM 38, ZSD 38, ZGST 36, ZMDG 35, ZVIM 33, ZBRI_EXP 20, ZPM 9, Z080 7,
ZQM 6, ZPP 5, ZIP_VISTEX 2, ZARTEC_PAYMENTS 1, ZHR 1, ZVT 1.

Objects with the most findings: `ZFI_WHT_VALIDATION_FBA6` 39, `ZENT_ASSET_APPROVAL` 26,
`ZGST_VALIDATIONS_VF01` 22, `ZMM_SHIPMENT_DOCUMENT_ENHANCE` 20, `ZGST_VALIDATIONS_VA01_0` 10,
`ZMDG_ENH_EQUIPMENT_WERKS` 10, `ZMV45AFZZ_SAVE_DOCUMENT` 10.

## 5. How findings were typed

One rule per combination of check title, check message, referenced object and SAP note.
Types fall into five families:

| Family | Meaning | Findings |
|---|---|---|
| 1 | Unsorted database result | 115 |
| 2 | Retired transaction code in a literal | 23 |
| 3 | Changed table or function | 54 |
| 4 | Field length extension | 102 |
| 5 | Prerequisite: syntax error or missing object | 7 |

The build fails on any finding that matches no rule, so no row can be left without a fix.

## 6. Fix source

| Fix Source | Findings | Meaning |
|---|---|---|
| Earlier fix - real | 122 | Same type as in the Adobe forms, same real fix |
| Knowledge base - pseudo | 78 | Confirmed by the knowledge base as a reviewed pseudo comment |
| Earlier fix - pseudo | 31 | Same type as in the Adobe forms, same pseudo comment |
| Earlier rule, new object - pseudo | 18 | Same rule, different table, function or field |
| Decided 22.11.2026 - pseudo | 16 | Uses the decision of 22.11.2026 |
| Earlier rule, new object - real | 10 | Same rule, different object (e.g. VBRK follows the VBRP rule) |
| Knowledge base - functional decision | 10 | Needs a functional decision (EIKP, KNKK, LFA1) |
| No earlier fix recorded - manual | 7 | Syntax errors and one missing object |
| Knowledge base - real fix | 3 | VBUK, LIKPUK |
| Knowledge base - gated cipla fix | 2 | DZAEHK: a fix from another client, to be confirmed for DCM |
| Left open (decided 21.11.2026) | 2 | RKEOBJNR IS-INITIAL check |
| Knowledge base - real fix, else pseudo | 1 | SETVAL offset access |
| New type - proposed pseudo | 1 | "LOOP AT empty itab"; not in any earlier source |
| **Total** | **301** | |

## 7. Fix catalogue

Rules that hold throughout: real fixes carry change markers; pseudo comments are inline, one
per line, without markers; no pseudo comment on a P1 finding without approval. The full fix
text for every type is in the workbook; the tables below give the rule.

### 7.1 Family 1 — Unsorted database result

| Message | Prio | Findings | Fix |
|---|---|---|---|
| SELECT SINGLE is possibly not unique | P3 | 88 | Drop `SINGLE`; rebuild in strict form with `ORDER BY` and `UP TO 1 ROWS` ... `ENDSELECT`. `ORDER BY PRIMARY KEY` only on `SELECT *` or when the full key is selected. No STRING or RAWSTRING column in the ORDER BY. Real |
| Empty SELECT/ENDSELECT | P3 | 13 | Inline `"#EC CI_NOORDER` on the SELECT line (decision of 22.11.2026). Real alternative: an existence check with `SELECT SINGLE @abap_true` |
| READ TABLE ... INDEX 1 | P3 | 5 | Inline `"#EC CI_NOORDER` |
| DELETE ADJACENT DUPLICATES | P1 | 3 | `SORT <itab> BY <compare fields>` before the statement. No pseudo at P1 |
| SELECT for (former) cluster / pool table without ORDER BY | P3 | 3 | `ORDER BY PRIMARY KEY` on `SELECT *`, otherwise ORDER BY the selected key fields. With FOR ALL ENTRIES use `"#EC CI_NOORDER`. Where the S/4 key differs (VBFA), ORDER BY the explicit old key fields |
| LOOP AT itab. EXIT/RETURN/LEAVE | P3 | 2 | Inline `"#EC CI_NOORDER` |
| LOOP AT empty itab | P3 | 1 | Proposed: inline `"#EC CI_NOORDER`. Read as a LOOP with an empty body; confirm on the reported line. Where the row matters, `SORT` before the LOOP |

### 7.2 Family 2 — Retired transaction codes in literals

All P3, all closed with an inline `"#EC CI_USAGE_OK[<note>]` on the line with the literal.

| Literal | Note | Findings | Remark |
|---|---|---|---|
| SICH | 2689873 | 13 | Normally the SAVE function code, not the IS-H transaction: a false positive. Check the literal first |
| VT02N, VI01, VI02, VI04 | 2270199 | 7 | Non-strategic only; the transactions still exist |
| CN22 | 2267333 | 2 | Non-strategic only |
| ME28 | 1803189 | 1 | If the code really calls ME28, confirm the replacement with the functional owner first |

### 7.3 Family 3 — Changed tables and functions

| Object | Note | Prio | Findings | Fix |
|---|---|---|---|---|
| `J_1IMOCUST` | 2877717 | P1 | 8 | `FROM kna1`, `TYPE kna1-X`; same field names. Confirmed for DCM on 21.11.2026 |
| `KONV` | 2220005 | P1 | 7 | `FROM v_konv`, rewritten as strict SQL; drop CLIENT SPECIFIED and `mandt`. Per statement |
| `EIKP` | 2223144 | P1 | 5 | **Decision needed.** (a) redirect to the `ITM_*` field on the document table (note 3482527), e.g. EIKP-STGBE to LIKP-ITM_STGBE; or (b) fit-gap, no successor |
| `J_1IMOVEND` | 2877717 | P1 | 4 | `FROM lfa1`, `TYPE lfa1-X`; same field names. Confirmed for DCM on 21.11.2026 |
| `LFA1` (direct UPDATE) | 2265093 | P1 | 4 | **Decision needed.** Replace the UPDATE with `VMD_EI_API=>maintain_bapi`. If it only sets append fields the API drops them: leave the statement and flag it functional |
| `BSEG` | 2431747 | P1 | 2 | Explicit-field SELECT to `I_OperationalAcctgDocItem`, each element aliased to the BSEG field. SELECT * and SELECT ... ENDSELECT stay on BSEG with a pseudo comment that needs approval |
| `DZAEHK` | 2220005 | P1 | 2 | **Decision needed.** Z data element copied from the old definition; retype the usage to it. A fix from another client |
| `VBUK` | 2198647 | P1 | 2 | Status reads go to `VBAK` or `LIKP`, same field names. Where the document category is unknown, `V_VBUK_S4` in strict SQL |
| `KNKK` | 2227014 | P1 | 1 | **Decision needed.** Type references: decouple to the data element. Real reads: FSCM rework, validated by the credit team |
| `LIKPUK` | 2198647 | P1 | 1 | `FROM likp` where only header and status fields are read; otherwise `I_DeliveryDocument` or `V_VBUK_S4` |
| `VBRK` | 2768887 | P1 | 1 | `I_BillingDocumentBasic`, field-aliased. Confirmed pairs: vbeln, vtweg, bukrs, spart. BUPLA has no CDS element; SELECT * and JOINs stay on VBRK with `DRAFT = SPACE` |
| `VFSI`, `VFKPD`, `VFKP`, `BAPISHIPMENTHEADERDEADLINE` | 2270199 | P2 | 11 | Inline `"#EC CI_USAGE_OK[2270199]`. Same rule as VTTK / VTTP in the Adobe forms |
| `ALM_ME_READ_USER_STATUS`, `ALM_ME_USER_STATUS_CHANGES` | 2250183 | P2 | 6 | Inline `"#EC CI_USAGE_OK[2250183]`. Non-strategic; the objects still exist |

### 7.4 Family 4 — Field length extension

| Message | Field(s), note | Prio | Findings | Fix |
|---|---|---|---|---|
| EXPORT issue | 52 amount fields, mostly `WT_*`; note 2610650 | P3 | 54 | Inline `"#EC CI_FLDEXT_OK[2610650]` on the EXPORT, no CONV. Check the matching IMPORT first. One pseudo closes every field on the statement |
| IMPORT issue | Amount fields; note 2610650 | P3 | 9 | `ACCEPTING PADDING` on the IMPORT |
| IMPORT issue | MATNR; note 2215424 | P3 | 7 | `ACCEPTING PADDING` on the IMPORT |
| ASSIGN COMPONENT | SCHRW, WRTMA; note 2610650 | P3 | 6 | Inline `"#EC CI_FLDEXT_OK[2610650]` after checking the field symbol and its target are typed generically or with the amount data element |
| EXPORT issue | MATNR; note 2215424 | P3 | 4 | As for the amount fields |
| Generic source code issue | MATNR; note 2215424 | P3 | 4 | Inline `"#EC CI_FLDEXT_OK[2215424]` after checking the value is not moved into a shorter field |
| Generic destination code issue | MATNR; note 2215424 | P3 | 3 | Inline `"#EC CI_FLDEXT_OK[2215424]` (decision of 22.11.2026) |
| Old SPLIT length conflict | ATWRT; note 2215424 | P3 | 3 | Inline `"#EC CI_FLDEXT_OK[2215424]`. Retype the targets only where a value longer than 30 can reach them |
| IS-INITIAL check for component | RKEOBJNR; note 3320010 | P2 | 2 | Left open (decision of 21.11.2026). Optional fix: `IF x IS INITIAL OR x = '0000000000'` |
| CALL METHOD generic parameter | STOFF; note 2215424 | P3 | 2 | Inline `"#EC CI_FLDEXT_OK[2215424]` on the call line |
| Offset/Length access | SETVAL; note 2215424 | P2 | 1 | Rework the offset access `+5(l_len)` first; pseudo only if there is no clean fix |
| Other single findings | CUOBN, MATNR, RKEOBJNR, SGT_SRCA, WRTMA | P3 | 7 | Inline `"#EC CI_FLDEXT_OK[<note>]`; see the workbook |

The seven single findings are: Old Compare (CUOBN), Dynamic Assign (MATNR), Old Concatenate
(MATNR), EXPORT (RKEOBJNR, note 3320010), EXPORT (SGT_SRCA, note 2522971), Generic destination
(WRTMA) and Generic source (WRTMA).

### 7.5 Family 5 — Prerequisites

| Message | Prio | Findings | Fix |
|---|---|---|---|
| Syntax error in ... | P3 | 6 | Manual. Open the enhancement implementation, correct the syntax or delete it if obsolete. ATC skips the object until it compiles, so its real findings only show after a re-run |
| Used object ... does not exist | P2 | 1 | Manual. Bring the missing object in, repoint the code, or delete the implementation if it is orphaned |

Objects: `ZSD_NUM_RANGE_EXPORT`, `ZVIM_BDC_EBELN`, `ZVIM_CALC_WHT_TAX`,
`ZVIM_COA_LIMIT_EXP_TYPE`, `ZVIM_IDX_UI_CONTROLLER`, `ZVX_REFRESH_AGREED_PRICE_GLBLS` (syntax
errors) and `ZSD_PREPARE` (missing object).

## 8. Knowledge-base check

The first version of the workbook was built without access to the knowledge base. 95 findings
were then of a type the Adobe forms work had not covered. They were checked against
`ovl/atc/ATC_HANDOVER.md` and `ovl/atc/kb/`; 94 are covered and their fix text now follows
the knowledge base.

| Type | Findings | What the check changed |
|---|---|---|
| Field length: EXPORT, ASSIGN COMPONENT, generic parameter, Dynamic Assign, generic source, old compare, old SPLIT | 78 | Pseudo comment confirmed, no CONV. Only wording and Fix Source changed |
| EIKP | 5 | Two contradicting entries found: `ITM_*` redirect (note 3482527) or fit-gap |
| LFA1 direct UPDATE | 4 | `VMD_EI_API=>maintain_bapi`; an option to keep the UPDATE under a pseudo comment was dropped |
| VBUK | 2 | `VBAK` / `LIKP` or `V_VBUK_S4`. A function module named from memory was removed |
| DZAEHK | 2 | Replaced the first proposal with the Z data element fix |
| KNKK | 1 | Type references decoupled; real reads need FSCM rework |
| LIKPUK | 1 | `I_DeliveryDocument` or `V_VBUK_S4` added; `FROM likp` kept as the simple route |
| SETVAL offset access | 1 | Real fix first, pseudo only as fallback |
| LOOP AT empty itab | 1 | Not in the knowledge base; stays a proposal |

Outside those 95, the VBRK text gained the four confirmed CDS pairs and the BUPLA caveat, and
the seven prerequisite rows gained the sentence that prerequisite findings are manual.

**Not covered by the knowledge base:** note 3320010 (RKEOBJNR), the Mobile Asset Management
objects (note 2250183), the transaction-code notes, the CDS element names of
`I_DeliveryDocument`, elements of `I_BillingDocumentBasic` beyond four pairs, and EIKP
`ITM_*` pairs beyond STGBE and KZGBE.

## 9. Decisions pending for DCM

The knowledge-base entries are precedents from other clients, not DCM decisions. These 12
findings need a decision before anyone codes them:

| Object | Findings | Enhancement(s) | Decision |
|---|---|---|---|
| `EIKP` | 5 | `ZGST_VALIDATIONS_VF01` | Redirect to `ITM_*` fields, or fit-gap |
| `LFA1` UPDATE | 4 | `ZMDG_ENH_SERACH_TERM` | Replace with the API, or leave and flag as functional |
| `DZAEHK` | 2 | `ZGST_VALIDATIONS_VA01_0`, `ZGST_VALIDATIONS_VF01` | Accept the Z data element fix for DCM |
| `KNKK` | 1 | `ZSBGSD_CUST_CR_LIMIT` | Scope of the FSCM rework, with the credit team |

## 10. Objects of the P1 findings

| Type | Enhancement implementations |
|---|---|
| J_1IMOCUST (8) | `ZMDG_ENH_SERACH_TERM` 2, `ZMDG_ENH_VALIDATION_CIN` 6 |
| KONV (7) | `ZENH_EXBAS_CHANGE_IN_CIN`, `ZGST_VALIDATIONS_VA01_0`, `ZGST_VALIDATIONS_VF01`, `ZMM_SHIPMENT_DOCUMENT_ENHANCE`, `ZSD_VF05_C` 2, `ZVIM_BDC_EBELN` |
| J_1IMOVEND (4) | `ZGST_FB60_FM` 2, `ZMDG_ENH_SERACH_TERM` 2 |
| DELETE ADJACENT DUPLICATES (3) | `ZBRI_EDSET_DEFA_DATA9102_S32` 2, `ZENH_GATE_ENTRY_DATA_MAPPING` |
| BSEG (2) | `ZGST_FB60_FM`, `ZVIM_VA2_DATA_PROV_OUTH` |
| VBUK (2) | `ZGST_VALIDATIONS_VA01_0`, `ZOPEN_CONTRACT_DISPLAY_ONLY` |
| VBRK (1) | `ZVF01_ZFRF` |
| LIKPUK (1) | `ZENH_SD_GENI` |

The pending P1 types are in section 9. The object for every other finding is in the Data sheet.

## 11. How the workbook was built

A Python rule engine read the export, applied one rule per finding, wrote columns U–W and the
Fix Types sheet, and failed on any finding without a rule. A second script checked that the
original cells were untouched, that no new cell was blank, and that every finding is counted
exactly once. The result was built in a temporary copy, recalculated and checked before the
file in Downloads was written; the raw export was kept as a backup.

The scripts were working files in a temporary folder of that session. They are not in the
repo and may no longer exist.

## 12. Not verified

- **SAP notes were not opened** (they need a login). The statement that RKEOBJNR changes from NUMC to CHAR under note 3320010 is unconfirmed, as is anything about note 2250183 and the transaction-code notes beyond the export's own short texts.
- **`ACCEPTING PADDING` for packed amounts.** The documentation consulted says the target may be longer for types n, p and x. It says nothing about decimal places, and it was a third-party copy of the 7.54 documentation.
- **CDS element names** for `I_DeliveryDocument`, and for `I_BillingDocumentBasic` beyond the four pairs, are unverified. Verify before use; a wrong name costs an activation cycle.
- **"LOOP AT empty itab"** (`ZVIM_VA2_DATA_PROV_OUTH`) is a reading of the message, not a confirmed diagnosis.
- **The seven prerequisite rows will produce more findings.** ATC has not really checked those enhancements.
- The check variant recorded for the run is `S4HANA_READINESS_2025_NO_FLE`, yet the export holds 102 field-length findings. Whether this export comes from that variant is not established.

## 13. Open points

| # | Open point | Owner |
|---|---|---|
| O1 | Decide the 12 pending findings (section 9) | Arnav / functional owners |
| O2 | Get include and line per finding through the ATC "Generate report" route | Arnav |
| O3 | Fix the six syntax errors and the missing object, then re-run ATC on those enhancements | Arnav |
| O4 | Confirm the "LOOP AT empty itab" reading on the reported line | Arnav |
| O5 | Verify the CDS element names before the VBRK and LIKPUK fixes are coded | Arnav |
| O6 | Code the corrections; nothing has been applied yet | Arnav |

## 14. Change log

| Date | Change |
|---|---|
| 23.11.2026 | Workbook built: three columns and the Fix Types sheet, 301 findings in 45 types |
| 23.11.2026 | 95 new-type findings checked against the knowledge base; fix texts updated |
| 23.11.2026 | Checked version made the single current file; raw export kept as `_original` |
| 23.11.2026 | TS written from the session record and the workbook |
