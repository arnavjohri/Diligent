*----------------------------------------------------------------------*
* Enhancement : ZEI_MM_SES_VH_MPC (enhancement implementation, source code)
* Where       : class CL_MM_PUR_SES_MAINTAIN_MPC_EXT, method DEFINE,
*               implicit enhancement option at the END of the method
*               (after define_vocab_annotations( ), before ENDMETHOD).
*               Redefinition read 10/12/26 (149 lines); no enhancement
*               there yet.
* Author      : Arnav Johri (Diligent)      Created: 10.12.2026
* Package / TR: ZMM_OTH / OCDK920384
* Order       : LAST - needs ZCL_MM_SES_VH_DPC, ZCL_MM_SES_VH_MPC and
*               ZEI_MM_SES_VH_DPC active. This is the switch - rollback =
*               comment out the call.
*----------------------------------------------------------------------*
* Short text of the enhancement: "SES value helps - model".
* Content between ENHANCEMENT and ENDENHANCEMENT:
*----------------------------------------------------------------------*
*BOC By SAP_ABAP on 10/12/26
  " Value helps for the SES header custom fields (ZCL_MM_SES_VH_MPC):
  " Reason for Deduction (dropdown), Reference (F4, by purchase order).
  " Rows: ZCL_MM_SES_VH_DPC via ZEI_MM_SES_VH_DPC. Requested by Venkat, 04.12.2026.
  zcl_mm_ses_vh_mpc=>add_value_helps( io_model       = model
                                      io_vocan_model = vocab_anno_model ).
*EOC By SAP_ABAP on 10/12/26
