# ovl/zfi_bank_reval — Bank Revaluation report for Group Reporting (custom analytical query)

**Client:** OVL · **System:** ovlrisedev (Fiori: *Custom Analytical Queries*) · **Filed:** 28/10/26
**Requester:** functional (FI) via Excel `original/FIORI_Development_-_Bank_Revaluation_-_Updated_V2.xlsx`

## What it is

A period-end bank revaluation sheet, one row per foreign/local-currency bank G/L account:
balance in the account currency, OVL's participating-interest (PI) share of it, the
exchange rate to USD at the key date, and the USD balance after revaluation, next to the
USD figure SAP already carries. The FI team built it in the Fiori app *Custom Analytical
Queries* as `ZZ1_BR_REPORT` ("Journal Entry Analyzer"), which generated the CDS query
`ZZ9_BR_REPORT` (SQL view `ZZ9_M8G5FS3XP4U2`) on `I_GLAccountLineItemCube`, with the G/L
hierarchy `H109/ONGC/BANK_REVAL` on the rows. Source as supplied:
`original/ZZ9_BR_REPORT.ddls.asddls` (806 lines); screenshot `original/*.png`.

## Why the generated query cannot be extended

`ZZ9_BR_REPORT` is correct for what it is — a valid app-generated query — but it is the
wrong layer for the two new columns:

- An `@Analytics.query: true` view can only re-expose elements of its one data source and
  add formulas over its measures. It cannot join a table, read TCURR, or carry a constant.
- `ZZ9_*` objects are generated; any manual edit is overwritten on the next *Publish* and
  the app does not let a query change its data source.

So the columns go into a **custom cube**, and the query is **re-created** in the app on
that cube (a new ID, e.g. `ZZ1_BR_REPORT2`; fields re-selected — far fewer than the 247
now selected; hierarchy re-picked).

## Status 01/12/26

- Arnav's reply went out at 11:38 (his shortened version, three OCD screenshots, asking for her FBL3N
  selection screen). Khyati answered the same day with FBL3N of the **Production** server as on 31.03.2026:
  COP 2,516,920,499 / INR 64,294,806.56 / USD 685,811.27
  (`original/Khyati_mail_2026-12-01_FBL3N_PRD_95671.webp`). Her figure was Production all along, not OCD.
- That is the OCD balance without document 1325000001, exact in COP and USD (OCD -315,492,521 /
  -108,583.68; the document nets -2,832,413,020 / -794,394.95). The document was entered in OCD on
  14.10.2026 by SAP_JV through SE38. **Production was not looked at** - this rests on her total.
- Her words: if the issue is confined to Development and Production is right, treat the observation as
  addressed and closed. Reply drafted 01/12/26. No report change.
- TASA Recon and Subsidiaries Loan Schedule tiles created the same day: see their own NOTES.

## Status 30/11/26

Third testing mail (Khyati, received by 30/11/26; screenshots `original/Khyati_mail_2026-11-30_*.png`). After the
25/11 query changes (Account Number column after G/L Account, Converted USD in USD, Difference = SAP Reported
Amount - Converted USD; app changes per Arnav's mail of 25/11, not otherwise logged here) the report is "largely
in line". Two points, **no code for either**:

- **95671** (COP): tile -315,492,521 COP / -108,583.68 USD, her FBL3N 2,516,920,499 COP / 685,811.27 USD. The tile
  equals the ledger three ways (FY 2025 opening + movements; the FY 2026 carry-forward; all COP documents of all
  years from `export_4` - `export_5`). FBL3N's line-item total is 2,832,413,020 COP / 794,394.95 USD above the
  ledger. **Checked in OCD 500 on 30/11/26** (screenshots in `evidence/2026-11-30_OCD_*.jpg`): FAGLB03 95671 /
  OVL / 2025 / 0L in COP = carry-forward 19,661,932,111, period 12 cumulative -315,492,521. `FBL3N` redirects to
  FAGLL03 here; open items at key date 31.03.2026 = 1,026 items, G/L view and Entry view both COP -315,492,521 /
  USD -108,583.68; no parked or noted items. **The whole difference is one document in OVL: 1325000001**, type CL
  "Colombia Doc Transfer", posting date 31.01.2026, reference `OVC/001/2026`, created by SAP_JV on 14.10.2026 via
  SE38 - it books company code OVC's January 2026 bank movements into OVL (95671 against 200355) and nets
  USD -794,394.95 / COP -2,832,413,020 on 95671. Her FBL3N figure is the OVL balance without it (31.12.2025
  balance 679,951.47 + the six other Jan-Mar documents 5,859.80 = 685,811.27). The tile is right for the data in
  OCD; whether that document should be in OVL's books is FI's / the JV team's call (looks like a DEV test run of
  the transfer program, not confirmed). The sister G/Ls 956711 / 956712 exist only in OVC and are not the cause.
  **OVC** (ONGC Videsh Ltd-Colombia) is a separate company code in COP on a calendar year; 95671 exists there too
  (FY 2026 carry-forward -149,480,649,550 COP). ISSUES #16.
