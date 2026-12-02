# Technical Specification (TS) — DCM ATC Remediation: Adobe Form Interfaces

| | |
|---|---|
| **Client / project** | DCM — S/4HANA conversion, ATC remediation |
| **System** | HG1, client 100 (development) |
| **Module** | Cross-module: SD, MM, PM, FI, QM, HR, VIM (Adobe forms) |
| **Objects** | 137 Adobe forms; the code sits in 94 form interfaces (SFPI), of which 93 are corrected and activated |
| **ATC result** | "HG1: Wednesday, CW47 2026", run series `ATC2025FPS01`, check variant `S4HANA_READINESS_2025_NO_FLE` |
| **Transport** | `HG1K900067` "ATC Fix" — every change saved as a repair |
| **Change marker** | `* * BEGIN OF CHANGE SAP_ABAP1 21.11.2026 - ATC: <reason>` … `* * END OF CHANGE SAP_ABAP1 21.11.2026` |
| **Author** | Arnav Johri |
| **Work done** | 21.11.2026 – 22.11.2026 |
| **TS date / version** | 23.11.2026 / 1.0 |
| **Status** | 2,995 findings at the start; 241 left by count (one SAP-delivered interface, one form with a syntax error). No form has been test-printed |

## 1. Purpose

The S/4HANA readiness ATC run on HG1 reported 2,995 findings against Adobe forms. This
document records what the findings were, the correction rule applied to each type, which
interfaces were changed, how the result was verified, and what is still open.

The tooling and the step-by-step SFP procedure are in the companion document
`TS_DCM_ATC_CORRECTION_TOOLKIT`.

## 2. Scope

**In scope**

- Code Initialization and FORM Routines of the Adobe form interfaces (transaction SFP).
- All findings of object type SFPF in the CW47 result: 2,995 findings on 137 forms.

**Out of scope**

- Other object types in the same run (the run holds 6,802 findings in total).
- The generated function-group includes. They are never edited; they regenerate from the interface.
- Form layouts and form context.

## 3. Where the code lives

ATC reports each finding against the generated include `/1BCDWB/LSM<8 digits>F01` of a form.
That include is generated, so the fix is made in the interface:

| In the generated include | Maintained in SFP as |
|---|---|
| `FORM %GLOBAL_INIT` | Interface → Initialization → Code Initialization |
| Any other `FORM` | Interface → FORM Routines |

2,981 findings sit in `%GLOBAL_INIT`, 13 in the form routine `PRINT_ADDRESS` (interfaces
`Z_PO_ADB` and `Z_PO_ADB_BIND`), and 1 is the syntax error of form `Z_TRY`. Several forms share
one interface, so one correction closes the findings on every form that uses it: 2,995
findings came down to 637 distinct statements in 94 interfaces.

## 4. Findings baseline

Priority totals: P1 235 (on 68 forms), P2 54, P3 2,706.

| Check | Message | Prio | Findings |
|---|---|---|---|
| SELECT/OPEN CURSOR without ORDER BY | SELECT SINGLE is possibly not unique | P3 | 1,344 |
| | READ TABLE ... INDEX 1 for result of statement | P3 | 178 |
| | SELECT for (former) cluster table without ORDER BY | P3 | 104 |
| | CONCATENATE in LOOP | P2 | 26 |
| | READ TABLE ... INDEX for result of SELECT | P3 | 24 |
| | LOOP AT itab. EXIT/RETURN/LEAVE | P3 | 22 |
| | LOOP AT itab FROM/TO | P2 | 21 |
| | SELECT for (former) pool table without ORDER BY | P3 | 21 |
| | DELETE ADJACENT DUPLICATES | P1 | 3 |
| | SELECT .. UP TO .. ROWS without ORDER BY | P3 | 2 |
| | Empty SELECT/ENDSELECT | P3 | 1 |
| | LOOP AT itab. AT ... ENDAT. | P1 | 1 |
| Simplified Transactions in Literals | Functionality unavailable (notes 2223144, 2469385, 2270335) | P3 | 914 |
| | Non-strategic function (JITC, note 3159740) | P3 | 12 |
| | Syntactically incompatible change (WB03, note 2354101) | P3 | 12 |
| Usages of Simplified Objects | J_1IMOVEND 49, J_1IMOCUST 45 (note 2877717) | P1 | 94 |
| | J_1BBRANCH 53 (note 3404390) | P1 | 53 |
| | ISP_CONVERT_FIRSTCHARS_TOUPPER (note 2469385) | P1 | 9 |
| | CURRENCY_AMOUNT_SAP_TO_DISPLAY (note 2340247) | P1 | 6 |
| | VTTK 3, VTTP 2, TVSAKT 1 (note 2270199) | P2 | 6 |
| Database Operations | SELECT on KONV (note 2220005) | P1 | 50 |
| | SELECT on BSEG (note 2431747) | P1 | 10 |
| | SELECT on VBRP (note 2768887) | P1 | 2 |
| Field Length Extensions | Old Concatenate length conflict (ATWRT 32, MATNR 8) | P3 | 40 |
| | IMPORT issue (MATNR) | P3 | 18 |
| | Old Move type conflict (MATNR) | P3 | 12 |
| | Move length conflict (ATWRT) | P1 | 6 |
| | Generic destination code issue (MATNR) | P3 | 2 |
| | IS-INITIAL check for component RKEOBJNR (note 3320010) | P2 | 1 |
| Prerequisites for the test | Syntax error in `/1BCDWB/SAPLSM00000018` (form `Z_TRY`) | P1 | 1 |
| **Total** | | | **2,995** |

