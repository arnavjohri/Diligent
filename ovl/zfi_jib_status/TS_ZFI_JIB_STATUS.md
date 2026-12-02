# TS — ZI_JIB_STATUS_CUBE and seven supporting CDS views, delivery ZFI_JIB_STATUS (Management Dashboard — JIB Status)

## 1. Document control

| Item | Value |
|---|---|
| Version | 1.0 |
| Author | Arnav Johri, Diligent Global |
| Date | 23.11.2026 |
| Project / system | OVL (ONGC Videsh) · development system OCD, client 500 · sample documents read in production (PRD), display only |
| Related FS or requirement source | Workbook `Management_Dashboard_-_JIB_Status_-_Final.xlsx`, sheet *JIB Status*; test feedback of Corporate Accounts, 06.11.2026; mail of Corporate Accounts "Additional Requirements for JIB Report in FIORI", 17.11.2026; Business Unit per venture returned by the client, 19.11.2026. No separate FS document is on record |
| Companion documents | Delivery archive `ZFI_JIB_STATUS.zip`; Business Unit list of 19.11.2026 (49 ventures, 16 country prefixes); Diligent issue log for this object, items 1–13 (cited in the source comments as "ISSUES n") |
| Transport | TBD — no transport request is recorded; the header line *Transport* of all eight sources still holds a placeholder |

## 2. Purpose / background

OVL is the non-operating partner in its joint ventures; the operator's monthly Joint Interest
Billing (JIB) is posted as an FI document. For the Management Dashboard, Corporate Accounts needs
a card that shows, per joint venture and month of the fiscal year (April to March), whether the
JIB is posted (*Uploaded* / *Pending*), the day it was entered, its document number(s) and — since
17.11.2026 — document type, clearing date and clearing document. Nothing on an FI document says
"JIB": it is recognised by the document type (`JM`, stamped by the non-operated JIB upload, and
`OS`, used for the Bangladesh ventures) and the joint venture on its line items. This TS delivers
eight classic CDS views — seven basic views and the cube `ZI_JIB_STATUS_CUBE` — as the data source
of a query built in the Fiori app *Custom Analytical Queries* and shown as a launchpad tile.

## 3. Objects affected

| Object | Type | New / changed | Package | TR |
|---|---|---|---|---|
| `ZI_JIB_DOC` (SQL view `ZIJIBDOC`) | CDS DDL source, classic view, basic | New; last change 17.11.2026 | `ZFI_OTH` (existing) | TBD |
| `ZI_JIB_DOC_AGG` (SQL view `ZIJIBDOCAGG`) | same | New; last change 06.11.2026 | same | TBD |
| `ZI_JIB_YEAR_AGG` (SQL view `ZIJIBYEARAGG`) | same | New, 06.11.2026 | same | TBD |
| `ZI_JIB_QTR_AGG` (SQL view `ZIJIBQTRAGG`) | same | New, 06.11.2026 | same | TBD |
| `ZI_JIB_CLEARING` (SQL view `ZIJIBCLEARING`) | same | New, 17.11.2026 | same | TBD |
| `ZI_JIB_PERIOD` (SQL view `ZIJIBPERIOD`) | same | New; last change 06.11.2026 | same | TBD |
| `ZI_JIB_VENTURE` (SQL view `ZIJIBVENTURE`) | same | New; last change 17.11.2026 | same | TBD |
| `ZI_JIB_STATUS_CUBE` (SQL view `ZIJIBSTATUSCUBE`) | CDS DDL source, classic view, `@Analytics.dataCategory: #CUBE` | New; last change 19.11.2026 | same | TBD |
| Key-user release of `ZI_JIB_STATUS_CUBE` (API state, contract C1) | ADT, manual | New | — | TBD |
| Custom Analytical Query `ZZ1_TWKWN9B2DSJV` on the cube | Fiori app Custom Analytical Queries, by the functional consultant | Configured; three row fields still to add | — | TBD |
| Tile and target mapping `AccountingDocument-displayFB03` | Launchpad configuration, by the Fiori developer | Configured, 12.11.2026 | — | TBD |
| `ZI_JIB_ENTRY`, `ZI_JIB_WINDOW` | CDS DDL sources of the withdrawn version of 04.11.2026 | To be deleted where still present | `ZFI_OTH` | TBD |

Not touched: `BKPF`, `BSEG`, `T8JV`, `T8JVT` and `I_CompanyCode` are read only. No table, domain,
data element, program or authorisation object is created. The JIB upload and its GS01 set
`ZJVNONOPJIB_DOCTYP_MON` are neither changed nor read at runtime.

Status as recorded on 23.11.2026:

