# TS — ZC_PURCHASEORDERTP_EXT / ZCL_MM_PO_VH_MPC / ZCL_MM_PO_VH_DPC / ZEI_MM_PO_VH_MPC / ZEI_MM_PO_VH_DPC and six value-help views (Purchasing documents — custom fields and F4 in Fiori)

## 1. Document control

| Item | Value |
|---|---|
| Version | 1.0 |
| Author | Arnav Johri, Diligent Global |
| Date | 23.11.2026 |
| Project / system | OVL (ONGC Videsh) · system OCQ, client 500 — every activation and test quoted in this document was recorded on OCQ 500 |
| Related FS or requirement source | No functional specification on file. The requirements were raised informally between 19.10.2026 and 28.10.2026 (GUI screenshots, SE11 prints, verbal requests) and are recorded as issues 0–4 in `ISSUES.md` |
| Companion documents | `NOTES.md` (design record); `ISSUES.md` (issue log); `F4_FIELD_INVENTORY.md` (F4 source of each of the 84 PO header fields); `ZSTR_HEADER_vs_view.md` (structure `ZSTR_HEADER` against the extension view); `FIORI_HANDOVER_F4.md` (alternative UI-side route prepared on 22.10.2026, not used) |
| Transport | `OCQK901357` (task `OCQK901358`) for the 26 DDL sources; TBD for the ten objects created 19–23.10.2026 — no request number is recorded for them |

## 2. Purpose / background

OVL carries its own header fields on the purchase order (84 fields of the customer include `CI_EKKODB` of
table EKKO, shown in SAP GUI on the *Customer Data* tab of ME21N / ME22N) and further custom fields on
purchasing items, requisitions and contracts. To make them available to the Fiori purchasing apps, the
standard CDS view stack was extended level by level with 26 DDL sources (transport `OCQK901357`). This TS
records that set and the work of 19–28 October 2026 on the PO header in *Manage Purchase Orders*: four more
fields placed on the object page, and the value helps (F4) of the GUI reproduced in Fiori. The app's OData
service is SAP's generated Gateway project, whose entity sets are fixed when it is generated; the value-help
entity sets and their annotations are therefore added to the service model at runtime by two implicit
enhancements that call two new Z classes. No standard object is modified; the app stays on its service.

## 3. Objects affected

| Object | Type | New / changed | Package | TR |
|---|---|---|---|---|
| `ZC_PURCHASEORDERTP_EXT` (append view `ZCPURORDTP`) | DDL source, `extend view C_PurchaseOrderTP` | Changed | TBD | `OCQK901357`, task `OCQK901358` |
| PO, by name: `ZC_PURCHASEORDERITEMTP_EXT`, `ZI_PURCHASEORDER`, `ZI_PURCHASEORDERITEM`, `ZI_PURCHASEORDERITEMTP_EXT`, `ZI_PURCHASEORDERTP_EXT`, `ZR_PURCHASEORDERITEM_EXT`, `ZR_PURCHASEORDER_EXT` | DDL sources (7) | In the transport on 19.10.2026; not changed; source not on file | TBD | same |
| PO / contract, by name: `ZR_PURCHASINGDOCUMENT`, `ZR_PURCHASINGDOCUMENTITEM`, `ZR_PURCHASINGDOCUMENTITEM_EXT`, `ZR_PURCHASINGDOCUMENT_EXT` | DDL sources (4) | as above | TBD | same |
| PR, by name: `ZC_PURCHASEREQNITEM_EXT`, `ZI_PURCHASEREQNITEMBASIC_EXT`, `ZI_PURCHASEREQUISITIONITEM_EXT`, `ZP_PURCHASEREQNITEM_EXT`, `ZR_PURCHASEREQNITEM_EXT`, `ZT_PURCHASEREQNITEM_EXT` | DDL sources (6) | as above | TBD | same |
| Contract, by name: `ZC_CONTRACTMAINTAINITEM_EXT`, `ZC_CONTRACTMAINTAIN_EXT`, `ZI_PURCHASECONTRACTITEMWD_EXT`, `ZI_PURCHASECONTRACTITEM_EXT`, `ZI_PURCHASECONTRACTVERSION_EXT`, `ZI_PURCHASECONTRACTWD_EXT`, `ZR_PURCHASECONTRACTITEM_EXT`, `ZR_PURCHASECONTRACT_EXT` | DDL sources (8) | as above | TBD | same |
| `ZI_DOM_FIXVAL_VH` (SQL view `ZIDOMFIXVALVH`) | DDL source, classic CDS view, value help | New | TBD | TBD |
| `ZI_NAT_PROC_VH` (SQL view `ZINATPROCVH`) | DDL source, classic CDS view, value help | New | TBD | TBD |
| `ZI_REL_CODE_VH` (SQL view `ZIRELCODEVH`) | DDL source, classic CDS view, value help | New | TBD | TBD |
| `ZI_PERNR_VH` (SQL view `ZIPERNRVH`) | DDL source, classic CDS view, value help | New | TBD | TBD |
| `ZI_ADRC_VH` (SQL view `ZIADRCVH`) | DDL source, classic CDS view, value help | New | TBD | TBD |
| `ZI_GEM_ORDER_VH` (SQL view `ZIGEMORDERVH`) | DDL source, classic CDS view, value help | New | TBD | TBD |
| `ZCL_MM_PO_VH_MPC` | Global class | New | TBD | TBD |
| `ZCL_MM_PO_VH_DPC` | Global class | New | TBD | TBD |
| `ZEI_MM_PO_VH_MPC` | Enhancement implementation (source code), implicit option at the end of `CL_MM_PUR_PO_MAINT_V2_MPC_EXT`, method `DEFINE` | New | TBD | TBD |
| `ZEI_MM_PO_VH_DPC` | Enhancement implementation (source code), implicit option at the start of `CL_MM_PUR_PO_MAINT_V2_DPC_EXT`, method `/IWBEP/IF_MGW_APPL_SRV_RUNTIME~GET_ENTITYSET` | New | TBD | TBD |