The field-length findings carry note 2215424 unless stated. The result was flagged by ATC as
"Result probably incomplete – failures occurred during check run" (181 check failures).

## 5. Correction rules

### 5.1 General rules

- Old code is commented out with a leading `*`, never deleted.
- Real fixes are wrapped in the change markers. Pseudo-comment-only fixes are inline and carry no marker.
- One pseudo comment per line.
- No pseudo comment on a P1 finding without Arnav's approval.
- `ORDER BY PRIMARY KEY` only on `SELECT *`. STRING and RAWSTRING columns cannot go in `ORDER BY`.
- Strict SQL (comma field list, `@` host variables, `INTO` after `ORDER BY`) where the statement already uses `@` or moves to a view.

### 5.2 Rule per finding type

| Finding | Fix | Kind |
|---|---|---|
| SELECT SINGLE possibly not unique | Drop `SINGLE`; `UP TO 1 ROWS` + `ORDER BY` + `ENDSELECT` (677 statement blocks) | Real |
| READ TABLE INDEX 1 / INDEX; LOOP ... EXIT | Inline `"#EC CI_NOORDER` | Pseudo |
| CONCATENATE in LOOP; LOOP FROM/TO (P2) | Inline `"#EC CI_NOORDER`, by decision | Pseudo |
| Cluster / pool table SELECT; UP TO n ROWS without ORDER BY | `ORDER BY` added (26 blocks). SELECTs with FOR ALL ENTRIES (BSET, A016) cannot take it and get `"#EC CI_NOORDER` | Real / pseudo |
| DELETE ADJACENT DUPLICATES; AT ... ENDAT (P1) | `SORT` inserted before the statement | Real |
| Transaction-code literals | Inline `"#EC CI_USAGE_OK[<note>]`. The literals are condition types and values such as `kschl = 'JSA1'`, not transaction calls | Pseudo |
| `J_1IMOCUST`, `J_1IMOVEND` | Read `KNA1` / `LFA1` instead, same field names; type references retyped | Real |
| `J_1BBRANCH` | Read `P_BUSINESSPLACE`, strict SQL | Real |
| `KONV` | Read `V_KONV`, strict SQL; single-row reads ordered by the KONV key | Real |
| `BSEG` | Read `I_OperationalAcctgDocItem`, each element aliased to the BSEG field name | Real |
| `VBRP` | Read `I_BillingDocumentItemBasic` | Real |
| `ISP_CONVERT_FIRSTCHARS_TOUPPER` | Call `FI_CONVERT_FIRSTCHARS_TOUPPER` (same parameters, verified in HG1) | Real |
| `CURRENCY_AMOUNT_SAP_TO_DISPLAY` | Call `BAPI_CURRENCY_CONV_TO_EXTERNAL` (6 places, "try once") | Real |
| `VTTK`, `VTTP`, `TVSAKT` (P2, non-strategic) | Inline `"#EC CI_USAGE_OK[2270199]` | Pseudo |
| IMPORT issue (MATNR) | `ACCEPTING PADDING` added to the IMPORT | Real |
| Move length / Old Move type conflict | `CONV #( )` on the source plus `"#EC CI_FLDEXT_OK[2215424]` | Real |
| Old Concatenate length conflict | Inline `"#EC CI_FLDEXT_OK[2215424]` | Pseudo |
| Empty SELECT/ENDSELECT; Generic destination | Left open on 21.11; pseudo applied on 22.11 by decision | Pseudo |
| IS-INITIAL check on RKEOBJNR | Left open by decision | — |
| Syntax error in `Z_TRY` | Manual | — |

