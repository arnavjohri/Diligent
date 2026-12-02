//----------------------------------------------------------------------
// Object    : ZI_GR_CNSUNIT_CC (DDL source, classic view)
// Title     : Consolidation unit -> company code, from ACDOCU reported data
// Project   : OVL                                  Module: FI-CS (Group Reporting)
// Author    : Arnav Johri                          Date: 30.11.2026
// Transport : <TR>
//----------------------------------------------------------------------
// DESCRIPTION
//   Distinct consolidation unit / original company code pairs of the
//   reported data released from the universal journal (posting level
//   blank, ROBUKRS filled). Needed for the opening balance: GR's balance
//   carryforward (period 000, posting level 00) keeps only the unit and
//   the FS item - no company code, no G/L account. Verified OCD 500:
//   OVL -> OVL, OVSL -> OSL.
//
// CHANGE HISTORY
//   30.11.2026  Arnav Johri  <TR>  Initial development
//----------------------------------------------------------------------
@AbapCatalog.sqlViewName: 'ZIGRCNSUNITCC'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.buffering.status: #NOT_ALLOWED
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Cons. unit to company code (ACDOCU)'

define view ZI_GR_CNSUNIT_CC
  as select from acdocu
{
  key rbunit  as ConsolidationUnit,
  key robukrs as CompanyCode
}
where plevl   =  ''
  and robukrs <> ''
group by
  rbunit,
  robukrs
