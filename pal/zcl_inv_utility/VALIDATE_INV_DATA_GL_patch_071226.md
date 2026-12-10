# validate_inv_data_gl - one account object per line (patch sheet, 07/12/26)

Object: class `ZCL_INV_UTILITY`, method `VALIDATE_INV_DATA_GL`. One inserted block, nothing
replaced, no signature change. Built on the repo copy of 12/10/26 (no fresh download), so
locate the place by the anchors below, not by line number. Not syntax-checked.

## Where

Inside `VALIDATE_INV_DATA_GL`, directly after the `* Cost Center Validation` block and
directly before the `"COPA and Coding Block validation` comment. In the GL method the next
statement after that comment reads `<fs_data>-zz1tailnumbermse` (no underscores) - the AR
and copy methods have a similar place with `zz1_tailnumber_mse`; do not paste there.

Anchor above (existing, ends the cost centre check):

```abap
              MODIFY  ct_data FROM <fs_data> TRANSPORTING  status WHERE documentid = <fs_data>-documentid.
              CONTINUE.
*            EXIT.
            ENDIF.
          ENDIF.
```

Anchor below (existing, stays as it is):

```abap
          "COPA and Coding Block validation
          DATA(lv_copa_cb) = abap_true.
          IF <fs_data>-zz1tailnumbermse IS NOT INITIAL.
```

## Block to insert between the two anchors

```abap
*BOC By Arnav on 07/12/26
* One account object per line. A line item is built from ONE of cost centre /
* profit centre / WBS element (IF / ELSEIF chain under "* GLAccount" below),
* but its amount is then looked up with all three. A line with two of them
* filled got no amount and the document was parked out of balance without a
* message (07/12/26: stray character in the WBS column of a profit centre
* line). Such a line is now an error. Every line of the document is checked,
* because <fs_data> is only the first line of it.
          DATA: lv_obj_cnt TYPE i,
                lv_obj_err TYPE abap_bool.
          CLEAR lv_obj_err.
          LOOP AT lt_data INTO DATA(ls_obj_chk).
            CLEAR lv_obj_cnt.
            IF ls_obj_chk-costcenter IS NOT INITIAL.
              lv_obj_cnt = lv_obj_cnt + 1.
            ENDIF.
            IF ls_obj_chk-profitcent IS NOT INITIAL.
              lv_obj_cnt = lv_obj_cnt + 1.
            ENDIF.
            IF ls_obj_chk-wbselement IS NOT INITIAL.
              lv_obj_cnt = lv_obj_cnt + 1.
            ENDIF.
            IF lv_obj_cnt < 2.
              CONTINUE.
            ENDIF.
            lv_obj_err = abap_true.
            ls_message-line_no = ls_obj_chk-linenumber.
            ls_message-line_id = ls_obj_chk-lineid.
            ls_message-invoice_id = ls_obj_chk-documentid.
            ls_message-status = 'Error'.
            ls_message-code = '1'.
            ls_message-message = 'Line Item &1: fill only one of Cost Center (&2),' &&
                                 ' Profit Center (&3), WBS Element (&4)'.
            REPLACE '&1' WITH ls_obj_chk-linenumber INTO ls_message-message.
            REPLACE '&2' WITH ls_obj_chk-costcenter INTO ls_message-message.
            REPLACE '&3' WITH ls_obj_chk-profitcent INTO ls_message-message.
            REPLACE '&4' WITH ls_obj_chk-wbselement INTO ls_message-message.
*           After an error the outer loop comes back to this document once per
*           line, so a message already logged is not logged again.
            READ TABLE lt_message TRANSPORTING NO FIELDS
                 WITH KEY line_no    = ls_message-line_no
                          invoice_id = ls_message-invoice_id
                          message    = ls_message-message.
            IF sy-subrc NE 0.
              APPEND ls_message TO lt_message.
              ev_errorcount = ev_errorcount + 1.
            ENDIF.
          ENDLOOP.
          IF lv_obj_err = abap_true.
            ev_status = 'E'.
            <fs_data>-status = 'E'.
            MODIFY ct_data FROM <fs_data> TRANSPORTING status WHERE documentid = <fs_data>-documentid.
            CONTINUE.
          ENDIF.
*EOC By Arnav on 07/12/26
```

## Test

1. Upload `DOC - NOV 2026-OUTSTATION-LTO.xlsx` as received (row 720 has a backtick in WBS
   Element next to profit centre PAXPPS). Expected: validation error
   "Line Item 715: fill only one of Cost Center (), Profit Center (PAXPPS), WBS Element (`)",
   nothing parked.
2. Clear cell Y720 and upload again. Expected: no error from this block, six documents parked
   and balanced.
