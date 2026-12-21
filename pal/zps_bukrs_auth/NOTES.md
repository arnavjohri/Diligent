# ZPS_BUKRS_AUTH - NOTES

PAL, Project System. Users see and process only their own company code in CJ20N and CJI3.
CJ88 waits for SAP pilot note 1151783. Paste-only (CMOD exit includes + SU21 object).

## Confirmed in DS4 on 20/12/26 (display only, nothing created or changed)

| Exit | Include | Our code |
|---|---|---|
| EXIT_SAPLCNAU_001 project definition | ZXCN1U05 | check on SAP_PROJ-VBUKR |
| EXIT_SAPLCNAU_002 WBS element | ZXCN1U06 | check on SAP_PRPS-PBUKR |
| EXIT_SAPLCNAU_003 to 006 | ZXCN1U07 to ZXCN1U10 | return 'X' only |
| EXIT_SAPLCNAU_007 simulation version | ZXCN1U38 | return 'X' only |
| EXIT_SAPDBPSJ_001 (fields for logical DB PSJ) | ZXCN1U23 | leave empty |
| EXIT_SAPLKAEP_005 actual line items | ZXKAEPU05 | check on CS_RECORD-BUKRS, I_REP_OBJECT = 'PD' |

- SAP_X_ACTVT = 'X' means authorized (SMOD documentation of CNEX0002). An empty include would
  therefore block, which is why 003 to 007 carry code.
- MODACT: neither CNEX0002 nor COOMEP01 is in a CMOD project.
- TOBJ: no Z_PS_BUKRS. The SE38 search shows no ZXCN1U05, ZXCN1U06 or ZXKAEPU05.
- Note 896531 misprints two names: the parameter is I_REP_OBJECT, the domain is KAEP_OBJ.

## Scope and assumptions

- CNAU exits (ZXCN1U05/06) are limited to sy-tcode CJ20N and CJI3 (CJI3 checks ACTVT 03). CJ02, CJ03, CJ30, other reports and jobs are not checked.
- 21/12/26: testing showed CJI3 goes through the CNAU exits (ZXCN1U05/06), not ZXKAEPU05, so CJI3 was added to the sy-tcode condition. ZXKAEPU05 left as is.
- Any activity other than 01 and 03 is checked as 02.
- A blank company code is not checked.
- CJI3 checks the company code of the line item, which can differ from that of the WBS element.
- Code is not syntax-checked yet.

## Order

1. SU21: object Z_PS_BUKRS, fields BUKRS and ACTVT, activities 01, 02, 03.
2. Roles: security adds the object with the company codes. Before step 4, or users are blocked.
3. CMOD: one project with CNEX0002 and COOMEP01; create and paste the eight includes; activate them.
4. Activate the CMOD project.
5. Test with one user per company code.
