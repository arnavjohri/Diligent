*&---------------------------------------------------------------------*
*& Report         : ZGR_MCR_ACDOCA_READ
*& Title          : Group Reporting - matrix cube with ACDOCA Z1: read
*& Project        : OVL                          Module: FI-CS (Group Reporting)
*& Related FS     : None - request in chat, 25.11.2026
*&                  (repo: ovl/zgr_mcr_acdoca/NOTES.md)
*& Author         : Arnav Johri                  Date: 30.11.2026
*& Transport      : <TR>
*&---------------------------------------------------------------------*
*& DESCRIPTION
*&   Reads ZI_GR_MCR_ACDOCA_FSITEM - the matrix cube with ACDOCA ledger
*&   Z1 HSL / KSL, summed per unit / FS item / period over the reported
*&   data and the opening balance (GR balance carryforward) - for one
*&   ledger, dimension, version, fiscal year, period mode and
*&   consolidation group, a period range and optional units and FS
*&   items. One row per unit / FS item / period:
*&     ACDOCU amount in local currency (cons unit currency, HSL)
*&     ACDOCU amount in group currency (KSL)
*&     ACDOCA HSL (company code currency) and KSL (global currency)
*&   and compares each ACDOCU amount with the ACDOCA amount in the SAME
*&   currency (OVL: local USD = ACDOCA KSL; group INR = ACDOCA HSL).
*&   Period 000 = opening balance. Every filter HANA pushes into the
*&   ACDOCU key is obligatory - the unfiltered cube dumps (HANA statement
*&   memory, 06.11 and 30.11.2026). Period mode and group are single
*&   values: the standard cube repeats every line per PER / YTD and per
*&   consolidation group.
*&
*& CHANGE HISTORY
*&   30.11.2026  Arnav Johri  <TR>  Initial development
*&   30.11.2026  Arnav Johri  <TR>  ACDOCU group currency (KSL) added
*&                                  with its own comparison
*&   30.11.2026  Arnav Johri  <TR>  Opening balance (period 000) shown
*&   30.11.2026  Arnav Johri  <TR>  Reads ZI_GR_MCR_ACDOCA_FSITEM: one
*&                                  row per unit / FS item / period, no
*&                                  G/L account, posting level or
*&                                  document type split
*&---------------------------------------------------------------------*
REPORT zgr_mcr_acdoca_read.

*----------------------------------------------------------------------*
* Types and data
*----------------------------------------------------------------------*
TYPES: BEGIN OF ty_result,
         consolidationunit         TYPE zi_gr_mcr_acdoca_fsitem-consolidationunit,
         financialstatementitem    TYPE zi_gr_mcr_acdoca_fsitem-financialstatementitem,
         fiscalyearperiod          TYPE zi_gr_mcr_acdoca_fsitem-fiscalyearperiod,
         fiscalperiod              TYPE zi_gr_mcr_acdoca_fsitem-fiscalperiod,
         linetype                  TYPE c LENGTH 20,
         localcurrency             TYPE zi_gr_mcr_acdoca_fsitem-localcurrency,
         amountinlocalcurrency     TYPE zi_gr_mcr_acdoca_fsitem-amountinlocalcurrency,
         groupcurrency             TYPE zi_gr_mcr_acdoca_fsitem-groupcurrency,
         amountingroupcurrency     TYPE zi_gr_mcr_acdoca_fsitem-amountingroupcurrency,
         acdocacompanycodecurrency TYPE zi_gr_mcr_acdoca_fsitem-acdocacompanycodecurrency,
         acdocaamountincocodecrcy  TYPE zi_gr_mcr_acdoca_fsitem-acdocaamountincocodecrcy,
         acdocaglobalcurrency      TYPE zi_gr_mcr_acdoca_fsitem-acdocaglobalcurrency,
         acdocaamountinglobalcrcy  TYPE zi_gr_mcr_acdoca_fsitem-acdocaamountinglobalcrcy,
         " ACDOCU local currency vs ACDOCA in the same currency
         acdocaamountinlc          TYPE zi_gr_mcr_acdoca_fsitem-amountinlocalcurrency,
         difference                TYPE zi_gr_mcr_acdoca_fsitem-amountinlocalcurrency,
         ties                      TYPE abap_bool,
         status                    TYPE c LENGTH 20,
         " ACDOCU group currency vs ACDOCA in the same currency
         acdocaamountingc          TYPE zi_gr_mcr_acdoca_fsitem-amountingroupcurrency,
         differencegc              TYPE zi_gr_mcr_acdoca_fsitem-amountingroupcurrency,
         tiesgc                    TYPE abap_bool,
         statusgc                  TYPE c LENGTH 20,
       END OF ty_result,
       ty_t_result TYPE STANDARD TABLE OF ty_result WITH DEFAULT KEY.