- 04.11.2026: first version (status by month of entry) imported with abapGit on OCD; a query ran on it. Withdrawn after the client's test of 06.11.2026.
- 06.11.2026: model rebuilt (month = posting period, one row per document, year and quarter summary, reversed JIBs counted). The client's retest of the same day ran on it; the key-user release (C1) of the cube is recorded as in place since 06.11.2026.
- 17.11.2026: the client confirmed the report as "working well and meeting expectations" and asked for four additions. `ZI_JIB_VENTURE`, `ZI_JIB_DOC`, `ZI_JIB_CLEARING` (new) and the cube were entered in ADT on the development system in that order the same day.
- Document type `OS` with the reversal filter (17.11.2026) and Business Unit by country prefix (19.11.2026): delivered; activation on the development system is not recorded, although the client's export of 19.11.2026 already lists the Bangladesh ventures.
- Not recorded as done: the query change for the three new columns, the client's retest of all changes since 17.11.2026, and any transport to a quality or production system.

## 4. Detailed changes

### 4.1 Build and activation order

All eight objects are DDL sources written as classic views (`define view` with
`@AbapCatalog.sqlViewName`). The archive `ZFI_JIB_STATUS.zip` holds `.abapgit.xml` (10 lines:
master language E, starting folder `/src/`, folder logic PREFIX) and 16 files — per view one
`.ddls.asddls` source and one `.ddls.xml` metadata file (13 lines each: `DDLNAME`, `DDLANGUAGE` E,
`DDTEXT`, `SOURCE_TYPE` V) — and no package file. The archive was compared with the sources
described below on 23.11.2026 and is identical to them.

| Order | Object | Source file | Lines | Reads |
|---|---|---|---|---|
| 1 | `ZI_JIB_DOC` | `zi_jib_doc.ddls.asddls` | 161 | `bkpf`, `bseg` |
| 2 | `ZI_JIB_DOC_AGG` | `zi_jib_doc_agg.ddls.asddls` | 62 | `ZI_JIB_DOC` |
| 3 | `ZI_JIB_YEAR_AGG` | `zi_jib_year_agg.ddls.asddls` | 54 | `ZI_JIB_DOC` |
| 4 | `ZI_JIB_QTR_AGG` | `zi_jib_qtr_agg.ddls.asddls` | 53 | `ZI_JIB_DOC` |
| 5 | `ZI_JIB_PERIOD` | `zi_jib_period.ddls.asddls` | 258 | `bkpf` |
| 6 | `ZI_JIB_VENTURE` | `zi_jib_venture.ddls.asddls` | 80 | `t8jv`, `ZI_JIB_DOC`, `t8jvt` |
| 7 | `ZI_JIB_CLEARING` | `zi_jib_clearing.ddls.asddls` | 81 | `ZI_JIB_DOC`, `bseg` |
| 8 | `ZI_JIB_STATUS_CUBE` | `zi_jib_status_cube.ddls.asddls` | 361 | objects 1–7, `I_CompanyCode` |

**Step 1 — Create and activate the eight views.** Either by abapGit: `ZABAPGIT_STANDALONE` → New
Offline Repo → package `ZFI_OTH` → Import ZIP → Pull → transport request when asked; the views are
activated in the order above. Or in ADT: New → Data Definition per object in the order above, paste
the source file whole, activate — the route recorded for the changes of 17.11.2026 and the fallback
if the pull stops on a DDL source. Where `ZI_JIB_ENTRY` and `ZI_JIB_WINDOW` still exist, abapGit
offers both for deletion; nothing references them.

**Step 2 — Checks before the current `ZI_JIB_DOC` is activated (SE16N, display).** `BKPF`, company
code `OVL`: document 1025001669 / 2025 must show `XREVERSAL` 1 and 9102500194 / 2025 must show 2;
if it is the other way round, the literal in line 160 of the source is changed. With document type
`OS`: `XBLNR`, `BKTXT` and `TCODE` show whether OS also carries postings that are not JIBs.

**Step 3 — Key-user release of the cube (ADT).** Right-click `ZI_JIB_STATUS_CUBE` → Properties →
API State → Add Release State → *Use in Key User Apps (C1)* → Finish; without it the cube is not
offered as a data source in Custom Analytical Queries. Later changes only add elements, so an
existing release remains; if it is gone after activation, add it again. Then `RSRTS_ODP_DIS` →
`2CZIJIBSTATUSCUBE` must open without errors.

**Step 4 — Query (Custom Analytical Queries, functional consultant).** Published query
`ZZ1_TWKWN9B2DSJV` on data source `ZI_JIB_STATUS_CUBE`. Rows: JV Code, Business Unit, Project Name,
Month, Status, Date of JIB Upload, Document Number; sort by Posting Period, not by Month (text).
Filters: Fiscal Year, Fiscal Quarter, Posting Period, Business Unit, JV Code, or a range on Period
Start Date; none is mandatory. For the additions of 17.11.2026: Edit → *Field Selection*: tick
Document Type, Clearing Date, Clearing Document → *Display*: all three as Row, after Document
Number → *Filters*: remove any fixed value on JV Code or Business Unit (it would hide the added
ventures) → Save → Publish. The published name does not change, so the tile stays as it is; a user
with a saved personal view adds the three columns once via Settings.

