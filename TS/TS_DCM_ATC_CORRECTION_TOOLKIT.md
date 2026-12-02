# Technical Specification (TS) — DCM ATC Remediation: Offline Correction Toolkit and SFP Procedure

| | |
|---|---|
| **Client / project** | DCM — S/4HANA conversion, ATC remediation |
| **System** | HG1, client 100 (development) |
| **Scope** | Tooling and working procedure for correcting ATC findings in Adobe form interfaces |
| **Objects** | Python and PowerShell tools in the work folder `DCM_ATC_Adobe`; supporting report `ZR_PROGRAM_DOWNLOAD` |
| **Location** | `Downloads\DCM_ATC_Adobe` on the consultant's laptop — **not in the git repo** |
| **Runtime** | Python standard library only, run as `python -I`; Windows PowerShell for the clipboard helpers |
| **Author** | Arnav Johri |
| **Work done** | 21.11.2026 – 22.11.2026 |
| **TS date / version** | 23.11.2026 / 1.0 |
| **Status** | In use. Applied to 93 interfaces; one interface prepared and not applied |

## 1. Purpose

ATC reports the Adobe form findings against generated includes, which cannot be edited; each
fix has to be made in the form interface in SFP. This document describes the toolkit that
prepares the corrections offline and the fixed procedure used to put each one into SFP, so
the same run can be repeated on another result or picked up by someone else.

What was corrected, and the rule per finding type, is in `TS_DCM_ATC_ADOBE_FORM_INTERFACES`.

## 2. Design principles

- **Correct the real text.** The engine runs on the code copied out of SFP, not on the generated include. The two differ in empty lines, and the SFP text is what gets pasted back.
- **Prove before paste.** Each corrected text is checked offline: only change blocks and pseudo-comment lines may differ from the original.
- **Prove after paste.** The code is copied back out of SFP and compared line by line with the prepared file before anything is saved.
- **Nothing is saved on doubt.** A mismatch or a syntax error ends with `/nSFP`, which discards the change.
- **No third-party packages.** Workbooks are written with `zipfile` and XML.

## 3. Work folder

