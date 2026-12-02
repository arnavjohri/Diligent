//----------------------------------------------------------------------
// Object    : ZI_GR_ACDCU_RPT_FD (DDL source, classic view)
// Title     : ACDOCU reported data - first document per ACDOCA join key
// Project   : OVL                                  Module: FI-CS (Group Reporting)
// Author    : Arnav Johri                          Date: 30.11.2026
// Transport : <TR>
//----------------------------------------------------------------------
// DESCRIPTION
//   ACDOCU reported data is not unique at the ACDOCA join grain (OCD,
//   OVL 2025/02: 1,425 lines, 1,310 join keys; up to 13 lines per key,
//   split by functional area, partner, customer, material, WBS ... and
//   by release document). To carry the ACDOCA amount exactly once per
//   join key, it is put on the first line of the group: step 1 here
//   (lowest document number), step 2 in ZI_GR_ACDCU_RPT_FL (lowest line
//   in that document). Version is part of the key, so A10 and G10 each
//   get the ACDOCA amount once.
//
// CHANGE HISTORY
//   30.11.2026  Arnav Johri  <TR>  Initial development
//----------------------------------------------------------------------
@AbapCatalog.sqlViewName: 'ZIGRACDCURPTFD'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.buffering.status: #NOT_ALLOWED
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ACDOCU reported data - first doc per key'

define view ZI_GR_ACDCU_RPT_FD
  as select from ZI_GR_ACDCU_RPT_P
{
  key ConsolidationLedger,
  key ConsolidationDimension,
  key ConsolidationVersion,
  key FiscalYear,
  key FiscalPeriod,
  key CompanyCode,
  key GLAccount,
  key PartnerCompany,
  key FinTransTypeForJoin,
  key BusinessArea,
  key ProfitCenter,
  key Segment,
  key CostCenter,
      min( ConsolidationDocumentNumber ) as FirstDocumentNumber
}
group by
  ConsolidationLedger,
  ConsolidationDimension,
  ConsolidationVersion,
  FiscalYear,
  FiscalPeriod,
  CompanyCode,
  GLAccount,
  PartnerCompany,
  FinTransTypeForJoin,
  BusinessArea,
  ProfitCenter,
  Segment,
  CostCenter
