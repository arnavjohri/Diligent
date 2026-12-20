*----------------------------------------------------------------------*
* Include     : ZXCN1U05
* Exit        : EXIT_SAPLCNAU_001  (enhancement CNEX0002)
* Created by  : Arnav Johri                    Date : 20.12.2026
* Purpose     : Company code check on the project definition in CJ20N.
*               Object Z_PS_BUKRS, fields BUKRS and ACTVT.
*----------------------------------------------------------------------*
*BOC By Arnav on 20/12/26
* SAP_X_ACTVT = 'X' means authorized, blank means blocked (SMOD doc).
  DATA lv_actvt TYPE activ_auth.

  sap_x_actvt = 'X'.

* Scope is CJ20N only. Every other caller keeps the standard result.
* A blank company code (new object, not filled yet) is not checked.
  IF sy-tcode = 'CJ20N' AND sap_proj-vbukr IS NOT INITIAL.

* ASSUMPTION: any activity other than create or display is a change
    CASE sap_actvt.
      WHEN '01' OR '03'.
        lv_actvt = sap_actvt.
      WHEN OTHERS.
        lv_actvt = '02'.
    ENDCASE.

    AUTHORITY-CHECK OBJECT 'Z_PS_BUKRS'
      ID 'BUKRS' FIELD sap_proj-vbukr
      ID 'ACTVT' FIELD lv_actvt.
    IF sy-subrc <> 0.
      CLEAR sap_x_actvt.
    ENDIF.
  ENDIF.
*EOC By Arnav on 20/12/26
