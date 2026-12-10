# ZMM_SES_FIORI_VH - Reference / Reason for Deduction in Manage Service Entry Sheets (F2027)

## Requirement
Venkatesh Babu MG (SAP), mail of 04.12.2026: the ML81N header fields "Reference" (ESSR-XBLNR) and
"Reason for Reduction/Deduction" (ESSR-BKTXT), which have custom F4 helps in GUI, are needed in the Fiori app
Manage Service Entry Sheets - Lean Services (F2027, OData `MM_PUR_SES_MAINTAIN_SRV`).

## Solution (OCD 500)
1. **Custom fields** (Custom Fields app, business context `MMPUR_SES_HEADER`, published):
   - `ZZ1_SESReference_MDH` - Text 30, label "Reference"
   - `ZZ1_DeductionReason_MDH` - Text 25, label "Reason for Deduction"
   Enabled for the UI/OData usage of `MM_PUR_SES_MAINTAIN_SRV`; editable in create/edit, read-only in display
   (standard field control of the app).
2. **Value helps** - `C_ServiceEntrySheetWD` has no `@Metadata.allowExtensions`, so no DDLX route. Instead the
   gateway service is enhanced (same pattern as `ovl/zmm_purchdoc_cds_ext`):
   - `ZCL_MM_SES_VH_MPC` - adds entity sets `ZVH_SESReason`, `ZVH_SESReference` and `Common.ValueList`
     annotations. Called from enhancement `ZEI_MM_SES_VH_MPC` at the end of
     `CL_MM_PUR_SES_MAINTAIN_MPC_EXT->DEFINE`.
   - `ZCL_MM_SES_VH_DPC` - serves the rows. Called from enhancement `ZEI_MM_SES_VH_DPC` at the start of
     `CL_MM_PUR_SES_MAINTAIN_DPC->/IWBEP/IF_MGW_APPL_SRV_RUNTIME~GET_ENTITYSET` (generated base class, because
     `..._DPC_EXT` does not redefine GET_ENTITYSET). Only entity sets `ZVH_SES*` are intercepted.
   - Entity types are bound to the class row types (`TY_REASON`, `TY_REFERENCE`); no DDIC/CDS objects.
3. **UI** - key-user adaptation (Adapt UI) on the object page: both fields added to General Information >
   Basic Data, version "SES Reference and Reason for Deduction" activated, so every user sees them.

## Value help logic (copied from ML81N, include LMLSRI02)
- Reason for Deduction: `ZMM_IMS_PAYREF` where `RSN_FLG = 'X'` -> dropdown (`sap:value-list="fixed-values"`).
- Reference: `ZMM_IMS_STATUS` (TRACKTYP M/S, MBLS_STAT R/Y, MBLS_ASN not A/D, EBELN in PO list; for a PO starting
  with 506 the contract and all its release orders via EKAB) joined to `ZMM_IMS`, plus `ZMM_IMS_PAYREF` where
  `SES_FLG = 'X'` -> F4 dialog (`standard`) with In-parameter PurchaseOrder and columns Invoice Number, Invoice
  Date, Invoice Value, Vendor, IMS PO, Location.
- Reference is an F4 dialog and not a dropdown on purpose: SmartField dropdowns filter In-parameters on the
  client and would drop the PO-independent entries.

## Test evidence (OCD 500, 10.12.2026)
- `$metadata` shows both fields with value-list annotations; SES list/object page unaffected.
- SES 3000020 (PO 5300000075): Edit -> Reason dropdown shows 12 reasons, Reference F4 pre-filtered by PO shows
  3 entries; saved "PERIOD END LIABILITY" / "NO DEDUCTION"; shown in display mode.
- `ZVH_SESReference?$filter=PurchaseOrder eq '0407002441'` -> 3 fixed entries + 2 IMS tracking numbers;
  PO 4010064308 -> 3 + 1.

## Transport
- Classes and enhancement implementations: package ZMM_OTH, request OCDK920384 (task OCDK920385).
- Custom fields and the UI adaptation are NOT yet on a transport (register via "Register Extensions for
  Transport" / Adapt UI "Publish"). Release stays manual.

## Open points
- No save check yet. ML81N issues info messages i938(zmm) / i957(zmm) for values outside the lists. Equivalent
  would be an implementation of BAdI `MM_PUR_S4_SES_CHECK_HEADER` (`IF_MM_PUR_S4_SES_CHECK_HEADER~CHECK_HEADER`;
  `MMPUR_S_SES_HDR` already contains both ZZ1 fields).
- Reference is 30 chars here; ESSR-XBLNR is 16.
- The values live in the lean SES custom fields only; they do not flow to the GR/accounting document.
- F2027 handles lean-service POs only; classic service POs stay in ML81N.
