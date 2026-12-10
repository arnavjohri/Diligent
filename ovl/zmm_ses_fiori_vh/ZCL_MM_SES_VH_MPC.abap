*----------------------------------------------------------------------*
* Class      : ZCL_MM_SES_VH_MPC
* Title      : Value-help entity sets + Common.ValueList annotations for
*              the custom header fields of the service entry sheet,
*              added at runtime to the model of MM_PUR_SES_MAINTAIN_SRV
*              (Manage Service Entry Sheets, F2027, entity
*              C_ServiceEntrySheetWD)
* Author     : Arnav Johri (Diligent)      Created: 10.12.2026
* Project    : OVL - SES Fiori app, header fields Reference and Reason
*              for Deduction (request: Venkat, 04.12.2026)
* Package/TR : ZMM_OTH / OCDK920384
*----------------------------------------------------------------------*
* Same route as the PO and the contract (ZCL_MM_PO_VH_MPC,
* ZCL_MM_PC_VH_MPC): the app runs on SAP's generated SEGW project, whose
* entity sets are fixed at generation. This class adds two sets and the
* annotations after SAP's DEFINE has built the model. Called from one
* implicit enhancement at the END of DEFINE of
* CL_MM_PUR_SES_MAINTAIN_MPC_EXT (ZEI_MM_SES_VH_MPC - the switch):
*
*   zcl_mm_ses_vh_mpc=>add_value_helps( io_model       = model
*                                       io_vocan_model = vocab_anno_model ).
*
* Fields (Custom Fields app, context MMPUR_SES_HEADER, 10/12/26):
*   ZZ1_DeductionReason_MDH  Reason for Deduction  dropdown
*        set ZVH_SESReason    - ZMM_IMS_PAYREF, RSN_FLG (ML81N F4_BKTXT)
*   ZZ1_SESReference_MDH     Reference             F4 dialog, filtered by
*        set ZVH_SESReference   the purchase order of the entry sheet -
*        IMS tracking numbers + ZMM_IMS_PAYREF SES_FLG (ML81N F4_XBLNR)
* Rows: ZCL_MM_SES_VH_DPC, called from ZEI_MM_SES_VH_DPC. The entity
* types are bound to the row types of that class, so no DDIC structure
* and no CDS view is needed.
*
* Nothing here can break the SES service: every block is inside TRY; a
* failing field is skipped and named in GV_LAST_ERROR (debugger).
*
* Read from $metadata on 10/12/26 (OCD 500): header type
*   C_ServiceEntrySheetWDType, properties ZZ1_DeductionReason_MDH (25),
*   ZZ1_SESReference_MDH (30), PurchaseOrder (10); schema namespace
*   MM_PUR_SES_MAINTAIN_SRV.
*----------------------------------------------------------------------*
CLASS zcl_mm_ses_vh_mpc DEFINITION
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
      gc_ses_entity_type  TYPE string VALUE 'C_ServiceEntrySheetWDType',   "VOCAN target
      gc_common           TYPE string VALUE 'com.sap.vocabularies.Common.v1',
      gc_schema_namespace TYPE string VALUE 'MM_PUR_SES_MAINTAIN_SRV',
      gc_reason_struct    TYPE string VALUE 'ZCL_MM_SES_VH_DPC=>TY_REASON',
      gc_reference_struct TYPE string VALUE 'ZCL_MM_SES_VH_DPC=>TY_REFERENCE'.

    "! Entity type of ZVH_SESReason (reasons for deduction)
    CLASS-METHODS create_reason_type
      IMPORTING
        io_model              TYPE REF TO /iwbep/if_mgw_odata_model
      RETURNING
        VALUE(ro_entity_type) TYPE REF TO /iwbep/if_mgw_odata_entity_typ
      RAISING
        /iwbep/cx_mgw_med_exception.

    "! Entity type of ZVH_SESReference (IMS tracking numbers of the order)
    CLASS-METHODS create_reference_type
      IMPORTING
        io_model              TYPE REF TO /iwbep/if_mgw_odata_model
      RETURNING
        VALUE(ro_entity_type) TYPE REF TO /iwbep/if_mgw_odata_entity_typ
      RAISING
        /iwbep/cx_mgw_med_exception.

    "! One property of a value-help type: string, read-only, filterable
    CLASS-METHODS add_property
      IMPORTING
        io_entity_type     TYPE REF TO /iwbep/if_mgw_odata_entity_typ
        iv_name            TYPE ty_name40
        iv_field           TYPE ty_field30
        iv_length          TYPE i
        iv_is_key          TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(ro_property) TYPE REF TO /iwbep/if_mgw_odata_property
      RAISING
        /iwbep/cx_mgw_med_exception.

    "! abap_true when the row type exists - checked BEFORE an entity type
    "! is created on it: a type bound to a missing structure dumps every
    "! request of the service (PO, 22/10/26)
    CLASS-METHODS structure_exists
      IMPORTING
        iv_structure     TYPE string
      RETURNING
        VALUE(rv_exists) TYPE abap_bool.

    "! Flags shared by every value-help entity set
    CLASS-METHODS set_vh_set_flags
      IMPORTING
        io_entity_set TYPE REF TO /iwbep/if_mgw_odata_entity_set
      RAISING
        /iwbep/cx_mgw_med_exception.

    "! Common.ValueList + value-list kind on one property of
    "! C_ServiceEntrySheetWDType
    CLASS-METHODS annotate_value_list
      IMPORTING
        io_vocan_model  TYPE REF TO /iwbep/if_mgw_vocan_model
        io_ses_property TYPE REF TO /iwbep/if_mgw_odata_property
        iv_property     TYPE string        "header property, e.g. ZZ1_SESReference_MDH
        iv_label        TYPE string        "title of the value help
        iv_vh_set       TYPE string        "entity set that serves it
        iv_vh_key       TYPE string        "key property of that set (in/out)
        iv_dropdown     TYPE abap_bool DEFAULT abap_false   "dropdown instead of dialog
        iv_in_property  TYPE string OPTIONAL   "header property handed to the set as filter;
                                               "the set has a property of the same name
        it_vh_columns   TYPE string_table OPTIONAL   "further dialog columns, display only
      RAISING
        /iwbep/cx_mgw_med_exception.
