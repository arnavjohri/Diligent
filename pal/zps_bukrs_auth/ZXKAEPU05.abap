*----------------------------------------------------------------------*
* Include     : ZXKAEPU05
* Exit        : EXIT_SAPLKAEP_005  (enhancement COOMEP01)
* Created by  : Arnav Johri                    Date : 20.12.2026
* Purpose     : Company code check per actual line item, project reports (CJI3).
*               Object Z_PS_BUKRS, fields BUKRS and ACTVT (03).
*----------------------------------------------------------------------*
*BOC By Arnav on 20/12/26
* Runs once per line item, so the result is kept per company code.
* AUTHORITY_HAS_BEEN_CHECKED stays blank: the standard check still runs.
  TYPES: BEGIN OF lty_auth,
           bukrs TYPE bukrs,
           subrc TYPE sy-subrc,
         END OF lty_auth.
  STATICS st_auth TYPE HASHED TABLE OF lty_auth
                  WITH UNIQUE KEY bukrs.
  DATA ls_auth TYPE lty_auth.

* PD = project (domain KAEP_OBJ). Cost centre and order reports skip this.
  IF i_rep_object = 'PD' AND cs_record-bukrs IS NOT INITIAL.
    READ TABLE st_auth INTO ls_auth
         WITH TABLE KEY bukrs = cs_record-bukrs.
    IF sy-subrc <> 0.
      AUTHORITY-CHECK OBJECT 'Z_PS_BUKRS'
        ID 'BUKRS' FIELD cs_record-bukrs
        ID 'ACTVT' FIELD '03'.
      ls_auth-subrc = sy-subrc.
      ls_auth-bukrs = cs_record-bukrs.
      INSERT ls_auth INTO TABLE st_auth.
    ENDIF.
    IF ls_auth-subrc <> 0.
      RAISE no_authority.
    ENDIF.
  ENDIF.
*EOC By Arnav on 20/12/26