### 5.3 Code patterns

SELECT SINGLE not unique:

```
* * BEGIN OF CHANGE SAP_ABAP1 21.11.2026 - ATC: SELECT SINGLE not unique -> UP TO 1 ROWS + ORDER BY
*      SELECT SINGLE ccobj FROM wcaod INTO lv_eq_no WHERE objnr = lv_objnr.
      SELECT ccobj
        FROM wcaod
        INTO lv_eq_no
        UP TO 1 ROWS
        WHERE objnr = lv_objnr
        ORDER BY ccobj.
      ENDSELECT.
* * END OF CHANGE SAP_ABAP1 21.11.2026
```

KONV to V_KONV:

```
*  SELECT SINGLE kwert kbetr FROM konv INTO (gv_trade_margin, gv_trade_margin_per) WHERE
*  knumv = gwa_vbrk-knumv AND
*  kschl = 'ZGAC' .
  SELECT kwert, kbetr
    FROM v_konv
    WHERE knumv = @gwa_vbrk-knumv
      AND kschl = 'ZGAC'
    ORDER BY knumv, kposn, stunr, zaehk
    INTO (@gv_trade_margin, @gv_trade_margin_per)
    UP TO 1 ROWS.
  ENDSELECT.
```

J_1BBRANCH to P_BUSINESSPLACE:

```
*  SELECT SINGLE gstin FROM j_1bbranch INTO gv_gstin WHERE
*    bukrs = gwa_vbrk-bukrs AND
*    branch = gwa_vbrk-bupla.
  SELECT SINGLE gstin
    FROM p_businessplace
    WHERE bukrs = @gwa_vbrk-bukrs
      AND branch = @gwa_vbrk-bupla
    INTO @gv_gstin.
```

J_1IMOVEND to LFA1 (J_1IMOCUST to KNA1 follows the same shape):

```
*  SELECT SINGLE * FROM j_1imovend INTO wa_j_1imovend WHERE lifnr = wa_ekko-lifnr.
  SELECT SINGLE *
    FROM lfa1
    INTO CORRESPONDING FIELDS OF wa_j_1imovend
    WHERE lifnr = wa_ekko-lifnr.
```

BSEG to I_OperationalAcctgDocItem (from `ZFI_TCS_DEBIT_NOTE_INTERFACE`; the original
statement stays above it, commented out):

```
* * BEGIN OF CHANGE SAP_ABAP1 21.11.2026 - ATC: BSEG -> I_OperationalAcctgDocItem (note 2431747)
    SELECT CompanyCode AS bukrs,
           AccountingDocument AS belnr,
           FiscalYear AS gjahr,
           AccountingDocumentItem AS buzei,
           FinancialAccountType AS koart,
           TaxItemGroup AS txgrp,
           Customer AS kunnr,
           DueCalculationBaseDate AS zfbdt,
           PurchasingDocument AS ebeln,
           PurchasingDocumentItem AS ebelp,
           TaxItemAcctgDocItemRef AS taxps
      FROM i_operationalacctgdocitem
      WHERE CompanyCode = @i_bukrs
        AND AccountingDocument = @i_belnr
        AND FiscalYear = @i_gjahr
        AND FinancialAccountType = 'D'
      INTO TABLE @lt_bseg.
* * END OF CHANGE SAP_ABAP1 21.11.2026
```

VBRP to I_BillingDocumentItemBasic:

```
*  SELECT SINGLE vbeln
*                FROM vbrp INTO lv_vbeln WHERE vgbel = likp-vbeln.
  SELECT BillingDocument AS vbeln
    FROM i_billingdocumentitembasic
    WHERE ReferenceSDDocument = @likp-vbeln
    ORDER BY BillingDocument
    INTO @lv_vbeln
    UP TO 1 ROWS.
  ENDSELECT.
```

Currency conversion function (the old call stays above it, commented out):

```
DATA lv_atc_amt_ext TYPE bapicurr-bapicurr.
CALL FUNCTION 'BAPI_CURRENCY_CONV_TO_EXTERNAL'
  EXPORTING
    currency             = lv_curr
    amount_internal      = lv_amount
    max_number_of_digits = 23
  IMPORTING
    amount_external      = lv_atc_amt_ext.
lv_amt_ct = lv_atc_amt_ext.
```

