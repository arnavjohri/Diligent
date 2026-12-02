# ovl/zfi_sub_loan_sched - Subsidiaries Loan and Deemed Investment Schedule (custom analytical query)

**Client:** OVL · **Filed:** 20/11/26 · **Status 20/11/26 (later):** Arnav: build on the assumptions, ship by abapGit ZIP. All objects written, **none imported or
activated yet**. The queries in `FSD/ZFI_SLDI_Assumptions_and_Queries.docx` were not sent to functional; every assumed
answer is an `ASSUMPTION:` line in the sources.
**Requirement:** `docs/SAP_FIORI_-_Subsidiaries_Loan_and_Deemed_Investment_Schedule_-_Annual_FY26.xlsx`

## Status 01/12/26 - tile created and tested (Claude, desktop control; Arnav: "Same as Bank Reval")

- **Tile:** Launchpad Designer, client 500 (CUST), catalog `ZZ1_BANKREVAL_REPORT` ("Bank Revaluation Report").
  Static tile **Subsidiaries Loan Schedule**, target URL
  `#AnalyticQuery-analyze?bsa_query=2CZZ1_0R6A7YF63UIC&sap-app-origin-hint`. Semantic object
  `SubLoanSchedule` / action `display` are stored but unused ("Use semantic object navigation" off), as on
  the Per Barrel tile. Saved without a transport prompt. No target mapping created: the tile navigates by URL.
- **Group:** added to `ZZ1_BANKREVAL_REPORT` ("Bank Reports").
- **Not on a page.** This launchpad runs in spaces and pages. The Bank Revaluation tile is shown on page
  `Z_FI_S_GR` (space "BANK REPORT"), which sits on SAP_GRC3's request OCDK920462. Arnav, 01/12/26: "leave
  space for now". Until the tile is added there, it opens from the App Finder (search the title).
- **Tested from the App Finder as SAP_ABAP, 01.04.2025 - 31.03.2026 - as on 24/11/26:**
  - Loan: opening 2,234,863,836.91, additional funding 230,634,276.36.
  - Interest: opening 422,303,968.81, interest recognised 114,360,603.07, repayment -1,620,095.73.
  - Deemed: opening 20,277,777.07, additional funding 320,198,415.21, conversion to equity
    -147,289,824.64, conversion to preference -37,626,953.00.
  - The closing columns were cut off at the screen edge and were not read in full.
  - Screenshot `evidence/2026-12-01_OCD_tile_Loan_Schedule_FY26.jpg`.
- **Not checked:** a tester's user (authorisation, and whether their role carries the catalog).
- Release mail to Khyati drafted 01/12/26 (reply on the bank reval thread), sending is Arnav's.

## Status 23/11/26 - built, active and published on OCD 500 (Claude, desktop control)

Everything below exists in OCD client 500, package `ZFI_OTH`, workbench request **OCDK920552**
(task OCDK920553, "SAP: FI: Subsidiary Loan & Deemed Investment Schedule CAQ"). **Nothing transported.**

| Step | Done how | Result |
|---|---|---|
| 2 DOMA, 7 DTEL, 2 TABL | **ADT wizards** (not abapGit: the only offline repo on `ZFI_OTH` is the JIB one, and a different ZIP in it offers the JIB views for deletion - see `ovl/per_barrel_agenda/NOTES.md`) | all active |
| `ZI_SLDI_ITEM_TF`, `ZCL_SLDI_ITEM_TF`, `ZI_SLDI_CUBE` | ADT paste of `src/`, in that order | all active. **Proven:** view parameters passed into a table function (`TF( p_from : $parameters.P_FromDate )`) |
| SM30 | SE54: FG `ZFI_SLDI`, auth group `&NC&`, one step, screens 0001 (ROW) / 0002 (MOV), no recording routine | generated |
| Entries | SM30, 15 ROW + 5 MOV rows, words checked against ACDOCA first - `ZFI_SLDI_load.txt` | saved (client data, not on the TR) |
| C1 | ADT, API State, Use System-Internally (C1), Released, Use in Key User Apps | released (warnings only) |
| Queries | Custom Analytical Queries, all **Published** | see below |