- **96488**: *G/L House Bank Account* shows `96488` because that is the account ID in Manage Bank Accounts (one BAM
  row, proven by the 16/11 extraction). **Checked in OCD on 30/11/26**, SE16N T012K: OVL / HB101 / account ID
  `96488` / bank account 3220001 / USD, "SBI A/C: MYANMAR B-2 (14000003220001) USD". Master data, FI to correct;
  same as ISSUES #15. ISSUES #17.

She also asks for TASA Recon, Subsidiaries Loan Schedule and Provisional Capex to be released for testing once
these two are closed.

## Status 18/11/26

Second testing mail (Khyati, 18/11/26, key date 31.03.2026, `original/Bank_Statement_FIORI_Updates_2026-11-18.xlsx`):
93201 now correct (the 16/11 figure was a FY 2026 key date, ISSUES #10 closed); 95312 single house bank row
(helper v3 proven). Still 39 accounts on two rows because **Transaction Currency is still on the query rows**;
each pair adds up to the FBL3N balance, 0 exceptions (`RECON_2026-11-18.md`). The calculated measures came
back on the old *Amount in Transaction Currency* base and are wrong on every foreign-currency INR row
(ISSUES #14). Two app changes outstanding, no code: rows (Transaction Currency off, Account Currency on) and
measures (OVL Share and Balance After Revaluation on *Balance in Account Currency*, ALC deleted).

## Status 17/11/26

Testing sheet from Khyati Sharma (16/11/26, `original/Bank_Revaluation_-_FY25_FIORI_Testing_2026-11-16.xlsx`):
four points, ISSUES #10-#13. Code: `ZI_BR_HOUSEBANKACCT` v3 (one row per G/L, ends the 95312 double row).
Query: Transaction Currency off the rows, Account Currency on; OVL Share / Balance After Revaluation
rebuilt on *Balance in Account Currency* (they were chained on *Amount in Transaction Currency*, which
left the Field Selection on 10/11 and took the three derived columns with it). 93201 needs Khyati's
key date and FBL3N figure.

## Status 03/11/26

All four CDS objects active on OCD (`ZFI_BR_GLMAP`, `ZI_BR_HOUSEBANKACCT` v2, `ZI_BR_BANKREVAL_ITM` v4,
`ZI_BR_BANKREVAL_CUBE` released for key-user apps), 48 mapping rows loaded for company code OVL,
query built in the app on the cube: PI share, rate type, exchange rate, house bank and bank account
number all show. Open: TR number to be noted; SE54 maintenance view for `ZFI_BR_GLMAP`; FI to confirm
which currency type is USD (Global / Functional / Free-defined 1) so the other two measures can go;
optional removal of the two line-item fields `HouseBank` / `HouseBankAccount` from the cube (Arnav said
yes on 03/11/26, parked while the house bank issue was open — one cube activation, query must drop the
field first).

## Balance logic — read before answering a "does not match FBL3N" mail

The cube is line items. A balance as on a key date is: fiscal year of the key date + posting
date ≤ key date, both enforced in the cube's `where` since 10/11/26 (V3: year of key date − 3
months); before that the year was left to a query filter, which the users' variable did not apply. The opening balance of that year is the
period-000 carry-forward line in ACDOCA, written only by *Carry Forward Balances* (FAGLGVTR)
for that year, ledger and company code. Without it the query shows the year's movements only
(ISSUES #5, 10/11/26 — in that case the carry-forward existed and the users had run the query with **no** fiscal-year filter, which is the opposite error; an account that closed the prior year at 0.00 gets no carry-forward line at all, 93483). Carry-forward lines carry TransactionCurrency = INR with the local amount and the account balance in BalanceTransactionCurrency; that is why *Balance in Account Currency* reads `AmountInBalanceTransacCrcy` for foreign-currency accounts (ISSUES #8). Do not "fix" this by removing the fiscal-year filter: every year's
carry-forward line plus the prior year's items would then be counted twice, and converted
systems hold pre-migration balances only as carry-forward lines anyway.

**Transaction Currency must not be on the query rows** (ISSUES #11, 17/11/26). A foreign-currency
account has INR lines (carry-forward) and own-currency lines, so with Transaction Currency on the rows it
splits into two rows: the INR row's *Balance in Account Currency* is the opening balance in the account
currency, the other row the year's movements. One row per G/L needs Account Currency on the rows instead.
The flip side: *Amount in Transaction Currency* then shows `*` on those accounts (mixed currencies in one
cell, ISSUES #2) - it cannot be both one row per G/L and split by currency. The measure is still in the
ITM and the cube; only the query dropped it. The calculated measures must be built on *Balance in Account
Currency*, not on it (ISSUES #12).

## Column map — Excel → source

| Excel col | Heading | Source in the cube |
|---|---|---|
| B/C | GL Code / GL Description | `GLAccount` with `_GLAccountInChartOfAccounts` (key + text, hierarchy); description also as its own column `GLAccountLongName` = SKAT-TXT50 (03/11/26) |
| D | Account No | `BankAccountNumber` = T012K-BANKN, T012K joined on BUKRS + HKONT = G/L account (blank until the house bank account exists — Excel says "To be created") |
| E | House Bank | `GLHouseBank` / `GLHouseBankAccount` = T012K-HBKID / HKTID (03/11/26; SKB1-HBKID/HKTID are not maintained on S/4) |
| F | Project/Section | `ProjectSection` — mapping table (text; replace by an SAP org element if one maps) |
| G | Business Unit | `BusinessUnit` — mapping table ("fixed element" per the Excel) |
| H | Account Currency | `GLAccountCurrency` = SKB1-WAERS |
| I | PI Interest in Bank Account | `PIShare` — mapping table, factor (0.97, 0.45, 1, 0.4, 0.9) |
| J | Local Currency Balance | `AmountInGLAccountCurrency` (company-code amount for INR accounts, **balance-transaction amount** otherwise — carry-forward lines carry INR as transaction currency, 10/11/26) |
| K | OVL Share = J × I | **query calculated measure** `AmountInGLAccountCurrency * PIShare` |
| L | Exchange Rate (from OB08) | `ExchangeRate` — SAP `currency_conversion` of 1 unit at `P_RevalDate` with the account's rate type |
| M | Exchange Rate Type (CLT / M / TTA) | `ExchangeRateType` — mapping table (it is an **input** to the rate lookup, not read from TCURR) |
| N | USD Balance after revaluation = K × L | **query calculated measure** `OVL Share * ExchangeRate` |
| O | Reported USD Balance SAP | `AmountInGlobalCurrency` — Global currency is USD at OVL (ACDOCA RKCUR = USD, confirmed 10/11/26); Functional / Free-defined 1 can be dropped |

Prompts: Fiscal Year + Period range as today (query variables), plus `P_RevalDate`
(user input, the revaluation date) and `P_RevalCurrency` (fixed value `USD` in the query).

## Objects, in activation order

### 1. DDIC — `ZFI_BR_GLMAP` + domain/data element `ZBR_PISHARE` (in the ZIP) + TMG (SE54, by hand)

| Field | Key | Data element | Type | Meaning |
|---|---|---|---|---|
| `MANDT` | X | `MANDT` | CLNT 3 | |
| `BUKRS` | X | `BUKRS` | CHAR 4 | Company code |
| `SAKNR` | X | `SAKNR` | CHAR 10 | G/L account |
| `ZPISHARE` | | **`ZBR_PISHARE`** (new; domain `ZBR_PISHARE` DEC 7, 4 decimals) | DEC 7.4 | PI share as a factor, 1.0000 = 100 % |
| `KURST` | | `KURST_CURR` (TCURR's own) | CHAR 4 | Exchange rate type for the revaluation (CLT / M / TTA) |
| `ZPROJSECT` | | `TEXT40` | CHAR 40 | Project/Section (Excel col F) |
| `ZBUSUNIT` | | `TEXT40` | CHAR 40 | Business Unit (Excel col G) |

Delivery class **A**, *Display/Maintenance Allowed*, size category 0, no buffering.
Maintenance: SE54 table maintenance generator (one-step, function group `ZFI_BR_GLMAP`),
optional SE93 parameter transaction on SM30. Maintained in each system directly, so PI
changes need no transport. Load the 49 rows of the Excel once it exists. Field labels
come from the data elements, so `ZBR_PISHARE` needs short/medium/long texts
("PI Share").

Alternative considered and **not** recommended: hardcoding the 49 PI values in a CDS
`CASE` on `GLAccount`. Every farm-in/out would then be a transport.

### 1b. `ZI_BR_HOUSEBANKACCT` — `src/zi_br_housebankacct.ddls.asddls` (03/11/26)

Helper on **`V_T012K_BAM`** (the compatibility view T012K is redirected to; a CDS `select from t012k` reads the physical table with only the legacy ECC rows, 03/11/26). **v3 (17/11/26, 76 lines): one row per company code + G/L** - `group by bukrs, hkont`, `min()` on house bank, account ID, bank account number and currency. BAM holds two account IDs for G/L 95312 (HB130, HB131); before v3 every line of that account joined twice and the query showed it on two rows with the full balance on each (ISSUES #11). A G/L with two BAM rows under one account ID would have been doubled invisibly (suspected for 93201, ISSUES #10). The `lpad` is gone: HKONT is stored padded (SE16N 03/11/26), and a function in the select list of a grouped classic view was not worth an activation cycle. Join in the ITM unchanged. Activate before the ITM; the ITM and cube need no change for v3.

### 2. `ZI_BR_BANKREVAL_ITM` — `src/zi_br_bankreval_itm.ddls.asddls` (147 lines, v4)

Classic `define view`, SQL view `ZIBRBNKREVITM`. `I_GLAccountLineItemCube` left-outer
joined to `skb1`, `t012k`, `zfi_br_glmap`. Adds `GLAccountCurrency`, house bank fields,
`BankAccountNumber`, the four mapping fields, `AmountInGLAccountCurrency` (CASE on
account currency = company code currency) and `UnitAmount` = 1.0 as `abap.curr(23,10)`.
Every `I_GLAccountLineItemCube` element name used is one that appears in the generated
query, so they are confirmed on this system. Table fields `skb1-waers/hbkid/hktid`,
`t012k-bankn` are standard.

### 3. `ZI_BR_BANKREVAL_CUBE` — `src/zi_br_bankreval_cube.ddls.asddls` (173 lines)

Classic `define view`, `@Analytics.dataCategory: #CUBE`, SQL view `ZIBRBNKREVCUBE`,
parameters `P_RevalDate : vdm_v_key_date` and `P_RevalCurrency : waers`. The exchange
rate element:

```
cast( currency_conversion( amount => Item.UnitAmount, source_currency => Item.GLAccountCurrency,
      target_currency => $parameters.P_RevalCurrency, exchange_rate_type => Item.ExchangeRateType,
      exchange_rate_date => $parameters.P_RevalDate, round => ' ', decimal_shift => ' ',
      decimal_shift_back => ' ', error_handling => 'SET_TO_NULL' ) as abap.dec(23,10) )
```

Why this and not a join on TCURR: OVL maintains `CLT` as `USD → INR` in OB08
(`ovl/zfi_jv_tb/ZFI_JV_TB.abap`, `FCURR = 'USD' AND TCURR = 'INR'`), while the Excel needs
*account currency → USD*. A hand-written join would have to redo inversion, `TCURF`
ratios (per-100/1000 currencies such as VND, IRR), negative (indirect) rates and
reference-currency triangulation, plus the inverted `GDATU` key date. `currency_conversion`
is SAP's own routine for all of that; converting exactly **1.0000000000** unit with
`round => ' '` and `decimal_shift => ' '` returns the rate itself, to 10 decimals, in the
right direction. Unmapped G/L (no rate type) or missing rate → `NULL`, visible as a blank
rate — the signal that `ZFI_BR_GLMAP` or OB08 lacks a row.

`PIShare` and `ExchangeRate` are **MAX** measures: correct on a G/L row, meaningless on a
total row (the Excel has no totals; switch totals off for them in the query).
`where PostingDate <= P_RevalDate` keeps the balance consistent with the rate date.

Dimension associations defined in the cube itself (`I_Ledger`, `I_CompanyCode`,
`I_GLAccountInChartOfAccounts` — standard keys), so key+text display and the
`H109/ONGC/BANK_REVAL` hierarchy work as they do on the standard cube.

### 4. Query — in the app (manual)

New custom analytical query on `ZI_BR_BANKREVAL_CUBE`. Rows: Company Code, G/L Account
(hierarchy `H109/ONGC/BANK_REVAL`, key+text), Account Currency, Exchange Rate Type,
Project/Section, Business Unit, Bank Account Number, G/L House Bank. Columns: Balance in
Account Currency, PI Share, Exchange Rate at Key Date, the USD currency-type amount, and
two **calculated measures**: *OVL Share* = `AmountInGLAccountCurrency * PIShare`, *USD
Balance after revaluation* = `OVL Share * ExchangeRate` (decimals: rate 6, amounts 2).
Filters: Ledger (derived leading), Company Code (mandatory), Fiscal Year (make it
mandatory), Period range; parameters: `P_RevalDate` user input, `P_RevalCurrency` fixed
`USD`. If the calculated measures are not wanted in the app, a third view on top of the
cube can carry them as CDS measures (same pattern, one more object).

## Release-constraint fallbacks (MEMORY §4 — none of these constructs is yet proven on OCQ)

| Construct | If activation rejects it |
|---|---|
| `cast( 1.0 as abap.curr(23,10) )` in object 2 | `cast( 1.0 as abap.dec(23,10) )`; `currency_conversion` accepts DEC amounts |
| `cast( currency_conversion(...) as abap.dec(23,10) )` in object 3 | drop the cast, annotate `@Semantics.amount.currencyCode: 'RevaluationCurrency'`, set decimals in the query |
| `decimal_shift_back` unknown parameter | remove it (no effect for a 2-decimal target currency) |
| `@Consumption.defaultValue` on the parameter | remove it; set the fixed value in the query instead |
| App does not offer the cube's parameters | write the query in ADT as `@Analytics.query: true` on the cube with `with parameters` passed through — then it is paste/ADT only, not key-user |

## Checks before go (Arnav / functional — no system access from here)

1. OB08 for `CLT`, `M`, `TTA`: which pairs exist for each account currency in the Excel
   (USD, MMK, EUR, BDT, VND, COP, VEB, AZN, INR, IRR, LYD, RUB, GBP) and in which
   direction; OB07 for those types: inversion allowed / reference currency. A missing pair
   shows as a blank rate, not a wrong one.
2. FINSC_LEDGER (or OB22) for the company codes: which currency type is USD — that decides
   Global / Functional / Free-defined 1 for Excel col O.
3. FS00 → Control data for the INR accounts (`93294`, `93201`, `93292`): account currency
   INR confirms the CASE branch; nothing to do if so.
4. The hierarchy ID `H109/ONGC/BANK_REVAL` is taken from the app's value help; re-pick it in
   the new query rather than typing it.
5. `vdm_v_key_date` and `waers` exist (both already used by the generated query / standard).

## How it ships — abapGit ZIP `ZFI_BANK_REVAL.zip` (28/10/26)

`.abapgit.xml` (`STARTING_FOLDER /src/`, `FOLDER_LOGIC PREFIX`) at the folder root, `src/`
with 8 files: `package.devc.xml`, `zbr_pishare.doma.xml`, `zbr_pishare.dtel.xml`,
`zfi_br_glmap.tabl.xml`, `zi_br_bankreval_itm.ddls.asddls` + `.ddls.xml`,
`zi_br_bankreval_cube.ddls.asddls` + `.ddls.xml`. DOMA / DTEL / TABL / DEVC XML copied
from the shapes that pulled on 19/10/26 (`kpmg/zpp_forecast_paints/src/`, MEMORY §6). The
DDLS shape (`DDLNAME, DDLANGUAGE, DDTEXT, SOURCE_TYPE = V`) is abapGit's standard
serialisation of `DDDDLSRCV`; it has **not** yet been pulled on this landscape — first DDLS
through a ZIP here.

Import: `ZABAPGIT_STANDALONE` → New Offline Repo → package **`ZFI_BANK_REVAL`** (new; the
ZIP's `package.devc.xml` sets the package description, so do not point it at an existing
package) → Import ZIP → Pull → transport request when asked. abapGit activates DDIC and
DDLS together in dependency order (domain → data element → table → ITM → CUBE).

If the pull fails on a DDLS with a CDS syntax error, the DDIC is already in; open the view
in ADT, paste the error here, fix comes back as the one file. If it fails with
`XML_FORMAT_ERROR` / `CX_XSLT_FORMAT_ERROR` before anything is created, the DDLS XML is the
suspect (the DDIC shapes are proven): fall back to SE11 for the table (spec above) and ADT
paste of the two `src/*.asddls` — same objects, same order.

Still manual afterwards: SE54 TMG for `ZFI_BR_GLMAP` (and optional SE93 on SM30), the SM30
rows, the query in the app. Re-zip after any change:

    cd ovl/zfi_bank_reval && rm -f ZFI_BANK_REVAL.zip && zip -X ZFI_BANK_REVAL.zip .abapgit.xml src/*

## Do not

- Do not edit `ZZ9_BR_REPORT` in ADT — generated, overwritten on Publish.
- Do not replace `currency_conversion` by a `SELECT`-style TCURR join without handling
  direction, ratios and indirect quotation; the Excel's rate is account currency → USD,
  OB08 holds USD → INR.
- Do not add `@Analytics.query` views to an OData V4 service binding (MEMORY §4.1); the
  app's generated query handles OData itself.

## Handover — how the objects reach the functional consultant (added 28/10/26)

Nothing in this folder is visible to FI until step 3. The chain is: table rows → cube
active → query built on the cube in the app → published query run as a tile / in Excel.

| Step | Who | Where | What |
|---|---|---|---|
| 1 | Arnav | SE11 / SE54 | `ZBR_PISHARE` domain + data element, `ZFI_BR_GLMAP`, TMG. Hand FI the SM30 transaction |
| 2 | Arnav (02/11/26), then FI | SM30 `ZFI_BR_GLMAP` | Company code **OVL** for all rows (Arnav, 02/11/26; the Excel has no company code column). Load sheet ready: `ZFI_BR_GLMAP_load.xlsx` / `.txt` (48 accounts, col B → `SAKNR` 10-digit, col I → PI share, col M → rate type, col F → Project/Section, col G → Business Unit; source row 43 has no G/L and is not loaded). Paste the `.txt` rows into SM30 *New Entries*. FI owns the list from then on |
| 3 | Arnav | ADT | Activate `ZI_BR_BANKREVAL_ITM`, then `ZI_BR_BANKREVAL_CUBE`. Quick check in ADT Data Preview with `P_RevalDate` = a month end and `P_RevalCurrency` = `USD`: the rate column is filled for the mapped accounts |
| 3a | Arnav | ADT | **Release the cube for key users**, or the app will not list it (28/10/26: both views active, `RSRTS_ODP_DIS` builds `2CZIBRBNKREVCUBE`, app search empty). Project Explorer → right-click DDL source `ZI_BR_BANKREVAL_CUBE` → *Properties* → tab *API State* → *Add Release State* → contract **Use in Key User Apps (C1)** → the release checks run → *Finish*. If a check fails, paste it. SAP KBA 2783951 (ADT-created CDS views in key-user apps incl. Custom Analytical Queries), KBA 2668461; community thread 03/2021 |
| 3b | Arnav | ADT | 28/10/26, released but still not listed: cube re-delivered with `@ObjectModel.modelingPattern: #ANALYTICAL_CUBE`, `@ObjectModel.supportedCapabilities: [#ANALYTICAL_PROVIDER, …]`, `@Metadata.allowExtensions: true` (the classification the key-user catalogue reads; the ZZ9 query carries the query-side equivalents). After activation check Properties → API State still says Released. Cross-check in the *View Browser* app: the cube should show type Cube and the key-user release flag |
| 4 | FI (or Arnav with them) | Fiori *Custom Analytical Queries* → *New* | Data source: search `ZI_BR_BANKREVAL_CUBE` or `ZI_BR` — **no asterisk**, the dialog searches "contains" and takes `*` literally (`zi*` returned nothing on 28/10/26). Listed once it is a `#CUBE`, classified, **and** released for key-user apps. Before going to the app, prove the analytic engine accepts the cube: `RSRTS_ODP_DIS` → `2CZIBRBNKREVCUBE` (2C + SQL view name) must open without errors; `RSRT` → `2CZIBRBNKREVCUBE/!2CZIBRBNKREVCUBE` (the `/!…` suffix is the default query; the bare provider name gives *GENUNIID is invalid*) runs it with the two parameters prompted. Query name e.g. `ZZ1_BR_REPORT2`, label "Bank Revaluation" |
| 5 | FI | *Field Selection* | Tick: Ledger, Company Code, G/L Account, Account Currency, Exchange Rate Type, Project/Section, Business Unit, Bank Account Number, G/L House Bank, Fiscal Year, Fiscal Period, Posting Date, Accounting Document; measures Balance in Account Currency, PI Share, Exchange Rate at Key Date, and the one USD amount (Global / Functional / Free-defined 1 — whichever is USD) |
| 6 | FI | *Display* | Rows: Company Code, G/L Account (Display Hierarchy on, pick `H109/ONGC/BANK_REVAL`, key and text), Account Currency, Exchange Rate Type, Project/Section, Business Unit. Columns: the measures. *Add Calculated Measure* twice: **OVL Share** = `Balance in Account Currency * PI Share`; **USD Balance after revaluation** = `OVL Share * Exchange Rate at Key Date`. Decimals: rate 6, amounts 2. Totals off for PI Share and Exchange Rate. **17/11/26:** the live query (`ZZ1_BZHO1M6TDK65`, "Bank Revaluation Report") still has *Transaction Currency* on the rows (remove, put *Account Currency* there) and its ALC / OVL Share / Balance After Revaluation chain was built on *Amount in Transaction Currency*, which is no longer selected - rebuild the two measures as above on *Balance in Account Currency*, delete ALC or redefine it as that measure (the cube already restricts the year) |
| 7 | FI | *Filters* | Parameters: `P_RevalDate` = User Input Value (the revaluation date), `P_RevalCurrency` = Fixed Value `USD`. Variables: Ledger (derived, leading), Company Code mandatory, Fiscal Year mandatory, Period range optional |
| 8 | FI | *Preview* → *Publish* | Preview with Company Code, FY, key date 30.09.2026 → one row per bank G/L, columns as in the Excel. Publish generates `ZZ9_BR_REPORT2` |
| 9 | FI / users | Run | Three ways to the same query: (a) *Query Browser* app → search the query → *Open* / *Create Tile* on the user's launchpad; (b) Excel via Analysis for Office, BW query `2CZZ9_BR_REPORT2`; (c) Fiori *Create Tile* from the query itself. The Excel sheet for Group Reporting is the export of (a) or (b) |

Usability (12/11/26): after *Navigate To* → Display Journal Entry and back, the app restores the filter bar but not the result — save the variant with *Set as Default* + *Apply Automatically*, or open documents in a new tab (Ctrl+click). Standard Fiori behaviour, nothing in the query.

Monthly use: enter company code, fiscal year, revaluation date; the balance is cumulative to
that date (carry-forward included), the rate is OB08 on that date for each account's rate
type. New bank account → FI adds a row in SM30 and the account to the hierarchy; nothing
in ADT changes. PI share change → SM30 only.

Authorisation: end users need the role that carries the *Query Browser* / tile plus the FI
analytics objects they already have for the current query (the cube inherits the access
control of `I_GLAccountLineItemCube`; the generated query runs privileged, as today).
Building the query needs the analytics-specialist catalog the functional consultant
already uses.
