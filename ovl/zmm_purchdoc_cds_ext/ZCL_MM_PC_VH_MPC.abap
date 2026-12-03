*----------------------------------------------------------------------*
* Class      : ZCL_MM_PC_VH_MPC
* Title      : Value-help entity sets + Common.ValueList annotations for
*              the custom header fields of the purchase contract, added
*              at runtime to the model of MM_PUR_OA_MAINTAIN_SRV
*              (Manage Purchase Contracts, entity C_ContractMaintain)
* Author     : Arnav Johri (Diligent)      Created: 03.12.2026
* Project    : OVL - Fiori F4 on EKKO custom fields, purchase contract
*              (ZC_CONTRACTMAINTAIN_EXT). Request: Venkat, 03/12/26,
*              "purchase contract Fiori app- Dropdown values".
* Ships by   : paste (ADT global class). Object 1 of 3.
*----------------------------------------------------------------------*
* Same route as the PO (ZCL_MM_PO_VH_MPC, in use since 22/10/26): the
* contract app runs on SAP's generated SEGW project MM_PUR_OA_MAINTAIN
* (referenced data source). Its entity sets are fixed at generation, so
* no value-help view ever becomes an entity set through CDS alone. This
* class adds the sets and the annotations after SAP's DEFINE has built
* the model. Called from one implicit enhancement at the END of DEFINE
* of CL_MM_PUR_OA_MAINTAIN_MPC_EXT (object 3, pasted last - it is the
* switch that puts the sets into $metadata):
*
*   zcl_mm_pc_vh_mpc=>add_value_helps( io_model       = model
*                                      io_vocan_model = vocab_anno_model ).
*
* Rows: served by the PO's ZCL_MM_PO_VH_DPC, unchanged. It knows the sets
* by name only (ZVH_<DOMAIN>, ZVT_NAT_PROC, ZVT_ADRC, ZVT_MSE, ZVT_PERNR),
* not the service. Called from ZEI_MM_PC_VH_DPC (object 2) at the START
* of GET_ENTITYSET in CL_MM_PUR_OA_MAINTAIN_DPC_EXT. Object 2 goes in
* before object 3, so no F4 request ever reaches SAP's dispatch, which
* does not know the sets (PO, 22/10/26: "GET_ENTITYSET not implemented").
* The entity type and set names are therefore the PO's on purpose. They
* cannot clash: another service, another model.
*
* Fields (EKKO append, CDS elements of ZC_CONTRACTMAINTAIN_EXT):
*   zznat_proc  Tender Process    table ZNAT_PROC   dropdown
*   zzvend_cat  Vendor Category   domain ZVEND_CAT  dropdown
*   zzqad_det   QAD Department    ADRC (ADMC)       dialog
*   zzcpo       Contact person    PA0002            dialog - GC_WITH_PERNR, on 03/12/26
*   zzindper    Indenting person  PA0002            dialog - GC_WITH_PERNR, on 03/12/26
*   zzmse       For MSE           table ZMSE_EKKO   dropdown
*
* Nothing here can break the contract service: every block is inside
* TRY; a failing field is skipped and named in GV_LAST_ERROR (debugger).
*
* Confirmed in SE24 on 03/12/26 (OCD 500):
*   DEFINE of CL_MM_PUR_OA_MAINTAIN_MPC_EXT is redefined; it reads the
*   header type through GC_C_CONTRACTMAINTAINTYPE ("Get the entity type
*   C_ContractMaintainType") and passes iv_namespace =
*   'MM_PUR_OA_MAINTAIN_SRV' to the flex metadata API. Its DPC_EXT
*   redefines GET_ENTITYSET with INCLUDE mm_pur_odata_check_entity at
*   the top, as the PO's does.
* ASSUMPTION A1: the custom properties of C_ContractMaintainType carry the
*   CDS element names of ZC_CONTRACTMAINTAIN_EXT (zznat_proc ...), as SADL
*   named them on the PO. If one field shows no F4 while the others do,
*   read its name in $metadata and correct the literal in its block.
* ASSUMPTION A2: SQL views ZIDOMFIXVALVH, ZINATPROCVH, ZIADRCVH, ZIMSEVH
*   (all serve the PO today) and ZIPERNRVH (ZI_PERNR_VH, created on OCD
*   03/12/26), with the columns the PO class binds.
* ASSUMPTION A3: the Common vocabulary is already referenced by SAP's
*   model (its own fields carry Common.ValueList); none is created here.
* Decision 03/12/26 (Arnav): ZVT_PERNR on - employee names visible to
*   contract users without an HR authorisation check; Venkat informed.
*----------------------------------------------------------------------*
CLASS zcl_mm_pc_vh_mpc DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    "! Fields skipped in the last run, with the reason; initial when all went in
    CLASS-DATA gv_last_error TYPE string READ-ONLY.

    "! Add the value-help entity sets and the ValueList annotations.
    "! Never raises: a failing block is skipped and named in GV_LAST_ERROR.
    CLASS-METHODS add_value_helps
      IMPORTING
        io_model       TYPE REF TO /iwbep/if_mgw_odata_model
        io_vocan_model TYPE REF TO /iwbep/if_mgw_vocan_model.

  PRIVATE SECTION.
    TYPES:
      ty_name40  TYPE c LENGTH 40,     "OData names into the MED API
      ty_field30 TYPE c LENGTH 30.     "ABAP field names into the MED API

    CONSTANTS:
*BOC By SAP_ABAP on 03/12/26
*      gc_with_pernr       TYPE abap_bool VALUE abap_false,  "ZVT_PERNR: on once HR has agreed
      gc_with_pernr       TYPE abap_bool VALUE abap_true,   "ZVT_PERNR on - Arnav, 03/12/26
*EOC By SAP_ABAP on 03/12/26
      gc_ctr_entity_type  TYPE string VALUE 'C_ContractMaintainType',    "VOCAN target
      gc_common           TYPE string VALUE 'com.sap.vocabularies.Common.v1',
      gc_schema_namespace TYPE string VALUE 'MM_PUR_OA_MAINTAIN_SRV'.

    "! Shared entity type ZI_DOM_FIXVAL_VH (DD07L / DD07T fixed values)
    CLASS-METHODS create_dom_fixval_type
      IMPORTING
        io_model              TYPE REF TO /iwbep/if_mgw_odata_model
      RETURNING
        VALUE(ro_entity_type) TYPE REF TO /iwbep/if_mgw_odata_entity_typ
      RAISING
        /iwbep/cx_mgw_med_exception.

    "! Entity type for ZI_NAT_PROC_VH (Tender Process, table ZNAT_PROC)
    CLASS-METHODS create_nat_proc_type
      IMPORTING
        io_model              TYPE REF TO /iwbep/if_mgw_odata_model
      RETURNING
        VALUE(ro_entity_type) TYPE REF TO /iwbep/if_mgw_odata_entity_typ
      RAISING
        /iwbep/cx_mgw_med_exception.

    "! Entity type for ZI_ADRC_VH (address numbers, ADRC)
    CLASS-METHODS create_adrc_type
      IMPORTING
        io_model              TYPE REF TO /iwbep/if_mgw_odata_model
      RETURNING
        VALUE(ro_entity_type) TYPE REF TO /iwbep/if_mgw_odata_entity_typ
      RAISING
        /iwbep/cx_mgw_med_exception.

    "! Entity type for ZI_PERNR_VH (personnel numbers, PA0002)
    CLASS-METHODS create_pernr_type
      IMPORTING
        io_model              TYPE REF TO /iwbep/if_mgw_odata_model
      RETURNING
        VALUE(ro_entity_type) TYPE REF TO /iwbep/if_mgw_odata_entity_typ
      RAISING
        /iwbep/cx_mgw_med_exception.

    "! Entity type for ZI_MSE_VH (For MSE, table ZMSE_EKKO)
    CLASS-METHODS create_mse_type
      IMPORTING
        io_model              TYPE REF TO /iwbep/if_mgw_odata_model
      RETURNING
        VALUE(ro_entity_type) TYPE REF TO /iwbep/if_mgw_odata_entity_typ
      RAISING
        /iwbep/cx_mgw_med_exception.

    "! One property of a value-help type: string, read-only, filterable;
    "! length 0 = take it from the bound structure. Labels are added by the
    "! caller with literals.
    CLASS-METHODS add_property
      IMPORTING
        io_entity_type     TYPE REF TO /iwbep/if_mgw_odata_entity_typ
        iv_name            TYPE ty_name40
        iv_field           TYPE ty_field30
        iv_length          TYPE i DEFAULT 0
        iv_is_key          TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(ro_property) TYPE REF TO /iwbep/if_mgw_odata_property
      RAISING
        /iwbep/cx_mgw_med_exception.

    "! abap_true when the DDIC structure (SQL view) is active - checked
    "! BEFORE an entity type is created on it: a type bound to a missing
    "! structure dumps every request of the service (PO, 22/10/26)
    CLASS-METHODS structure_exists
      IMPORTING
        iv_structure     TYPE ty_field30
      RETURNING
        VALUE(rv_exists) TYPE abap_bool.

    "! Flags shared by every value-help entity set
    CLASS-METHODS set_vh_set_flags
      IMPORTING
        io_entity_set TYPE REF TO /iwbep/if_mgw_odata_entity_set
      RAISING
        /iwbep/cx_mgw_med_exception.

    "! Common.ValueList + value-list kind + text arrangement on one
    "! property of C_ContractMaintainType
    CLASS-METHODS annotate_value_list
      IMPORTING
        io_vocan_model  TYPE REF TO /iwbep/if_mgw_vocan_model
        io_ctr_property TYPE REF TO /iwbep/if_mgw_odata_property
        iv_property     TYPE string        "contract property, e.g. zznat_proc
        iv_label        TYPE string        "title of the value help
        iv_vh_set       TYPE string        "entity set that serves it
        iv_vh_key       TYPE string        "key property of that set
        iv_vh_text      TYPE string OPTIONAL   "its description property, if any
        iv_dropdown     TYPE abap_bool DEFAULT abap_false   "dropdown instead of dialog
*BOC By SAP_ABAP on 03/12/26
        it_vh_columns   TYPE string_table OPTIONAL   "dialog columns, in order; key = in/out
*EOC By SAP_ABAP on 03/12/26
      RAISING
        /iwbep/cx_mgw_med_exception.
ENDCLASS.


CLASS zcl_mm_pc_vh_mpc IMPLEMENTATION.

  METHOD add_value_helps.
    DATA lo_vh_type    TYPE REF TO /iwbep/if_mgw_odata_entity_typ.
    DATA lo_entity_set TYPE REF TO /iwbep/if_mgw_odata_entity_set.

    CLEAR gv_last_error.
    IF io_model IS NOT BOUND OR io_vocan_model IS NOT BOUND.
      gv_last_error = 'Model references not bound'.
      RETURN.
    ENDIF.

    " 0. The contract header entity type - without it nothing to annotate
    TRY.
        DATA(lo_ctr_type) = io_model->get_entity_type( 'C_ContractMaintainType' ).
      CATCH cx_root INTO DATA(lx_setup).
        " Deliberate: the contract service must come up even if the value
        " helps cannot be added. The missing sets in $metadata are the signal.
        gv_last_error = lx_setup->get_text( ).
        RETURN.
    ENDTRY.

    " 1. Tender Process - table ZNAT_PROC through ZI_NAT_PROC_VH, dropdown
    IF structure_exists( 'ZINATPROCVH' ) = abap_false.
      gv_last_error = |{ gv_last_error }zznat_proc: ZINATPROCVH not active; |.
    ELSE.
      TRY.
          lo_vh_type = create_nat_proc_type( io_model ).
          lo_entity_set = lo_vh_type->create_entity_set( 'ZVT_NAT_PROC' ).
          set_vh_set_flags( lo_entity_set ).
          annotate_value_list( io_vocan_model  = io_vocan_model
                               io_ctr_property = lo_ctr_type->get_property( 'zznat_proc' )
                               iv_property     = 'zznat_proc'
                               iv_label        = 'Tender Process'
                               iv_vh_set       = 'ZVT_NAT_PROC'
                               iv_vh_key       = 'TenderProcess'
                               iv_vh_text      = 'TenderProcessText'
                               iv_dropdown     = abap_true ).
        CATCH cx_root INTO DATA(lx_nat).
          gv_last_error = |{ gv_last_error }zznat_proc: { lx_nat->get_text( ) }; |.
      ENDTRY.
    ENDIF.

    " 2. Vendor Category - fixed values of domain ZVEND_CAT, dropdown. The
    "    set name carries the domain: the DPC reads ZI_DOM_FIXVAL_VH with
    "    DOMAINNAME = the part after ZVH_
    IF structure_exists( 'ZIDOMFIXVALVH' ) = abap_false.
      gv_last_error = |{ gv_last_error }zzvend_cat: ZIDOMFIXVALVH not active; |.
    ELSE.
      TRY.
          lo_vh_type = create_dom_fixval_type( io_model ).
          lo_entity_set = lo_vh_type->create_entity_set( 'ZVH_ZVEND_CAT' ).
          set_vh_set_flags( lo_entity_set ).
          annotate_value_list( io_vocan_model  = io_vocan_model
                               io_ctr_property = lo_ctr_type->get_property( 'zzvend_cat' )
                               iv_property     = 'zzvend_cat'
                               iv_label        = 'Vendor Category'
                               iv_vh_set       = 'ZVH_ZVEND_CAT'
                               iv_vh_key       = 'DomainValue'
                               iv_vh_text      = 'DomainValueText'
                               iv_dropdown     = abap_true ).
        CATCH cx_root INTO DATA(lx_dom).
          gv_last_error = |{ gv_last_error }zzvend_cat: { lx_dom->get_text( ) }; |.
      ENDTRY.
    ENDIF.

    " 3. QAD Department - address number, ADRC through ZI_ADRC_VH, dialog
    "    (GUI search help ADMC, as the PO's QA Department)
    IF structure_exists( 'ZIADRCVH' ) = abap_false.
      gv_last_error = |{ gv_last_error }zzqad_det: ZIADRCVH not active; |.
    ELSE.
      TRY.
          lo_vh_type = create_adrc_type( io_model ).
          lo_entity_set = lo_vh_type->create_entity_set( 'ZVT_ADRC' ).
          set_vh_set_flags( lo_entity_set ).
          annotate_value_list( io_vocan_model  = io_vocan_model
                               io_ctr_property = lo_ctr_type->get_property( 'zzqad_det' )
                               iv_property     = 'zzqad_det'
                               iv_label        = 'QAD Department'
                               iv_vh_set       = 'ZVT_ADRC'
                               iv_vh_key       = 'AddressNumber'
                               iv_vh_text      = 'Name' ).
        CATCH cx_root INTO DATA(lx_adrc).
          gv_last_error = |{ gv_last_error }zzqad_det: { lx_adrc->get_text( ) }; |.
      ENDTRY.
    ENDIF.

    " 4. Contact person / Indenting person - PA0002 through ZI_PERNR_VH,
    "    dialog; one set, two fields. On since 03/12/26 (GC_WITH_PERNR).
    IF gc_with_pernr = abap_true AND structure_exists( 'ZIPERNRVH' ) = abap_true.
      TRY.
          lo_vh_type = create_pernr_type( io_model ).
          lo_entity_set = lo_vh_type->create_entity_set( 'ZVT_PERNR' ).
          set_vh_set_flags( lo_entity_set ).
*BOC By SAP_ABAP on 03/12/26
*         annotate_value_list( io_vocan_model  = io_vocan_model
*                              io_ctr_property = lo_ctr_type->get_property( 'zzcpo' )
*                              iv_property     = 'zzcpo'
*                              iv_label        = 'Contact Person'
*                              iv_vh_set       = 'ZVT_PERNR'
*                              iv_vh_key       = 'PersonnelNumber'
*                              iv_vh_text      = 'EmployeeName' ).
*         annotate_value_list( io_vocan_model  = io_vocan_model
*                              io_ctr_property = lo_ctr_type->get_property( 'zzindper' )
*                              iv_property     = 'zzindper'
*                              iv_label        = 'Indenting Person'
*                              iv_vh_set       = 'ZVT_PERNR'
*                              iv_vh_key       = 'PersonnelNumber'
*                              iv_vh_text      = 'EmployeeName' ).
          " Dialog columns as in the GUI F4 (search help PREM, tab PREMN
          " "Last name - First name"); its date of birth is left out - the
          " GUI shows it only after the HR authorisation check.
          DATA lt_pernr_cols TYPE string_table.
          APPEND `LastName`        TO lt_pernr_cols.
          APPEND `FirstName`       TO lt_pernr_cols.
          APPEND `Title`           TO lt_pernr_cols.
          APPEND `PersonnelNumber` TO lt_pernr_cols.
          APPEND `ValidFrom`       TO lt_pernr_cols.
          APPEND `ValidTo`         TO lt_pernr_cols.
          annotate_value_list( io_vocan_model  = io_vocan_model
                               io_ctr_property = lo_ctr_type->get_property( 'zzcpo' )
                               iv_property     = 'zzcpo'
                               iv_label        = 'Contact Person'
                               iv_vh_set       = 'ZVT_PERNR'
                               iv_vh_key       = 'PersonnelNumber'
                               iv_vh_text      = 'EmployeeName'
                               it_vh_columns   = lt_pernr_cols ).
          annotate_value_list( io_vocan_model  = io_vocan_model
                               io_ctr_property = lo_ctr_type->get_property( 'zzindper' )
                               iv_property     = 'zzindper'
                               iv_label        = 'Indenting Person'
                               iv_vh_set       = 'ZVT_PERNR'
                               iv_vh_key       = 'PersonnelNumber'
                               iv_vh_text      = 'EmployeeName'
                               it_vh_columns   = lt_pernr_cols ).
*EOC By SAP_ABAP on 03/12/26
        CATCH cx_root INTO DATA(lx_pernr).
          gv_last_error = |{ gv_last_error }zzcpo/zzindper: { lx_pernr->get_text( ) }; |.
      ENDTRY.
    ENDIF.

    " 5. For MSE - check table ZMSE_EKKO through ZI_MSE_VH, dropdown
    "    (GUI: MODULE pop_up_mse, code + description)
    IF structure_exists( 'ZIMSEVH' ) = abap_false.
      gv_last_error = |{ gv_last_error }zzmse: ZIMSEVH not active; |.
    ELSE.
      TRY.
          lo_vh_type = create_mse_type( io_model ).
          lo_entity_set = lo_vh_type->create_entity_set( 'ZVT_MSE' ).
          set_vh_set_flags( lo_entity_set ).
          annotate_value_list( io_vocan_model  = io_vocan_model
                               io_ctr_property = lo_ctr_type->get_property( 'zzmse' )
                               iv_property     = 'zzmse'
                               iv_label        = 'For MSE'
                               iv_vh_set       = 'ZVT_MSE'
                               iv_vh_key       = 'MseCode'
                               iv_vh_text      = 'MseText'
                               iv_dropdown     = abap_true ).
        CATCH cx_root INTO DATA(lx_mse).
          gv_last_error = |{ gv_last_error }zzmse: { lx_mse->get_text( ) }; |.
      ENDTRY.
    ENDIF.
  ENDMETHOD.


  METHOD create_dom_fixval_type.
    ro_entity_type = io_model->create_entity_type( iv_entity_type_name = 'ZI_DOM_FIXVAL_VH'
                                                   iv_def_entity_set   = abap_false ).

    add_property( io_entity_type = ro_entity_type iv_name = 'DomainName' iv_field = 'DOMAINNAME'
                  iv_length = 30 iv_is_key = abap_true
      )->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap'
      )->add( iv_key = 'label' iv_value = 'Domain' ).

    " One 'sap' annotation object, two keys: label, and text = the
    " description property, which gives the dropdown its wording
    DATA(lo_sap_anno) = add_property( io_entity_type = ro_entity_type iv_name = 'DomainValue'
                                      iv_field = 'DOMAINVALUE' iv_length = 10 iv_is_key = abap_true
                          )->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap' ).
    lo_sap_anno->add( iv_key = 'label' iv_value = 'Value' ).
    lo_sap_anno->add( iv_key = 'text'  iv_value = 'DomainValueText' ).

    add_property( io_entity_type = ro_entity_type iv_name = 'DomainValueText'
                  iv_field = 'DOMAINVALUETEXT' iv_length = 60
      )->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap'
      )->add( iv_key = 'label' iv_value = 'Description' ).

    add_property( io_entity_type = ro_entity_type iv_name = 'ValuePosition'
                  iv_field = 'VALUEPOSITION' iv_length = 4
      )->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap'
      )->add( iv_key = 'label' iv_value = 'Sequence' ).

    ro_entity_type->bind_structure( iv_structure_name = 'ZIDOMFIXVALVH' ).  "ASSUMPTION A2
  ENDMETHOD.


  METHOD create_nat_proc_type.
    ro_entity_type = io_model->create_entity_type( iv_entity_type_name = 'ZI_NAT_PROC_VH'
                                                   iv_def_entity_set   = abap_false ).

    DATA(lo_sap_anno) = add_property( io_entity_type = ro_entity_type iv_name = 'TenderProcess'
                                      iv_field = 'ZZNAT_PROC' iv_length = 2 iv_is_key = abap_true
                          )->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap' ).
    lo_sap_anno->add( iv_key = 'label' iv_value = 'Tender Process' ).
    lo_sap_anno->add( iv_key = 'text'  iv_value = 'TenderProcessText' ).

    add_property( io_entity_type = ro_entity_type iv_name = 'TenderProcessText'
                  iv_field = 'NAT_PROC_DESC'
      )->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap'
      )->add( iv_key = 'label' iv_value = 'Description' ).

    ro_entity_type->bind_structure( iv_structure_name = 'ZINATPROCVH' ).    "ASSUMPTION A2
  ENDMETHOD.


  METHOD create_adrc_type.
    ro_entity_type = io_model->create_entity_type( iv_entity_type_name = 'ZI_ADRC_VH'
                                                   iv_def_entity_set   = abap_false ).

    DATA(lo_sap_anno) = add_property( io_entity_type = ro_entity_type iv_name = 'AddressNumber'
                                      iv_field = 'ADDRESSNUMBER' iv_length = 10 iv_is_key = abap_true
                          )->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap' ).
    lo_sap_anno->add( iv_key = 'label' iv_value = 'Address Number' ).
    lo_sap_anno->add( iv_key = 'text'  iv_value = 'Name' ).

    add_property( io_entity_type = ro_entity_type iv_name = 'Name' iv_field = 'NAME' iv_length = 40
      )->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap'
      )->add( iv_key = 'label' iv_value = 'Name' ).

    add_property( io_entity_type = ro_entity_type iv_name = 'City' iv_field = 'CITY' iv_length = 40
      )->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap'
      )->add( iv_key = 'label' iv_value = 'City' ).

    add_property( io_entity_type = ro_entity_type iv_name = 'Street' iv_field = 'STREET' iv_length = 60
      )->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap'
      )->add( iv_key = 'label' iv_value = 'Street' ).

    add_property( io_entity_type = ro_entity_type iv_name = 'PostalCode' iv_field = 'POSTALCODE'
                  iv_length = 10
      )->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap'
      )->add( iv_key = 'label' iv_value = 'Postal Code' ).

    ro_entity_type->bind_structure( iv_structure_name = 'ZIADRCVH' ).       "ASSUMPTION A2

    " Address numbers shown and filtered without leading zeros, as in the
    " GUI F4 (domain AD_ADDRNUM, ALPHA) - same as the PO since 23/10/26
    ro_entity_type->get_property( 'AddressNumber' )->set_conversion_exit( iv_conv_exit = 'ALPHA' ).
  ENDMETHOD.


  METHOD create_pernr_type.
    ro_entity_type = io_model->create_entity_type( iv_entity_type_name = 'ZI_PERNR_VH'
                                                   iv_def_entity_set   = abap_false ).

    DATA(lo_sap_anno) = add_property( io_entity_type = ro_entity_type iv_name = 'PersonnelNumber'
                                      iv_field = 'PERSONNELNUMBER' iv_length = 8 iv_is_key = abap_true
                          )->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap' ).
    lo_sap_anno->add( iv_key = 'label' iv_value = 'Personnel Number' ).
    lo_sap_anno->add( iv_key = 'text'  iv_value = 'EmployeeName' ).

    add_property( io_entity_type = ro_entity_type iv_name = 'LastName' iv_field = 'LASTNAME'
                  iv_length = 40
      )->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap'
      )->add( iv_key = 'label' iv_value = 'Last Name' ).

    add_property( io_entity_type = ro_entity_type iv_name = 'FirstName' iv_field = 'FIRSTNAME'
                  iv_length = 40
      )->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap'
      )->add( iv_key = 'label' iv_value = 'First Name' ).

