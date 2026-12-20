*----------------------------------------------------------------------*
* Include     : ZXCN1U07
* Exit        : EXIT_SAPLCNAU_003  (enhancement CNEX0002)
* Created by  : Arnav Johri                    Date : 20.12.2026
* Purpose     : No extra check on the network header.
*               Must still return 'X': once CNEX0002 is active, a blank
*               return value means not authorized.
*----------------------------------------------------------------------*
*BOC By Arnav on 20/12/26
  sap_x_actvt = 'X'.
*EOC By Arnav on 20/12/26