**Step 5 — Tile and document click (launchpad, Fiori developer).** Tile target URL
`#AnalyticQuery-analyze?bsa_query=2CZZ1_TWKWN9B2DSJV&sap-ushell-next-navmode=explace`. Target
mapping `AccountingDocument-displayFB03`: application type Transaction, `FB03`, parameters renamed
AccountingDocument → `RF05L-BELNR`, CompanyCode → `RF05L-BUKRS`, FiscalYear → `RF05L-GJAHR`,
additional parameters allowed. The tile parameter opens every document in a new browser tab;
without it the second navigation from the report failed with HTTP 403 (settled 12.11.2026).

Release constraints of this landscape that shaped the design (each confirmed by activation):

- `YEAR` / `MONTH` functions are not available, and a `CASE` is not allowed in `GROUP BY`: month name and fiscal quarter are literal `CASE`s on the posting period, and the quarter is computed in `ZI_JIB_DOC` so that `ZI_JIB_QTR_AGG` groups on a field.
- A cast between INT4 and NUMC is not possible: the twelve periods are literal `cast( 'nn' as abap.numc( 2 ) )` keys in twelve `UNION ALL` branches, not computed.
- No function, cast or arithmetic in the `WHERE` or `ON` of a classic view: every join and filter compares a field with a field or a literal.
- `dats_add_months` needs its third argument; `cast( concat( ... ) as abap.dats )`, `UNION ALL` of `select distinct` branches, `max()` on character fields and `count( distinct )` were proven on OCD by the import of 04.11.2026. *Custom Analytical Queries* lists only views released with contract C1 (Step 3).

### 4.2 View `ZI_JIB_DOC` — `zi_jib_doc.ddls.asddls` (161 lines)

One row per JIB document and joint venture. Lines 1–89 header comment, 90–97 annotations
(`@VDM.viewType: #BASIC`, `@AccessControl.authorizationCheck: #NOT_REQUIRED`,
`@ClientHandling.algorithm: #SESSION_VARIABLE`, `@Metadata.ignorePropagatedAnnotations: true` — the
same set on all seven basic views), 98–102 source and join, 103–153 element list, 154–161 filter.
Lines 98–102 and 154–161:

```
define view ZI_JIB_DOC
  as select distinct from bkpf as Doc
    inner join            bseg as Item on  Item.bukrs = Doc.bukrs
                                       and Item.belnr = Doc.belnr
                                       and Item.gjahr = Doc.gjahr

// 17/11/26: OS added for the Bangladesh JIBs; reversal documents out
// by XREVERSAL, whatever their type (ISSUES 12)
// where Doc.blart  = 'JM'
//   and Item.vname <> ''
where ( Doc.blart = 'JM'
     or Doc.blart = 'OS' )
  and Doc.xreversal <> '2'
  and Item.vname    <> ''
```

| Element (line) | Key | Source | Label |
|---|---|---|---|
| `CompanyCode` (105), `AccountingDocument` (107), `FiscalYear` (109) | X | `bkpf-bukrs`, `belnr`, `gjahr` | Company Code, Document Number, Fiscal Year |
| `JointVenture` (111) | X | `bseg-vname` | Joint Venture |
| `AccountingDocumentType` (116) | | `bkpf-blart` | Document Type |
| `FiscalPeriod` (118), `FiscalQuarter` (120–131) | | `bkpf-monat`; `CASE`: 01–03 Q1, 04–06 Q2, 07–09 Q3, else Q4 | Posting Period, Fiscal Quarter |
| `PostingDate` (133), `EntryDate` (135) | | `bkpf-budat`, `bkpf-cpudt` | Posting Date, Date of JIB Upload |
| `DocumentHeaderText` (137), `Reference` (139), `EnteredBy` (141) | | `bkpf-bktxt`, `xblnr`, `usnam` | Document Header Text, Reference, Entered By |
| `ReversalDocument` (143), `ReversalIndicator` (145–148) | | `bkpf-stblg`; X when `stblg` is filled | Reversal Document, Reversed |
| `One` (152) | | `cast( 1 as abap.int4 )` | One (document count for the cube) |

`select distinct` collapses the line items of a document to one row; parked documents have no
`BSEG` lines and drop out through the inner join (no `BSTAT` filter). A reversed JIB stays and
counts for its month; the reversal document itself (`XREVERSAL` 2) is excluded. Changes of
17.11.2026 in the current file: Document Type is lines 113–116, inserted after the key block; the
filter is lines 154–161 (lines 156–157 keep the earlier `WHERE` as a comment, 158–161 are active).

### 4.3 View `ZI_JIB_DOC_AGG` — `zi_jib_doc_agg.ddls.asddls` (62 lines)

`select from ZI_JIB_DOC` (lines 39–40), keys `CompanyCode`, `JointVenture`, `FiscalYear`,
`FiscalPeriod` (lines 43–49): one row per venture and month that has at least one JIB. Lines 51–62:

```
      @EndUserText.label: 'Last JIB Upload Date'
      max( Doc.EntryDate )                     as LastEntryDate,
      @EndUserText.label: 'Last JIB Posting Date'
      max( Doc.PostingDate )                   as LastPostingDate,
      @EndUserText.label: 'Last Document'
      max( Doc.AccountingDocument )            as LastDocument,
      @EndUserText.label: 'JIB Documents'
      count( distinct Doc.AccountingDocument ) as JibDocuments,
      @EndUserText.label: 'JIB Posted'
      count( distinct Doc.CompanyCode )        as JibPosted
}
group by Doc.CompanyCode, Doc.JointVenture, Doc.FiscalYear, Doc.FiscalPeriod
```

`JibPosted` is 1 on every row (one company code per group); the cube turns it into the status
text, and a missing row (null after the left outer join) into Pending.

### 4.4 Views `ZI_JIB_YEAR_AGG` (54 lines) and `ZI_JIB_QTR_AGG` (53 lines)

Files `zi_jib_year_agg.ddls.asddls` and `zi_jib_qtr_agg.ddls.asddls`. Same pattern as 4.3 one and
two levels up, for a one-line-per-venture view of a year or quarter. `ZI_JIB_YEAR_AGG`: keys
`CompanyCode`, `JointVenture`, `FiscalYear` (lines 39–43); lines 45–54:

```
      @EndUserText.label: 'Last JIB Upload in Fiscal Year'
      max( Doc.EntryDate )                     as LastEntryDate,
      @EndUserText.label: 'Months Uploaded in Fiscal Year'
      count( distinct Doc.FiscalPeriod )       as MonthsUploaded,
      @EndUserText.label: 'JIB Documents in Fiscal Year'
      count( distinct Doc.AccountingDocument ) as JibDocuments,
      @EndUserText.label: 'JIB Posted'
      count( distinct Doc.CompanyCode )        as JibPosted
}
group by Doc.CompanyCode, Doc.JointVenture, Doc.FiscalYear
```

`ZI_JIB_QTR_AGG` has the fourth key `FiscalQuarter` (line 42), the same four aggregates with the
labels ending "in Quarter" (lines 44–51) and `Doc.FiscalQuarter` added to the `GROUP BY` (line 53).

### 4.5 View `ZI_JIB_CLEARING` — `zi_jib_clearing.ddls.asddls` (81 lines)

New on 17.11.2026. One row per cleared JIB document; an open JIB has no row. Lines 60–81:

```
define view ZI_JIB_CLEARING
  as select from ZI_JIB_DOC as Doc
    inner join   bseg       as Item on  Item.bukrs = Doc.CompanyCode
                                    and Item.belnr = Doc.AccountingDocument
                                    and Item.gjahr = Doc.FiscalYear
{
      @EndUserText.label: 'Company Code'
  key Doc.CompanyCode,
      @EndUserText.label: 'Document Number'
  key Doc.AccountingDocument,
      @EndUserText.label: 'Fiscal Year'
  key Doc.FiscalYear,

      @EndUserText.label: 'Clearing Date'
      max( Item.augdt )                as ClearingDate,
      @EndUserText.label: 'Clearing Document'
      max( Item.augbl )                as ClearingDocument
}
// vendor line (account type K) that has been cleared
where Item.koart = 'K'
  and Item.augbl <> ''
group by Doc.CompanyCode, Doc.AccountingDocument, Doc.FiscalYear
```

The clearing is read from the vendor line of the document. It is a view of its own because
`AUGBL` in the `select distinct` list of `ZI_JIB_DOC` would split a cleared document into two rows
and double the counts. It reads `ZI_JIB_DOC`, so the document type filter stays in one place.

### 4.6 View `ZI_JIB_PERIOD` — `zi_jib_period.ddls.asddls` (258 lines)

The frame of months: for every company code and fiscal year that has any FI document, all twelve
posting periods, so that a month without a JIB — also a month still to come — gets a row. Twelve
`UNION ALL` branches of `select distinct from bkpf`. Branch 01 is lines 46–60 (`PeriodStartDate` =
1 April of the fiscal year, lines 58–59); branch 02 is lines 64–78:

```
  select distinct from bkpf as Doc
{
      // -- period 02 -----------------------------------------------------
      @EndUserText.label: 'Company Code'
  key Doc.bukrs                      as CompanyCode,
      @EndUserText.label: 'Fiscal Year'
  key Doc.gjahr                      as FiscalYear,
      @EndUserText.label: 'Posting Period'
  key cast( '02' as abap.numc( 2 ) ) as FiscalPeriod,
      @EndUserText.label: 'Fiscal Quarter'
      cast( 'Q1' as abap.char( 2 ) )  as FiscalQuarter,
      @EndUserText.label: 'Period Start Date'
      dats_add_months( cast( concat( cast( Doc.gjahr as abap.char( 4 ) ), '0401' ) as abap.dats ),
                       1, 'INITIAL' )  as PeriodStartDate
}
```

