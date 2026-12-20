# Issues - ZPS_BUKRS_AUTH

Running log: issue -> cause -> fix -> TR -> date. Newest last.

| Date | Issue | Cause | Fix | TR |
|---|---|---|---|---|
| 20/12/26 | Users can see and process projects of other company codes in CJ20N and CJI3 | Standard has no company code check there (KBA 2542789, note 896531) | Object Z_PS_BUKRS checked in exits of CNEX0002 and COOMEP01. Object, class ZPS and CMOD project ZPSBUKRS (inactive) created in DS4; includes being pasted by hand, not yet syntax-checked | DS4K910200 |