Field length:

```
IMPORT ls_genh = ls_genh FROM MEMORY ID 'GATE1' ACCEPTING PADDING.
gwa_table-col4 = CONV #( wa_config-atwrt ). "#EC CI_FLDEXT_OK[2215424]
```

### 5.4 BSEG field map used

The DDL of `I_OperationalAcctgDocItem` was read in HG1 (SA38 `RUTDDLSSHOW2`) before the
rewrite. It is a view entity over `P_BSEG_COM` with `@AccessControl.authorizationCheck: #CHECK`.

| BSEG field | CDS element | BSEG field | CDS element |
|---|---|---|---|
| BUKRS | CompanyCode | KUNNR | Customer |
| BELNR | AccountingDocument | LIFNR | Supplier |
| GJAHR | FiscalYear | MATNR | Material |
| BUZEI | AccountingDocumentItem | MENGE | Quantity |
| BUZID | AccountingDocumentItemType | MEINS | BaseUnit |
| KOART | FinancialAccountType | EBELN | PurchasingDocument |
| UMSKZ | SpecialGLCode | EBELP | PurchasingDocumentItem |
| WRBTR | AbsoluteAmountInTransacCrcy | BUPLA | BusinessPlace |
| TXBFW | OriginalTaxAbsoluteBaseAmount | H_BUDAT | PostingDate |
| TXGRP | TaxItemGroup | HSN_SAC | IN_HSNOrSACCode |
| TAXPS | TaxItemAcctgDocItemRef | ZFBDT | DueCalculationBaseDate |
| ANLN1 | MasterFixedAsset | SGTXT | DocumentItemText |
| ANLN2 | FixedAsset | HKONT | GLAccount |

The engine rewrote three BSEG statements in the first pass. The seven statements that read
TXBFW, TXGRP or EBELP (8 findings) were rewritten later the same day, after the DDL check.
Those seven are in
`ZFI_ASSET_SALES_PRINT` (1), `ZFI_CUSTOMER_INV` (1), `ZFI_RECEIPT_VENDOR` (2),
`ZFI_TCS_DEBIT_NOTE_INTERFACE` (2) and `ZINF_RCM_PROCESS` (1). Pseudo comments were prepared
for them first and withdrawn; they never reached HG1.

### 5.5 VBFA — findings created by the correction itself

The SELECT SINGLE rewrite put `ORDER BY PRIMARY KEY` on five `SELECT * FROM vbfa` statements.
The recheck then reported five new P1 findings "DB Operation SELECT found" on VBFA (note
2198647). The fix chosen was an explicit ORDER BY on the old key fields:

```
SELECT *
  FROM vbfa
  INTO lwa_vbfa
  UP TO 1 ROWS
  WHERE vbeln = i_vbeln
  ORDER BY vbelv posnv vbeln posnn vbtyp_n.
ENDSELECT.
```

Applied to `ZSD_EXCISE_INVOICE_FENESTA_A` (1), `ZSD_EXCISE_INVOICE_F_ZRD5` (1),
`ZSD_EXCISE_INVOICE_F_ZRD5_FENE` (1) and `ZSD_LD05_SCR_A` (2). The cause assumed is that the
VBFA key changed in S/4HANA; that reading is confirmed only by the clean recheck of the first
interface. `I_SalesDocumentFlow` was checked as a replacement and does not exist in HG1;
`I_SDDocumentMultiLevelProcFlow` is `#PRIVILEGED_ONLY` and was not used.

Rule that came out of it: never `ORDER BY PRIMARY KEY` on VBFA; use explicit fields.

### 5.6 Manual adjustments

| Interface | Change | Reason |
|---|---|---|
| `ZFI_CUSTOMER_INV` | `ORDER BY INV_REG_NUM QRCODE` became `ORDER BY INV_REG_NUM` | QRCODE is a STRING column |
| `ZSD_EWAY_BILL_B2C` | `ORDER BY file_raw` became `ORDER BY file_guid` | FILE_RAW is RAWSTRING; FILE_GUID is the key of EDOCUMENTFILE |

## 6. Objects and status

