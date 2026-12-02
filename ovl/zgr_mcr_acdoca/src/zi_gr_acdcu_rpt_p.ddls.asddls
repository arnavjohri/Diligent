//----------------------------------------------------------------------
// Object    : ZI_GR_ACDCU_RPT_P (DDL source, classic view)
// Title     : ACDOCU reported data + opening balance with ACDOCA join keys
// Project   : OVL                                  Module: FI-CS (Group Reporting)
// Author    : Arnav Johri                          Date: 30.11.2026
// Transport : <TR>
//----------------------------------------------------------------------
// DESCRIPTION
//   One row per ACDOCU line that has an ACDOCA ledger Z1 counterpart,
//   with the keys that bind it. Two branches:
//   1. Reported data (posting level blank, original company code
//      filled). Verified in OCD 500 on 30.11.2026 (2025 / period 2, OSL
//      by account, OVL by business area / partner / transaction type):
//        ACDOCA RBUKRS = ACDOCU ROBUKRS (ACDOCU has no RBUKRS)
//        ACDOCA RMVCT ' ' = ACDOCU RMVCT ' ' or '915' (GR fills the
//          default subitem 915 on FS items with a transaction-type
//          breakdown when the ledger line has none) -> 915 folded here.
//   2. Opening balance = GR balance carryforward (period 000, posting
//      level 00). These lines carry only unit, FS item and subitem: no
//      company code, account, partner, business area, profit center,
//      segment or cost center. Bound by unit -> company code
//      (ZI_GR_CNSUNIT_CC) and FS item = G/L account number; all other
//      keys are blank, matching branch 2 of ZI_GR_ACDOCA_Z1_AGG.
//      Verified OCD 500, OVL 2025/000: ACDOCU LC by FS item = ACDOCA Z1
//      KSL by account on the 10 accounts checked.
//   Release constraints: no CASE / cast in a classic ON, so the join
//   keys are computed here; UNION ALL needs identical types, so the
//   account is cast to CHAR 10 in both branches.
//
// CHANGE HISTORY
//   30.11.2026  Arnav Johri  <TR>  Initial development
//   30.11.2026  Arnav Johri  <TR>  Branch 2: opening balance (period 000)
//----------------------------------------------------------------------
@AbapCatalog.sqlViewName: 'ZIGRACDCURPTP'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.buffering.status: #NOT_ALLOWED
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ACDOCU reported data with ACDOCA join keys'

define view ZI_GR_ACDCU_RPT_P
  as select from acdocu
{
  key rldnr                                 as ConsolidationLedger,
  key rdimen                                as ConsolidationDimension,
  key ryear                                 as FiscalYear,
  key docnr                                 as ConsolidationDocumentNumber,
  key docln                                 as ConsolidationPostingItem,
      rvers                                 as ConsolidationVersion,
      poper                                 as FiscalPeriod,
      robukrs                               as CompanyCode,
      cast( racct as abap.char(10) )        as GLAccount,
      rassc                                 as PartnerCompany,
      rmvct                                 as FinancialTransactionType,
      // ACDOCA has no 915 where ACDOCU shows the default subitem 915
      case rmvct
        when '915' then cast( '' as abap.char(3) )
        else rmvct
      end                                   as FinTransTypeForJoin,
      rbusa                                 as BusinessArea,
      prctr                                 as ProfitCenter,
      segment                               as Segment,
      rcntr                                 as CostCenter
}
where plevl   =  ''
  and robukrs <> ''

union all

  //BOC By Arnav on 30/11/26 - opening balance (GR balance carryforward)
  select from acdocu           as Line
    inner join ZI_GR_CNSUNIT_CC as Unit
      on Unit.ConsolidationUnit = Line.rbunit
{
  key Line.rldnr                            as ConsolidationLedger,
  key Line.rdimen                           as ConsolidationDimension,
  key Line.ryear                            as FiscalYear,
  key Line.docnr                            as ConsolidationDocumentNumber,
  key Line.docln                            as ConsolidationPostingItem,
      Line.rvers                            as ConsolidationVersion,
      Line.poper                            as FiscalPeriod,
      Unit.CompanyCode                      as CompanyCode,
      // FS item number = G/L account number on this chart
      cast( Line.ritem as abap.char(10) )   as GLAccount,
      // blank on every carryforward line (checked) - same types as above
      Line.rassc                            as PartnerCompany,
      Line.rmvct                            as FinancialTransactionType,
      cast( Line.rmvct as abap.char(3) )    as FinTransTypeForJoin,
      Line.rbusa                            as BusinessArea,
      Line.prctr                            as ProfitCenter,
      Line.segment                          as Segment,
      Line.rcntr                            as CostCenter
}
where Line.poper = '000'
  and Line.plevl = '00'
  //EOC By Arnav on 30/11/26 - opening balance (GR balance carryforward)
