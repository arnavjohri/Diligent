//----------------------------------------------------------------------
// Object    : ZI_GR_MCR_ACDOCA_FSITEM (DDL source, classic view)
// Title     : Matrix cube vs ACDOCA Z1 - summed per FS item and period
// Project   : OVL                                  Module: FI-CS (Group Reporting)
// Author    : Arnav Johri                          Date: 30.11.2026
// Transport : <TR>
//----------------------------------------------------------------------
// DESCRIPTION
//   ZI_GR_MCR_ACDOCA_CUBE summed to one row per ledger / dimension /
//   version / year / period / period mode / consolidation group / unit /
//   FS item (+ currency keys): ACDOCU local and group currency, ACDOCA
//   Z1 HSL and KSL. Only the lines that have an ACDOCA counterpart:
//     reported data    - posting level blank
//     opening balance  - GR balance carryforward: posting level 00,
//                        document type 00 (period 000; in period mode
//                        YTD repeated in every period)
//   so no posting level / document type split is left. The ACDOCA
//   amount sits on one cube line per join key, so the SUM is exact.
//   Always read with ledger, version, year, period, period mode and
//   group filters - the unfiltered cube dumps (HANA statement memory).
//   ACDOCA currency keys are MAX, not grouped: NULL on the cube lines
//   that do not carry the ACDOCA amount.
//
// CHANGE HISTORY
//   30.11.2026  Arnav Johri  <TR>  Initial development
//----------------------------------------------------------------------
@AbapCatalog.sqlViewName: 'ZIGRMCRACDOCAFSI'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.buffering.status: #NOT_ALLOWED
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ClientHandling.algorithm: #SESSION_VARIABLE
@EndUserText.label: 'Matrix cube vs ACDOCA Z1 per FS item'

define view ZI_GR_MCR_ACDOCA_FSITEM
  with parameters
    P_ConsolidationUnitHierarchy : fincs_hryid_consunit,
    P_ConsolidationPrftCtrHier   : fincs_hryid_profitcenter,
    P_ConsolidationSegmentHier   : fincs_hryid_segment,
    @Environment.systemField: #SYSTEM_DATE
    P_KeyDate                    : vdm_v_key_date

  as select from ZI_GR_MCR_ACDOCA_CUBE(
                   P_ConsolidationUnitHierarchy: $parameters.P_ConsolidationUnitHierarchy,
                   P_ConsolidationPrftCtrHier:   $parameters.P_ConsolidationPrftCtrHier,
                   P_ConsolidationSegmentHier:   $parameters.P_ConsolidationSegmentHier,
                   P_KeyDate:                    $parameters.P_KeyDate ) as Cube
{
  key Cube.ConsolidationLedger,
  key Cube.ConsolidationDimension,
  key Cube.ConsolidationVersion,
  key Cube.FiscalYear,
  key Cube.FiscalPeriod,
  key Cube.FiscalYearPeriod,
  key Cube.PeriodMode,
  key Cube.ConsolidationGroup,
  key Cube.ConsolidationUnit,
  key Cube.FinancialStatementItem,

      @Semantics.currencyCode: true
  key Cube.LocalCurrency,

      @Semantics.currencyCode: true
  key Cube.GroupCurrency,

      @Semantics.amount.currencyCode: 'LocalCurrency'
      sum( Cube.AmountInLocalCurrency )     as AmountInLocalCurrency,

      @Semantics.amount.currencyCode: 'GroupCurrency'
      sum( Cube.AmountInGroupCurrency )     as AmountInGroupCurrency,

      @Semantics.currencyCode: true
      max( Cube.AcdocaCompanyCodeCurrency ) as AcdocaCompanyCodeCurrency,

      @Semantics.amount.currencyCode: 'AcdocaCompanyCodeCurrency'
      sum( Cube.AcdocaAmountInCoCodeCrcy )  as AcdocaAmountInCoCodeCrcy,

      @Semantics.currencyCode: true
      max( Cube.AcdocaGlobalCurrency )      as AcdocaGlobalCurrency,

      @Semantics.amount.currencyCode: 'AcdocaGlobalCurrency'
      sum( Cube.AcdocaAmountInGlobalCrcy )  as AcdocaAmountInGlobalCrcy
}
// reported data + opening balance (GR balance carryforward) only
where Cube.PostingLevel = ''
   or (     Cube.PostingLevel              = '00'
        and Cube.ConsolidationDocumentType = '00' )
group by
  Cube.ConsolidationLedger,
  Cube.ConsolidationDimension,
  Cube.ConsolidationVersion,
  Cube.FiscalYear,
  Cube.FiscalPeriod,
  Cube.FiscalYearPeriod,
  Cube.PeriodMode,
  Cube.ConsolidationGroup,
  Cube.ConsolidationUnit,
  Cube.FinancialStatementItem,
  Cube.LocalCurrency,
  Cube.GroupCurrency
