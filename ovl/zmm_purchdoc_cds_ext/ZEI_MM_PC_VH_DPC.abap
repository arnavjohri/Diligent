*----------------------------------------------------------------------*
* Enhancement : ZEI_MM_PC_VH_DPC (enhancement implementation, source code)
* Where       : class CL_MM_PUR_OA_MAINTAIN_DPC_EXT, method
*               /IWBEP/IF_MGW_APPL_SRV_RUNTIME~GET_ENTITYSET, implicit
*               enhancement option at the START of the method (before
*               INCLUDE mm_pur_odata_check_entity). Redefinition confirmed
*               in SE24 03/12/26; no enhancement there yet.
* Author      : Arnav Johri (Diligent)      Created: 03.12.2026
* Package / TR: ZMM_OTH / OCDK920384 (as ZEI_MM_PR_VH_DPC, 02/12/26)
* Ships by    : SAP GUI, SE24 -> method -> Enhance. Object 2 of 3; needs
*               ZCL_MM_PO_VH_DPC active (it is). Goes in BEFORE object 3.
*----------------------------------------------------------------------*
* Same block as ZEI_MM_PO_VH_DPC v3 (PO, active since 22/10/26). The
* sets ZVH_ZVEND_CAT, ZVT_NAT_PROC, ZVT_ADRC, ZVT_MSE (ZVT_PERNR later)
* are added to the contract model by ZCL_MM_PC_VH_MPC; SAP's dispatch
* below does not know them. This block answers them first and leaves
* the method. Every other entity set falls through unchanged.
* Short text of the enhancement: "Contract value helps - data".
* Replace the whole content between ENHANCEMENT and ENDENHANCEMENT:
*----------------------------------------------------------------------*
*BOC By SAP_ABAP on 03/12/26
  " Serves the contract value-help sets (added by ZCL_MM_PC_VH_MPC) via
  " ZCL_MM_PO_VH_DPC, before SAP's dispatch, which does not know them.
  " Requested by Venkat, 03.12.2026.
  IF iv_entity_set_name CP 'ZVH_*' OR iv_entity_set_name CP 'ZVT_*'.
    DATA lv_zvh_count  TYPE i.
    DATA lv_zvh_served TYPE abap_bool.

    zcl_mm_po_vh_dpc=>get_entityset(
      EXPORTING iv_entity_set_name = iv_entity_set_name
                iv_osql_where      = io_tech_request_context->get_osql_where_clause_convert( )
                it_order           = it_order
                is_paging          = is_paging
      IMPORTING er_entityset       = er_entityset
                ev_count           = lv_zvh_count
                ev_served          = lv_zvh_served ).

    IF lv_zvh_served = abap_true.
      IF io_tech_request_context->has_inlinecount( ) = abap_true.
        es_response_context-inlinecount = lv_zvh_count.
      ENDIF.
      RETURN.
    ENDIF.
  ENDIF.
*EOC By SAP_ABAP on 03/12/26