DATA: gt_result TYPE ty_t_result,
      gv_poper  TYPE zi_gr_mcr_acdoca_fsitem-fiscalperiod,
      gv_bunit  TYPE zi_gr_mcr_acdoca_fsitem-consolidationunit,
      gv_ritem  TYPE zi_gr_mcr_acdoca_fsitem-financialstatementitem.
" GV_TT1 / GV_TT2 (block titles) are declared by SELECTION-SCREEN ...
" WITH FRAME TITLE itself on this release - a DATA for them fails.

*----------------------------------------------------------------------*
* Selection screen
*----------------------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE gv_tt1.
PARAMETERS: p_rldnr TYPE zi_gr_mcr_acdoca_fsitem-consolidationledger    OBLIGATORY,
            p_dimen TYPE zi_gr_mcr_acdoca_fsitem-consolidationdimension OBLIGATORY,
            p_rvers TYPE zi_gr_mcr_acdoca_fsitem-consolidationversion   OBLIGATORY,
            p_ryear TYPE zi_gr_mcr_acdoca_fsitem-fiscalyear             OBLIGATORY,
            p_pmode TYPE zi_gr_mcr_acdoca_fsitem-periodmode             OBLIGATORY,
            p_congr TYPE zi_gr_mcr_acdoca_fsitem-consolidationgroup.
SELECT-OPTIONS: s_poper FOR gv_poper OBLIGATORY,
                s_bunit FOR gv_bunit,
                s_ritem FOR gv_ritem.
SELECTION-SCREEN END OF BLOCK b1.

SELECTION-SCREEN BEGIN OF BLOCK b2 WITH FRAME TITLE gv_tt2.
PARAMETERS: p_cuhry TYPE fincs_hryid_consunit,
            p_pchry TYPE fincs_hryid_profitcenter,
            p_sghry TYPE fincs_hryid_segment,
            p_keydt TYPE vdm_v_key_date.
SELECTION-SCREEN END OF BLOCK b2.

*----------------------------------------------------------------------*
* Events
*----------------------------------------------------------------------*
INITIALIZATION.
  gv_tt1  = 'Selection'.
  gv_tt2  = 'Cube parameters ($ = no hierarchy)'.
  p_rldnr = '1G'.
  p_dimen = 'Y1'.
  p_rvers = 'A10'.
  p_pmode = 'PER'.
  p_cuhry = '$'.
  p_pchry = '$'.
  p_sghry = '$'.
  p_keydt = sy-datum.

AT SELECTION-SCREEN.
  IF p_cuhry IS INITIAL OR p_pchry IS INITIAL OR p_sghry IS INITIAL.
    MESSAGE 'Enter $ in the hierarchy fields when no hierarchy is to be used' TYPE 'E'.
  ENDIF.
  IF p_keydt IS INITIAL.
    MESSAGE 'Enter a key date' TYPE 'E'.
  ENDIF.

START-OF-SELECTION.
  PERFORM fetch_data.
  IF gt_result IS INITIAL.
    MESSAGE 'No data found for the given selection' TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.
  PERFORM compare.

END-OF-SELECTION.
  IF gt_result IS NOT INITIAL.
    PERFORM display_alv.
  ENDIF.