| Query | Label | Technical name for the tile (`#AnalyticQuery-analyze?bsa_query=`) | Filter |
|---|---|---|---|
| `ZZ1_SLDI_LOAN` | Subsidiary Loan Movement Schedule | `2CZZ1_200HYYH5R7ZM` | ScheduleType = L |
| `ZZ1_SLDI_INTEREST` | Accrued Interest Movement Schedule | `2CZZ1_14IFEG0E06GT` | ScheduleType = I |
| `ZZ1_SLDI_DEEMED` | Deemed Investment Schedule | `2CZZ1_GZ22O2H113GC` | ScheduleType = D |
| **`ZZ1_SLDI_SCHEDULE`** | **Subsidiaries Loan and Deemed Investment Schedule** | **`2CZZ1_0R6A7YF63UIC`** | none - all three blocks |

**One tile (24/11/26, Arnav: "i want one tile").** `ZZ1_SLDI_SCHEDULE` is a copy of the Deemed query with the
`ScheduleType = D` filter removed, so the workbook's three blocks come out in one table:

- **Rows:** Schedule (sorted descending, so L, I, D = Loan, Interest, Deemed) > Schedule Name > Row No. >
  Subsidiary. There is a total per block and no grand total, because adding loan, interest and deemed
  together would mean nothing.
- **Columns:**
  - USD: Opening, Additional Funding / Interest Recognised, Repayment / Conversion / Interest, Conv. to
    Equity, Conv. to Preference, Closing before Conv. to Loan, Conv. to Loan, Closing, Provision Made, Net
    Balance.
  - INR: the INR movements and the four INR/USD rates.
  - Unclassified Movement.
- **Prompts:** From and To Date, mandatory, with no default. A hard-coded FY26 default would go stale.
- **Name:** read from the analyze URL of the published query (`ZZ1_` prefix, not a `ZZ9_` preview, M-31).
- **FY26 check on screen:**
  - Loan total: opening 2,234,863,836.91, addition 230,634,276.36, closing 2,465,498,113.27 (as the workbook).
  - Interest total: closing 535,330,375.40.
  - Deemed total: closing 20,031,307.84.
  - Unclassified is 0 in every row.
  - The open points below still apply.
- **The three single-block queries above stay.** Delete them only if Arnav says so.

All three: prompts From Date / To Date (mandatory), rows Row No. + Subsidiary with a Grand Total, G/L Account
free for drill-down. Deemed adds calculated measures *Closing Balance before Conv. to Loan* (`Closing - Conv. to
Loan`) and `INR/USD` per movement (`NDIV0( INR / USD )`). Names read from `DDLDEPENDENCY`, not from a preview
(M-31).

Two cube changes were forced by Custom Analytical Queries (both in `src/zi_sldi_cube.ddls.asddls`, MEMORY §4.1):
parameters `DATUM` -> `VDM_V_KEY_DATE` ("The use of Data Element DATUM is not permitted") and element
`Schedule` -> `ScheduleType` ("SCHEDULE is a reserved word"). The rename was blocked until the draft query that
used the old field was deleted (DDIC: field still used in a view).

FY26 run (01.04.2025-31.03.2026) checks: ONGC Narmada opening = closing = 31,403,156.30 (= the workbook's
Provision Made amount); BREML deemed conversion to loan -135,528,106.80 = Loan to BREML addition; Carabobo
opening 246,469.23 fully converted to equity.

**Reconciliation to the workbook (sheet Loan & Interest Movement), FY26, after the movement rules were
changed to net like the workbook (23/11/26 later, `ZFI_SLDI_load.txt`):**

| Block | Result |
|---|---|
| Loan | Every row and column equal to the cent, except Provision Made / Net for ONGC Narmada (no provision G/L) |
| Deemed (USD) | Every row and column equal (Unclassified now 0) |
| Deemed (INR) | OVRL equal (5.35 INR rounding on conversion to equity); BREML conversions equal; BREML Additional Funding INR 15,321,989,177.29 vs workbook 14,919,977,377.29 (+402,011,800 INR) - the workbook's INR for the netted cash-call reversals differs from the posted INR amounts |
| Interest | OVRL, BREML equal. Imperial +3,768.54 (WHT line "WHT @ 15% Acc Interest 28Jan to 31 Mar 2025", no subsidiary in the text, falls to seq 999 = Imperial; not in the workbook). OVSL +282,130.71 on interest recognised and closing - not explainable from the workbook (its line-item sheets are FY21); FBL3N 91905 at 31.03.2026 for the OVSL lines will show it |