| Path | Contents |
|---|---|
| `tools\` | Scripts and their data files (section 4) |
| `src\` | `ALL_OBJECTS.txt` (single-file download of the generated includes), DDL texts of `I_OperationalAcctgDocItem` and `I_SDDocumentMultiLevelProcFlow` |
| `original\` | 141 downloaded sources, one file per include |
| `corrected\` | 96 files produced from the generated code — superseded by `interfaces\` |
| `interfaces\` | 95 `.sfp.abap` (code as copied from SFP), 95 `.corrected.abap` (what is pasted), `manifest.json`, `pass2_log.txt`, `manual_adjustments.txt` |
| Folder root | `ATC_Adobe_Correction_Log.xlsx`, `FPCONTEXT_forms.xlsx` |

Related files in Downloads: `ATC_Adobe_Forms.xlsx`, `ATC_Adobe_Forms_earlier_fixes.xlsx`,
`ATC_Adobe_Forms_with_lines.xlsx`, `ATC_Adobe_Report.docx`.

## 4. Tools

### 4.1 Preparation and correction (Python)

| Script | Input | Output / purpose |
|---|---|---|
| `parse_report.py` | The ATC "Generate report" `.docx` | `sfpf_findings.json`: the 2,995 SFPF findings with priority, title, message, object, package, include, line and detail |
| `split_sources.py` | `src\ALL_OBJECTS.txt` | One `.abap` file per include in `original\`; checks the line numbering |
| `abaplib.py` | — | Helpers: mask literals and comments, find statement boundaries |
| `fix_engine.py` | A code segment and its findings | Corrected lines and a log entry per finding. The correction engine (section 5) |
| `finalize.py` | Engine output, `fix_log.json`, `form_interface.json` | Corrected files and `ATC_Adobe_Correction_Log.xlsx` (sheets Findings, Interfaces, Open Items); checks for open statements and lines over 255 characters |
| `verify.py` | Original and corrected texts | Independent check that only change blocks and pseudo comments differ |
| `compare_one.py` | One SFP text and its interface name | Compares the SFP text with the generated `%GLOBAL_INIT` body, remaps the finding lines, runs the engine on the real text |
| `correct_all.py` | The work folder | The same for every `interfaces\<NAME>.sfp.abap`; writes `<NAME>.corrected.abap` and `manifest.json` |
| `bseg_cds.py`, `left_pseudo.py`, `vbfa_orderby.py` | The `interfaces\` folder | One-off patches on the corrected texts for decisions taken after the main run |
| `bseg_pseudo.py` | The `interfaces\` folder | One-off patch that was withdrawn; its output never reached HG1 |

Data files in `tools\`: `sfpf_findings.json`, `form_interface.json` (from FPCONTEXT: 166
forms, 118 interfaces), `fix_log.json`.

### 4.2 Clipboard helpers (PowerShell)

| Script | Purpose |
|---|---|
| `clip_save.ps1 <name>` | Saves the clipboard to `interfaces\<name>.sfp.abap`, prints characters and lines, then sets the clipboard to a marker. Reports FAILED if the clipboard did not change |
| `clip_load.ps1 <name>` | Loads `interfaces\<name>.corrected.abap` into the clipboard |
| `clip_mark.ps1` | Sets the clipboard to the marker `__CLAUDE_MARKER__` |
| `clip_verify.ps1 <name>` | Compares the clipboard with the corrected file line by line; prints and logs VERIFIED, VERIFY MISMATCH or VERIFY FAILED |
| `p2_log.ps1 <name> <status>` | Appends a status line to `pass2_log.txt` |

The marker is what makes a failed copy visible: if the clipboard still holds the marker after
a copy, nothing was copied.

## 5. Correction engine (`fix_engine.py`)

Entry point: `process_segment(seg_lines, finds, name)` returns the new lines and a log.

| Part | Role |
|---|---|
| `parse_select`, `render_select` | Take a SELECT statement apart and write it back in the target form |
| `plan_statement` | Chooses the fix for one statement from the findings on it |
| `plan_sort_at` | Places the `SORT` before DELETE ADJACENT DUPLICATES and AT ... ENDAT |
| `plan_currency` | Replaces the currency conversion function call |
| `form_ranges`, `balance` | Locate FORM boundaries; check that statements and blocks stay balanced |

Constants that hold the decisions:

| Constant | Value |
|---|---|
| `AUTHOR` | `SAP_ABAP1` |
| `DATE` | `21.11.2026` |
| `VIEW_SWAP` | KONV to `v_konv`; J_1BBRANCH to `p_businessplace` |
| `TABLE_SWAP` | J_1IMOCUST to `kna1`; J_1IMOVEND to `lfa1` |
| `KONV_KEY` | ORDER BY fields for single-row KONV reads |
| `BSEG_MAP`, `VBRP_MAP` | BSEG and VBRP field to CDS element |

Results of the checks on the main run:

| Check | Result |
|---|---|
| `verify.py` on the generated code | 135,315 lines untouched, 894 change blocks, 342 pseudo lines, structure balanced |
| `correct_all.py` on the real SFP texts | 95 texts read, 94 changed, 0 problems |
| Change blocks across the 95 corrected texts | 896 (includes the WCM text that was not applied) |

## 6. One-time preparation

1. In ATC, open the result, select all rows, Export → "Generate report and store as local file". The plain Excel export has no include or line number; the report does.
2. Run `parse_report.py` on the report to get the findings with include and line.
3. Download the generated includes with `ZR_PROGRAM_DOWNLOAD` in HG1: "Main objects only" unticked, line numbers on, one file. The run covered 141 source objects and 531,311 lines.
4. Run `split_sources.py` to split the download into one file per include.
5. Read table FPCONTEXT (NAME, STATE = 'A', INTERFACE) to map each form to its interface.

## 7. Procedure per interface

1. Work in an own SAP window (System → New GUI Window), never in the consultant's window.
2. **Read-only pass.** SFP → Interface → name → Display → double-click Code Initialization → click a code line → Ctrl+A, Ctrl+C → `clip_save.ps1`.
3. Run `correct_all.py`. It proves the SFP text equals the downloaded code apart from empty lines, corrects the real text, and proves that only change blocks and pseudo lines differ.
4. `clip_load.ps1` → SFP → Change → confirm the repair notice → double-click Code Initialization twice → click a code line → Ctrl+A → wait 1–2 seconds → Ctrl+V.
5. `clip_mark.ps1` → Ctrl+A, Ctrl+C → `clip_verify.ps1` must print VERIFIED.
6. Ctrl+F2 must show "No syntax errors found".
7. Activate (Ctrl+F3). The transport prompt must show `HG1K900067` "ATC Fix". In the activation list select only the interface's own row. Wait for "Object(s) activated", then log it with `p2_log.ps1 <interface> ACTIVATED`.
8. On any mismatch or syntax error: cancel the prompt and leave with `/nSFP`. Nothing is saved.
9. **Recheck.** ATC → Manage Results → open the result → filter Object Type = SFPF → double-click the Total row → select all → right-click → Recheck. About 10 minutes for 137 forms. The forms do not need regenerating first.

Special cases:

- `Z_PO_ADB` and `Z_PO_ADB_BIND` also have FORM Routines; these are pasted separately.
- `ZTON_HT_CIR_INTERFACE` has an extra Tables node in the tree.
- To regenerate a form without changing it: SE37, test `FP_FUNCTION_MODULE_NAME` with `I_NAME` = form name.

## 8. Incidents and the rules they produced

| Incident | Rule now followed |
|---|---|
| Keystrokes landed in the consultant's Transport Organizer window. The request list looked unchanged | Screenshot before every step; work only in an own SAP window |
| A batch of keystrokes landed on the SE38 start screen | Verify the screen before sending a batch |
| A paste went into the Import parameter grid instead of the code (`ZFORM_TK11_APPROVED1`; caught as a verify mismatch) | Double-click the code node twice before pasting |
| On large texts the paste replaced the code with a single character (`Z_SALE_NOTE`) | Wait 1–2 seconds between Ctrl+A and Ctrl+V or Ctrl+C |
| The input-history dropdown opened the wrong interface (`Z_SALE_NOTE_0700` instead of `Z_SALE_NOTE`) | Press Delete after the name, click an empty area, check the name before Change |
| ORDER BY on a STRING or RAWSTRING column failed the syntax check (`ZFI_CUSTOMER_INV`, `ZSD_EWAY_BILL_B2C`) | Adjust by hand and log it in `manual_adjustments.txt` |
| `correct_all.py` doubled a pseudo comment (`"#EC CI_USAGE_OK["#EC CI_USAGE_OK[n]]`) | Note number restored from the finding detail; output re-verified |
| Text the consultant had copied was pasted into an interface (`ZFIL_TAX_FJOC_A`); caught before saving | Reload the clipboard immediately before each paste; the consultant does not copy while a batch runs |
| The correction's own `ORDER BY PRIMARY KEY` on VBFA produced five new P1 findings | Never ORDER BY PRIMARY KEY on VBFA; use explicit fields |
| The session worked in the consultant's only HG1 window | Open an own window first, every time |

