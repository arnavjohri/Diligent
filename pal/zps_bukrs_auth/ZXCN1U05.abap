*----------------------------------------------------------------------*
* Include     : ZXCN1U05
* Exit        : EXIT_SAPLCNAU_001  (enhancement CNEX0002)
* Created by  : Arnav Johri                    Date : 20.12.2026
* Purpose     : Company code check on the project definition, CJ20N/CJI3.
*               Object Z_PS_BUKRS, fields BUKRS and ACTVT.
*----------------------------------------------------------------------*
*BOC By Arnav on 20/12/26
* SAP_X_ACTVT = 'X' means authorized, blank means blocked (SMOD doc).
  DATA lv_actvt TYPE activ_auth.

  sap_x_actvt = 'X'.

* Scope is CJ20N and CJI3. Every other caller keeps the standard result.
* A blank company code (new object, not filled yet) is not checked.
*  IF sy-tcode = 'CJ20N' AND sap_proj-vbukr IS NOT INITIAL.
  IF ( sy-tcode = 'CJ20N' OR sy-tcode = 'CJI3' )   "Changes by Arnav on 21/12/26
     AND sap_proj-vbukr IS NOT INITIAL.                "Changes by Arnav on 21/12/26

* ASSUMPTION: any activity other than create or display is a change
    CASE sap_actvt.
      WHEN '01' OR '03'.
        lv_actvt = sap_actvt.
      WHEN OTHERS.
        lv_actvt = '02'.
    ENDCASE.
* CJI3 is a display report: check display only.
    IF sy-tcode = 'CJI3'.                          "Changes by Arnav on 21/12/26
      lv_actvt = '03'.                             "Changes by Arnav on 21/12/26
    ENDIF.                                         "Changes by Arnav on 21/12/26

    AUTHORITY-CHECK OBJECT 'Z_PS_BUKRS'
      ID 'BUKRS' FIELD sap_proj-vbukr
      ID 'ACTVT' FIELD lv_actvt.
    IF sy-subrc <> 0.
      CLEAR sap_x_actvt.
    ENDIF.
  ENDIF.
*EOC By Arnav on 20/12/26