**Open - for functional / Arnav:**
1. ~~Provision G/L still not named (query 3).~~ **Found and mapped 24/11/26.**
   - **How it was found:** OCD SQL console, searching for a G/L with an FY26 balance equal to the Narmada loan.
     That gave 400998, SKAT "Provision for Loans/Advances to ONGC Narmada Limited". Its only line items are
     three documents of 01.04.2016, "USD Correction entry for Ind AS" (1016003619, 1016003767, 9101600175),
     netting to -31,403,156.30 and carried forward unchanged since.
   - **Mapping:** SM30 `ZFI_SLDI_ROW` OVL / 400998 / 001 / L / 03 / ONGC Narmada Limited / Provision = X.
   - **Tile, FY26:** Narmada Provision Made -31,403,156.30, Net 0.00. Loan total Net 2,434,094,956.97.
     **The Loan block now equals the workbook in every column.**
2. Interest: Imperial +3,768.54 and OVSL +282,130.71 against the workbook. **Explained 24/11/26** from the
   ACDOCA lines of G/L 91905, FY26, in the OCD SQL console. Both are the same thing: **15% withholding tax on
   OVSL interest, 285,899.25 in total**, which is still on 91905.
   - **Doc 1025001435 (30.06.2025):** Dr 91905 / Cr 209726, 3,768.54, text "WHT @ 15% Acc Interest 28Jan to
     31 Mar 2025". It grosses up OVSL's opening: 21,355.02 / 0.85 = 25,123.56, and 15% of that is 3,768.54.
     So it belongs to **OVSL, not Imperial**. It falls on Imperial only because the text names no subsidiary
     (seq 999). Without it, Imperial equals the workbook (13,995.30).
   - **Doc 1025005739 (30.01.2026)** is OVSL's "Repayment of interest", 1,620,095.73 to bank G/L 91299.
     That is 85% of the gross interest accrued up to then:
     - opening, gross: 25,123.56
     - Q1 36,289.57 + Q2 735,280.28 + Q3 908,786.78 + Q4 part 200,514.80 = 1,880,871.43
     - total 1,905,994.99 x 0.85 = 1,620,095.74.
     The 15% withheld by OVSL, 282,130.71 (= 1,880,871.43 x 0.15), was never posted out of 91905.
   - **What the workbook does:** it shows OVSL net of WHT. Its interest recognised is the SAP figure minus
     282,130.71, and its closing 779,387.04 is only the Q4 accrual of 31.03.2026. It leaves the 3,768.54
     line out altogether.
   - **The tile shows the G/L as booked.** 91905 OVSL + Imperial at 31.03.2026 is 1,081,478.58. The
     workbook's 795,579.33 is 285,899.25 lower.
   - **Fix:**
     - *Accounting:* a posting from 91905 to the WHT credit G/L for 285,899.25. Functional to confirm the
       G/L and whether it is due.
     - *Mapping, done 24/11/26 in SM30 (OCD 500, client data):* `ZFI_SLDI_ROW` rule 91905 seq 003, word
       `WHT @`, to row I 03 OVSL. Tile re-run for FY26:
       - Imperial interest 13,995.30, closing 16,192.29: equal to the workbook.
       - OVSL interest 2,664,027.00, closing 1,065,286.29: each the workbook figure + 285,899.25 WHT.
       - Interest block total closing unchanged at 535,330,375.40.
     - **Net of WHT, done 24/11/26 (Arnav: "correct it and make the figures match"):**
       - New data element `ZSLDI_WHTPC` (DEC 5,2) and a new field `WHTPC` on `ZFI_SLDI_ROW`.
       - SE54 regenerated with "new field" (screen 0001 rebuilt).
       - SM30: 15.00 on 91905 / 001 (LOAN TO OVSL).
       - `ZCL_SLDI_ITEM_TF` adds one derived line per interest receipt on a row with a rate:
         receipt x rate / (100 - rate), into column 1. Document = the receipt's, line `W` + its line number,
         text "WHT 15.00% withheld by subsidiary (derived)".
       - No change to the table function's fields, the cube or the query. All on OCDK920552.
       - **FY26 result: the interest block equals the workbook in every row and column**
         (interest recognised 114,360,603.07, closing 535,044,476.15).
       - The tile now differs from the 91905 G/L balance by 285,899.25 until the WHT is posted. When it is
         posted, clear the rate, or the tax is deducted twice.