| Group | Interfaces | Forms | Original findings | Status |
|---|---|---|---|---|
| Proof interface `ZFEN_INS_INV_FRM` | 1 | 1 | 7 | Corrected, activated, form regenerated, rechecked clean |
| Batch of 21.11.2026 | 91 | 130 | 2,745 | Corrected and activated |
| `ZCFS_INTERFACE` (22.11.2026) | 1 | 1 | 2 | Two pseudo comments, activated, rechecked clean |
| `WCM_IF_WCM_OBJECT` | 1 | 4 | 240 | **Pending** — see 6.1 |
| Form `Z_TRY` | — | 1 | 1 | **Open** — own syntax error, manual |
| **Total** | **94** | **137** | **2,995** | |

Second changes after the first activation:

| Interfaces | Change | Verified |
|---|---|---|
| `ZFI_ASSET_SALES_PRINT`, `ZFI_CUSTOMER_INV`, `ZFI_RECEIPT_VENDOR`, `ZFI_TCS_DEBIT_NOTE_INTERFACE`, `ZINF_RCM_PROCESS` | BSEG to CDS, 21.11 | Reactivated; P1 recheck shows the BSEG findings gone |
| `ZFIL_TAX_FJOC_A` | `"#EC CI_NOORDER` on the empty SELECT/ENDSELECT, 22.11 | Reactivated and rechecked |
| `ZSD_EXCISE_INVOICE_FENESTA_A` | VBFA explicit ORDER BY, 22.11 | Reactivated; recheck "All objects passed the checks successfully" |
| `ZSD_EXCISE_INVOICE_F_ZRD5`, `ZSD_EXCISE_INVOICE_F_ZRD5_FENE` | VBFA explicit ORDER BY, 22.11 | Reactivated; **not rechecked** |
| `ZSD_LD05_SCR_A` | VBFA explicit ORDER BY, 22.11 | Paste verified; activation interrupted and **not logged**; not rechecked |

The full interface list is in Appendix A.

### 6.1 WCM_IF_WCM_OBJECT

This interface is SAP-delivered (package `WCM_PDF`, original system SAP) and was already
modified on the system. It carries 60 findings on each of four forms: `ZHOT_WORK_PERMIT`,
`ZWCM_EXCAVATION_WRK_PERMIT`, `ZWCM_VES_ENTRY_WORK_PERMIT` and `ZWORK_PERMIT`.
`ZWCM_GENERAL_WP_FORM` uses it as well and has no findings.

- 21.11.2026: skipped by decision ("leave wcm").
- 22.11.2026: approved for change. The interface was opened in change mode and the repair notice confirmed; the step was then interrupted.
- **Nothing was pasted, saved or activated.** The interface was left open in change mode, so it stays locked until someone leaves the transaction (`/nSFP`).
- The corrected text is prepared: 2,389 lines become 2,575; 60 distinct findings, 20 real fixes and 40 pseudo comments.

## 7. Counts

| When (IST) | Event | Findings left |
|---|---|---|
| 21.11.2026 | Baseline: 137 forms | 2,995 |
| 21.11.2026 evening | 92 interfaces activated; ATC recheck of all 137 forms | 258 (P1 13, P2 17, P3 228) |
| 21.11.2026 night | BSEG rewritten to CDS; recheck of the P1 findings | P1: 6 (Z_TRY + 5 new VBFA) |
| 22.11.2026 | Three left-open findings closed with pseudo comments | — |
| 22.11.2026 | VBFA explicit ORDER BY applied to four interfaces | — |
| 22.11.2026 | **Latest count: done 2,754, left 241** | 241 |

The 258 after the first full recheck were the 253 expected (WCM 240, BSEG 8, left open 4,
Z_TRY 1) plus the 5 new VBFA findings.

The figure of 241 is a count, not a recheck result. It rests on three things:

- The WCM figure of about 240 comes from the original list.
- The RKEOBJNR finding on `ZMM_DC_COST_CENTER1` is counted as done by instruction but is still open in the system.
- The last three VBFA interfaces are assumed to recheck clean.

## 8. Testing and verification

| What | How | Result |
|---|---|---|
| Pasted code equals the prepared text | Code copied back out of SFP and compared line by line before each save | VERIFIED on every interface activated |
| Syntax | Ctrl+F2 in SFP before saving | "No syntax errors found" on every interface activated |
| Only intended lines changed | Offline check of corrected against original texts | 135,315 lines untouched, 894 change blocks, 342 pseudo lines |
| One interface end to end | `ZFEN_INS_INV_FRM`: correct, activate, regenerate form, recheck | Clean |
| All 137 forms | ATC recheck on the CW47 result after the first batch | 2,995 became 258 |
| P1 findings | ATC recheck after the BSEG rewrite | 6 P1 left (Z_TRY, 5 VBFA) |
| P3 field-length findings | ATC recheck on 22.11 | Only the 5 VBFA findings came back |

