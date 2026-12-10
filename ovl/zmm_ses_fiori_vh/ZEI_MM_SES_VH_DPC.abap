*----------------------------------------------------------------------*
* Enhancement : ZEI_MM_SES_VH_DPC (enhancement implementation, source code)
* Where       : class CL_MM_PUR_SES_MAINTAIN_DPC (generated base class),
*               method /IWBEP/IF_MGW_APPL_SRV_RUNTIME~GET_ENTITYSET,
*               implicit enhancement option at the START of the method.
*               The DPC_EXT of this service does not redefine
*               GET_ENTITYSET (read 10/12/26), so the PO / contract place
*               (the _DPC_EXT) does not exist here.
* Author      : Arnav Johri (Diligent)      Created: 10.12.2026
* Package / TR: ZMM_OTH / OCDK920384
* Order       : needs ZCL_MM_SES_VH_DPC active. Goes in BEFORE
*               ZEI_MM_SES_VH_MPC (the switch).
*----------------------------------------------------------------------*
* Short text of the enhancement: "SES value helps - data".
* Content between ENHANCEMENT and ENDENHANCEMENT:
*----------------------------------------------------------------------*
*BOC By SAP_ABAP on 10/12/26
  " Serves the value-help sets of the SES header fields Reference and
  " Reason for Deduction (added to the model by ZCL_MM_SES_VH_MPC) before
  " SAP's dispatch, which does not know them. Requested by Venkat, 04.12.2026.
  IF iv_entity_set_name CP 'ZVH_SES*'.
    DATA lv_zvh_count  TYPE i.
    DATA lv_zvh_served TYPE abap_bool.

    zcl_mm_ses_vh_dpc=>get_entityset(
      EXPORTING iv_entity_set_name      = iv_entity_set_name
                io_tech_request_context = io_tech_request_context
                it_order                = it_order
                is_paging               = is_paging
      IMPORTING er_entityset            = er_entityset
                ev_count                = lv_zvh_count
                ev_served               = lv_zvh_served ).

    IF lv_zvh_served = abap_true.
      IF io_tech_request_context->has_inlinecount( ) = abap_true.
        es_response_context-inlinecount = lv_zvh_count.
      ENDIF.
      RETURN.
    ENDIF.
  ENDIF.
*EOC By SAP_ABAP on 10/12/26
