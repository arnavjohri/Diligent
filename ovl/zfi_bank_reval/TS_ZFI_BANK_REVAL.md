# TS — ZFI_BR_GLMAP / ZI_BR_HOUSEBANKACCT / ZI_BR_BANKREVAL_ITM / ZI_BR_BANKREVAL_CUBE (Bank Revaluation Report for Group Reporting)

## 1. Document control

| Item | Value |
|---|---|
| Version | 1.0 |
| Author | Arnav Johri, Diligent Global |
| Date | 23.11.2026 |
| Project / system | OVL (ONGC Videsh) · S/4HANA development system OCD (recorded system name `ovlrisedev`); the query is built in the Fiori app *Custom Analytical Queries* on the same system |
| Related FS or requirement source | No separate FS. Requirement workbook `FIORI_Development_-_Bank_Revaluation_-_Updated_V2.xlsx`, sheet *Bank Revaluation*, from the finance team (filed 28.10.2026), together with the existing generated query `ZZ9_BR_REPORT` (806 lines) and its field-selection screenshot; client testing workbooks `Bank_Revaluation_-_FY25_FIORI_Testing_2026-11-16.xlsx` and `Bank_Statement_FIORI_Updates_2026-11-18.xlsx` |
| Companion documents | `ZFI_BANK_REVAL.zip` (abapGit archive, 11 files, built 17.11.2026); `ZFI_BR_GLMAP_load.xlsx` / `ZFI_BR_GLMAP_load.txt` (mapping load, 48 rows); `RECON_2026-11-18.md` (reconciliation of the client extraction of 18.11.2026) |
| Transport | TBD — no transport request number is recorded (open point 1) |

## 2. Purpose / background

Group Reporting needs a period-end bank revaluation sheet with one row per bank G/L account: the
balance in the account currency, OVL's participating-interest (PI) share of it, the exchange rate
to USD at the revaluation date, the USD balance after revaluation, and next to it the USD balance
SAP already reports. The finance team had built the sheet as a custom analytical query
(`ZZ1_BR_REPORT`, generated view `ZZ9_BR_REPORT`) directly on the standard cube
`I_GLAccountLineItemCube`. A query can only re-expose the elements of its one data source, so it
cannot carry a PI share per account or an exchange rate read at a key date, and a generated
`ZZ9_*` view is overwritten at every *Publish*. This TS therefore delivers a mapping table that
finance maintains, three CDS views ending in a custom analytical cube with the parameters
revaluation date and revaluation currency, and the definition of the query that is re-created on
that cube in the app. Development and testing ran from 28.10.2026 to 18.11.2026 on OCD.

## 3. Objects affected

| Object | Type | New / changed | Package | TR |
|---|---|---|---|---|
| `ZBR_PISHARE` | Domain, DEC 7 with 4 decimals | New | `SUPPORT_OCD` (as imported on OCD, 28.10.2026) | TBD |
| `ZBR_PISHARE` | Data element | New | same | TBD |
| `ZFI_BR_GLMAP` | Transparent table (G/L mapping) | New | same | TBD |
| `ZI_BR_HOUSEBANKACCT` (SQL view `ZIBRHBANKACCT`) | CDS DDL source, classic view, basic | New | TBD (created 03.11.2026; package not recorded) | TBD |
| `ZI_BR_BANKREVAL_ITM` (SQL view `ZIBRBNKREVITM`) | CDS DDL source, classic view with parameter, composite | New | `SUPPORT_OCD` | TBD |
| `ZI_BR_BANKREVAL_CUBE` (SQL view `ZIBRBNKREVCUBE`) | CDS DDL source, classic view with parameters, `@Analytics.dataCategory: #CUBE` | New | `SUPPORT_OCD` | TBD |
| Key-user release of `ZI_BR_BANKREVAL_CUBE` (API State, contract C1) | ADT, manual | New | — | TBD |
| Table maintenance generator for `ZFI_BR_GLMAP` | SE54, manual (function group `ZFI_BR_GLMAP` as designed) | New; completion not recorded | TBD | TBD |
| Mapping rows in `ZFI_BR_GLMAP` | Table content, maintained in each system with SM30 | New | — | — (not transported) |
| Custom analytical query *Bank Revaluation Report* (recorded technical name `ZZ1_BZHO1M6TDK65`) | Fiori app *Custom Analytical Queries*, by the functional consultant | New | — | TBD |

Not changed: the standard cube `I_GLAccountLineItemCube` (read only) and the earlier query
`ZZ1_BR_REPORT` / `ZZ9_BR_REPORT`, which stays as it is and is superseded by the new query.

## 4. Detailed changes

### 4.1 Build and activation order

All objects are new; no existing object is modified, so there are no insert or replace positions
in existing code. Line numbers in §4.3–§4.5 refer to the delivered source files as on 23.11.2026;
their content is identical to the files in `ZFI_BANK_REVAL.zip`. Each DDL source is accompanied
in the archive by a metadata file of the same name ending in `.ddls.xml` (13 lines each).