*BOC By SAP_ABAP on 03/12/26
    " Further columns of the GUI F4 (PREMN): Title, Start / End date of
    " the PA0002 record. Dates as Edm.DateTime + display-format Date, the
    " way SEGW types a DATS field, so the dialog shows them formatted.
    add_property( io_entity_type = ro_entity_type iv_name = 'Title' iv_field = 'TITLE'
                  iv_length = 15
      )->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap'
      )->add( iv_key = 'label' iv_value = 'Title' ).

    DATA(lo_from) = add_property( io_entity_type = ro_entity_type iv_name = 'ValidFrom'
                                  iv_field = 'VALIDFROM' ).
    lo_from->set_type_edm_datetime( ).
    DATA(lo_from_anno) = lo_from->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap' ).
    lo_from_anno->add( iv_key = 'label'          iv_value = 'Start Date' ).
    lo_from_anno->add( iv_key = 'display-format' iv_value = 'Date' ).

    DATA(lo_to) = add_property( io_entity_type = ro_entity_type iv_name = 'ValidTo'
                                iv_field = 'VALIDTO' ).
    lo_to->set_type_edm_datetime( ).
    DATA(lo_to_anno) = lo_to->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap' ).
    lo_to_anno->add( iv_key = 'label'          iv_value = 'End Date' ).
    lo_to_anno->add( iv_key = 'display-format' iv_value = 'Date' ).