3. 91905 / 391908 lines **without item text** fall to the seq 999 rows (Imperial / OVRL). With the FY26 data
   the OVRL interest row matches the workbook this way; confirm before deleting any 999 row.
4. **Deemed INR: all three differences are on the workbook's side. The tile shows the INR as posted.**
   Checked 24/11/26, OCD SQL console. Not "fixed": matching would copy the workbook's mistakes into the tile.
   - **BREML Additional Funding +402,011,800 INR (G/L 100125).**
     - The March'26 cash call of 5,029,500.00 USD was posted on 12.03.2026 as 1025006468 at 62,361,935.00 INR,
       an implied rate of 12.40.
     - It was reversed the same day by 9102500718 and reposted as 1025006731 at 464,373,735.00 INR (rate 92.33).
     - The workbook uses the INR of the reversed posting: 464,373,735 - 62,361,935 = 402,011,800.
     - Its BREML INR/USD rate of 86.17 is therefore low; SAP's is 88.49.
   - **Carabobo Conversion to Equity -21,856,891.32 INR (G/L 100122).** Doc 1025003938 of 10.11.2025,
     "Con. Adv into Equity", -246,469.23 USD at 88.68. The workbook shows the USD but leaves the INR and rate at 0.
   - **OVRL Conversion to Equity, 5.35 INR (G/L 80538).** The conversions were posted 5.35 INR below the
     funding. G/L 80538 at 31.03.2026 is USD 0.00 / INR 5.78 (5.35 from FY26). The workbook sets conversion
     INR equal to funding INR.
   Earlier text kept for history: Deemed BREML Additional Funding in INR differs from the workbook by
   402,011,800 INR (USD equal).
   Carabobo Conversion to Equity in INR is -21,856,891.32 in SAP (rate 88.68) and 0 in the workbook, so the
   INR total of that column is -13,087,561,471.32 against -13,065,704,585.35. The USD side is equal. The
   workbook seems to leave Carabobo's INR out. Found on the one-tile check, 24/11/26.
5. Tile: one tile on `2CZZ1_0R6A7YF63UIC` (`ZZ1_SLDI_SCHEDULE`); ~~catalog / group assignment pending (Arnav to
   name them)~~ created 01/12/26 in catalog and group `ZZ1_BANKREVAL_REPORT`, see the top; adding it to page
   `Z_FI_S_GR` is open. Transport of the queries themselves is a
   separate key-user step (they are not on OCDK920552).
6. The ZIPs in this folder were **not** used; the system was built from `src/` by ADT. They predate the two cube
   changes - do not import them.

## What it is

Three schedules in USD for company code OVL, period 01.04.2025 - 31.03.2026:

| Schedule | Rows (G/L) | Columns |
|---|---|---|
| Loan movement | Imperial 100121 · OVRL 100133 · ONGC Narmada 100115 · OVSL 100611 + 100136 · BREML 100618 | Opening · Additional Funding · Repayment/Conversion/Interest · Closing · Provision Made · Net |
| Accrued interest | Imperial 91905 · OVRL 391908 · OVSL 91905 · BREML 391908 (shared G/Ls, split by text) | Opening · Interest recognised · Repayment/Conversion · Closing · Provision Made · Net |
| Deemed investment | Carabobo 100122 · BREML 100125 · OVRL 80538 · OVRL interest component 80541 | Opening · Additional Funding · Conv. to Equity · Conv. to Preference · Closing · Conv. to Loan · Closing; the four movements again in INR; INR/USD per movement |

Basis (sheet *Basis of Extraction*): opening/closing = FBL3N open items at key date, amount in local
currency 2; movement = all items posted in the period, classified **by item text**.

## Can it be a Custom Analytical Query

Yes, as bank reval / PBA / JIB: custom cube, query built in the app. Not on the standard cube, because
a query cannot (a) put two G/Ls on one row or one G/L on two rows, (b) split a movement by item text,
(c) take open items at two different key dates. All three go into the data source.

## Objects (dependency = creation order) - built 20/11/26