1. Domain `ZBR_PISHARE`, data element `ZBR_PISHARE`, table `ZFI_BR_GLMAP` — by abapGit (`ZABAPGIT_STANDALONE` → New Offline Repo → package → Import ZIP → Pull → transport request when asked) or by hand in SE11 with the settings of §4.2.
2. `ZI_BR_HOUSEBANKACCT` — must be active before the ITM view.
3. `ZI_BR_BANKREVAL_ITM`.
4. `ZI_BR_BANKREVAL_CUBE`. abapGit activates steps 1–4 in dependency order; by hand: ADT → New → Data Definition, paste the source whole, activate, in this order.
5. Release the cube for key-user apps (ADT): DDL source `ZI_BR_BANKREVAL_CUBE` → *Properties* → tab *API State* → *Add Release State* → contract *Use in Key User Apps (C1)* → *Finish*. Without the release the app does not list the cube as a data source.
6. Table maintenance generator for `ZFI_BR_GLMAP` (SE54): one-step maintenance, function group `ZFI_BR_GLMAP`; optionally an SE93 parameter transaction on SM30 (name TBD).
7. Mapping rows: SM30 → *New Entries* → paste the rows of `ZFI_BR_GLMAP_load.txt`. The rows are maintained in each system directly and are not transported.
8. Engine check: `RSRTS_ODP_DIS` → `2CZIBRBNKREVCUBE` opens without errors; `RSRT` → `2CZIBRBNKREVCUBE/!2CZIBRBNKREVCUBE` runs the default query and prompts both parameters.
9. Query in *Custom Analytical Queries* on the cube (§4.6), by the functional consultant.

Status as recorded:

| Object | Delivered version | Status on OCD |
|---|---|---|
| `ZBR_PISHARE` (domain, data element), `ZFI_BR_GLMAP` | First version | Created by the abapGit import of 28.10.2026; table in use with loaded rows by 03.11.2026 |
| `ZI_BR_HOUSEBANKACCT` | v3, 76 lines | v1 and v2 active 03.11.2026; v3 activated 17.11.2026 |
| `ZI_BR_BANKREVAL_ITM` | v7, 184 lines | First activation 28.10.2026; v3 and v4 active 03.11.2026. v5 (G/L description), v6 (fiscal year of the key date) and v7 (balance transaction currency) were delivered on 03.11 and 10.11.2026; their individual activation dates are not recorded, their effect is visible in the exports of 10.11.2026 and the client extractions of 16.11 and 18.11.2026 |
| `ZI_BR_BANKREVAL_CUBE` | 255 lines | Activated and released (C1) 28.10.2026; listed in the app 02.11.2026. The source read back from OCD on 10.11.2026 (234 lines) contains the changes of 03.11.2026; a filter added there by hand was removed on OCD the same day; an export with the fiscal-year restriction is dated 10.11.2026 |
| Mapping rows | 48 rows, company code `OVL` | Loaded by 03.11.2026; three further rows (G/L 93251, 93281, 93291) added by finance, reported 16.11.2026 |
| Query *Bank Revaluation Report* | — | Built on the cube 02.11–03.11.2026; two changes outstanding (§4.6) |
| Other systems | — | No import into any other system is recorded |

### 4.2 Domain, data element and table `ZFI_BR_GLMAP`

Files: `zbr_pishare.doma.xml` (16 lines), `zbr_pishare.dtel.xml` (22 lines),
`zfi_br_glmap.tabl.xml` (81 lines), `package.devc.xml` (10 lines), `.abapgit.xml` (10 lines).

- Domain `ZBR_PISHARE`: DEC, length 7, 4 decimals, output length 8; text *PI share as a factor, 4 decimals (1.0000 = 100%)*.
- Data element `ZBR_PISHARE`: domain `ZBR_PISHARE`; short *PI Share*, medium *PI Share (factor)*, long *PI Share (factor, 1 = 100%)*, heading *PI Share*.
- Table `ZFI_BR_GLMAP`: short text *Bank revaluation: PI share, rate type, project, BU per G/L account*; delivery class A; *Display/Maintenance Allowed*; data class `APPL0`, size category 0, no buffering; enhancement category value `1`. The definition contains no foreign keys.

| # | Field | Key | Data element | Type | Content |
|---|---|---|---|---|---|
| 1 | `MANDT` | X | `MANDT` | CLNT 3 | Client |
| 2 | `BUKRS` | X | `BUKRS` | CHAR 4 | Company code |
| 3 | `SAKNR` | X | `SAKNR` | CHAR 10 | Bank G/L account |
| 4 | `ZPISHARE` | | `ZBR_PISHARE` | DEC 7, 4 decimals | PI share as a factor (workbook column I) |
| 5 | `KURST` | | `KURST_CURR` | CHAR 4 | Exchange rate type for the revaluation: CLT, M or TTA (column M) |
| 6 | `ZPROJSECT` | | `TEXT40` | CHAR 40 | Project/Section (column F) |
| 7 | `ZBUSUNIT` | | `TEXT40` | CHAR 40 | Business Unit (column G) |