In every case where a paste or copy failed, nothing was saved.

## 9. Constraints

- **One Windows session, one operator.** SAP GUI is driven with the same mouse, keyboard, focus and clipboard as the consultant. A second monitor or a virtual desktop does not change that; a second machine, a virtual machine or a cloud desktop does.
- SAP GUI security popup: "Allow once" only, never "Remember My Decision".
- No P1 pseudo comment without approval. At activation, only the object being corrected is selected.
- Sources are stored as downloaded. The generated includes are never edited.

## 10. Supporting report ZR_PROGRAM_DOWNLOAD

`ZR_PROGRAM_DOWNLOAD` is the consultant's mass-download report. It exists in HG1 (created
21.11.2026) and produced the include download in section 6.

On 21.11.2026 the report was run in the debugger on system OCD, client 500, with variant
TEST. The program was not changed and the variant was not saved. Observations:

| # | Observation | Status |
|---|---|---|
| D1 | The result list shows 990 lines where the source has 984. Line 499 overwrites the line count with the output file size (5 header lines + 1 footer) | Open |
| D2 | Line 244: the package selection reads only CLAS from TADIR, so interfaces (INTF) are never picked up despite the "Take classes / interfaces" checkbox | Open |
| D3 | `show_log` counts every row that is not OK under "Not found" | Open |
| D4 | `OPEN DATASET` in `write_file` has no exception handling | Open |
| D5 | "OPEN DATASET failed" never appears with variant TEST. Proven: with "Download to PC" set, line 905 takes the GUI_DOWNLOAD branch and skips the server branch (lines 921–935). With "Write to application server" and a folder that does not exist, line 923 returns SY-SUBRC = 8 and the message is shown | Explained, by design |

D1 to D4 were found and reported; the decision was "not now". None is fixed.

## 11. Open points

| # | Open point | Owner |
|---|---|---|
| O1 | The toolkit and all prepared texts exist only in `Downloads\DCM_ATC_Adobe`. Decide whether they move into the repo | Arnav |
| O2 | `DATE` in `fix_engine.py` is fixed at 21.11.2026. Lines edited on 22.11 inside existing blocks carry the 21.11 marker | Arnav |
| O3 | `AUTHOR` = `SAP_ABAP1` was assumed from the HG1 user and never confirmed | Arnav |
| O4 | `interfaces\WCM_IF_WCM_OBJECT__CODE_INITIALIZATION.corrected.abap` is prepared and not applied | Arnav |
| O5 | `pass2_log.txt` has no ACTIVATED line for the second activation of `ZSD_LD05_SCR_A` | Arnav |
| O6 | `ZR_PROGRAM_DOWNLOAD` defects D1–D4 | Arnav |
| O7 | The later decisions (BSEG tax fields to CDS, the three pseudo comments, VBFA) were applied by one-off patch scripts on the corrected texts. Check whether a fresh run of the engine reproduces them before reusing it | Arnav |

## 12. Change log

| Date | Change |
|---|---|
| 21.11.2026 | `ZR_PROGRAM_DOWNLOAD` debugged on OCD; defects D1–D4 noted |
| 21.11.2026 | Report parser, source splitter and correction engine built; first offline run on the generated code |
| 21.11.2026 | Switched to correcting the real SFP text; clipboard helpers and `correct_all.py` added; procedure proven on `ZFEN_INS_INV_FRM` |
| 21.11.2026 | `bseg_cds.py` added after the CDS field check |
| 22.11.2026 | `left_pseudo.py` and `vbfa_orderby.py` added |
| 23.11.2026 | TS written from the session record and the work folder |