*&---------------------------------------------------------------------*
*& Form fetch_data
*&---------------------------------------------------------------------*
*  The view is already one row per unit / FS item / period (reported
*  data + opening balance summed, no posting level or document type);
*  with ledger, dimension, version, year, period mode and group fixed
*  there is one row per unit / FS item / period / currency pair.
*----------------------------------------------------------------------*
FORM fetch_data.
  CLEAR gt_result.

  SELECT consolidationunit,
         financialstatementitem,
         fiscalyearperiod,
         fiscalperiod,
         localcurrency,
         amountinlocalcurrency,
         groupcurrency,
         amountingroupcurrency,
         acdocacompanycodecurrency,
         acdocaamountincocodecrcy,
         acdocaglobalcurrency,
         acdocaamountinglobalcrcy
    FROM zi_gr_mcr_acdoca_fsitem( p_consolidationunithierarchy = @p_cuhry,
                                  p_consolidationprftctrhier   = @p_pchry,
                                  p_consolidationsegmenthier   = @p_sghry,
                                  p_keydate                    = @p_keydt )
    WHERE consolidationledger     = @p_rldnr
      AND consolidationdimension  = @p_dimen
      AND consolidationversion    = @p_rvers
      AND fiscalyear              = @p_ryear
      AND fiscalperiod           IN @s_poper
      AND periodmode              = @p_pmode
      AND consolidationgroup      = @p_congr
      AND consolidationunit      IN @s_bunit
      AND financialstatementitem IN @s_ritem
    ORDER BY consolidationunit,
             financialstatementitem,
             fiscalyearperiod
    INTO CORRESPONDING FIELDS OF TABLE @gt_result.

  LOOP AT gt_result ASSIGNING FIELD-SYMBOL(<ls_result>).
    IF <ls_result>-fiscalperiod = '000'.
      <ls_result>-linetype = 'Opening balance'.
    ELSEIF p_pmode = 'YTD'.
      <ls_result>-linetype = 'Cumulative (YTD)'.
    ELSE.
      <ls_result>-linetype = 'Reported data'.
    ENDIF.
  ENDLOOP.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form compare
*&---------------------------------------------------------------------*
*  Two comparisons per row, each with the ACDOCA amount in the SAME
*  currency - HSL when that currency is the company code currency, KSL
*  when it is the global currency:
*    1. ACDOCU local currency (cons unit currency; OVL USD -> ACDOCA KSL)
*    2. ACDOCU group currency (OVL INR -> ACDOCA HSL)
*----------------------------------------------------------------------*
FORM compare.
  LOOP AT gt_result ASSIGNING FIELD-SYMBOL(<ls_result>).
    IF <ls_result>-acdocacompanycodecurrency IS INITIAL
   AND <ls_result>-acdocaglobalcurrency      IS INITIAL.
      <ls_result>-status   = 'No ACDOCA amount'.
      <ls_result>-statusgc = 'No ACDOCA amount'.
      CONTINUE.
    ENDIF.

    " 1. Local currency
    IF <ls_result>-localcurrency = <ls_result>-acdocacompanycodecurrency.
      <ls_result>-acdocaamountinlc = <ls_result>-acdocaamountincocodecrcy.
    ELSEIF <ls_result>-localcurrency = <ls_result>-acdocaglobalcurrency.
      <ls_result>-acdocaamountinlc = <ls_result>-acdocaamountinglobalcrcy.
    ELSE.
      <ls_result>-status = 'No currency match'.
    ENDIF.
    IF <ls_result>-status IS INITIAL.
      <ls_result>-difference = <ls_result>-amountinlocalcurrency
                             - <ls_result>-acdocaamountinlc.
      IF <ls_result>-difference = 0.
        <ls_result>-ties   = abap_true.
        <ls_result>-status = 'Ties'.
      ELSE.
        <ls_result>-status = 'Differs'.
      ENDIF.
    ENDIF.

    " 2. Group currency
    IF <ls_result>-groupcurrency = <ls_result>-acdocacompanycodecurrency.
      <ls_result>-acdocaamountingc = <ls_result>-acdocaamountincocodecrcy.
    ELSEIF <ls_result>-groupcurrency = <ls_result>-acdocaglobalcurrency.
      <ls_result>-acdocaamountingc = <ls_result>-acdocaamountinglobalcrcy.
    ELSE.
      <ls_result>-statusgc = 'No currency match'.
    ENDIF.
    IF <ls_result>-statusgc IS INITIAL.
      <ls_result>-differencegc = <ls_result>-amountingroupcurrency
                               - <ls_result>-acdocaamountingc.
      IF <ls_result>-differencegc = 0.
        <ls_result>-tiesgc   = abap_true.
        <ls_result>-statusgc = 'Ties'.
      ELSE.
        <ls_result>-statusgc = 'Differs'.
      ENDIF.
    ENDIF.
  ENDLOOP.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form display_alv