Mapping load `ZFI_BR_GLMAP_load.txt`: 48 lines, no header line, tab-separated, six columns in
table order without the client — `BUKRS`, `SAKNR` (10 digits with leading zeros), `ZPISHARE`
(four decimals), `KURST`, `ZPROJSECT`, `ZBUSUNIT`. All rows carry company code `OVL` (the
workbook has no company code column); 48 distinct G/L accounts; rate types CLT 27, TTA 12, M 9;
PI shares 1.0000 (31 rows), 0.9700 (6), 0.4500 (6), 0.4000 (4), 0.9000 (1); five Business Units.
It was generated from the requirement workbook (column B → `SAKNR`, I → `ZPISHARE`, M → `KURST`,
F → `ZPROJSECT`, G → `ZBUSUNIT`); workbook row 43 has no G/L account and is not loaded.
`ZFI_BR_GLMAP_load.xlsx` holds the same 48 rows on sheet `ZFI_BR_GLMAP`, with a header row and a
seventh, reference-only column (G/L description) that is not a table field.

### 4.3 `ZI_BR_HOUSEBANKACCT` — file `zi_br_housebankacct.ddls.asddls` (76 lines)

Helper view: one row per company code and G/L account with house bank, account ID, bank account
number and currency. It reads `V_T012K_BAM`, the compatibility view to which `T012K` is redirected
on this release; a CDS view on `t012k` itself reads only the legacy rows (§4.7). Since v3 it is
grouped by company code and G/L account, because Bank Account Management holds two account IDs
(HB130, HB131) for G/L 95312 and every line item of that account joined twice. A G/L with several
account IDs shows the alphabetically first one. Lines 1–42 are the header comment; lines 43–76:

```
@AbapCatalog.sqlViewName: 'ZIBRHBANKACCT'
@AbapCatalog.compiler.compareFilter: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Bank Revaluation - house bank account per G/L'
@VDM.viewType: #BASIC
@ClientHandling.algorithm: #SESSION_VARIABLE
define view ZI_BR_HOUSEBANKACCT
  //BOC By Arnav on 03/11/26
  //  as select from t012k
  as select from V_T012K_BAM
  //EOC By Arnav on 03/11/26
{
  //BOC By Arnav on 17/11/26 - one row per company code + G/L account
  //  key bukrs                    as CompanyCode,
  //  key hbkid                    as HouseBank,
  //  key hktid                    as HouseBankAccount,
  //      lpad( hkont, 10, '0' )   as GLAccount,
  //      bankn                    as BankAccountNumber,
  //      @Semantics.currencyCode: true
  //      waers                    as BankAccountCurrency
  key bukrs                    as CompanyCode,
  key hkont                    as GLAccount,
      min( hbkid )             as HouseBank,
      min( hktid )             as HouseBankAccount,
      min( bankn )             as BankAccountNumber,
      @Semantics.currencyCode: true
      min( waers )             as BankAccountCurrency
  //EOC By Arnav on 17/11/26 - one row per company code + G/L account
}
//BOC By Arnav on 17/11/26 - one row per company code + G/L account
group by
  bukrs,
  hkont
//EOC By Arnav on 17/11/26 - one row per company code + G/L account
```

### 4.4 `ZI_BR_BANKREVAL_ITM` — file `zi_br_bankreval_itm.ddls.asddls` (184 lines)

G/L line items of `I_GLAccountLineItemCube`, left-outer joined to the account master (`skb1`),
the helper view, the mapping table and the G/L text (`skat`, logon language). Lines 1–52 are the
header comment (assumptions and change history). Lines 53–60 are the view annotations: SQL view
`ZIBRBNKREVITM`, `compareFilter`, `preserveKey`, authorisation check `#NOT_REQUIRED`,
`@VDM.viewType: #COMPOSITE`, `@ClientHandling.algorithm: #SESSION_VARIABLE`,
`@Metadata.ignorePropagatedAnnotations: true`. Lines 61–87, parameter and joins:

```
define view ZI_BR_BANKREVAL_ITM
  //BOC By Arnav on 10/11/26 - key date for the fiscal year column
  with parameters
    @EndUserText.label: 'Revaluation Key Date'
    P_RevalDate : vdm_v_key_date
  //EOC By Arnav on 10/11/26 - key date for the fiscal year column
  as select from I_GLAccountLineItemCube as Item
    left outer join skb1         as AcctCoCd on  AcctCoCd.bukrs = Item.CompanyCode
                                             and AcctCoCd.saknr = Item.GLAccount
    //BOC By Arnav on 03/11/26
    //  left outer join t012k        as BankAcct on  BankAcct.bukrs = AcctCoCd.bukrs
    //                                           and BankAcct.hbkid = AcctCoCd.hbkid
    //                                           and BankAcct.hktid = AcctCoCd.hktid
    //  left outer join t012k        as BankAcct on  BankAcct.bukrs = Item.CompanyCode
    //                                           and BankAcct.hkont = Item.GLAccount
    left outer join ZI_BR_HOUSEBANKACCT as BankAcct
                                             on  BankAcct.CompanyCode = Item.CompanyCode
                                             and BankAcct.GLAccount   = Item.GLAccount
    //EOC By Arnav on 03/11/26
    left outer join zfi_br_glmap as Map      on  Map.bukrs = Item.CompanyCode
                                             and Map.saknr = Item.GLAccount
    //BOC By Arnav on 03/11/26 - G/L description
    left outer join skat         as AcctText on  AcctText.ktopl = Item.ChartOfAccounts
                                             and AcctText.saknr = Item.GLAccount
                                             and AcctText.spras = $session.system_language
    //EOC By Arnav on 03/11/26 - G/L description
{
```

Element list, lines 88–183:

| Group (lines) | Elements | Source |
|---|---|---|
| Key (88–92) | `Ledger`, `CompanyCode`, `FiscalYear`, `AccountingDocument`, `LedgerGLLineItem` | standard cube |
| G/L and organisation (95–102) | `ChartOfAccounts`, `GLAccount`, `GLAccountLongName`, `ProfitCenter`, `Segment`, `JointVenture` | standard cube; `GLAccountLongName` = `skat-txt50` (line 98) |
| Time (105–114) | `LedgerFiscalYear`, `KeyDateFiscalYear`, `FiscalPeriod`, `FiscalYearPeriod`, `FiscalYearVariant`, `PostingDate`, `DocumentDate` | standard cube; `KeyDateFiscalYear` computed (lines 107–108) |
| Document (117–122) | `AccountingDocumentType`, `AccountingDocumentItem`, `DocumentItemText`, `AssignmentReference`, `HouseBank`, `HouseBankAccount` | standard cube |
| Account master (125–135) | `GLAccountCurrency`, `GLHouseBank`, `GLHouseBankAccount`, `BankAccountNumber` | `skb1-waers` (line 126); helper view (lines 133–135) |
| Mapping (139–142) | `PIShare`, `ExchangeRateType`, `ProjectSection`, `BusinessUnit` | `zfi_br_glmap` |
| Currencies and amounts (145–166) | Transaction, company code, global, functional and free-defined 1 currency, each with its amount | standard cube |
| Derived (169–183) | `AmountInGLAccountCurrency`, `UnitAmount` | see below |

Lines 105–109, fiscal year of the key date (fiscal year variant V3 assumed: April to March, year
named by the calendar year of April, so fiscal year = calendar year of key date minus 3 months):

```
      Item.LedgerFiscalYear,
      //BOC By Arnav on 10/11/26 - fiscal year of the key date (V3)
      cast( substring( dats_add_months( $parameters.P_RevalDate, -3, 'INITIAL' ), 1, 4 )
            as abap.numc(4) )            as KeyDateFiscalYear,
      //EOC By Arnav on 10/11/26 - fiscal year of the key date (V3)
```

Lines 168–183, balance in the account currency and the unit amount for the rate:

```
      // Balance in the account's own currency (Excel col J)
      @Semantics.amount.currencyCode: 'GLAccountCurrency'
      case
        when AcctCoCd.waers = Item.CompanyCodeCurrency
        then Item.AmountInCompanyCodeCurrency
        //BOC By Arnav on 10/11/26 - carry-forward lines carry the account
        // balance in the balance transaction currency, not the transaction one
        //  else Item.AmountInTransactionCurrency
        else Item.AmountInBalanceTransacCrcy
        //EOC By Arnav on 10/11/26
      end                              as AmountInGLAccountCurrency,

      // One unit of the account currency, 10 decimals. The cube converts
      // it at the key date; the converted value is the exchange rate.
      @Semantics.amount.currencyCode: 'GLAccountCurrency'
      cast( 1 as abap.curr(23,10) )    as UnitAmount
```

Balance carry-forward lines of a foreign-currency account are written with transaction currency
INR and the account balance in the balance transaction currency; that is why the `else` branch
reads `AmountInBalanceTransacCrcy` (10.11.2026: G/L 96488 showed INR 1,058,510.38 instead of the
opening balance USD 12,550.14 while the transaction-currency amount was used).

### 4.5 `ZI_BR_BANKREVAL_CUBE` — file `zi_br_bankreval_cube.ddls.asddls` (255 lines)

The data source of the query. Lines 1–62 are the header comment. Lines 63–80 are the view
annotations: SQL view `ZIBRBNKREVCUBE`, `compareFilter`, `preserveKey`,
`@AccessControl.authorizationCheck: #NOT_REQUIRED`, `@VDM.viewType: #COMPOSITE`,
`@Analytics.dataCategory: #CUBE`, `@ObjectModel.modelingPattern: #ANALYTICAL_CUBE`,
`@ObjectModel.supportedCapabilities` (`#ANALYTICAL_PROVIDER`, `#CDS_MODELING_DATA_SOURCE`,
`#CDS_MODELING_ASSOCIATION_TARGET`, `#SQL_DATA_SOURCE`), `@Metadata.allowExtensions: true`,
`@ObjectModel.usageType` (size category `#XXL`, service quality `#D`, data class `#MIXED`).
Lines 81–104, parameters, data source and dimension associations:

```
define view ZI_BR_BANKREVAL_CUBE
  with parameters
    @EndUserText.label: 'Revaluation Key Date'
    @Semantics.businessDate.at: true
    P_RevalDate     : vdm_v_key_date,
    @EndUserText.label: 'Revaluation Currency'
    @Consumption.defaultValue: 'USD'
    P_RevalCurrency : waers
  //BOC By Arnav on 10/11/26 - key date passed to the ITM
  //  as select from ZI_BR_BANKREVAL_ITM as Item
  as select from ZI_BR_BANKREVAL_ITM( P_RevalDate: $parameters.P_RevalDate ) as Item
  //EOC By Arnav on 10/11/26 - key date passed to the ITM
  association [0..1] to I_Ledger                     as _Ledger
    on $projection.Ledger = _Ledger.Ledger
  association [0..1] to I_CompanyCode                as _CompanyCode
    on $projection.CompanyCode = _CompanyCode.CompanyCode
  association [0..1] to I_GLAccountInChartOfAccounts as _GLAccountInChartOfAccounts
    on  $projection.ChartOfAccounts = _GLAccountInChartOfAccounts.ChartOfAccounts
    and $projection.GLAccount       = _GLAccountInChartOfAccounts.GLAccount
  //BOC By Arnav on 03/11/26 - chart of accounts dimension
  association [0..1] to I_ChartOfAccounts            as _ChartOfAccounts
    on $projection.ChartOfAccounts = _ChartOfAccounts.ChartOfAccounts
  //EOC By Arnav on 03/11/26 - chart of accounts dimension
{
```

Lines 105–171 are the dimensions: the elements of the ITM view except `KeyDateFiscalYear` and
`UnitAmount`, with `@ObjectModel.foreignKey.association` on `Ledger` (line 106), `CompanyCode`
(108), `ChartOfAccounts` (115) and `GLAccount` (118), so that key and text display and the G/L
hierarchy `H109/ONGC/BANK_REVAL` work as on the standard cube. Own labels: *G/L Account
Description* (lines 121–122), *G/L House Bank*, *G/L House Bank Account*, *Bank Account Number*,
*Exchange Rate Type*, *Project/Section*, *Business Unit* (142–153), *Account Currency* (157–158)
and *Revaluation Currency* = `$parameters.P_RevalCurrency` (169–171). Measures, lines 173–235:

| Element | Aggregation | Label | Lines |
|---|---|---|---|
| `AmountInGLAccountCurrency` | SUM | Balance in Account Currency | 174–177 |
| `PIShare` | MAX | PI Share | 179–181 |
| `ExchangeRate` | MAX | Exchange Rate at Key Date | 183–219 |
| `AmountInTransactionCurrency`, `AmountInCompanyCodeCurrency`, `AmountInGlobalCurrency`, `AmountInFunctionalCurrency`, `AmountInFreeDefinedCurrency1` | SUM | none set in the cube | 221–235 |

Lines 173–196 (the first of three branches that differ only in the rate type literal; the branch
for `'M'` is lines 197–207, for `'TTA'` lines 208–218, `end as ExchangeRate` line 219):

```
      // -- measures --------------------------------------------------
      @DefaultAggregation: #SUM
      @Semantics.amount.currencyCode: 'GLAccountCurrency'
      @EndUserText.label: 'Balance in Account Currency'
      Item.AmountInGLAccountCurrency,

      @DefaultAggregation: #MAX
      @EndUserText.label: 'PI Share'
      Item.PIShare,

      @DefaultAggregation: #MAX
      @EndUserText.label: 'Exchange Rate at Key Date'
      case
        when Item.ExchangeRateType = 'CLT'
        then cast( currency_conversion( amount             => Item.UnitAmount,
                                        source_currency    => Item.GLAccountCurrency,
                                        target_currency    => $parameters.P_RevalCurrency,
                                        exchange_rate_type => 'CLT',
                                        exchange_rate_date => $parameters.P_RevalDate,
                                        round              => ' ',
                                        decimal_shift      => ' ',
                                        decimal_shift_back => ' ',
                                        error_handling     => 'SET_TO_NULL' )
                   as abap.dec(23,10) )
```

The rate is not read from `TCURR` by a join. OVL maintains rate type `CLT` as USD → INR in OB08,
while the sheet needs account currency → USD; `currency_conversion` is SAP's own routine for
inversion, ratios and reference currencies. Converting exactly one unit without rounding and
decimal shift returns the rate itself, to 10 decimals, in the required direction. An account
without a mapping row, with a rate type other than CLT, M or TTA, or without a rate in OB08 shows
an empty rate. `PIShare` and `ExchangeRate` are MAX measures: correct on a G/L row, not meaningful
on a total row. Lines 237–243 expose the four associations. Lines 245–255, the selection:

```
where
  Item.PostingDate <= $parameters.P_RevalDate
  //BOC By Arnav on 10/11/26 - found active on OCD, added by hand, no marker
  // Dropped every account without a house bank account in BAM (Excel: most
  // are "To be created"; 96468 has none). The hierarchy already scopes the
  // report - removed again by Arnav on 10/11/26, 96468 visible since.
  //  and Item.GLHouseBankAccount is not initial
  //EOC By Arnav on 10/11/26 - found active on OCD
  //BOC By Arnav on 10/11/26 - fiscal year of the key date (V3), from the ITM
  and Item.LedgerFiscalYear = Item.KeyDateFiscalYear
  //EOC By Arnav on 10/11/26 - fiscal year of the key date (V3), from the ITM
```

Balance rule: the balance as on the key date is the sum of the line items of the fiscal year of
the key date with posting date up to the key date. The opening balance of that year enters only
as the period-000 carry-forward line, which exists after *Carry Forward Balances* (FAGLGVTR) has
run for that year, ledger and company code. The restriction to one fiscal year must stay:
without it each year's carry-forward line is added to the earlier years it already summarises
(10.11.2026: G/L 93483 showed 2,519.71 instead of 0.00).

### 4.6 Key-user release and query definition (manual, no code)

The release is step 5 of §4.1. In the app the data source is found by typing part of the name
without an asterisk. Required query definition on `ZI_BR_BANKREVAL_CUBE`:

- Rows: Company Code, G/L Account (display hierarchy `H109/ONGC/BANK_REVAL`, key and text), Account Currency, Exchange Rate Type, Project/Section, Business Unit, Bank Account Number, G/L House Bank. *Transaction Currency* must not be on the rows: a foreign-currency account has INR lines (carry-forward) and own-currency lines and would split into two rows.
- Columns: Balance in Account Currency, PI Share, Exchange Rate at Key Date, Amount in Global Currency (USD), and two calculated measures: *OVL Share* = Balance in Account Currency × PI Share; *USD Balance after revaluation* = OVL Share × Exchange Rate at Key Date. Decimals: rate 6, amounts 2. Totals off for PI Share and Exchange Rate.
- Parameters: `P_RevalDate` = user input (the revaluation date), `P_RevalCurrency` = fixed value `USD`. Variables: Ledger (derived, leading ledger), Company Code mandatory. A fiscal-year filter is not needed; the cube restricts itself to the fiscal year of the key date.

State of the published query on 18.11.2026: *Transaction Currency* is still on the rows, and the
measures *ALC*, *OVL Share* and *Balance After Revaluation* are still chained on *Amount in
Transaction Currency*. Both must be changed as above (ALC deleted) before the next extraction.

### 4.7 Constructs dictated by the system release

| Message at activation or symptom (date) | Construct used | Where |
|---|---|---|
| `CAST 1.0 of type FLTP to type CURR is not possible` (28.10.2026) | Integer literal: `cast( 1 as abap.curr(23,10) )` | ITM line 183 |
| `Function CURRENCY_CONVERSION: for parameter EXCHANGE_RATE_TYPE only expressions of type literal` (28.10.2026) | `case` on the rate type with one literal call per type | Cube lines 185–219 |
| Cube active and released, yet not listed in the app (28.10.2026) | C1 release plus `@ObjectModel.modelingPattern`, `supportedCapabilities`, `@Metadata.allowExtensions` | Cube lines 70–74, 77 |
| CDS view on `t012k` returns none of the rows SE16N shows (03.11.2026) | Select from the compatibility view `V_T012K_BAM` | Helper line 52 |
| Warning `Association of field GLACCOUNT ignored: Association for field CHARTOFACCOUNTS is inconsistent` (03.11.2026) | Association `_ChartOfAccounts` with a foreign-key annotation on `ChartOfAccounts` | Cube lines 101–102, 115, 241 |
| `Random expressions are not supported in a condition` (10.11.2026) | Fiscal year of the key date computed as a column in the ITM; the cube compares two fields | ITM lines 107–108; cube line 254 |

## 5. Requirement mapping