Branches 03–12 (lines 82–258, 18 lines apart) repeat branch 02 with the period literal `'03'` to
`'12'`, the quarter literal (01–03 Q1, 04–06 Q2, 07–09 Q3, 10–12 Q4) and the month offset 2 to 11.

### 4.7 View `ZI_JIB_VENTURE` — `zi_jib_venture.ddls.asddls` (80 lines)

The ventures the card reports on: every venture of `T8JV`, in any company code, that has at least
one JIB document. Lines 57–63:

```
define view ZI_JIB_VENTURE
  as select from t8jv as Venture
    // 17/11/26: scope = ventures with at least one JIB document
    inner join      ZI_JIB_DOC as Doc  on  Doc.CompanyCode  = Venture.bukrs
                                       and Doc.JointVenture = Venture.vname
    left outer join t8jvt      as Text on  Text.bukrs = Venture.bukrs
                                       and Text.vname = Venture.vname
```

Elements: keys `CompanyCode` (`t8jv-bukrs`, line 66) and `JointVenture` (`t8jv-vname`, line 68);
`VentureType` (`t8jv-vtype`, line 71); `JointVentureName` = `max( Text.vtext )` (line 73). Line 80
groups by company code, venture and venture type, so a venture comes out once whatever the number
of its documents or text languages. Change of 17.11.2026 in the current file: lines 59–61 inserted
after line 58 (the scope join); lines 75–79 keep the earlier `WHERE` on four ventures as comments.

### 4.8 Cube `ZI_JIB_STATUS_CUBE` — `zi_jib_status_cube.ddls.asddls` (361 lines)

The data source of the query. Lines 1–131 header comment; lines 132–149 annotations, among them
`@VDM.viewType: #COMPOSITE`, `@Analytics.dataCategory: #CUBE`,
`@ObjectModel.modelingPattern: #ANALYTICAL_CUBE`, `@ObjectModel.supportedCapabilities` (analytical
provider, CDS modelling data source and association target, SQL data source) and
`@Metadata.allowExtensions: true`. Grain: one row per company code, venture, fiscal year, posting
period and JIB document; a month without a JIB has exactly one row with no document, which the
query shows as `#`. Lines 150–173:

```
define view ZI_JIB_STATUS_CUBE
  as select from ZI_JIB_VENTURE as Venture
    inner join      ZI_JIB_PERIOD  as Period on  Period.CompanyCode = Venture.CompanyCode
    left outer join ZI_JIB_DOC_AGG as Month  on  Month.CompanyCode  = Venture.CompanyCode
                                             and Month.JointVenture = Venture.JointVenture
                                             and Month.FiscalYear   = Period.FiscalYear
                                             and Month.FiscalPeriod = Period.FiscalPeriod
    left outer join ZI_JIB_DOC     as Doc    on  Doc.CompanyCode    = Venture.CompanyCode
                                             and Doc.JointVenture   = Venture.JointVenture
                                             and Doc.FiscalYear     = Period.FiscalYear
                                             and Doc.FiscalPeriod   = Period.FiscalPeriod
    // 17/11/26: clearing of the document's vendor line (ISSUES 11)
    left outer join ZI_JIB_CLEARING as Clr   on  Clr.CompanyCode        = Doc.CompanyCode
                                             and Clr.AccountingDocument = Doc.AccountingDocument
                                             and Clr.FiscalYear         = Doc.FiscalYear
    left outer join ZI_JIB_YEAR_AGG as Year  on  Year.CompanyCode   = Venture.CompanyCode
                                             and Year.JointVenture  = Venture.JointVenture
                                             and Year.FiscalYear    = Period.FiscalYear
    left outer join ZI_JIB_QTR_AGG as Qtr    on  Qtr.CompanyCode    = Venture.CompanyCode
                                             and Qtr.JointVenture   = Venture.JointVenture
                                             and Qtr.FiscalYear     = Period.FiscalYear
                                             and Qtr.FiscalQuarter  = Period.FiscalQuarter
  association [0..1] to I_CompanyCode as _CompanyCode
    on $projection.CompanyCode = _CompanyCode.CompanyCode
```

