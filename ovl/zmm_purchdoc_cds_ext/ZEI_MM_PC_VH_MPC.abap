*----------------------------------------------------------------------*
* Enhancement : ZEI_MM_PC_VH_MPC (enhancement implementation, source code)
* Where       : class CL_MM_PUR_OA_MAINTAIN_MPC_EXT, method DEFINE,
*               implicit enhancement option at the END of the method
*               (after model->set_soft_state_enabled, before ENDMETHOD).
*               Redefinition confirmed in SE24 03/12/26 (333 lines); no
*               enhancement there yet.
* Author      : Arnav Johri (Diligent)      Created: 03.12.2026
* Package / TR: ZMM_OTH / OCDK920384 (as ZEI_MM_PR_VH_MPC, 02/12/26)
* Ships by    : SAP GUI, SE24 -> DEFINE -> Enhance. Object 3 of 3, LAST:
*               needs ZCL_MM_PC_VH_MPC and ZEI_MM_PC_VH_DPC active. This
*               is the switch - rollback = comment out the call.
*----------------------------------------------------------------------*
* Short text of the enhancement: "Contract value helps - model".
* Paste between ENHANCEMENT and ENDENHANCEMENT:
*----------------------------------------------------------------------*
*BOC By SAP_ABAP on 03/12/26
  " Value helps for the contract header custom fields (ZCL_MM_PC_VH_MPC):
  " Tender Process, Vendor Category, QAD Department, For MSE. Rows:
  " ZCL_MM_PO_VH_DPC via ZEI_MM_PC_VH_DPC. Requested by Venkat, 03.12.2026.
  zcl_mm_pc_vh_mpc=>add_value_helps( io_model       = model
                                     io_vocan_model = vocab_anno_model ).
*EOC By SAP_ABAP on 03/12/26