Not touched: the standard view `C_PurchaseOrderTP`; the SEGW project `MM_PUR_PO_MAINTAIN_V2` and its classes
(enhanced at implicit enhancement options only, no modification); the service registration
`ZMM_PUR_PO_MAINT_V2_SRV` (a technical service name in `/IWFND/MAINT_SERVICE` whose external service name is
the standard `MM_PUR_PO_MAINT_V2_SRV`); the Fiori app itself (no UI change); the GUI screen 0001 of
`SAPLZMEPOBADI_CUST_DATA_GRP`; the tables `ZNAT_PROC` and `ZGEM_ORDERDET`.

## 4. Detailed changes

### 4.1 Build and activation order

Every object is created or changed by pasting the delivered source in ADT (DDL source editor, class editor);
the two enhancement implementations are created from the class editor through its implicit enhancement
options. The order matters: a model enhancement is live for every user of the service once it is active.

1. Value-help views, in any order: `ZI_DOM_FIXVAL_VH`, `ZI_NAT_PROC_VH`, `ZI_REL_CODE_VH`, `ZI_GEM_ORDER_VH`, `ZI_ADRC_VH`. `ZI_PERNR_VH` only after the HR decision (open point 5).
2. Class `ZCL_MM_PO_VH_DPC`.
3. Enhancement implementation `ZEI_MM_PO_VH_DPC` (start of `GET_ENTITYSET` in `CL_MM_PUR_PO_MAINT_V2_DPC_EXT`).
4. Class `ZCL_MM_PO_VH_MPC`.
5. Enhancement implementation `ZEI_MM_PO_VH_MPC` (end of `DEFINE` in `CL_MM_PUR_PO_MAINT_V2_MPC_EXT`). From this activation on the value helps are part of the service model.
6. `/IWFND/MAINT_SERVICE` → service `ZMM_PUR_PO_MAINT_V2_SRV` → *Load Metadata*; then `/IWBEP/CACHE_CLEANUP`, `/IWFND/CACHE_CLEANUP` and `/UI2/INVALIDATE_CLIENT_CACHES`.
7. Gateway Client: the `$metadata` of `/sap/opu/odata/sap/MM_PUR_PO_MAINT_V2_SRV/` lists the `ZVH_*` and `ZVT_*` entity sets (test 1). Only then test in the app.
8. Independently of steps 1–7: `ZC_PURCHASEORDERTP_EXT` (whole source), activate, repeat step 6.

A view that is not active costs only its own value help: its block in `ZCL_MM_PO_VH_MPC` checks the SQL view
first and skips itself, with the reason in `GV_LAST_ERROR`; after activating it, repeat steps 6 and 7.
Switch-off if the service misbehaves: comment out the one call in `ZEI_MM_PO_VH_MPC` and repeat step 6 —
used on 22.10.2026, the app loaded again without value helps.

### 4.2 `ZC_PURCHASEORDERTP_EXT` and the 26 DDL sources — `ZC_PURCHASEORDERTP_EXT.ddls.asddls` (175 lines)

The transport holds one DDL source per level of the standard view stack for purchase order, requisition and
contract (names in section 3). A view exposes only what its data source carries, so a custom field is added
at every level, from the view on the table up to the consumption view, and the extensions are activated
bottom-up. Only the top PO header extension is on file; the other 25 sources are not (open point 2).

`ZC_PURCHASEORDERTP_EXT`: line 24 `extend view C_PurchaseOrderTP with ZC_PurchaseOrderTP_EXT`, append view
`ZCPURORDTP` (line 22). Lines 31–167 list 84 elements, each a pass-through of a field the base view already
carries (line 31: `PurchaseOrderTP.zzt_nature as zzt_nature`): the 79 custom components of structure
`ZSTR_HEADER` plus `zzusr`, `zzflag_kol`, `zzflag_mum`, `zzflag_chen`, `zzflag_del` from the EKKO include.
16 elements carry `@UI.identification` (positions 120–260); the other 68 reach the service metadata but no
section of the object page. The object is delivered as a whole source. Against the system copy read on
22.10.2026 (124 lines; as first supplied on 19.10.2026: 118 lines) the differences are:

| Delivered lines | Position in the system copy of 22.10.2026 | Content |
|---|---|---|
| 1–21 | Insert before line 1 | Header comment (object, change history) |
| 25–29 | Insert after line 3 (`extend view C_PurchaseOrderTP with ZC_PurchaseOrderTP_EXT`) | Association `_ZzInspTypVH` to the value-help view — test of 22.10.2026, negative result, commented out |
| 45–53 | Replace lines 19–24 | Value-help annotation on `zzinsp_typ`: annotation unchanged, comment text revised |
| 125–127 | Insert after line 95, before `PurchaseOrderTP.zsupconct` (line 96) | `@UI.identification: [{ position: 230 }]` — Supplier Contact |
| 130–132 | Insert before `PurchaseOrderTP.zsupemail` (line 97) | Position 240 — Supplier Email |
| 135–137 | Insert before `PurchaseOrderTP.zfileno` (line 98) | Position 250 — File No. |
| 164–166 | Insert before `PurchaseOrderTP.zgempo` (line 123) | Position 260 — GEM PO No. |
| 169–174 | Insert after line 123 | Exposure of `_ZzInspTypVH` in the select list — same test, commented out |

Delivered lines 125–128; lines 130–133, 135–138 and 164–167 repeat the pattern with 240, 250 and 260:

```
    //BOC By Arnav on 19/10/26
    @UI.identification: [{ position: 230 }]
    //EOC By Arnav on 19/10/26
    PurchaseOrderTP.zsupconct      as zsupconct,
```