| Requirement (workbook column or source) | Implemented by |
|---|---|
| B / C — GL Code, GL Description | `GLAccount` with `_GLAccountInChartOfAccounts` (key, text, hierarchy); `GLAccountLongName` as a separate exportable column (requested 03.11.2026) |
| D — Account No | `BankAccountNumber` from `ZI_BR_HOUSEBANKACCT` (field `bankn` of `V_T012K_BAM`); empty until the house bank account exists |
| E — House Bank | `GLHouseBank`, `GLHouseBankAccount` from `ZI_BR_HOUSEBANKACCT` |
| F — Project/Section | `ProjectSection` = `ZFI_BR_GLMAP-ZPROJSECT` |
| G — Business Unit | `BusinessUnit` = `ZFI_BR_GLMAP-ZBUSUNIT` |
| H — Account Currency | `GLAccountCurrency` = `SKB1-WAERS` |
| I — PI Interest in Bank Account | `PIShare` = `ZFI_BR_GLMAP-ZPISHARE`, maintained with SM30 without a transport |
| J — Local Currency Balance | `AmountInGLAccountCurrency` (ITM lines 169–178), label *Balance in Account Currency* |
| K — OVL Share = J × I | Calculated measure in the query (§4.6) |
| L — Exchange Rate (from OB08) | `ExchangeRate` (cube lines 183–219) at `P_RevalDate` to `P_RevalCurrency` |
| M — Exchange Rate Type (CLT / M / TTA) | `ExchangeRateType` = `ZFI_BR_GLMAP-KURST`; it is an input to the rate lookup |
| N — USD Balance after revaluation = K × L | Calculated measure in the query (§4.6) |
| O — Reported USD Balance SAP | `AmountInGlobalCurrency`; global currency is USD at OVL (confirmed 10.11.2026) |
| Balance as on the revaluation date, matching FBL3N | Cube selection, lines 245–255: fiscal year of the key date and posting date up to the key date |
| One row per bank G/L account | `ZI_BR_HOUSEBANKACCT` v3 (one row per company code and G/L) and Account Currency instead of Transaction Currency on the query rows |
| Rows restricted to the bank accounts of the sheet | G/L hierarchy `H109/ONGC/BANK_REVAL` on the query rows, as in the earlier query |
| Query built and changed by the finance team in the app | Cube classified as analytical cube and released for key-user apps (C1) |

## 6. Test scenarios

| # | Input | Expected output | Actual |
|---|---|---|---|
| 1 | Import of the first version of `ZFI_BANK_REVAL.zip` with abapGit on OCD | DDIC objects and DDL sources created and active | 28.10.2026: DDIC objects and both DDL sources created; activation stopped on the first two messages of §4.7; corrected sources activated the same day |
| 2 | `RSRTS_ODP_DIS` → `2CZIBRBNKREVCUBE` | Provider opens with both parameters | 28.10.2026: provider shown with both parameters |
| 3 | *Custom Analytical Queries* → *New* → search for the cube | Cube listed as data source | 28.10.2026: not listed, also after the C1 release; 02.11.2026: listed after the classification annotations, query built |
| 4 | Query run with an empty mapping table | PI Share and Exchange Rate empty | 02.11.2026: both empty, the table had no rows |
| 5 | Query run after loading the 48 rows for `OVL` | PI share, rate type, rate, house bank and bank account number filled | 03.11.2026: all five shown (house bank after the change to `V_T012K_BAM` the same day) |
| 6 | G/L 93483, key date 30.09.2026; FBL3N balance 0.00 | 0.00 or no row | 10.11.2026: 2,519.71 before the fiscal-year restriction; with it, the same day, the account is absent from the export (no FY 2026 line items) |
| 7 | G/L 96488 (USD), opening balance FY 2026 | USD 12,550.14 | 10.11.2026: INR 1,058,510.38 before ITM v7; client extraction of 16.11.2026: 12,550.14 |
| 8 | G/L 96468 (RUB), key date 30.09.2026 | Balance as in FAGLB03 | 10.11.2026: query 0.00 RUB, FAGLB03 0.00. The client's FBL3N figure of 0.94 awaits the client's selection criteria (open point 9) |
| 9 | G/L 95312, two account IDs (HB130, HB131) in Bank Account Management | One house bank row, balance not doubled | 16.11.2026: two rows with INR 87 each; 18.11.2026, after helper v3: one house bank row (HB130) |
| 10 | G/L 93201 (INR), key date 31.03.2026 | Balance as in FBL3N | 18.11.2026: 1,179,518.36 INR, marked correct by the client tester |
| 11 | Client extraction of 18.11.2026, key date 31.03.2026: 39 accounts on two rows (Transaction Currency on the rows) | The two rows of an account add up to its balance | 18.11.2026 reconciliation: 38 accounts equal the FY 2026 opening balance of the 16.11.2026 extraction; 93483 nets to 0.00 with no comparison value; 0 exceptions |
| 12 | Same extraction, single-row accounts (93201, 93235, 93282, 93292, 93294, 93652, 96495 and three zero-balance accounts) | Balance as in FBL3N | 18.11.2026: marked correct by the client tester |
| 13 | Same extraction, measures *OVL Share* and *Balance After Revaluation* | Balance × PI share × rate per G/L | 18.11.2026: wrong on the INR row of every foreign-currency account (93253: 368,663,341.41 against 761,701.20 USD expected), because the measures are still based on *Amount in Transaction Currency* |
| 14 | G/L 93251, 93281, 93291 after finance added their mapping rows | Business Unit, rate type, Project/Section, PI share and rate shown | 16.11.2026: attributes shown, PI Share 0 and Exchange Rate 0 on all three (PI share not entered); 18.11.2026: PI Share still 0 |
| 15 | *Navigate To* → Display Journal Entry and back | Filter and result restored | 12.11.2026: filter bar restored, result not (standard app behaviour); workaround: variant with *Apply Automatically* or open in a new tab |
| 16 | Query after the changes of §4.6, key date 31.03.2026 | One row per G/L; balance equals FBL3N | Not yet run |
| 17 | *OVL Share* and *USD Balance after revaluation* after the rebuild, revaluation currency USD | Equal to the workbook arithmetic (J × I, K × L) | Not yet run |
| 18 | Exchange rate per rate type (CLT, M, TTA) and account currency against OB08 at the key date | Rate account currency → USD, including inverted pairs and ratios | Not yet run (the exports of 10.11.2026 were run with revaluation currency INR) |
| 19 | Mapping row with a fourth rate type; account currency without a rate in OB08 | Empty rate, no wrong value | Not yet run |
| 20 | *Amount in Global Currency* against the USD balance in SAP (FAGLB03) | Equal | Not yet run |
| 21 | Import of the current archive or transport into a follow-on system, C1 release, SM30 rows, query | All steps of §4.1 repeatable | Not yet run |
| 22 | User authorised for one company code only | Result per the authorisation concept (open point 11) | Not yet run |