**Not tested**

- No form was test-printed. Runtime behaviour is unverified for the six currency BAPI swaps, the BSEG and VBRP CDS reads, and every other rewrite.
- Whether an access control (DCL) on `I_OperationalAcctgDocItem` restricts print users was not checked.
- No full recheck was run after the 22.11 changes.
- After the BSEG rewrite only P1 was rechecked. The cluster-table finding on `ZFI_RECEIPT_VENDOR` was not confirmed.
- A full run of series `ATC2025FPS01` was scheduled on 22.11 (immediate, background job for `SATC_CI_CFG_SERIES_SCHEDULE`). It was never seen in the run monitor and no new result was seen.

## 9. Deployment

- All changes are in transport `HG1K900067` "ATC Fix", saved as repairs because HG1 is not the original system of these objects.
- At activation only the interface being corrected was selected. Other inactive objects of the same user (enhancement `ZFINT_PRCTR`, two methods of `ZCL_BADI_EDOC_REL`) were left inactive.
- Release of the transport was not discussed.

## 10. Open points

| # | Open point | Owner |
|---|---|---|
| O1 | `WCM_IF_WCM_OBJECT`: release the lock, then apply the prepared text or drop it (about 240 findings) | Arnav |
| O2 | `ZSD_LD05_SCR_A`: confirm it is active after the VBFA change | Arnav |
| O3 | Recheck `ZSD_EXCISE_INVOICE_F_ZRD5`, `ZSD_EXCISE_INVOICE_F_ZRD5_FENE` and `ZSD_LD05_SCR_A`; then run a full recheck of all 137 forms | Arnav |
| O4 | Test-print forms per module, with priority on the currency BAPI, BSEG and VBRP changes | Functional team |
| O5 | Check whether a DCL on `I_OperationalAcctgDocItem` blocks print users | Arnav / security |
| O6 | Confirm the change-marker author tag `SAP_ABAP1`. It was assumed from the HG1 user and never confirmed | Arnav |
| O7 | Form `Z_TRY`: fix or delete (syntax error) | Arnav |
| O8 | RKEOBJNR IS-INITIAL check on `ZMM_DC_COST_CENTER1`: still open in the system | Arnav |
| O9 | Confirm the scheduled full ATC run produced a result | Arnav |

## 11. Change log

| Date | Change |
|---|---|
| 21.11.2026 | ATC result exported, findings classified, correction rules decided per type |
| 21.11.2026 | Proof on `ZFEN_INS_INV_FRM`; then 91 further interfaces corrected and activated in `HG1K900067` |
| 21.11.2026 | Full ATC recheck: 2,995 to 258. BSEG reads rewritten to CDS in five interfaces |
| 22.11.2026 | Pseudo comments for three left-open findings (`ZFIL_TAX_FJOC_A`, `ZCFS_INTERFACE`) |
| 22.11.2026 | VBFA explicit ORDER BY in four interfaces |
| 22.11.2026 | `WCM_IF_WCM_OBJECT` approved, opened in change mode, not applied |
| 23.11.2026 | TS written from the session record and the work folder |

## Appendix A — Interfaces and forms

Findings are the original counts, summed over the forms of the interface. Where the form
column is empty, the form has the same name as the interface.