*&---------------------------------------------------------------------*
FORM display_alv.
  DATA: lo_alv     TYPE REF TO cl_salv_table,
        lo_columns TYPE REF TO cl_salv_columns_table,
        lo_column  TYPE REF TO cl_salv_column_table,
        lv_title   TYPE lvc_title,
        lv_msg     TYPE string.

  TRY.
      cl_salv_table=>factory( IMPORTING r_salv_table = lo_alv
                              CHANGING  t_table      = gt_result ).
    CATCH cx_salv_msg INTO DATA(lx_msg).
      lv_msg = lx_msg->get_text( ).
      MESSAGE lv_msg TYPE 'E'.
  ENDTRY.

  lo_alv->get_functions( )->set_all( abap_true ).
  lo_alv->get_display_settings( )->set_striped_pattern( abap_true ).
  lv_title = |ACDOCU vs ACDOCA Z1 per FS item - { p_rldnr } / { p_dimen } / { p_rvers } / { p_ryear } / { p_pmode }|.
  lo_alv->get_display_settings( )->set_list_header( lv_title ).

  lo_columns = lo_alv->get_columns( ).
  lo_columns->set_optimize( abap_true ).

  PERFORM set_column_text USING lo_columns 'CONSOLIDATIONUNIT'
                                'Cons.Unit' 'Cons. Unit' 'Consolidation Unit'.
  PERFORM set_column_text USING lo_columns 'FINANCIALSTATEMENTITEM'
                                'FS Item' 'FS Item' 'FS Item'.
  PERFORM set_column_text USING lo_columns 'FISCALYEARPERIOD'
                                'Year/Per.' 'Fiscal Year/Period' 'Fiscal Year / Period'.
  PERFORM set_column_text USING lo_columns 'LINETYPE'
                                'Line Type' 'Line Type' 'Opening Balance / Reported'.
  PERFORM set_column_text USING lo_columns 'LOCALCURRENCY'
                                'LC' 'Unit Local Crcy' 'Cons. Unit Local Currency'.
  PERFORM set_column_text USING lo_columns 'AMOUNTINLOCALCURRENCY'
                                'ACDOCU LC' 'ACDOCU Amount LC' 'ACDOCU Amount in Local Crcy'.
  PERFORM set_column_text USING lo_columns 'GROUPCURRENCY'
                                'GC' 'Group Currency' 'Group Currency'.
  PERFORM set_column_text USING lo_columns 'AMOUNTINGROUPCURRENCY'
                                'ACDOCU GC' 'ACDOCU Amount GC' 'ACDOCU Amount in Group Crcy'.
  PERFORM set_column_text USING lo_columns 'ACDOCACOMPANYCODECURRENCY'
                                'CoCd Crcy' 'ACDOCA CoCd Crcy' 'ACDOCA Company Code Currency'.
  PERFORM set_column_text USING lo_columns 'ACDOCAAMOUNTINCOCODECRCY'
                                'ACDOCA HSL' 'ACDOCA HSL' 'ACDOCA Z1 Amount (HSL)'.
  PERFORM set_column_text USING lo_columns 'ACDOCAGLOBALCURRENCY'
                                'Glob.Crcy' 'ACDOCA Global Crcy' 'ACDOCA Global Currency'.
  PERFORM set_column_text USING lo_columns 'ACDOCAAMOUNTINGLOBALCRCY'
                                'ACDOCA KSL' 'ACDOCA KSL' 'ACDOCA Z1 Amount (KSL)'.
  PERFORM set_column_text USING lo_columns 'ACDOCAAMOUNTINLC'
                                'ACDOCA LC' 'ACDOCA in Unit Crcy' 'ACDOCA in Cons. Unit Currency'.
  PERFORM set_column_text USING lo_columns 'DIFFERENCE'
                                'Diff.' 'Difference' 'ACDOCU minus ACDOCA (Unit Crcy)'.
  PERFORM set_column_text USING lo_columns 'TIES'
                                'Ties LC' 'Ties (LC)' 'ACDOCU = ACDOCA in Local Crcy'.
  PERFORM set_column_text USING lo_columns 'STATUS'
                                'Status LC' 'Status (LC)' 'Comparison Status - Local Crcy'.
  PERFORM set_column_text USING lo_columns 'ACDOCAAMOUNTINGC'
                                'ACDOCA GC' 'ACDOCA in Group Crcy' 'ACDOCA in Group Currency'.
  PERFORM set_column_text USING lo_columns 'DIFFERENCEGC'
                                'Diff. GC' 'Difference GC' 'ACDOCU minus ACDOCA (Group Crcy)'.
  PERFORM set_column_text USING lo_columns 'TIESGC'
                                'Ties GC' 'Ties (GC)' 'ACDOCU = ACDOCA in Group Crcy'.
  PERFORM set_column_text USING lo_columns 'STATUSGC'
                                'Status GC' 'Status (GC)' 'Comparison Status - Group Crcy'.

  TRY.
      " the period is already in Year/Period - keep it for sorting only
      lo_columns->get_column( 'FISCALPERIOD' )->set_technical( abap_true ).

      lo_column ?= lo_columns->get_column( 'AMOUNTINLOCALCURRENCY' ).
      lo_column->set_currency_column( 'LOCALCURRENCY' ).
      lo_column ?= lo_columns->get_column( 'ACDOCAAMOUNTINCOCODECRCY' ).
      lo_column->set_currency_column( 'ACDOCACOMPANYCODECURRENCY' ).
      lo_column ?= lo_columns->get_column( 'ACDOCAAMOUNTINGLOBALCRCY' ).
      lo_column->set_currency_column( 'ACDOCAGLOBALCURRENCY' ).
      lo_column ?= lo_columns->get_column( 'ACDOCAAMOUNTINLC' ).
      lo_column->set_currency_column( 'LOCALCURRENCY' ).
      lo_column ?= lo_columns->get_column( 'DIFFERENCE' ).
      lo_column->set_currency_column( 'LOCALCURRENCY' ).
      lo_column ?= lo_columns->get_column( 'TIES' ).
      lo_column->set_cell_type( if_salv_c_cell_type=>checkbox ).
      lo_column ?= lo_columns->get_column( 'AMOUNTINGROUPCURRENCY' ).
      lo_column->set_currency_column( 'GROUPCURRENCY' ).
      lo_column ?= lo_columns->get_column( 'ACDOCAAMOUNTINGC' ).
      lo_column->set_currency_column( 'GROUPCURRENCY' ).
      lo_column ?= lo_columns->get_column( 'DIFFERENCEGC' ).
      lo_column->set_currency_column( 'GROUPCURRENCY' ).
      lo_column ?= lo_columns->get_column( 'TIESGC' ).
      lo_column->set_cell_type( if_salv_c_cell_type=>checkbox ).
    CATCH cx_salv_not_found INTO DATA(lx_not_found).
      lv_msg = lx_not_found->get_text( ).
      MESSAGE lv_msg TYPE 'E'.
  ENDTRY.

  lo_alv->display( ).
ENDFORM.

*&---------------------------------------------------------------------*
*& Form set_column_text
*&---------------------------------------------------------------------*
*  Readable column headings; a column that is not found is reported,
*  not skipped silently.
*----------------------------------------------------------------------*
FORM set_column_text USING po_columns TYPE REF TO cl_salv_columns_table
                           pv_name    TYPE lvc_fname
                           pv_short   TYPE scrtext_s
                           pv_medium  TYPE scrtext_m
                           pv_long    TYPE scrtext_l.
  DATA: lo_column TYPE REF TO cl_salv_column,
        lv_msg    TYPE string.

  TRY.
      lo_column = po_columns->get_column( pv_name ).
      lo_column->set_short_text( pv_short ).
      lo_column->set_medium_text( pv_medium ).
      lo_column->set_long_text( pv_long ).
    CATCH cx_salv_not_found INTO DATA(lx_not_found).
      lv_msg = lx_not_found->get_text( ).
      MESSAGE lv_msg TYPE 'E'.
  ENDTRY.
ENDFORM.