| Group (lines) | Elements, with the label where it differs | Source / rule |
|---|---|---|
| Keys (175–189) | `CompanyCode`; `JointVenture` (JV Code, text `ProjectName`); `FiscalYear`; `FiscalPeriod` (Posting Period, text `PeriodMonth`); `AccountingDocument` (Document Number) | Venture, Period, Doc. `@Consumption.semanticObject: 'AccountingDocument'` on the document (line 187); null on a Pending row |
| Month (191–211) | `PeriodMonth` (Month), `FiscalQuarter`, `PeriodStartDate` | `CASE` on the period: 01 = April to 12 = March; `ZI_JIB_PERIOD` |
| Venture (213–257) | `ProjectName`, `JointVentureName` (SAP Venture Name), `VentureType`, `BusinessUnit` | see below the table |
| Month status (259–276) | `JibStatus` (Status), `LastEntryDate` (Last JIB Upload Date), `LastPostingDate`, `LastDocument` (Last Document Number, semantic object, line 272), `MonthJibDocuments` (Documents in Month) | `ZI_JIB_DOC_AGG`; the same value on every row of the month |
| Document (278–295) | `AccountingDocumentType` (Document Type), `EntryDate` (Date of JIB Upload), `PostingDate`, `DocumentHeaderText`, `Reference`, `EnteredBy`, `ReversalDocument`, `ReversalIndicator` (Reversed) | `ZI_JIB_DOC`; null on a Pending row |
| Clearing (297–302) | `ClearingDate`, `ClearingDocument` | `ZI_JIB_CLEARING`; null while the JIB is open and on a Pending row |
| Year summary (304–315) | `YearStatus`, `YearLastEntryDate`, `YearMonthsUploaded`, `YearJibDocuments` | `ZI_JIB_YEAR_AGG`; the same value on every row of the venture and year |
| Quarter summary (317–328) | `QuarterStatus`, `QuarterLastEntryDate`, `QuarterMonthsUploaded`, `QuarterJibDocuments` | `ZI_JIB_QTR_AGG`; the same value on every row of the venture and quarter |
| Measures (330–357) | `JibDocuments`, `JibPosted` (JIB Uploaded (1/0)), `JibPending` (JIB Pending (1/0)), `Ventures` | INT4, `@DefaultAggregation: #SUM`; code below |
| Association (172–173, 360) | `_CompanyCode` | `I_CompanyCode`, foreign key association of `CompanyCode` (line 176) |

`ProjectName` (lines 215–223) is the workbook's text for four ventures (AA2002 "ACG", SD2002
"Block 5A", MM2002 "A1, Myanmar", MM2012 "A3, Myanmar") and the `T8JVT` text for every other
venture. `BusinessUnit` (lines 238–257) is a `CASE` on `substring( Venture.JointVenture, 1, 2 )`,
the country prefix, from the client's list of 19.11.2026: AA, SD, SK, IQ, IR, LY give "MENA & CIS
BU"; BD, MM, VN, NZ, QA give "AP BU"; CL, CU give "LAC BU"; CP gives "Corporate"; MZ "Mozambique
BU"; RU "Russia BU"; any other prefix "Unassigned". Status (lines 260–264), measures (331–357):

```
      @EndUserText.label: 'Status'
      case Month.JibPosted
        when 1 then 'Uploaded'
        else        'Pending'
      end                                              as JibStatus,

      @DefaultAggregation: #SUM
      @EndUserText.label: 'JIB Documents'
      coalesce( Doc.One, cast( 0 as abap.int4 ) )      as JibDocuments,
      // 1 on the row of the month's highest document number only, so a
      // venture-month counts once however many documents it has
      @DefaultAggregation: #SUM
      @EndUserText.label: 'JIB Uploaded (1/0)'
      case when Doc.AccountingDocument = Month.LastDocument
           then cast( 1 as abap.int4 )
           else cast( 0 as abap.int4 )
      end                                              as JibPosted,
      @DefaultAggregation: #SUM
      @EndUserText.label: 'JIB Pending (1/0)'
      case Month.JibPosted
        when 1 then cast( 0 as abap.int4 )
        else        cast( 1 as abap.int4 )
      end                                              as JibPending,
      @DefaultAggregation: #SUM
      @EndUserText.label: 'Ventures'
      case Month.JibPosted
        when 1 then
          case when Doc.AccountingDocument = Month.LastDocument
               then cast( 1 as abap.int4 )
               else cast( 0 as abap.int4 )
          end
        else cast( 1 as abap.int4 )
      end                                              as Ventures,
```

`YearStatus` (lines 306–309) and `QuarterStatus` (lines 319–322) are the same `CASE` on
`Year.JibPosted` and `Qtr.JibPosted`. Summed, the measures give "x of n venture-months uploaded".
Changes of 17.11.2026 and 19.11.2026 in the current file: the clearing join is lines 161–164,
inserted after line 160; the `ProjectName` fallback is line 222 (line 221 keeps the earlier
`else 'OTHER'` as a comment); Business Unit is lines 228–257 (lines 231–237 keep the earlier `CASE`
per venture as comments); Document Type is lines 279–281; the clearing elements are lines 297–302.

## 5. Requirement mapping