## 7. Open points

1. **Transport and package.** No transport request number is recorded. On OCD the objects of the first import are in package `SUPPORT_OCD`; the archive was designed for a new package `ZFI_BANK_REVAL`; the package of `ZI_BR_HOUSEBANKACCT` is not recorded. Package and TR are to be fixed before transport. No import into another system is recorded.
2. **Query changes outstanding (no code).** Transaction Currency off the rows and Account Currency on; *OVL Share* and *Balance After Revaluation* rebuilt on *Balance in Account Currency*; *ALC* deleted; `P_RevalCurrency` fixed to `USD` (its current setting in the query is not recorded). How the query is moved to a follow-on system is TBD.
3. **Confirmation against FBL3N.** The client's mail of 18.11.2026 says the duplicated G/L rows do not match FBL3N as on 31.03.2026. The reconciliation shows that the two rows of each account add up to the account balance; a comparison with the client's own FBL3N figures for these 39 accounts is not on record and is to be confirmed by the client after point 2.
4. **Exchange rate not yet verified.** OB08 pairs and direction, and the OB07 settings, for CLT, M and TTA and the account currencies of the sheet (USD, MMK, EUR, BDT, VND, COP, VEB, AZN, INR, IRR, LYD, RUB, GBP) have not been checked against the report (scenarios 17–19).
5. **Rate types are fixed in the cube.** Only CLT, M and TTA are evaluated; a fourth rate type needs one more branch in the cube (code change and transport).
6. **Fiscal year variant.** The fiscal year of the key date assumes variant V3 (April to March, named by the calendar year of April). To be confirmed for every company code that is mapped.
7. **Mapping table.** No validity dates: one PI share per company code and G/L, so a past key date is revalued with the current share. Completion of the maintenance dialog (SE54) and an SE93 transaction are not recorded. No foreign keys: SM30 accepts any company code, G/L account or rate type. For 93251, 93281 and 93291 the PI share is not entered (with finance) and the rate shows 0; account currency (FS00) and the OB08 pair are to be checked.
8. **Fields that can be removed.** Functional and Free-defined 1 currency and amount (ITM lines 151–154 and 163–166, cube lines 165–168 and 230–235), global currency being USD; line-item `HouseBank` / `HouseBankAccount` (cube lines 139–140), agreed on 03.11.2026 and parked. The query must drop the fields first.
9. **Client questions.** Meaning of "LCC Currency Balance" in the testing workbook of 16.11.2026; the client's FBL3N selection for G/L 96468 (0.94 against 0.00 in the report and in FAGLB03).
10. **House bank data.** G/L 96488 shows account ID `96488` because it was created so in Manage Bank Accounts. For a G/L with several account IDs, house bank, account ID, bank account number and currency are each the minimum over its rows (95312: HB130), so they can come from different rows. The helper assumes the G/L account is stored in 10-digit form in `V_T012K_BAM` (seen in SE16N on 03.11.2026).
11. **Authorisation.** All three views carry `@AccessControl.authorizationCheck: #NOT_REQUIRED` and no access control object is delivered. Whether the report must restrict by company code or other FI authorisations, and the roles for the query and its tile, are to be decided.
12. **Source alignment before transport.** The active sources on OCD are to be compared with the delivered files (a manual change was found on OCD on 10.11.2026). Header comments that still describe earlier versions (ITM lines 8–9 and 40–42, helper lines 4–9, cube lines 38–41) are to be updated at the next change; no functional effect.
13. **Operational prerequisite.** *Carry Forward Balances* must have run for the fiscal year of the key date, ledger and company code; otherwise the report shows the movements of the year only.
