//----------------------------------------------------------------------
// Object    : ZI_GR_ACDOCA_Z1_AGG (DDL source, classic view)
// Title     : ACDOCA ledger Z1 amounts at the ACDOCU join grain
// Project   : OVL                                  Module: FI-CS (Group Reporting)
// Author    : Arnav Johri                          Date: 30.11.2026
// Transport : <TR>
//----------------------------------------------------------------------
// DESCRIPTION
//   ACDOCA ledger Z1 summed to the keys the functional gave (RBUKRS,
//   RASSC, RMVCT, business area, profit center, segment, cost center)
//   plus year, period and G/L account, without which every consolidation
//   line would get the total over all accounts and periods.
//   Branch 1: periods 001-016 at that full grain (reported data).
//   Branch 2: period 000 (balance carryforward) summed per company code
//     and account only, with the other keys blank - GR's carryforward
//     in ACDOCU keeps only the FS item (see ZI_GR_ACDCU_RPT_P branch 2).
//     Period 000 is not in branch 1, so no key is matched twice.
//   HSL = company code currency (OVL: INR). KSL = global currency
//   (OVL: USD). Note: ACDOCU HSL is the consolidation unit's local
//   currency (OVL: USD), so for OVL ACDOCU HSL ties to ACDOCA KSL, not
//   ACDOCA HSL - both are carried (verified OCD 500, 2025/02).
//   GSBER on the functional's list is RBUSA, KOSTL is RCNTR in ACDOCA.
//   UNION ALL needs identical types: the blank keys of branch 2 are
//   CHAR literals, so branch 1 casts the same keys to CHAR of the
//   same length.
//
// CHANGE HISTORY
//   30.11.2026  Arnav Johri  <TR>  Initial development
//   30.11.2026  Arnav Johri  <TR>  Branch 2: period 000 per account
//----------------------------------------------------------------------
@AbapCatalog.sqlViewName: 'ZIGRACDOCAZ1AGG'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.buffering.status: #NOT_ALLOWED
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ACDOCA Z1 amounts at ACDOCU join grain'

define view ZI_GR_ACDOCA_Z1_AGG
  as select from acdoca
{
  key rbukrs                          as CompanyCode,
  key ryear                           as FiscalYear,
  key poper                           as FiscalPeriod,
  key cast( racct   as abap.char(10) ) as GLAccount,
  key cast( rassc   as abap.char(6) )  as PartnerCompany,
  key cast( rmvct   as abap.char(3) )  as FinancialTransactionType,
  key cast( rbusa   as abap.char(4) )  as BusinessArea,
  key cast( prctr   as abap.char(10) ) as ProfitCenter,
  key cast( segment as abap.char(10) ) as Segment,
  key cast( rcntr   as abap.char(10) ) as CostCenter,

      @Semantics.currencyCode: true
      rhcur                           as CompanyCodeCurrency,

      @Semantics.currencyCode: true
      rkcur                           as GlobalCurrency,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      sum( hsl )                      as AmountInCompanyCodeCurrency,

      @Semantics.amount.currencyCode: 'GlobalCurrency'
      sum( ksl )                      as AmountInGlobalCurrency
}
where rldnr =  'Z1'
  and poper <> '000'
group by
  rbukrs,
  ryear,
  poper,
  racct,
  rassc,
  rmvct,
  rbusa,
  prctr,
  segment,
  rcntr,
  rhcur,
  rkcur

union all

  //BOC By Arnav on 30/11/26 - period 000 (balance carryforward) per account
  select from acdoca
{
  key rbukrs                          as CompanyCode,
  key ryear                           as FiscalYear,
  key poper                           as FiscalPeriod,
  key cast( racct as abap.char(10) )  as GLAccount,
  key cast( '' as abap.char(6) )      as PartnerCompany,
  key cast( '' as abap.char(3) )      as FinancialTransactionType,
  key cast( '' as abap.char(4) )      as BusinessArea,
  key cast( '' as abap.char(10) )     as ProfitCenter,
  key cast( '' as abap.char(10) )     as Segment,
  key cast( '' as abap.char(10) )     as CostCenter,
      rhcur                           as CompanyCodeCurrency,
      rkcur                           as GlobalCurrency,
      sum( hsl )                      as AmountInCompanyCodeCurrency,
      sum( ksl )                      as AmountInGlobalCurrency
}
where rldnr = 'Z1'
  and poper = '000'
group by
  rbukrs,
  ryear,
  poper,
  racct,
  rhcur,
  rkcur
  //EOC By Arnav on 30/11/26 - period 000 (balance carryforward) per account
