*----------------------------------------------------------------------*
* Class      : ZCL_MM_SES_VH_DPC
* Title      : Rows of the value-help entity sets that ZCL_MM_SES_VH_MPC
*              adds to the model of MM_PUR_SES_MAINTAIN_SRV (Fiori app
*              Manage Service Entry Sheets, F2027)
* Author     : Arnav Johri (Diligent)      Created: 10.12.2026
* Project    : OVL - SES Fiori app, header fields Reference and Reason
*              for Deduction (request: Venkat, 04.12.2026)
* Package/TR : ZMM_OTH / OCDK920384
*----------------------------------------------------------------------*
* Two sets, same rows as the two F4 modules of ML81N (LMLSRI02):
*   ZVH_SESReason     F4_BKTXT - ZMM_IMS_PAYREF rows with RSN_FLG = 'X'
*   ZVH_SESReference  F4_XBLNR - IMS tracking numbers open for the
*                     purchase order (ZMM_IMS_STATUS + ZMM_IMS) and the
*                     ZMM_IMS_PAYREF rows with SES_FLG = 'X'
* Called from ZEI_MM_SES_VH_DPC, the enhancement at the START of
* GET_ENTITYSET in CL_MM_PUR_SES_MAINTAIN_DPC (the DPC_EXT of this
* service does not redefine GET_ENTITYSET, so the hook sits one level
* down, in the generated class).
*
* The value help of Reference passes the purchase order of the service
* entry sheet as a filter (ValueListParameterIn). Without a purchase
* order in the filter only the SES_FLG rows are returned.
* Rows are built in memory, then filtered, sorted and paged with the
* framework utilities - both lists are short.
*
* ASSUMPTION A1: a reason longer than 25 characters or a SES_FLG entry
*   longer than 30 would be cut - the custom fields are Text 25 / 30.
*   Longest entries on 10/12/26: 25 and 30 characters.
*----------------------------------------------------------------------*
CLASS zcl_mm_ses_vh_dpc DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES:
      "! Row of ZVH_SESReason
      BEGIN OF ty_reason,
        deductionreason TYPE c LENGTH 25,
      END OF ty_reason,
      tt_reason TYPE STANDARD TABLE OF ty_reason WITH DEFAULT KEY,

      "! Row of ZVH_SESReference - components = property names in upper case
      BEGIN OF ty_reference,
        reference        TYPE c LENGTH 30,
        purchaseorder    TYPE c LENGTH 10,
        invoicenumber    TYPE c LENGTH 100,
        invoicedate      TYPE c LENGTH 10,
        invoicevalue     TYPE c LENGTH 30,
        supplier         TYPE c LENGTH 10,
        imspurchaseorder TYPE c LENGTH 10,
        location         TYPE c LENGTH 6,
      END OF ty_reference,
      tt_reference TYPE STANDARD TABLE OF ty_reference WITH DEFAULT KEY.

    CONSTANTS:
      gc_set_reason    TYPE string VALUE 'ZVH_SESREASON',
      gc_set_reference TYPE string VALUE 'ZVH_SESREFERENCE'.

    "! Serve one value-help entity set. EV_SERVED = abap_false when the set
    "! name is none of ours (the caller then lets SAP's code run).
    CLASS-METHODS get_entityset
      IMPORTING
        iv_entity_set_name      TYPE csequence
        io_tech_request_context TYPE REF TO /iwbep/if_mgw_req_entityset
        it_order                TYPE /iwbep/t_mgw_sorting_order
        is_paging               TYPE /iwbep/s_mgw_paging
      EXPORTING
        er_entityset            TYPE REF TO data
        ev_count                TYPE i                    "rows before paging ($inlinecount)
        ev_served               TYPE abap_bool.

    "! Reasons for deduction, as ML81N F4_BKTXT
    CLASS-METHODS get_reasons
      RETURNING
        VALUE(rt_reason) TYPE tt_reason.

    "! References allowed for one purchase order, as ML81N F4_XBLNR
    CLASS-METHODS get_references
      IMPORTING
        iv_purchaseorder    TYPE ebeln
      RETURNING
        VALUE(rt_reference) TYPE tt_reference.