ENDCLASS.


CLASS zcl_mm_ses_vh_mpc IMPLEMENTATION.

  METHOD add_value_helps.
    DATA lo_vh_type    TYPE REF TO /iwbep/if_mgw_odata_entity_typ.
    DATA lo_entity_set TYPE REF TO /iwbep/if_mgw_odata_entity_set.
    DATA lt_columns    TYPE string_table.

    CLEAR gv_last_error.
    IF io_model IS NOT BOUND OR io_vocan_model IS NOT BOUND.
      gv_last_error = 'Model references not bound'.
      RETURN.
    ENDIF.

    " 0. The SES header entity type - without it nothing to annotate
    TRY.
        DATA(lo_ses_type) = io_model->get_entity_type( 'C_ServiceEntrySheetWDType' ).
      CATCH cx_root INTO DATA(lx_setup).
        " Deliberate: the SES service must come up even if the value helps
        " cannot be added. The missing sets in $metadata are the signal.
        gv_last_error = lx_setup->get_text( ).
        RETURN.
    ENDTRY.

    " 1. Reason for Deduction - ZMM_IMS_PAYREF (RSN_FLG), dropdown
    IF structure_exists( gc_reason_struct ) = abap_false.
      gv_last_error = |{ gv_last_error }Reason: { gc_reason_struct } not active; |.
    ELSE.
      TRY.
          lo_vh_type = create_reason_type( io_model ).
          lo_entity_set = lo_vh_type->create_entity_set( 'ZVH_SESReason' ).
          set_vh_set_flags( lo_entity_set ).
          annotate_value_list( io_vocan_model  = io_vocan_model
                               io_ses_property = lo_ses_type->get_property( 'ZZ1_DeductionReason_MDH' )
                               iv_property     = 'ZZ1_DeductionReason_MDH'
                               iv_label        = 'Reason for Deduction'
                               iv_vh_set       = 'ZVH_SESReason'
                               iv_vh_key       = 'DeductionReason'
                               iv_dropdown     = abap_true ).
        CATCH cx_root INTO DATA(lx_reason).
          gv_last_error = |{ gv_last_error }Reason: { lx_reason->get_text( ) }; |.
      ENDTRY.
    ENDIF.

    " 2. Reference - IMS tracking numbers of the purchase order plus the
    "    ZMM_IMS_PAYREF entries (SES_FLG); dialog with the columns of the
    "    ML81N F4, the purchase order of the entry sheet as filter
    IF structure_exists( gc_reference_struct ) = abap_false.
      gv_last_error = |{ gv_last_error }Reference: { gc_reference_struct } not active; |.
    ELSE.
      TRY.
          lo_vh_type = create_reference_type( io_model ).
          lo_entity_set = lo_vh_type->create_entity_set( 'ZVH_SESReference' ).
          set_vh_set_flags( lo_entity_set ).

          APPEND 'InvoiceNumber'    TO lt_columns.
          APPEND 'InvoiceDate'      TO lt_columns.
          APPEND 'InvoiceValue'     TO lt_columns.
          APPEND 'Supplier'         TO lt_columns.
          APPEND 'IMSPurchaseOrder' TO lt_columns.
          APPEND 'Location'         TO lt_columns.
          annotate_value_list( io_vocan_model  = io_vocan_model
                               io_ses_property = lo_ses_type->get_property( 'ZZ1_SESReference_MDH' )
                               iv_property     = 'ZZ1_SESReference_MDH'
                               iv_label        = 'Reference (IMS Tracking Number)'
                               iv_vh_set       = 'ZVH_SESReference'
                               iv_vh_key       = 'Reference'
                               iv_in_property  = 'PurchaseOrder'
                               it_vh_columns   = lt_columns ).
        CATCH cx_root INTO DATA(lx_reference).
          gv_last_error = |{ gv_last_error }Reference: { lx_reference->get_text( ) }; |.
      ENDTRY.
    ENDIF.
  ENDMETHOD.


  METHOD create_reason_type.
    ro_entity_type = io_model->create_entity_type( iv_entity_type_name = 'ZVH_SESReasonType'
                                                   iv_def_entity_set   = abap_false ).

    add_property( io_entity_type = ro_entity_type iv_name = 'DeductionReason'
                  iv_field = 'DEDUCTIONREASON' iv_length = 25 iv_is_key = abap_true
      )->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap'
      )->add( iv_key = 'label' iv_value = 'Reason for Deduction' ).

    ro_entity_type->bind_structure( iv_structure_name = gc_reason_struct ).
  ENDMETHOD.


  METHOD create_reference_type.
    ro_entity_type = io_model->create_entity_type( iv_entity_type_name = 'ZVH_SESReferenceType'
                                                   iv_def_entity_set   = abap_false ).

    add_property( io_entity_type = ro_entity_type iv_name = 'Reference'
                  iv_field = 'REFERENCE' iv_length = 30 iv_is_key = abap_true
      )->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap'
      )->add( iv_key = 'label' iv_value = 'Reference' ).

    add_property( io_entity_type = ro_entity_type iv_name = 'PurchaseOrder'
                  iv_field = 'PURCHASEORDER' iv_length = 10 iv_is_key = abap_true
      )->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap'
      )->add( iv_key = 'label' iv_value = 'Purchase Order' ).

    add_property( io_entity_type = ro_entity_type iv_name = 'InvoiceNumber'
                  iv_field = 'INVOICENUMBER' iv_length = 100
      )->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap'
      )->add( iv_key = 'label' iv_value = 'Invoice Number' ).

    add_property( io_entity_type = ro_entity_type iv_name = 'InvoiceDate'
                  iv_field = 'INVOICEDATE' iv_length = 10
      )->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap'
      )->add( iv_key = 'label' iv_value = 'Invoice Date' ).

    add_property( io_entity_type = ro_entity_type iv_name = 'InvoiceValue'
                  iv_field = 'INVOICEVALUE' iv_length = 30
      )->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap'
      )->add( iv_key = 'label' iv_value = 'Invoice Value' ).

    add_property( io_entity_type = ro_entity_type iv_name = 'Supplier'
                  iv_field = 'SUPPLIER' iv_length = 10
      )->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap'
      )->add( iv_key = 'label' iv_value = 'Vendor' ).

    add_property( io_entity_type = ro_entity_type iv_name = 'IMSPurchaseOrder'
                  iv_field = 'IMSPURCHASEORDER' iv_length = 10
      )->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap'
      )->add( iv_key = 'label' iv_value = 'Purchasing Document (IMS)' ).

    add_property( io_entity_type = ro_entity_type iv_name = 'Location'
                  iv_field = 'LOCATION' iv_length = 6
      )->/iwbep/if_mgw_odata_annotatabl~create_annotation( 'sap'
      )->add( iv_key = 'label' iv_value = 'Location' ).

    ro_entity_type->bind_structure( iv_structure_name = gc_reference_struct ).
  ENDMETHOD.


  METHOD add_property.
    ro_property = io_entity_type->create_property( iv_property_name  = iv_name
                                                   iv_abap_fieldname = iv_field ).
    IF iv_is_key = abap_true.
      ro_property->set_is_key( ).
    ENDIF.
    ro_property->set_type_edm_string( ).
    ro_property->set_maxlength( iv_length ).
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
    " 1. sap:value-list on the header property, with the API SAP's own
    "    DEFINE uses. FIXED_VALUES renders a dropdown, STANDARD the dialog.
    IF iv_dropdown = abap_true.
      io_ses_property->set_value_list( /iwbep/if_mgw_odata_property=>gcs_value_list_type_property-fixed_values ).
    ELSE.
      io_ses_property->set_value_list( /iwbep/if_mgw_odata_property=>gcs_value_list_type_property-standard ).
    ENDIF.

    " 2. Common.ValueList, the way SAP's own fields carry it (VOCAN API)
    DATA(lv_target) = |{ gc_ses_entity_type }/{ iv_property }|.
    DATA(lo_ann_target) = io_vocan_model->create_annotations_target( lv_target ).
    lo_ann_target->set_namespace_qualifier( gc_schema_namespace ).

    DATA(lo_annotation) = lo_ann_target->create_annotation( |{ gc_common }.ValueList| ).
    DATA(lo_record) = lo_annotation->create_record( ).
    lo_record->create_property( 'Label' )->create_simple_value( )->set_string( iv_label ).
    lo_record->create_property( 'CollectionPath' )->create_simple_value( )->set_string( iv_vh_set ).
    lo_record->create_property( 'SearchSupported' )->create_simple_value( )->set_boolean( abap_false ).

    DATA(lo_parameters) = lo_record->create_property( 'Parameters' )->create_collection( ).

    " In/out: header field <-> key of the value help
    DATA(lo_param) = lo_parameters->create_record( |{ gc_common }.ValueListParameterInOut| ).
    lo_param->create_property( 'LocalDataProperty' )->create_simple_value( )->set_property_path( iv_property ).
    lo_param->create_property( 'ValueListProperty' )->create_simple_value( )->set_string( iv_vh_key ).

    " In: a header value the value help is filtered by (purchase order)
    IF iv_in_property IS NOT INITIAL.
      lo_param = lo_parameters->create_record( |{ gc_common }.ValueListParameterIn| ).
      lo_param->create_property( 'LocalDataProperty'
        )->create_simple_value( )->set_property_path( iv_in_property ).
      lo_param->create_property( 'ValueListProperty' )->create_simple_value( )->set_string( iv_in_property ).
    ENDIF.

    " Display only: the further columns of the dialog, in the given order
    LOOP AT it_vh_columns INTO DATA(lv_vh_column).
      lo_param = lo_parameters->create_record( |{ gc_common }.ValueListParameterDisplayOnly| ).
      lo_param->create_property( 'ValueListProperty' )->create_simple_value( )->set_string( lv_vh_column ).
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
