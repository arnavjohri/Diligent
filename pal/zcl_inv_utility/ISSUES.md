# ZCL_INV_UTILITY — ISSUES

| # | Date | Issue | Cause | Fix | TR | Status |
|---|------|-------|-------|-----|----|--------|
| 1 | 12/10/26 | AR / GL upload: local (or group) currency amounts do not balance, document currency does, no validation error. | In `validate_inv_data_ar` and `validate_inv_data_gl` the local / group checks sat inside `IF loc_curr IS NOT INITIAL AND gp_curr IS NOT INITIAL`. One code blank skipped every local / group check. The four totals were inline `DATA(...)` inside that branch and were never cleared, so a skipped document compared the previous document's totals. One combined IF with one message for all three currencies. | Both methods: totals declared explicitly and CLEARed per document; local and group validated in separate blocks, each only when its own code is filled; amount-without-code is now an error; balance check split into three IFs with currency-specific messages. PHP / USD hardcode kept as is. | — | Corrected, awaiting Arnav's test |
| 2 | 07/12/26 | GL upload, mail "JV Uploaded with Unbalanced Debit & Credit" (file `DOC - NOV 2026-OUTSTATION-LTO.xlsx`): the Excel balances, the parked document is short of one credit line. | Excel row 720 (line 715, Document 01, G/L 22430110, profit centre PAXPPS, PHP 255,915.00) has a stray backtick in the WBS Element cell. `validate_inv_data_gl` builds a line item from ONE of cost centre / profit centre / WBS (IF / ELSEIF chain) but looks its amount up with all three, so a line with two of them filled gets amount 0. The balance check runs on the Excel rows before the build and nothing re-checks the built lines; the park request (`doc_status = '2'`) is accepted out of balance. Original code, outside the 12/10/26 blocks. Not the posting enhancement (`UPDATE_AMOUNT` only overwrites DMBTR / DMBE2 on existing lines). | `validate_inv_data_gl`: every line of the document is checked; more than one of cost centre / profit centre / WBS filled is an error naming the line and the three values, nothing is built. Build chain and amount lookup unchanged. **Built on the repo copy of 12/10/26, no fresh download.** | — | Delivered for test, not syntax-checked. Cause read from the code and the Excel; not yet confirmed on the parked document (FBV3: Dr - Cr should be 255,915.00) |

## Open

- 07/12/26: the same IF / ELSEIF chain exists in `validate_inv_data_ar` and `validate_inv_data_copy`. Their amount
  lookup was not traced; the new check is in the GL method only.
- 07/12/26: no check on the built lines (an item with amount 0, or built total not zero) before `ZFM_INV_DOC_CHECK`.
- 07/12/26: second case with the same symptom, parked document 1200002960 (CAD, "NOV2026 MSIS HANDLING", credit short
  by 73,530.00). Its upload file has not been supplied; cause not established.
- Hardcoded PHP / USD (see NOTES). Decide whether to read T001 / ledger currencies.
- Rate check (document amount × TCURR rate vs supplied local amount) if the business
  wants wrong-but-balanced local amounts caught.
- `lv_no_curr` behaviour when only one of local / group is supplied (zero-amount type
  30 lines sent to the BAPI).