| Requirement (source) | Implemented by |
|---|---|
| JV Code (workbook) | Cube key `JointVenture`, label JV Code; `T8JV-VNAME` through `ZI_JIB_VENTURE` |
| Project Name (workbook) | `ProjectName`, cube lines 215–223; text element of JV Code |
| Business Unit, fixed per venture, usable as filter (workbook); for every venture (client's list 19.11.2026) | `BusinessUnit`, cube lines 238–257; not stored in SAP, derived from the venture's country prefix |
| Status Uploaded / Pending (workbook) | `JibStatus`, cube lines 260–264; the Pending rows come from `ZI_JIB_VENTURE` joined to `ZI_JIB_PERIOD` with left outer joins to the documents |
| Date (workbook) = day the JIB was entered | `EntryDate` (`BKPF-CPUDT`) per document; `LastEntryDate` per month |
| Filters Project, Business Unit, Period by month / quarter / year (workbook) | Characteristics `JointVenture`, `ProjectName`, `BusinessUnit`, `FiscalYear`, `FiscalQuarter`, `FiscalPeriod`, `PeriodStartDate`; set as filters in the query (Step 4) |
| One row per JIB month April–March, all twelve months, Pending for months not posted (client test 06.11.2026) | `ZI_JIB_PERIOD`; cube keyed on the posting period; `PeriodMonth` |
| Every document number of the month (06.11.2026) | Cube at document grain, key `AccountingDocument`; `LastDocument` and `MonthJibDocuments` for a one-row-per-month layout |
| One line per venture for a fiscal year or quarter (06.11.2026) | `ZI_JIB_YEAR_AGG`, `ZI_JIB_QTR_AGG`; cube lines 304–328 |
| A reversed JIB still counts as uploaded (client retest 06.11.2026) | No `STBLG` filter in `ZI_JIB_DOC`; `ReversalDocument`, `ReversalIndicator` |
| Click on the document number opens the document (06.11.2026) | Semantic object on `AccountingDocument` and `LastDocument` (cube lines 187, 272); target mapping and tile parameter (Step 5) |
| All ventures, not only the four (mail 17.11.2026) | `ZI_JIB_VENTURE`, lines 59–61 |
| Document Type (mail 17.11.2026) | `AccountingDocumentType`: `ZI_JIB_DOC` line 116, cube line 281 |
| Clearing Date and Clearing Document Number, filled only when cleared (mail 17.11.2026) | `ZI_JIB_CLEARING`; cube lines 162–164 and 299–302 |
| Bangladesh JIBs missing from the report (17.11.2026) | Document type `OS` in `ZI_JIB_DOC`, lines 158–161 |
| Counts for a header figure, "x of n uploaded" | Measures `JibDocuments`, `JibPosted`, `JibPending`, `Ventures`, cube lines 330–357 |

## 6. Test scenarios

"Not yet run" means that no dated result is on record for the scenario.

| # | Input | Expected | Actual |
|---|---|---|---|
| 1 | PRD, display: GS03 set `ZJVNONOPJIB_DOCTYP_MON`; SE16N `BKPF` `OVL` / `JM`, 2016–2018 | The set holds the document type of the monthly JIB upload; the JM documents are JIBs | 03.11.2026: one set line, `JM`; every listed document a JIB, six of them reversed |
| 2 | FB03 header of 1026003147 (parked by the upload, posted with `FBVB`) | Entry date and time are those of the posting, not of the parking | 06.11.2026: entry 14.10.2026 13:07:04, parking 14.10.2026 12:34:23 — `CPUDT` is written at the posting |
| 3 | Client test of the first version (status by month of entry), FY 2025-26, ACG | Every month with a posted JIB reads Uploaded | 06.11.2026: failed — August, November and February Pending although posted; FY 2026-27 also wrong. Model rebuilt the same day |
| 4 | Client retest of the rebuilt model, monthly layout with all document numbers | One row per JIB month, every document listed, Pending for months not posted | 06.11.2026: layout accepted; SD2002 June 2025 (1025001669) and December 2025 (1025005289, 1025005290) read Pending because the documents are reversed. Reversal filter removed the same day |
| 5 | Report for the four ventures after the change of scenario 4 | Reversed JIBs read Uploaded; layout as in the client's example | 17.11.2026: client's mail, "working well and meeting expectations" |
| 6 | Two document clicks in a row from the tile (Step 5) | FB03 opens for each document; the report keeps its state | 12.11.2026: each document opens in a new tab, confirmed. Before the tile parameter the second click failed with "Could not open app" / HTTP 403 |
| 7 | Report after the all-ventures change of 17.11.2026 | Every venture with a JIB document is listed | 17.11.2026: BD1012 and BD1112 missing — their JIBs are posted under type `OS`. `ZI_JIB_DOC` changed the same day |
| 8 | Business Unit column after the all-ventures change | Business Unit for every venture | 19.11.2026: "Unassigned" beyond the four original ventures. Cube changed the same day |
| 9 | Report for FY 2025-26 with document types JM and OS | BD1012 and BD1112 listed, Document Type OS | 19.11.2026: the client's export lists both among 49 ventures; the Document Type on these rows and the activation date are not recorded |
| 10 | SE16N `BKPF` `OVL`, 1025001669 / 2025 and 9102500194 / 2025, field `XREVERSAL` | 1 on the reversed JIB, 2 on the reversal document | Not yet run |
| 11 | SE16N `BKPF` `OVL`, document type `OS`: `XBLNR`, `BKTXT`, `TCODE` | Every OS document with a venture is a JIB | Not yet run |
| 12 | ADT Data Preview on the cube, AA2002, fiscal year 2026 | Twelve months; period 06 (September) Uploaded with four document rows, Date of JIB Upload 14.10.2026; periods 07–12 Pending without a document | Not yet run |
| 13 | ADT Data Preview on the cube, SD2002, fiscal year 2025 | June document 1025001669: Document Type JM, Clearing Document 9102500194, Clearing Date 01.07.2025, Reversed X; an open JIB shows `#` in both clearing columns | Not yet run |
| 14 | Published query after Step 4 | Document Type, Clearing Date and Clearing Document after Document Number; empty on Pending rows | Not yet run |
| 15 | Business Unit after activation of the cube of 19.11.2026 | As in the client's list for all 49 ventures; no "Unassigned" | Not yet run |
| 16 | Query with rows JV Code, Project Name, Business Unit, Year Status, Last JIB Upload in Fiscal Year, Months Uploaded in Fiscal Year; no Month, no Document Number | One line per venture and fiscal year | Not yet run |
| 17 | `RSRTS_ODP_DIS` → `2CZIJIBSTATUSCUBE`; ADT API State after re-activation | Provider opens without errors; contract C1 still set | Not yet run |

## 7. Open points

1. **Transport.** No transport request is recorded for the eight views, the key-user release or the query, and nothing is recorded as imported into a quality or production system. The header line *Transport* of each source is to be filled once the request is known.
2. **Activation and retest of the last changes.** Activation of the `OS` / `XREVERSAL` change (17.11.2026) and of the Business Unit change (19.11.2026), the query change of Step 4 and the client's retest of everything since 17.11.2026 are not recorded (scenarios 10–17).
3. **Document type `OS` and `XREVERSAL`.** It is assumed that every OS document with a venture on its lines is a JIB; this is proven only for the Bangladesh documents seen on 17.11.2026. In the client's export of 19.11.2026, 33 of the 49 ventures are Pending in all twelve months of FY 2025-26, and several of them are operated ventures that receive no JIB. If OS also carries other postings, a further marker is needed (scenario 11). The `XREVERSAL` values 1 (reversed document) and 2 (reversal document) are assumed as well and are to be checked before activation (scenario 10).
4. **Ventures without any JIB document** are not listed. Listing them needs a rule that separates non-operated from operated ventures, for example the venture type `T8JV-VTYPE`, whose values have not been read on this system. Client decision.
5. **Other document types and provisions.** Whether JIBs are posted under types other than `JM` and `OS` has not been checked; a further type is one more `OR` line in `ZI_JIB_DOC` (lines 158–159). The document type of JIB provisions is not known; if they are posted under `JM`, they read as Uploaded.
6. **Year and quarter status.** `YearStatus` and `QuarterStatus` read Uploaded as soon as one month of the year or quarter has a JIB; the months uploaded are shown beside it. Whether Uploaded should require every month is not confirmed by the client.
7. **Literals in the sources.** The document types, the four fixed project names and the 16 Business Unit prefixes are literals. A venture of a new country reads "Unassigned" until its `WHEN` line is added. A maintainable mapping table was considered and not built.
8. **Company code and fiscal year variant.** The views are not restricted to company code `OVL`. April to March is assumed for every company code and is confirmed for `OVL` only.
9. **Clearing.** With several vendor lines cleared by different documents, the date and the document number can come from different lines. A reversed JIB shows its reversal document and date as the clearing (Reversed = X). The clearing document has no click-through: the row carries the fiscal year of the JIB, and `BSEG-AUGGJ` was not used because its presence on this release is unconfirmed.
10. **Entry date of a parked JIB.** `CPUDT` as the posting date is confirmed on one document parked and posted on the same day (scenario 2); a document parked and posted on different days would settle it.
11. **Authorisations.** All eight views carry `@AccessControl.authorizationCheck: #NOT_REQUIRED` and there is no access control; the published query runs with the user's analytics authorisations. To be confirmed as acceptable for this card.
12. **Launchpad.** The HTTP 403 on a second in-place navigation is avoided by the tile parameter, not removed; a Basis ticket on it is optional. Taking the standard target `AccountingDocument-displayDocuments` out of the users' catalogs, so that only `displayFB03` is offered, is not recorded as done.
13. **Performance.** No runtime measurement on production data volumes is recorded (`ZI_JIB_DOC` joins `BKPF` and `BSEG`; `ZI_JIB_PERIOD` reads `BKPF` twelve times).
14. **Housekeeping.** `ZI_JIB_ENTRY` and `ZI_JIB_WINDOW` are to be deleted where the import of 04.11.2026 left them. Header comments in some sources still read "Object n of 7" or name `JM` as the only document type; the code is as described in this TS.