Line 52 carries `@Consumption.valueHelpDefinition: [{ entity: { name: 'ZI_DOM_FIXVAL_VH', element:
'DomainValue' } }]` on `zzinsp_typ`. It is the first approach of 22.10.2026 and is not what delivers the F4
today (section 4.4 does); see open point 3.

**Status:** the system copy of 22.10.2026 carries the annotation on `zzinsp_typ` (inserted by hand in ADT)
but not the positions 230–260. No later system copy is on file; activation of the delivered source is not
recorded and not tested.

### 4.3 Value-help views — six DDL sources

Six new classic CDS views: one over the domain fixed values, five over a GUI check table or search help. All
carry `@AbapCatalog.sqlViewName`, `@AbapCatalog.compiler.compareFilter: true`,
`@AccessControl.authorizationCheck: #NOT_REQUIRED`, `@EndUserText.label`, `@ObjectModel.representativeKey`
and `@Search.searchable: true`; `@ObjectModel.resultSet.sizeCategory: #XS` only on `ZI_DOM_FIXVAL_VH` and
`ZI_NAT_PROC_VH`. The element names matter: `ZCL_MM_PO_VH_MPC` binds each OData property to the SQL-view
column named in its type method, and `ZCL_MM_PO_VH_DPC` filters and sorts by those columns.

| View — file (lines) | SQL view | Data source | Elements (K = key; source field in brackets) | Restriction |
|---|---|---|---|---|
| `ZI_DOM_FIXVAL_VH` — `ZI_DOM_FIXVAL_VH.ddls.asddls` (68) | `ZIDOMFIXVALVH` | `dd07l`, left outer join `dd07t` in the logon language | K `DomainName` (`domname`), K `DomainValue` (`domvalue_l`), `DomainValueText` (`dd07t.ddtext`), `DomainValueHigh` (`domvalue_h`), `ValuePosition` (`valpos`) | `dd07l.as4local = 'A'` |
| `ZI_NAT_PROC_VH` — `ZI_NAT_PROC_VH.ddls.asddls` (40) | `ZINATPROCVH` | `znat_proc` | K `zznat_proc`, `nat_proc_desc` (text), `serial_no` — no aliases | `status = 'active'` |
| `ZI_REL_CODE_VH` — `ZI_REL_CODE_VH.ddls.asddls` (39) | `ZIRELCODEVH` | `t16fc`, left outer join `t16fd` in the logon language | K `ReleaseGroup` (`frggr`), K `ReleaseCode` (`frgco`), `ReleaseCodeText` (`t16fd.frgct`) | none |
| `ZI_PERNR_VH` — `ZI_PERNR_VH.ddls.asddls` (45) | `ZIPERNRVH` | `pa0002` | K `PersonnelNumber` (`pernr`), `LastName` (`nachn`), `FirstName` (`vorna`), `EmployeeName` (`concat_with_space(vorna, nachn, 1)`) | Record valid on the system date (`begda`, `endda`) |
| `ZI_ADRC_VH` — `ZI_ADRC_VH.ddls.asddls` (52) | `ZIADRCVH` | `adrc` | K `AddressNumber` (`addrnumber`), `Name` (`name1`), `City` (`city1`), `Street` (`street`), `PostalCode` (`post_code1`) | `nation = ''` and valid on the system date (`date_from`, `date_to`) |
| `ZI_GEM_ORDER_VH` — `ZI_GEM_ORDER_VH.ddls.asddls` (35) | `ZIGEMORDERVH` | `zgem_orderdet` | K `GemOrderId` (`order_id`), K `Supplier` (`lifnr`) | none |

The essential part of each source (the element lists not shown are in the table above):

```
// ZI_DOM_FIXVAL_VH.ddls.asddls, lines 38-44
define view ZI_DOM_FIXVAL_VH
  as select from dd07l
    left outer join dd07t on  dd07t.domname    = dd07l.domname
                          and dd07t.as4local   = dd07l.as4local
                          and dd07t.valpos     = dd07l.valpos
                          and dd07t.as4vers    = dd07l.as4vers
                          and dd07t.ddlanguage = $session.system_language
// ZI_NAT_PROC_VH.ddls.asddls, lines 24-40
define view ZI_NAT_PROC_VH
  as select from znat_proc
{
      @ObjectModel.text.element: ['nat_proc_desc']
      @UI.textArrangement: #TEXT_LAST
      @Search.defaultSearchElement: true
  key zznat_proc,

      @Semantics.text: true
      @Search.defaultSearchElement: true
      nat_proc_desc,

      @EndUserText.label: 'Sequence'
      serial_no
}
where
  status = 'active'
// ZI_REL_CODE_VH.ddls.asddls, lines 21-25
define view ZI_REL_CODE_VH
  as select from t16fc
    left outer join t16fd on  t16fd.frggr = t16fc.frggr
                          and t16fd.frgco = t16fc.frgco
                          and t16fd.spras = $session.system_language
// ZI_PERNR_VH.ddls.asddls, lines 41-45
      concat_with_space(vorna, nachn, 1) as EmployeeName
}
where
      begda <= $session.system_date
  and endda >= $session.system_date
// ZI_ADRC_VH.ddls.asddls, lines 49-52
where
      nation    = ''
  and date_from <= $session.system_date
  and date_to   >= $session.system_date
// ZI_GEM_ORDER_VH.ddls.asddls, lines 25-26
define view ZI_GEM_ORDER_VH
  as select from zgem_orderdet
```

