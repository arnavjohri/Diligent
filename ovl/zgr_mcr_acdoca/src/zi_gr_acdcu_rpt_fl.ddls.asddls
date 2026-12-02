//----------------------------------------------------------------------
// Object    : ZI_GR_ACDCU_RPT_FL (DDL source, classic view)
// Title     : ACDOCU reported data - first line per ACDOCA join key
// Project   : OVL                                  Module: FI-CS (Group Reporting)
// Author    : Arnav Johri                          Date: 30.11.2026
// Transport : <TR>
//----------------------------------------------------------------------
// DESCRIPTION
//   Step 2 of "first line per join key": within the first document of
//   the group (ZI_GR_ACDCU_RPT_FD) the lowest posting item. Result: one
//   ACDOCU line (ledger, dimension, year, document, item) per join key.
//
// CHANGE HISTORY
//   30.11.2026  Arnav Johri  <TR>  Initial development
//----------------------------------------------------------------------
@AbapCatalog.sqlViewName: 'ZIGRACDCURPTFL'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.buffering.status: #NOT_ALLOWED
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ACDOCU reported data - first line per key'

define view ZI_GR_ACDCU_RPT_FL
  as select from ZI_GR_ACDCU_RPT_P  as Line
    inner join   ZI_GR_ACDCU_RPT_FD as FirstDoc
      on  FirstDoc.ConsolidationLedger    = Line.ConsolidationLedger
      and FirstDoc.ConsolidationDimension = Line.ConsolidationDimension
      and FirstDoc.ConsolidationVersion   = Line.ConsolidationVersion
      and FirstDoc.FiscalYear             = Line.FiscalYear
      and FirstDoc.FiscalPeriod           = Line.FiscalPeriod
      and FirstDoc.CompanyCode            = Line.CompanyCode
      and FirstDoc.GLAccount              = Line.GLAccount
      and FirstDoc.PartnerCompany         = Line.PartnerCompany
      and FirstDoc.FinTransTypeForJoin    = Line.FinTransTypeForJoin
      and FirstDoc.BusinessArea           = Line.BusinessArea
      and FirstDoc.ProfitCenter           = Line.ProfitCenter
      and FirstDoc.Segment                = Line.Segment
      and FirstDoc.CostCenter             = Line.CostCenter
      and FirstDoc.FirstDocumentNumber    = Line.ConsolidationDocumentNumber
{
  key Line.ConsolidationLedger,
  key Line.ConsolidationDimension,
  key Line.ConsolidationVersion,
  key Line.FiscalYear,
  key Line.FiscalPeriod,
  key Line.CompanyCode,
  key Line.GLAccount,
  key Line.PartnerCompany,
  key Line.FinTransTypeForJoin,
  key Line.BusinessArea,
  key Line.ProfitCenter,
  key Line.Segment,
  key Line.CostCenter,
      Line.ConsolidationDocumentNumber,
      min( Line.ConsolidationPostingItem ) as FirstPostingItem
}
group by
  Line.ConsolidationLedger,
  Line.ConsolidationDimension,
  Line.ConsolidationVersion,
  Line.FiscalYear,
  Line.FiscalPeriod,
  Line.CompanyCode,
  Line.GLAccount,
  Line.PartnerCompany,
  Line.FinTransTypeForJoin,
  Line.BusinessArea,
  Line.ProfitCenter,
  Line.Segment,
  Line.CostCenter,
  Line.ConsolidationDocumentNumber