*EOC By SAP_ABAP on 03/12/26

    add_property( io_entity_type = ro_entity_type iv_name = 'EmployeeName' iv_field = 'EMPLOYEENAME'
      )->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap'
      )->add( iv_key = 'label' iv_value = 'Name' ).

    ro_entity_type->bind_structure( iv_structure_name = 'ZIPERNRVH' ).      "ASSUMPTION A2
  ENDMETHOD.


  METHOD create_mse_type.
    " Same type as the PO's v16 CREATE_MSE_TYPE (read in SE24 03/12/26)
    ro_entity_type = io_model->create_entity_type( iv_entity_type_name = 'ZI_MSE_VH'
                                                   iv_def_entity_set   = abap_false ).

    DATA(lo_sap_anno) = add_property( io_entity_type = ro_entity_type iv_name = 'MseCode'
                                      iv_field = 'MSECODE' iv_length = 2 iv_is_key = abap_true
                          )->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap' ).
    lo_sap_anno->add( iv_key = 'label' iv_value = 'For MSE' ).
    lo_sap_anno->add( iv_key = 'text'  iv_value = 'MseText' ).

    add_property( io_entity_type = ro_entity_type iv_name = 'MseText' iv_field = 'MSETEXT'
                  iv_length = 40
      )->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap'
      )->add( iv_key = 'label' iv_value = 'Description' ).

    ro_entity_type->bind_structure( iv_structure_name = 'ZIMSEVH' ).        "ASSUMPTION A2
  ENDMETHOD.


  METHOD add_property.
    ro_property = io_entity_type->create_property( iv_property_name  = iv_name
                                                   iv_abap_fieldname = iv_field ).
    IF iv_is_key = abap_true.
      ro_property->set_is_key( ).
    ENDIF.
    ro_property->set_type_edm_string( ).
    IF iv_length > 0.
      ro_property->set_maxlength( iv_length ).
    ENDIF.
    ro_property->set_creatable( abap_false ).
    ro_property->set_updatable( abap_false ).
    ro_property->set_filterable( abap_true ).
    ro_property->set_sortable( abap_true ).
    ro_property->set_nullable( abap_false ).
  ENDMETHOD.


  METHOD structure_exists.
    DATA lo_descr TYPE REF TO cl_abap_typedescr.
    cl_abap_typedescr=>describe_by_name( EXPORTING  p_name         = iv_structure
                                         RECEIVING  p_descr_ref    = lo_descr
                                         EXCEPTIONS type_not_found = 1
                                                    OTHERS         = 2 ).
    rv_exists = COND #( WHEN sy-subrc = 0 AND lo_descr IS BOUND THEN abap_true ELSE abap_false ).
  ENDMETHOD.


  METHOD set_vh_set_flags.
    io_entity_set->set_creatable( abap_false ).
    io_entity_set->set_updatable( abap_false ).
    io_entity_set->set_deletable( abap_false ).
    io_entity_set->set_pageable( abap_true ).
    io_entity_set->set_addressable( abap_true ).
    io_entity_set->set_subscribable( abap_false ).
    io_entity_set->set_has_ftxt_search( abap_false ).
    io_entity_set->set_filter_required( abap_false ).
  ENDMETHOD.


  METHOD annotate_value_list.
    " 1. sap:value-list on the contract property, with the API SAP's own
    "    DEFINE uses. FIXED_VALUES renders a dropdown, STANDARD the dialog.
    IF iv_dropdown = abap_true.
      io_ctr_property->set_value_list( /iwbep/if_mgw_odata_property=>gcs_value_list_type_property-fixed_values ).
    ELSE.
      io_ctr_property->set_value_list( /iwbep/if_mgw_odata_property=>gcs_value_list_type_property-standard ).
    ENDIF.

    " 2. Common.ValueList, the way SAP's own fields carry it (VOCAN API)
    DATA(lv_target) = |{ gc_ctr_entity_type }/{ iv_property }|.
    DATA(lo_ann_target) = io_vocan_model->create_annotations_target( lv_target ).
    lo_ann_target->set_namespace_qualifier( gc_schema_namespace ).

    DATA(lo_annotation) = lo_ann_target->create_annotation( |{ gc_common }.ValueList| ).
    DATA(lo_record) = lo_annotation->create_record( ).
    lo_record->create_property( 'Label' )->create_simple_value( )->set_string( iv_label ).
    lo_record->create_property( 'CollectionPath' )->create_simple_value( )->set_string( iv_vh_set ).
    lo_record->create_property( 'SearchSupported' )->create_simple_value( )->set_boolean( abap_false ).

    DATA(lo_parameters) = lo_record->create_property( 'Parameters' )->create_collection( ).