| View | Entity set | PO fields | Remark | Status on OCQ 500 as recorded |
|---|---|---|---|---|
| `ZI_DOM_FIXVAL_VH` | `ZVH_` + domain name (12 sets) | The 12 fixed-value fields of 4.4 | One view for all domains; `ZCL_MM_PO_VH_DPC` adds the domain from the set name. `DomainValue` stays CHAR 10 for CHAR 1/2/3 and NUMC 3 domains alike. Domain `ZARBIT` has a fixed value with a blank key (*No Arbitration*) | Created 21.10.2026; versions 1–3 active on 22.10.2026; version 4 (this file) delivered 22.10.2026, activation not recorded |
| `ZI_NAT_PROC_VH` | `ZVT_NAT_PROC` | `zznat_proc` | Same rows as the GUI F4 (module `pop_up`). Field names and the literal `'active'` are taken from that module, not from SE11. `serial_no` gives the default order only | **Open.** Reported activated on 23.10.2026; the metadata read that day had neither the set nor its entity type and SE11 showed no `ZINATPROCVH`; a later report of the same day says the type is now in the metadata. Set, annotation and the F4 in the app are not confirmed |
| `ZI_REL_CODE_VH` | `ZVT_RELCODE` | `zzrelcode` | Release codes are valid per release group; the dialog shows the group as a column, the field stores only the code, as in the GUI | Set in the metadata of 23.10.2026, so the view is active; dialog not tested |
| `ZI_PERNR_VH` | `ZVT_PERNR` | `zzcpo`, `zzindper` | `#NOT_REQUIRED` shows the name of every employee with a current PA0002 record to every user of the PO app; the GUI search help `PREM` checks HR authorisations | Delivered; activation not recorded; block switched off in the class |
| `ZI_ADRC_VH` | `ZVT_ADRC` | `zztpi_add`, `zzqad_det`, `zzport_con`, `zzult_con` | ADRC is large: filter, sort and paging of the dialog run on the database (4.6). Assumes GUI search help `ADMC` has no further restriction | Active 23.10.2026; dialog opened with *No data found*, corrected in 4.6, re-test not recorded |
| `ZI_GEM_ORDER_VH` | `ZVT_GEM_ORDER` | `zgempo` | Same two columns as GUI search help `ZGEM_ORDER` (selection method `ZGEM_ORDERDET`, parameters `ORDER_ID`, `LIFNR`) | Set in the metadata of 23.10.2026, so the view is active; dialog not tested |

`ZI_DOM_FIXVAL_VH` reads the values from DD07L (`DOMVALUE_L`, `DOMVALUE_H`) because the display fields
`DOMVAL_LD` / `DOMVAL_HD` of DD07T are empty on OCQ: on 22.10.2026, with version 3, the interval row of *Pre
award communication* showed its text but no values. DD07T supplies only the text.

### 4.4 `ZCL_MM_PO_VH_MPC` — `ZCL_MM_PO_VH_MPC.abap` (917 lines)

New global class, `PUBLIC FINAL`, static methods only. Public: `ADD_VALUE_HELPS( io_model io_vocan_model )`
(lines 245–636) and the read-only attribute `GV_LAST_ERROR`. It runs at the end of SAP's `DEFINE`, when the
framework has built the model, and adds per field an entity type bound to the SQL view of the value-help
view, an entity set, the value-list kind on the PO property, a `Common.ValueList` annotation and
`UI.TextArrangement`. PO entity type `C_PurchaseOrderTPType`, schema namespace `MM_PUR_PO_MAINT_V2_SRV`
(constants, lines 127–129). Every block has its own `TRY … CATCH cx_root`: a failing block is skipped and
named in `GV_LAST_ERROR`; the method never raises. 22 PO properties are wired, 20 of them switched on:

| Block | Lines | PO property — label | Entity set | Key / text property | Rendering | Pre-check |
|---|---|---|---|---|---|---|
| 1.1–1.10 | 279–457 | `zzinsp_typ` Inspection Type; `zzt_nature` Nature of tender; `zzbd_type` Bidding System; `zzt_duration` Tender Duration type; `zzvend_cat` Vendor Category; `zzinsp_auth` Inspection Authority; `zzarbit` Arbitration cases; `zzbider_agr` Bidder Agreement; `zzepc` EPC approval OLD Value; `zzdmep` DMEP | `ZVH_ZINSP_TYP`, `ZVH_ZT_NATURE`, `ZVH_ZBD_TYPE`, `ZVH_ZT_DURATION`, `ZVH_ZVEND_CAT`, `ZVH_ZINSP_AUTH`, `ZVH_ZARBIT`, `ZVH_ZBIDERAGR`, `ZVH_ZZEPC`, `ZVH_ZZDMEP` on the shared type `ZI_DOM_FIXVAL_VH` (lines 266–277) | `DomainValue` / `DomainValueText` | Dropdown | `ZIDOMFIXVALVH` exists |
| 1.11, 1.12 | 459–494 | `zzpre_awd` Pre award communication; `zzpst_awd` Post award communication | `ZVH_ZPRE_AWD`, `ZVH_ZPST_AWD` | `DomainValue` / `DomainValueHigh`, `DomainValueText` | Dialog | Column `DOMAINVALUEHIGH` exists |
| 2 | 496–515 | `zznat_proc` Tender Process | `ZVT_NAT_PROC` | `TenderProcess` / `TenderProcessText` | Dropdown | `ZINATPROCVH` exists |
| 3 | 517–535 | `zzrelcode` Final Release Code | `ZVT_RELCODE` | `ReleaseCode` / `ReleaseCodeText` | Dialog | `ZIRELCODEVH` exists |
| 4 | 537–561 | `zzcpo` Contact Person; `zzindper` Indenting Person | `ZVT_PERNR` | `PersonnelNumber` / `EmployeeName` | Dialog | `GC_WITH_PERNR` (line 124, **off**) and `ZIPERNRVH` exists |
| 5 | 563–601 | `zztpi_add` Third Party Inspection address; `zzqad_det` QA Department; `zzport_con` Port Consignee; `zzult_con` Ultimate consignee | `ZVT_ADRC` | `AddressNumber` / `Name` | Dialog | `GC_WITH_ADRC` (line 126, on) and `ZIADRCVH` exists |
| 7 | 603–623 | `zgempo` GEM PO No. | `ZVT_GEM_ORDER` | `GemOrderId`; PO `Supplier` passed in as filter | Dialog | `ZIGEMORDERVH` exists |
| 6 | 625–635 | `zzpsa` PO Signing Authority | `C_PurOrdCreatedByValHelp` (SAP's own set, no new type) | `UserID` | Dialog | none |

Block 2, lines 496–515 — the pattern of every table-based block:

```
    " 2. Tender Process - table ZNAT_PROC through ZI_NAT_PROC_VH, dropdown
    IF structure_exists( 'ZINATPROCVH' ) = abap_false.
      gv_last_error = |{ gv_last_error }zznat_proc: ZINATPROCVH not active; |.
    ELSE.
    TRY.
        lo_vh_type = create_nat_proc_type( io_model ).
        lo_entity_set = lo_vh_type->create_entity_set( 'ZVT_NAT_PROC' ).
        set_vh_set_flags( lo_entity_set ).
        annotate_value_list( io_vocan_model = io_vocan_model
                             io_po_property = lo_po_type->get_property( 'zznat_proc' )
                             iv_property    = 'zznat_proc'
                             iv_label       = 'Tender Process'
                             iv_vh_set      = 'ZVT_NAT_PROC'
                             iv_vh_key      = 'TenderProcess'
                             iv_vh_text     = 'TenderProcessText'
                             iv_dropdown    = abap_true ).
      CATCH cx_root INTO DATA(lx_nat).
        gv_last_error = |{ gv_last_error }zznat_proc: { lx_nat->get_text( ) }; |.
    ENDTRY.
    ENDIF.
```

Private methods: `CREATE_DOM_FIXVAL_TYPE` (639–676), `CREATE_NAT_PROC_TYPE` (679–695), `CREATE_REL_CODE_TYPE`
(698–719), `CREATE_PERNR_TYPE` (722–747), `CREATE_GEM_ORDER_TYPE` (750–769) and `CREATE_ADRC_TYPE` (772–804)
create the entity type and its properties with `sap:label` and `sap:text` and call `BIND_STRUCTURE`;
`ADD_PROPERTY` (807–822); `STRUCTURE_EXISTS` (825–832) and `STRUCTURE_HAS_FIELD` (835–849) are the
pre-checks; `SET_VH_SET_FLAGS` (852–861) makes a set read-only, pageable and addressable.
`ANNOTATE_VALUE_LIST` (864–915) sets the value-list kind (`fixed_values` = dropdown, `standard` = dialog,
lines 867–871), writes the `Common.ValueList` record (lines 873–908: `Label`, `CollectionPath`,
`SearchSupported` false, a `ValueListParameterInOut` between the PO property and the key of the set, up to
two `ValueListParameterDisplayOnly`, and for GEM PO No. a `ValueListParameterIn`) and `UI.TextArrangement` =
`TextLast` (lines 910–914). `AddressNumber` and the GEM `Supplier` carry conversion exit `ALPHA` (lines 803
and 768).

Why the pre-checks: `BIND_STRUCTURE` is not validated when it is called; the name is resolved when the model
is built, outside any `TRY`. On 22.10.2026 a type bound to a view that was not active ended every request on
the service with `MESSAGE_TYPE_X` (ST22: `/IWBEP/CL_MGW_MED_MODEL_UTIL`, structure `ZINATPROCVH` does not
exist). Since version 12 each block checks its SQL view before it creates the type. Names handed to the model
API are literals or the CHAR types `TY_NAME40` / `TY_FIELD30` (lines 119–121): on this release that API does
not accept STRING, and a method parameter cannot carry `LENGTH`.

**Status:** version 15 (this file) active on OCQ on 23.10.2026.

### 4.5 `ZEI_MM_PO_VH_MPC` — `ZEI_MM_PO_VH_MPC.abap` (22 lines)

New enhancement implementation in the standard class `CL_MM_PUR_PO_MAINT_V2_MPC_EXT`, method `DEFINE`,
implicit enhancement option at the **end** of the method: insert after the final `ENDTRY.` (line 141) and
before `ENDMETHOD.` (line 143) — line numbers of the method as displayed on OCQ on 22.10.2026 (reference copy
on file, 149 lines including six header comment lines). `DEFINE` is redefined in the `_EXT` class and calls
`super->define( )` first, so the model is complete when the enhancement runs. Path: method `DEFINE` →
*Enhance* → *Edit → Enhancement Operations → Show Implicit Enhancement Options* → the option after the last
statement → *Create Implementation* → *Code* → name `ZEI_MM_PO_VH_MPC`, short text *PO custom field value
helps*. Between `ENHANCEMENT` and `ENDENHANCEMENT`, file lines 17–22:

```
*BOC By SAP_ABAP on 22/10/26
  " Value-help entity set + Common.ValueList for the EKKO custom fields.
  " Everything is inside TRY in the class: the PO model cannot be broken.
  zcl_mm_po_vh_mpc=>add_value_helps( io_model       = model
                                     io_vocan_model = vocab_anno_model ).
*EOC By SAP_ABAP on 22/10/26
```

**Status:** active on OCQ since 22.10.2026. The call was commented out for a short time that evening
(switch-off after the dump) and is active again: the sets are in the metadata of 23.10.2026.

### 4.6 `ZCL_MM_PO_VH_DPC` — `ZCL_MM_PO_VH_DPC.abap` (271 lines)

New global class, `PUBLIC FINAL`, static methods only. `GET_ENTITYSET` (lines 98–197) reads any of the added
sets from its CDS view by name and returns `ER_ENTITYSET` (a table with the SQL view's structure), `EV_COUNT`
(rows before paging) and `EV_SERVED` (`abap_false` = not one of these sets). Lines 109–136 resolve view,
structure and default sort — for a `ZVH_*` set the domain is the set name from its fifth character, for a
`ZVT_*` set `SET_SOURCE` (lines 200–226) — then append the dialog's filter with `AND` and create the result
table:

| Entity set | CDS view | Structure (SQL view) | Default sort |
|---|---|---|---|
| `ZVH_` + domain name | `ZI_DOM_FIXVAL_VH` | `ZIDOMFIXVALVH` | `VALUEPOSITION` |
| `ZVT_NAT_PROC` | `ZI_NAT_PROC_VH` | `ZINATPROCVH` | `SERIAL_NO` |
| `ZVT_RELCODE` | `ZI_REL_CODE_VH` | `ZIRELCODEVH` | `RELEASEGROUP` |
| `ZVT_PERNR` | `ZI_PERNR_VH` | `ZIPERNRVH` | `LASTNAME` |
| `ZVT_ADRC` | `ZI_ADRC_VH` | `ZIADRCVH` | `NAME` |
| `ZVT_GEM_ORDER` | `ZI_GEM_ORDER_VH` | `ZIGEMORDERVH` | `GEMORDERID` |

Lines 144–164, the page request — count, sort and cut on the database, needed for ADRC:

```
    lv_order = db_order_by( it_order     = it_order
                            iv_structure = lv_structure
                            iv_default   = lv_sort_field ).
    IF is_paging-top > 0 AND lv_order IS NOT INITIAL.
      SELECT COUNT(*) FROM (lv_view)
        WHERE (lv_where)                                                "ASSUMPTION A2
        INTO @ev_count.

      lv_rows = is_paging-skip + is_paging-top.
      SELECT * FROM (lv_view)
        WHERE (lv_where)
*       ORDER BY (lv_sort_field)
        ORDER BY (lv_order)
*       INTO TABLE @<lt_rows>
        INTO CORRESPONDING FIELDS OF TABLE @<lt_rows>   "v4: MANDT in the SQL view
        UP TO @lv_rows ROWS.

      /iwbep/cl_mgw_data_util=>paging( EXPORTING is_paging = is_paging
                                       CHANGING  ct_data   = <lt_rows> ).
      RETURN.
    ENDIF.
```

`DB_ORDER_BY` (lines 229–269) returns the dialog's `$orderby` when every property in it is a column of the
view, the default sort when there is no `$orderby`, and nothing otherwise. Without `$top`, or when the sort
cannot be mapped (lines 167–196), all matching rows are read, put in the default order, counted and paged in
memory. Both reads use `INTO CORRESPONDING FIELDS OF TABLE`, because the SQL view of a view over a
client-dependent table starts with `MANDT` and the CDS entity does not.

**Status:** version 3 active on OCQ on 23.10.2026. Version 4 (the two defects behind *No data found* in the
address dialog) and version 5 (this file: a sort on `TenderProcess`, which is not a view column) were
delivered on 23.10.2026; an activation entry for version 5 is not recorded.

### 4.7 `ZEI_MM_PO_VH_DPC` — `ZEI_MM_PO_VH_DPC.abap` (49 lines)

New enhancement implementation in the standard class `CL_MM_PUR_PO_MAINT_V2_DPC_EXT`, method
`/IWBEP/IF_MGW_APPL_SRV_RUNTIME~GET_ENTITYSET`, implicit enhancement option at the **start** of the method:
insert directly after the `METHOD` statement, before `INCLUDE mm_pur_odata_check_entity`. The source of that
method is not on file, so no further line number is given. The block answers requests on the `ZVH_*` /
`ZVT_*` sets and leaves the method; every other entity set falls through to SAP's code unchanged.
`get_osql_where_clause_convert( )` hands over the dialog's `$filter` as an Open SQL condition, so the filter
runs on the database. Content between `ENHANCEMENT` and `ENDENHANCEMENT`: file lines 25–49, of which lines
25–28 and 49 are the change markers and a comment; lines 29–48:

```
  IF iv_entity_set_name CP 'ZVH_*' OR iv_entity_set_name CP 'ZVT_*'.
    DATA lv_zvh_count  TYPE i.
    DATA lv_zvh_served TYPE abap_bool.

    zcl_mm_po_vh_dpc=>get_entityset(
      EXPORTING iv_entity_set_name = iv_entity_set_name
                iv_osql_where      = io_tech_request_context->get_osql_where_clause_convert( ) "A3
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
```

**Status:** active on OCQ since 22.10.2026 (versions 1 and 2, which read the fixed-value view inside the
enhancement). Version 3 — this file, dispatch to the class — was delivered on 22.10.2026; its activation is
not separately recorded. The `ZVT_*` sets are served only through it.

## 5. Requirement mapping

| Requirement (source) | Implemented by |
|---|---|
| Custom fields of purchase order, requisition and contract available to the Fiori apps (issue 0) | The 26 DDL sources of `OCQK901357`; PO header: `ZC_PURCHASEORDERTP_EXT`, 84 elements (4.2) |
| Supplier Contact, Supplier Email, File No. and GEM PO No. visible on the PO object page (issue 1) | `ZC_PURCHASEORDERTP_EXT` lines 125–138 and 164–167, `@UI.identification` positions 230–260 — **not active as far as recorded** |
| F4 as in the GUI on the fixed-value fields: Inspection Type first, then nine more (issue 3) | `ZI_DOM_FIXVAL_VH`; `ZCL_MM_PO_VH_MPC` blocks 1.1–1.10 (lines 279–457); `ZCL_MM_PO_VH_DPC` lines 109–114 |
| The dropdown shows key and description together (issue 3) | `sap:text` on the key property (for example `ZCL_MM_PO_VH_MPC` line 654) and `UI.TextArrangement` = `TextLast` (lines 910–914) |
| Pre / Post award communication: the interval 001–100 visible as in the GUI F4 (issue 3) | `DomainValueHigh` (`ZI_DOM_FIXVAL_VH` line 62); blocks 1.11 and 1.12 (lines 459–494) |
| F4 on Tender Process: the rows of `ZNAT_PROC` with `STATUS = 'active'` (issue 2) | `ZI_NAT_PROC_VH`; block 2 (lines 496–515); `SET_SOURCE` lines 203–206 — **not confirmed working** |
| F4 on Final Release Code (issue 3) | `ZI_REL_CODE_VH`; block 3 (lines 517–535) |
| F4 on the four address-number fields (issue 3, decided 23.10.2026) | `ZI_ADRC_VH`; block 5 (lines 563–601); database paging in `ZCL_MM_PO_VH_DPC` lines 138–165 |
| F4 on GEM PO No. restricted to the supplier of the PO, as GUI search help `ZGEM_ORDER` (issue 3) | `ZI_GEM_ORDER_VH`; block 7 (lines 603–623); `ValueListParameterIn` (lines 902–908) |
| F4 on PO Signing Authority, a user ID (issue 3) | Block 6 (lines 625–635): annotation against SAP's own set `C_PurOrdCreatedByValHelp`, no new view |
| F4 on Contact Person and Indenting Person (issue 3) | `ZI_PERNR_VH`; block 4 (lines 537–561) — built, **switched off** (`GC_WITH_PERNR`, line 124) until the HR decision |
| No modification of standard objects; the app stays on its service (issue 3, route chosen 22.10.2026) | `ZEI_MM_PO_VH_MPC` and `ZEI_MM_PO_VH_DPC`, implicit enhancements only |
| The PO service must keep working when a value-help view is missing (dump of 22.10.2026) | `STRUCTURE_EXISTS` / `STRUCTURE_HAS_FIELD` (lines 825–849) before each block; a `TRY` per block |
| F4 on For MSE (`zzmse`) and Collective Number (`zzsubmi`) (issue 3) | **Not built** — open point 7 |
| Validity Start / End date visible and editable in the app (issue 4) | **Not built** — open point 9 |

## 6. Test scenarios

URLs are relative to `/sap/opu/odata/sap/MM_PUR_PO_MAINT_V2_SRV/` in the Gateway Client (`/IWFND/GW_CLIENT`),
client 500. *Actual* is filled only where a result with its date is on record.

| # | Input | Expected | Actual |
|---|---|---|---|
| 1 | `$metadata` after step 6 of 4.1 | The 12 `ZVH_*` sets, `ZVT_NAT_PROC`, `ZVT_RELCODE`, `ZVT_ADRC`, `ZVT_GEM_ORDER` and their entity types; `Common.ValueList` on the 20 PO properties switched on in 4.4 | 23.10.2026: the 12 `ZVH_*` sets, `ZVT_RELCODE`, `ZVT_ADRC`, `ZVT_GEM_ORDER` and their types present; 18 `zz*` properties carry `Common.ValueList`. `ZVT_NAT_PROC` and type `ZI_NAT_PROC_VH` absent, `zznat_proc` without annotation. Reported later the same day: the type is now in the metadata; set and annotation not re-checked |
| 2 | `ZVH_ZT_NATURE?$format=json` | Ten rows, 1 *ST - OEM* to 10 *Open Tender*, in position order | 22.10.2026: ten rows in position order |
| 3 | App, PO in edit mode: F4 on Inspection Type | Dropdown with 1 *Source Inspection* and 2 *Destination Inspection*, key and description | 22.10.2026: working, dropdown with key and description (class version 7) |
| 4 | App: F4 on Nature of tender, Bidding System, Tender Duration type, Vendor Category, Inspection Authority, Arbitration cases, Bidder Agreement, EPC approval OLD Value, DMEP | Dropdown with the fixed values of the field's own domain | 22.10.2026 (class version 8): no F4 on the nine fields, corrected in version 11. 23.10.2026: Bidding System shows its dropdown; the other eight are not individually recorded |
| 5 | App: Arbitration cases, choose *No Arbitration* (blank key), save | The blank value is accepted and stored | Not yet run |
| 6 | App: F4 on Pre award communication and Post award communication | Dialog with one row: Value 001, Upper Value 100, *Validate the ranges from 1 to 100* | 22.10.2026 (view version 3): text shown, Value and Upper Value blank; corrected in view version 4, re-test not recorded |
| 7 | `ZVT_NAT_PROC?$format=json`; app: F4 on Tender Process | The 14 rows of the GUI F4; dropdown in the app | 23.10.2026: no dropdown on the field (set missing from the metadata, see test 1). URL test not yet run |
| 8 | `ZVT_ADRC?$top=5&$inlinecount=allpages&$format=json` | Five rows, address numbers without leading zeros, `__count` filled | Not yet run |
| 9 | App: F4 on the four address fields; filter by name or city | Dialog lists the addresses and pages without reading ADRC whole | 23.10.2026 (DPC class version 3): dialog opens, *No data found*; corrected in versions 4 and 5, re-test not recorded |
| 10 | `ZVT_RELCODE?$format=json`; app: F4 on Final Release Code | Dialog with release group, release code and description | Not yet run |
| 11 | App: F4 on GEM PO No. on a PO with a supplier | Dialog lists only the GEM orders of that supplier | Not yet run |
| 12 | App: F4 on PO Signing Authority | Dialog on SAP's set `C_PurOrdCreatedByValHelp`, the user ID is taken over | Not yet run |
| 13 | Any F4 field: pick a value, save the PO, SE16N on EKKO | The key is stored in the EKKO field; display mode shows key and description | Not yet run |
| 14 | A value-help view is not active when the model is built | Service and app keep working; only that field has no F4; reason in `GV_LAST_ERROR` | 22.10.2026 (class version 11, no pre-check): every request HTTP 500 `MESSAGE_TYPE_X`; app restored by commenting out the call. 23.10.2026 (version 15): `ZVT_NAT_PROC` skipped, all other sets in the metadata, app in use |
| 15 | `ZC_PURCHASEORDERTP_EXT` activated; open a PO in the app | Supplier Contact, Supplier Email, File No. and GEM PO No. on the object page after DMEP | Not yet run — the change was not in the system copy of 22.10.2026 |

## 7. Open points

1. **Transport and package.** No transport request and no package are recorded for the ten objects of 19–23.10.2026; the package of the 26 DDL sources is not recorded either. Whether `OCQK901357` is released, and which systems it has reached, is not known. Nothing is recorded for any system other than OCQ 500.
2. **The other 25 DDL sources.** Only their names are on file. Base view, field list and consuming app of each are to be read from the system. For `ZI_PURCHASEORDER`, `ZI_PURCHASEORDERITEM`, `ZR_PURCHASINGDOCUMENT` and `ZR_PURCHASINGDOCUMENTITEM` (no `_EXT` suffix) it is not known whether they are extensions or views of their own.
3. **`ZC_PURCHASEORDERTP_EXT`.** (a) Positions 230–260 are not active as far as recorded; compare a fresh system copy with the delivered source before pasting. (b) 68 elements have no `@UI.identification`, to be decided field by field. (c) Position 170 is used twice (`zzport_con`, `zzult_con`). (d) The 24 address text fields (`zult*`, `zinv*`, `zins*`, `zpay*`) carry the generic labels of their data elements (Name 1, Street, …) and need `@EndUserText.label`. (e) Separate sections need `@UI.facet`, which an `extend view` cannot add, and `C_PurchaseOrderTP` carries no `@Metadata.allowExtensions`. (f) The `@Consumption.valueHelpDefinition` on `zzinsp_typ` (line 52) is left from the first approach; keep or remove to be decided.
4. **Tender Process.** Confirm in ADT that `ZI_NAT_PROC_VH` is active and that SE11 shows `ZINATPROCVH`; then steps 6 and 7 of 4.1 and tests 1 and 7. If the activation fails, the SE11 field list of `ZNAT_PROC` is needed (`STATUS` and `NAT_PROC_DESC` were never confirmed). If the URL returns no rows, the literal `'active'` does not match the table content.
5. **Employee value help.** `ZI_PERNR_VH` would show employee names to every user of the PO app without an HR authorisation check. Decision of HR and the functional consultant pending; if a check is wanted, an access control (DCL) on the view is a further object. Until then `GC_WITH_PERNR` stays `abap_false`.
6. **Address value help.** The result after DPC class versions 4 and 5 is not recorded (tests 8 and 9). Whether GUI search help `ADMC` restricts the addresses, for example by address group, is to be confirmed in SE11; if it does, the same condition goes into `ZI_ADRC_VH`.
7. **`zzmse` and `zzsubmi`.** The GUI F4 comes from `ZMSE_EKKO` (module `pop_up_mse`) and from the foreign key to `ZMM_PUR_TENDER_D`. The field lists of both tables were not supplied, so no view exists.
8. **Assumptions in the code still to be proven in the app:** the property `Supplier` of the PO header as filter of the GEM dialog; `UserID` as key of `C_PurOrdCreatedByValHelp`; conversion exit `ALPHA` on `AddressNumber` and on the GEM `Supplier` (numbers without leading zeros in the dialog and in its filter); `ORDER_ID` + `LIFNR` unique in `ZGEM_ORDERDET`.
9. **Validity Start / End date (issue 4).** `C_PurchaseOrderTP` hides `ValidityStartDate` and `ValidityEndDate` with `@Consumption.hidden: true` (lines 681–684 of the standard source), so they are not in the service. Options on record: re-expose them under new names in `ZC_PURCHASEORDERTP_EXT` (display certain, save unproven), or bypass the client's validity checks for non-GUI processing in BAdI `ME_PROCESS_PO_CUST` (tracked separately). A test of 26.10.2026 showed that `KDATB` / `KDATE` are already defaulted from the custom Scheduled Work Start / End dates at save. Decision pending with the functional consultant; nothing is built.
10. **Approved PO opens in the classic transaction.** In the same test the approved PO 5300000069 opened in ME23N (SAP GUI for HTML) from the app — the standard feature check behind `IsAdvancedPurchaseOrder`. Which check fails is not established; outside the scope of these objects.
11. **Enhancements in SAP classes.** Both implementations are enhancements, not modifications, but they sit in classes generated by SAP and must be re-checked in SPAU_ENH after every note or support package that touches `CL_MM_PUR_PO_MAINT_V2_MPC_EXT` or `CL_MM_PUR_PO_MAINT_V2_DPC_EXT`.
12. **Alternative route.** SEGW shows a customer project `ZMM_PO_MAINTAIN_EXT1` (*Manage Purchase Orde…*) that has not been opened. If it is a redefinition of `MM_PUR_PO_MAINT_V2_SRV`, the value-help views could be added there as referenced data sources instead of by enhancement.
13. **One-off error.** On 22.10.2026 the URL of `ZMM_PUR_PO_MAINT_V2_SRV` answered once with `/IWFND/MED/170` (no service found for that name); the cause is not established. The Gateway Client tests use the external name `MM_PUR_PO_MAINT_V2_SRV`.
14. **Scope.** Value helps for the custom fields of PO items, purchase requisitions and purchase contracts are not part of this work.