| # | Object | Type | Purpose | Depends on |
|---|---|---|---|---|
| 1 | `ZFI_SLDI_ROW` (+ data elements, domain for schedule) | Table, SM30 | Company code + G/L + sequence -> schedule (L/I/D), row no., subsidiary text, optional item-text pattern (shared G/Ls), provision flag | - |
| 2 | `ZFI_SLDI_MOV` (+ domain for movement column) | Table, SM30 | Company code + schedule + sequence -> item-text pattern, debit/credit -> movement column | - |
| 3 | `ZI_SLDI_ITEM_TF` | CDS table function | ACDOCA lines of the mapped G/Ls, leading ledger, no carry-forward rows; first matching rule of 1 and 2 per line; opening / movement / closing by From and To date | 1, 2 |
| 4 | `ZCL_SLDI_ITEM_TF` | AMDP class | Implementation of 3 (text patterns from a table need SQLScript `LIKE`; a CDS view takes only literal patterns) | 3 |
| 5 | `ZI_SLDI_CUBE` | CDS cube, parameters From date / To date | Dimensions: schedule, row, subsidiary, G/L, movement column, document, item text, assignment, partner. Measures USD: opening, the five movement columns, unclassified, closing, provision, net; INR: the movement columns | 3, 4 |
| - | SE54 maintenance for 1 and 2; C1 release of 5 (ADT, API State); three queries in the app; calculated measures there: closing before conversion to loan, INR / USD | manual | | 5 |

Shapes already proven on OCD: table function + AMDP under a classic cube (`ovl/per_barrel_agenda`,
10/11/26), parameterised cube in the app (`ovl/zfi_bank_reval`), DDIC by abapGit ZIP (bank reval, 28/10/26).
Not yet proven: passing view parameters into a table function.

## Requirement -> object

| Requirement | Implemented by |
|---|---|
| Rows per subsidiary, two G/Ls on one row | `ZFI_SLDI_ROW` |
| Shared G/L split by text | `ZFI_SLDI_ROW` pattern + 3/4 |
| Opening / closing = open items at key date, LC2 | 3/4 (posting date, clearing date; global currency = USD at OVL, confirmed 10/11/26 in bank reval) |
| Movement columns by text | `ZFI_SLDI_MOV` + 3/4 |
| Provision Made, Net Balance | `ZFI_SLDI_ROW` provision flag, cube measures - **G/L not named in the workbook (query 3)** |
| Actual INR at transaction date | cube measures in company code currency |
| Exchange rate impact | query calculated measure INR / USD |
| Three blocks | three queries on one cube |
| Hidden sheet "OVRL Loan Repayment Schedule" | **not mapped - assumed out of scope (query 10)** |

## Checks for Arnav before object 3 (display only, SE16N on ACDOCA, RLDNR 0L, RBUKRS OVL)

1. RACCT 91905 and 391908, GJAHR 2025: is RASSC (trading partner) filled and different per subsidiary?
2. RACCT 100125, GJAHR 2025: is GKONT filled on the conversion lines (100618 on the conversion to loan)?
3. RACCT 100115: is AUGDT filled on cleared lines, and do old years (2006 onwards) exist as line items
   with SGTXT? If history exists only as period 000 rows, the open-item basis cannot be rebuilt from ACDOCA.

## Shipping (20/11/26)

`src/` = 2 DOMA, 7 DTEL, 2 TABL, 2 DDLS, 1 CLAS, no DEVC (package chosen at import). Two ZIPs, same offline repo:

1. `ZFI_SLDI_1_of_2_without_cube.zip` - everything except `ZI_SLDI_CUBE`. Pull, activate.
2. `ZFI_SLDI_2_of_2_full.zip` - same plus the cube. Pull once the class is active (abapGit activates DDLS
   before CLAS, and a view on a table function does not activate before its class - PBA, 10/11/26).

XML shapes copied from bank reval (DOMA/DTEL/TABL/DDLS, pulled 28/10/26), `zdo_mts_mto` (fixed values) and
forecast paints (CLAS). **Not proven:** DDLS `SOURCE_TYPE = F` for the table function, and a CLAS without
`CLSCCINCL`. If either fails, paste `src/zi_sldi_item_tf.ddls.asddls` / `src/zcl_sldi_item_tf.clas.abap` in ADT.
Then by hand: SE54 for both tables, entries from `ZFI_SLDI_load.txt`, C1 release of the cube, the three queries.

Data elements reuse standard domains NUMC3, NUMC2, TEXT60, CHAR50, XFELD - assumed present (SE11 check).