| Interface | Form(s) | Findings |
|---|---|---|
| `ZCFS_INTERFACE` | ZSD_CFS_FORM01 | 2 |
| `ZFEN_INS_INV_FRM` | | 7 |
| `ZFIL_TAX_FJOC_A` | | 7 |
| `ZFITP_REQUEST_FORM` | ZFITP_REQUEST_FORM, ZFITP_REQUEST_FORM_N | 6 |
| `ZFI_ASSET_SALES_PRINT` | | 8 |
| `ZFI_CUSTOMER_INV` | | 7 |
| `ZFI_I_CHEQUE_KW` | ZFI_CHEQUE_KW | 6 |
| `ZFI_PYTADV_FORM` | | 1 |
| `ZFI_RECEIPT_VENDOR` | | 7 |
| `ZFI_TCS_DEBIT_NOTE_INTERFACE` | ZFI_TCS_DEBIT_NOTE_FORM | 4 |
| `ZFORM_TK11` | | 6 |
| `ZFORM_TK11_APPROVED1` | ZFORM_TK11_APPROVED | 7 |
| `ZFORM_VK11` | | 2 |
| `ZFORM_VK11_APPROVED` | | 2 |
| `ZHR_LETTERS` | ZHR_ADD_VERIFICATION | 3 |
| `ZIF_NVI_INVOICE` | ZFORM_NVI_INVOICE | 3 |
| `ZINF_DELIVERY_CHALLAN` | | 34 |
| `ZINF_RCM_PROCESS` | | 19 |
| `ZINF_TAX_INVOICE` | ZINF_TAX_INVOICE, ZINF_TAX_INVOICE_0900 | 140 |
| `ZINF_TAX_INVOICE_1` | | 41 |
| `ZINF_TAX_INVOICE_KERLA` | | 38 |
| `ZINF_TAX_INVOICE_ZRDA` | ZSD_TAX_INVOICE_0900_ZRDA, ZSD_TAX_INVOICE_ZRDA | 142 |
| `ZINF_TAX_INVOICE_ZRDB` | ZSD_TAX_INVOICE_0900_ZRDB, ZSD_TAX_INVOICE_ZRDB | 144 |
| `ZJOC_DELIVERY_CHALLAN` | | 23 |
| `ZMM_BRPI_BPS_IF` | ZMM_BPM_ADB, ZMM_BRPI_BPS_AF | 8 |
| `ZMM_DC_COST_CENTER1` | | 8 |
| `ZMM_INV_TRACK` | | 2 |
| `ZMM_PARK` | ZMM_MGP_SLIP | 2 |
| `ZMM_PURCHASE_CHALLAN` | | 14 |
| `ZMM_RESERVATION_SLIP_I` | ZMM_RESERVATION_SLIP | 1 |
| `ZMM_STOCKMVT_CHALLAN_I` | ZMM_STOCKMVT_CHALLAN | 3 |
| `ZMM_STOCKMVT_CHALLAN_I_NEW` | ZMM_STOCKMVT_CHALLAN_NEW | 6 |
| `ZMM_STRF_FORM_IF` | ZMM_STRF_FORM | 4 |
| `ZM_RETURN_NON_RETURN_CHALLAN` | | 7 |
| `ZPM_CAPA_FORM` | | 3 |
| `ZPM_GEN_WP_INF` | 13 work-permit forms: ZPM_ELE_WPF_KOTA, ZPM_ELE_WP_FORM, ZPM_EXCV_WPF_KOTA, ZPM_EXCV_WP_FORM, ZPM_GEN_WP_FORM, ZPM_GWP_HGT_WPF_KOTA, ZPM_HGT_WP_FORM, ZPM_HOT_WPF_KOTA, ZPM_HOT_WP_FORM, ZPM_LS_WPF_KOTA, ZPM_LS_WP_FORM, ZPM_VES_WPF_KOTA, ZPM_VE_WP_FORM | 715 |
| `ZPM_HHP_HCP_INT` | ZPM_HCP_WP_FORM, ZPM_HHP_WP_FORM | 28 |
| `ZPTRV_EXPENSE_FORM` | | 3 |
| `ZQM_CHALLAN_DOCUMENT` | | 9 |
| `ZQM_COA_AMJH_INTERFACE_NEW` | ZQM_COA_AMJH | 16 |
| `ZQM_COA_H2O2_PRINT_BATCH_INF` | ZQM_COA_H2O2_PRINT_BATCH_SF | 15 |
| `ZQM_COA_PRINT_BATCH` | | 13 |
| `ZQM_QCERT_01_IF` | ZQM_QCERT_01_AF | 11 |
| `ZQM_QCERT_01_IF_BIS` | ZQM_QCERT_01_AF_BIS, ZQM_QCERT_SAC_NABL | 32 |
| `ZSBGMM_PA_PRNT1` | ZSBGMM_PA_PRNT_DET, ZSBGMM_PA_PRNT_FRQ, ZSBGMM_PA_PRNT_MCH, ZSBGMM_PA_PRNT_PRC | 8 |
| `ZSD_BRPI_SO_INF` | ZSD_BRPI_SO_ADF | 5 |
| `ZSD_COM_INV_IF` | ZSD_COM_INV_AF | 9 |
| `ZSD_DELIVERY_CHALLAN_INF` | ZSD_DELIVERY_CHALLAN_FORM | 7 |
| `ZSD_DELIVERY_ORDER` | ZSD_DELIVERY_ORDER, ZSD_DELIVERY_RECEIPT | 8 |
| `ZSD_DI_MEMO_N` | | 1 |
| `ZSD_DUNNING_FORM` | | 2 |
| `ZSD_DUNNING_FORM1` | | 2 |
| `ZSD_DUNNING_INF` | ZSD_DUNNING_LETTER1_FORM | 2 |
| `ZSD_DUNNING_INF2` | ZSD_DUNNING_LETTER2_FORM | 2 |
| `ZSD_EWAY_BILL_B2C` | | 24 |
| `ZSD_EXCISE_INVOICE_A` | | 50 |
| `ZSD_EXCISE_INVOICE_DEPORT_A` | | 29 |
| `ZSD_EXCISE_INVOICE_FENC_A` | | 34 |
| `ZSD_EXCISE_INVOICE_FENESTA_A` | | 23 |
| `ZSD_EXCISE_INVOICE_F_ZRD5` | | 24 |
| `ZSD_EXCISE_INVOICE_F_ZRD5_FENE` | | 30 |
| `ZSD_EXCISE_INVOICE_SPRINT` | ZSD_EXCISE_INVOICE_SPIRIT | 55 |
| `ZSD_FD32_INTR` | ZSD_FD32_FORM, ZSD_FD32_FORM_1 | 4 |
| `ZSD_IF_QUOT_EXPRT` | ZSD_SFP_QUOT_EXPRT | 1 |
| `ZSD_INVOICE_N_INF` | ZSD_INVOICE_N_ADB | 6 |
| `ZSD_LD05_SCR_A` | | 22 |
| `ZSD_RETAIL_INV_SF_ADB` | | 17 |
| `ZSD_RETAIL_INV_SF_ADB_INDO` | | 14 |
| `ZSD_SALES_CONTRACT_FORM_A` | | 3 |
| `ZSD_SALES_CONTRACT_FORM_A_ZCWD` | | 3 |
| `ZSD_TON_DISP_CHALLAN` | | 2 |
| `ZSD_TON_EMP_RECIEPT` | | 1 |
| `ZTON_HT_CIR_INTERFACE` | ZTON_HT_CIR_FORM1 | 1 |
| `ZTRM_CP_ATTACHMENT` | | 1 |
| `ZTRM_CP_ATTACHMENT_CHANGE` | | 1 |
| `ZTRM_CP_ATTACHMENT_MF` | | 1 |
| `ZTRY` | | 2 |
| `ZTRY_1` | | 1 |
| `ZVIM_FIORI_FORM` | | 1 |
| `ZVINVOICE03_A` | | 5 |
| `ZVINVOICE03_A_INDO` | | 5 |
| `Z_CO_ADB` | ZF_VCSR_NEW, ZF_VCSR_NEW_OLD, Z_VLCU_NEW | 105 |
| `Z_PERFORMA_INV` | Z_SALE_NOTE_A_NEW1 | 11 |
| `Z_PO_ADB` (Code Initialization and FORM Routines) | 12 forms: Z_CON_QTCT_VLCU, Z_CON_QTCT_VLCU_OLD, Z_PO_ALL, Z_PO_CONTRACT, Z_PO_CONTRACT_2, Z_PO_PUR, Z_PO_PUR_OLD, Z_PO_ROMQ, Z_PO_ROMQ_OLD, Z_PO_SERVICE, Z_PO_VLCU, Z_VLCU_NEW_OLD | 480 |
| `Z_PO_ADB_BIND` (Code Initialization and FORM Routines) | Z_PO_PUR_BIND | 35 |
| `Z_PO_ADB_QCSR` | ZF_VQCSR, ZF_VQCSR_OLD | 62 |
| `Z_PO_CONTR_QCSR` | Z_PO_QCSR | 13 |
| `Z_PR_FORM` | | 1 |
| `Z_RFQ` | Z_RFQ_MATERIAL, Z_RFQ_SERVICE | 48 |
| `Z_SALE_NOTE` | Z_SALE_NOTE_A | 9 |
| `Z_SALE_NOTE_0700` | Z_SALE_NOTE_A_0700 | 9 |
| `Z_SALE_NOTE_FINESTA` | Z_SALE_NOTE_A_FINESTA | 7 |
| `Z_SALE_NOTE_INDO` | | 9 |
| `WCM_IF_WCM_OBJECT` (pending) | ZHOT_WORK_PERMIT, ZWCM_EXCAVATION_WRK_PERMIT, ZWCM_VES_ENTRY_WORK_PERMIT, ZWORK_PERMIT | 240 |
| Form `Z_TRY` (open) | | 1 |
| **Total** | **137 forms** | **2,995** |