*BOC By SAP_ABAP on 03/12/26
    " Columns given (Contact / Indenting person, as the GUI F4): one
    " parameter per column in that order - the key is the in/out one,
    " every other column display only. IV_VH_TEXT is not used then.
    IF it_vh_columns IS NOT INITIAL.
      LOOP AT it_vh_columns INTO DATA(lv_vh_column).
        IF lv_vh_column = iv_vh_key.
          DATA(lo_col) = lo_parameters->create_record( |{ gc_common }.ValueListParameterInOut| ).
          lo_col->create_property( 'LocalDataProperty'
            )->create_simple_value( )->set_property_path( iv_property ).
        ELSE.
          lo_col = lo_parameters->create_record( |{ gc_common }.ValueListParameterDisplayOnly| ).
        ENDIF.
        lo_col->create_property( 'ValueListProperty'
          )->create_simple_value( )->set_string( lv_vh_column ).
      ENDLOOP.
    ELSE.
*EOC By SAP_ABAP on 03/12/26
    " In/out: contract field <-> key of the value help
    DATA(lo_param) = lo_parameters->create_record( |{ gc_common }.ValueListParameterInOut| ).
    lo_param->create_property( 'LocalDataProperty' )->create_simple_value( )->set_property_path( iv_property ).
    lo_param->create_property( 'ValueListProperty' )->create_simple_value( )->set_string( iv_vh_key ).

    " Display only: the description, where the value help has one
    IF iv_vh_text IS NOT INITIAL.
      lo_param = lo_parameters->create_record( |{ gc_common }.ValueListParameterDisplayOnly| ).
      lo_param->create_property( 'ValueListProperty' )->create_simple_value( )->set_string( iv_vh_text ).
    ENDIF.
*BOC By SAP_ABAP on 03/12/26
    ENDIF.
*EOC By SAP_ABAP on 03/12/26

    " 3. Text arrangement of the contract field: key and description
    "    together, key first, as in the GUI popup
    lo_ann_target->create_annotation( 'com.sap.vocabularies.UI.v1.TextArrangement'
      )->create_simple_value( )->set_enum_member_by_name(
        'com.sap.vocabularies.UI.v1.TextArrangementType/TextLast' ).
  ENDMETHOD.

ENDCLASS.
