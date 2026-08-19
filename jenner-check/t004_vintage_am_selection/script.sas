/* Adapted from LPAU/SAS-Repo MD_Bighorn_382.sas, lines 317-351 and 922-930.
   The original PROC SQL builds AmId1/AmId2 (candidate assessment runs per
   property type, sorted by vintage sequence descending) from
   ALPAS.ALGV_ASMNT_METADATA joined to ALPAS.ALGV_CT_PUBLICATION_VINTAGE,
   then the DATA step "by AM_PT_ID descending PV_SEQUENCE_ORDER; if
   first.PV_SEQUENCE_ORDER = 1;" keeps only the latest-vintage run per
   property type - a BY-group first-observation dedup that recurs for
   every property class later in the program (SrOtClosingBal, WlClosingBal,
   PlClosingBal all follow the same "by LpauID; if first.LpauID = 1;"
   shape). It's copied verbatim below, with the two ALPAS Oracle views
   replaced by a small mock candidate-run table carrying the same columns
   (AM_PT_ID, PV_SEQUENCE_ORDER, AM_ASMNT_RUN_STATUS, AM_ID, AM_PV_ID) the
   original SELECT reads. The closing-balance AsmntJurID-fallback DATA step
   (lines 922-930) is also copied verbatim and run against the result. */

data AmId1;
  length AM_PT_ID 8 PV_SEQUENCE_ORDER 8 AM_ASMNT_RUN_STATUS $10 AM_ID 8 AM_PV_ID 8
         TaxJurid 8 AsmntJurID 8;
  input AM_PT_ID PV_SEQUENCE_ORDER AM_ASMNT_RUN_STATUS $ AM_ID AM_PV_ID TaxJurid AsmntJurID;
  datalines;
101 1899 DECLARED 5001 9001 382 382
101 1899 TRIAL    5002 9002 382 382
101 1000 DECLARED 5000 9000 382 382
102 2899 TRIAL    5010 9010 382 0
102 1899 DECLARED 5009 9009 382 400
103 1899 DECLARED 5020 9020 500 .
;
run;

proc sort data=AmId1;
  by AM_PT_ID descending PV_SEQUENCE_ORDER descending AM_ASMNT_RUN_STATUS descending AM_ID;
run;

/* Select the runs of interest based on sort sequence */
data VintageAm1;
set AmId1;
by AM_PT_ID descending PV_SEQUENCE_ORDER;
if first.PV_SEQUENCE_ORDER = 1;
run;

proc print data=VintageAm1 label;
  title 'MD Bighorn latest-vintage assessment run per property type (AmId1 -> VintageAm1)';
run;

/* closing-balance AsmntJurID fallback, copied verbatim from the original
   program's post-CB-macro cleanup step */
data closingbal1;
set VintageAm1;
if AsmntJurID in (.,0) then AsmntJurID=TaxJurid;
else AsmntJurID=AsmntJurID;
run;

proc print data=closingbal1 label;
  title 'MD Bighorn AsmntJurID fallback-to-TaxJurid check';
run;