ENDCLASS.


CLASS zcl_mm_ses_vh_dpc IMPLEMENTATION.

  METHOD get_entityset.
    DATA lt_filter    TYPE /iwbep/t_mgw_select_option.
    DATA lt_reference TYPE tt_reference.
    DATA lv_set       TYPE string.
    DATA lv_po        TYPE ebeln.
    FIELD-SYMBOLS <lt_rows> TYPE STANDARD TABLE.

    CLEAR: er_entityset, ev_count, ev_served.

    lv_set = to_upper( iv_entity_set_name ).
    IF lv_set <> gc_set_reason AND lv_set <> gc_set_reference.
      RETURN.                                     "not ours
    ENDIF.
    ev_served = abap_true.

    " $filter as select options (ABAP names). A filter the framework cannot
    " express that way arrives empty: the list is then not narrowed.
    IF io_tech_request_context IS BOUND.
      TRY.
          lt_filter = io_tech_request_context->get_filter( )->get_filter_select_options( ).
        CATCH cx_root.
          CLEAR lt_filter.
      ENDTRY.
    ENDIF.

    IF lv_set = gc_set_reason.
      CREATE DATA er_entityset TYPE tt_reason.
      ASSIGN er_entityset->* TO <lt_rows>.
      <lt_rows> = get_reasons( ).
    ELSE.
      " purchase order of the service entry sheet, handed over by the app
      LOOP AT lt_filter INTO DATA(ls_filter) WHERE property = 'PURCHASEORDER'.
        LOOP AT ls_filter-select_options INTO DATA(ls_option) WHERE sign = 'I' AND option = 'EQ'.
          lv_po = ls_option-low.
          EXIT.
        ENDLOOP.
      ENDLOOP.

      lt_reference = get_references( lv_po ).
      " every row carries the order it was read for, so the app's own
      " filter on PurchaseOrder keeps the rows that are not order-bound
      LOOP AT lt_reference ASSIGNING FIELD-SYMBOL(<ls_reference>).
        <ls_reference>-purchaseorder = lv_po.
      ENDLOOP.

      CREATE DATA er_entityset TYPE tt_reference.
      ASSIGN er_entityset->* TO <lt_rows>.
      <lt_rows> = lt_reference.
    ENDIF.

    TRY.
        /iwbep/cl_mgw_data_util=>filtering( EXPORTING it_select_options = lt_filter
                                            CHANGING  ct_data           = <lt_rows> ).
      CATCH cx_root.
        " Deliberate: an unusable filter must not empty the value help
        ev_served = abap_true.
    ENDTRY.

    TRY.
        /iwbep/cl_mgw_data_util=>orderby( EXPORTING it_order = it_order
                                          CHANGING  ct_data  = <lt_rows> ).
      CATCH cx_root.
        " Deliberate: an unknown sort column leaves the default order
        ev_served = abap_true.
    ENDTRY.

    ev_count = lines( <lt_rows> ).

    /iwbep/cl_mgw_data_util=>paging( EXPORTING is_paging = is_paging
                                     CHANGING  ct_data   = <lt_rows> ).
  ENDMETHOD.


  METHOD get_reasons.
    DATA ls_reason TYPE ty_reason.

    SELECT trackno
      FROM zmm_ims_payref
      WHERE rsn_flg = 'X'
      ORDER BY srno
      INTO TABLE @DATA(lt_payref).

    LOOP AT lt_payref INTO DATA(ls_payref).
      ls_reason-deductionreason = ls_payref-trackno.              "ASSUMPTION A1
      APPEND ls_reason TO rt_reason.
    ENDLOOP.
  ENDMETHOD.


  METHOD get_references.
    TYPES:
      BEGIN OF ty_doc,
        ebeln TYPE ebeln,
      END OF ty_doc.
    DATA lt_doc   TYPE STANDARD TABLE OF ty_doc WITH DEFAULT KEY.
    DATA ls_doc   TYPE ty_doc.
    DATA lt_track TYPE tt_reference.
    DATA ls_row   TYPE ty_reference.
    DATA lv_waers TYPE waers.

    " 1. Entries that do not depend on the order (ZMM_IMS_PAYREF, SES_FLG)
    SELECT trackno
      FROM zmm_ims_payref
      WHERE ses_flg = 'X'
      ORDER BY srno
      INTO TABLE @DATA(lt_payref).

    LOOP AT lt_payref INTO DATA(ls_payref).
      CLEAR ls_row.
      ls_row-reference = ls_payref-trackno.                       "ASSUMPTION A1
      APPEND ls_row TO rt_reference.
    ENDLOOP.

    IF iv_purchaseorder IS INITIAL.
      RETURN.
    ENDIF.

    " 2. Purchasing documents whose tracking numbers count for this order.
    "    Release order (506...): its contract and every release order of
    "    that contract, as in ML81N.
    IF iv_purchaseorder(3) = '506'.
      SELECT konnr
        FROM ekab
        WHERE ebeln = @iv_purchaseorder
        INTO TABLE @DATA(lt_contract).

      IF lt_contract IS NOT INITIAL.
        SELECT ebeln
          FROM ekab
          FOR ALL ENTRIES IN @lt_contract
          WHERE konnr = @lt_contract-konnr
          INTO TABLE @DATA(lt_release).
      ENDIF.

      LOOP AT lt_contract INTO DATA(ls_contract).
        ls_doc-ebeln = ls_contract-konnr.
        APPEND ls_doc TO lt_doc.
      ENDLOOP.
      LOOP AT lt_release INTO DATA(ls_release).
        ls_doc-ebeln = ls_release-ebeln.
        APPEND ls_doc TO lt_doc.
      ENDLOOP.
    ELSE.
      ls_doc-ebeln = iv_purchaseorder.
      APPEND ls_doc TO lt_doc.
    ENDIF.

    SORT lt_doc BY ebeln.
    DELETE ADJACENT DUPLICATES FROM lt_doc COMPARING ebeln.
    IF lt_doc IS INITIAL.
      RETURN.
    ENDIF.

    " 3. Tracking numbers that are open for service entry
    SELECT trackno, ebeln, invoiceval, waers
      FROM zmm_ims_status
      FOR ALL ENTRIES IN @lt_doc
      WHERE tracktyp  IN ('M','S')
        AND ebeln     = @lt_doc-ebeln
        AND mbls_stat IN ('R','Y')
        AND mbls_asn  NOT IN ('A','D')
      INTO TABLE @DATA(lt_status).
    IF lt_status IS INITIAL.
      RETURN.
    ENDIF.

    SELECT trackno, lifnr, ebeln, invoiceno, invoicedt, reqloc, waers
      FROM zmm_ims
      FOR ALL ENTRIES IN @lt_status
      WHERE trackno = @lt_status-trackno
      INTO TABLE @DATA(lt_ims).

    SORT lt_status BY trackno.

    LOOP AT lt_ims INTO DATA(ls_ims).
      CLEAR ls_row.
      ls_row-reference        = ls_ims-trackno.
      ls_row-invoicenumber    = ls_ims-invoiceno.
      ls_row-supplier         = |{ ls_ims-lifnr ALPHA = OUT }|.
      ls_row-imspurchaseorder = ls_ims-ebeln.
      ls_row-location         = ls_ims-reqloc.
      IF ls_ims-invoicedt IS NOT INITIAL.
        ls_row-invoicedate = |{ ls_ims-invoicedt DATE = USER }|.
      ENDIF.

      READ TABLE lt_status INTO DATA(ls_status)
           WITH KEY trackno = ls_ims-trackno BINARY SEARCH.
      IF sy-subrc = 0.
        lv_waers = ls_ims-waers.
        IF lv_waers IS INITIAL.
          lv_waers = ls_status-waers.
        ENDIF.
        ls_row-invoicevalue = |{ ls_status-invoiceval CURRENCY = lv_waers } { lv_waers }|.
      ENDIF.

      APPEND ls_row TO lt_track.
    ENDLOOP.

    " one row per tracking number: it is the key of the value help
    SORT lt_track BY reference.
    DELETE ADJACENT DUPLICATES FROM lt_track COMPARING reference.

    APPEND LINES OF lt_track TO rt_reference.
  ENDMETHOD.

ENDCLASS.
