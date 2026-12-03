//----------------------------------------------------------------------
// Object    : ZI_PERNR_VH (DDL source, value help view)
// Table     : PA0002 (personal data)
// Purpose   : Fiori value help for the PO custom fields ZZCPO (Contact
//             Person) and ZZINDPER (Indenting Person): data element
//             PERSNO, value table PA0003. Entity set ZVT_PERNR, created
//             in the model by ZCL_MM_PO_VH_MPC, served by ZCL_MM_PO_VH_DPC.
//             Also the contract app (ZCL_MM_PC_VH_MPC, 03.12.2026).
// Author    : Arnav Johri
// Date      : 22.10.2026; created on OCD 03.12.2026 (ZMM_OTH, OCDK920384)
//----------------------------------------------------------------------
// ASSUMPTION / RISK: #NOT_REQUIRED makes the name of every employee with
// a current PA0002 record visible to every user of the app. The GUI
// search help PREM checks HR authorisations. Arnav decided on 03.12.2026
// to enable it, functional lead (Venkat) informed; if an authorisation
// check is wanted later, a DCL on this view is the next object.
// Columns (03.12.2026, Arnav: "just like it shows in GUI"): the hit list
// of the GUI search help PREM, tab PREMN "Last name - First name" -
// Last name, First name, Title, Personnel no., Start date, End date.
// PREMN's date of birth (GBDAT) is left out on purpose: the GUI shows it
// only after the HR authorisation check, this view has none.
// Current record only, locked records (SPRPS) excluded - one row per
// personnel number, so the OData key stays unique.
//----------------------------------------------------------------------
@AbapCatalog.sqlViewName: 'ZIPERNRVH'
@AbapCatalog.compiler.compareFilter: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Personnel numbers - value help'
@ObjectModel.representativeKey: 'PersonnelNumber'
@Search.searchable: true
define view ZI_PERNR_VH
  as select from pa0002
{
      @EndUserText.label: 'Personnel Number'
      @ObjectModel.text.element: ['EmployeeName']
      @Search.defaultSearchElement: true
  key pernr                            as PersonnelNumber,

      @EndUserText.label: 'Last Name'
      @Search.defaultSearchElement: true
      nachn                            as LastName,

      @EndUserText.label: 'First Name'
      @Search.defaultSearchElement: true
      vorna                            as FirstName,

      @EndUserText.label: 'Title'
      titel                            as Title,

      @EndUserText.label: 'Start Date'
      begda                            as ValidFrom,

      @EndUserText.label: 'End Date'
      endda                            as ValidTo,

      @EndUserText.label: 'Name'
      @Semantics.text: true
      concat_with_space(vorna, nachn, 1) as EmployeeName
}
where
      begda <= $session.system_date
  and endda >= $session.system_date
  and sprps =  ''
