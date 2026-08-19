/* Adapted from LPAU/SAS-Repo MD_Bighorn_382.sas, lines 932-948.
   The original filters ClosingBal2 down to the MD Bighorn pipeline (PL)
   records for tax jurisdiction 382, keeps only invoiced/non-abandoned
   ('A') linear properties, builds the composite Lic_Line license/line/
   jurisdiction key with catx()+input(), then PROC EXPORTs the result to
   a hardcoded Windows GIS share path for joining in ArcMap. The DATA-step
   filter chain and the Lic_Line catx()/input() expression are copied
   verbatim; ClosingBal2 is replaced with a small mock table shaped like
   the columns the KEEP= list in &TJ.PL1 selects, and the hardcoded
   "C:\_LOCALdata\...\Alpasfile\pl\..." export target is swapped for a
   relative path (the substitution this bundle needed, since that share
   only exists on the author's machine). */

%let TJ = MD_Bighorn;
%let TJID = 382;

data ClosingBal2;
  length PtCode $4 AsmntYr 8 AsmntVint $10 LpauID 8 AsseId 8 TaxJurid 8 TJName $30
         AsmntJurID 8 Acc $6 AsseName $30 TJtype $4 PROP_QTY 8 PctT 8 PctE 8 PctG 8
         SchaBaseCost 8 SchbFctr 8 SchcFctr 8 SchdFctr 8 Asmnt 8 AsmntT 8
         InvNalFlag $1 SIMS_EUB_ID 8 EUB_LICENSE_NO $9 EUB_LINE_NO 8
         LICENSED_LENGTH 8 PROPERTY_LENGTH 8 PIPELINE_STATUS_CODE $2
         MAX_OPER_PRESSURE 8 OUTSIDE_DIAMETER 8;
  input PtCode $ AsmntYr AsmntVint $ LpauID AsseId TaxJurid TJName $ AsmntJurID
        Acc $ AsseName $ TJtype $ PROP_QTY PctT PctE PctG SchaBaseCost SchbFctr
        SchcFctr SchdFctr Asmnt AsmntT InvNalFlag $ SIMS_EUB_ID EUB_LICENSE_NO $
        EUB_LINE_NO LICENSED_LENGTH PROPERTY_LENGTH PIPELINE_STATUS_CODE $
        MAX_OPER_PRESSURE OUTSIDE_DIAMETER;
  datalines;
PL 2016 ANNUAL 7831201 2001 382 MD_Bighorn 382 01PL TransAlta COMP 12.5 100 0 0 5000 1.0 1.0 1.0 62500 62500 A 1001 012345 3 12.5 12.5 05 900 12.0
PL 2016 ANNUAL 7831202 2002 382 MD_Bighorn 382 01PL BighornRes COMP 8.0 100 0 0 3000 1.0 1.0 1.0 24000 24000 A 1002 012346 1 8.0 8.0 05 850 10.0
PL 2016 ANNUAL 7831203 2003 382 MD_Bighorn 382 01PL OldLine COMP 5.0 100 0 0 1000 1.0 1.0 1.0 5000 5000 I 1003 012347 2 5.0 5.0 05 600 8.0
PL 2016 ANNUAL 7831204 2004 500 OtherJur 500 01PL Elsewhere COMP 3.0 100 0 0 900 1.0 1.0 1.0 2700 2700 A 1004 012348 1 3.0 3.0 05 700 6.0
;
run;

data PL_&TJ;
set ClosingBal2;
if ptcode="PL" and TaxJurid=&TJID  ;
run;

data &TJ.PL;
set PL_&TJ;
if InvNalFlag="A";
run;

data &TJ.PL1(keep=PtCode AsmntYr AsmntVint  LpauID AsseId TaxJurid TJName AsmntJurID Acc AsseName TJtype PROP_QTY PctT PctE PctG SchaBaseCost SchbFctr SchcFctr SchdFctr Asmnt AsmntT InvNalFlag SIMS_EUB_ID EUB_LICENSE_NO EUB_LINE_NO LICENSED_LENGTH PROPERTY_LENGTH PIPELINE_STATUS_CODE MAX_OPER_PRESSURE OUTSIDE_DIAMETER Lic_Line );
set &TJ.PL;
Lic_Line=catx("x",input(EUB_LICENSE_NO,best12.), EUB_LINE_NO,TaxJurid,AsmntJurID);/***Put SchD also if this one is exists in data-only for PL***/
run;

proc print data=&TJ.PL1 label;
  var LpauID AsseName EUB_LICENSE_NO EUB_LINE_NO Lic_Line;
  title "MD Bighorn pipeline (PL) records with composite Lic_Line key";
run;

/* export target swapped from the hardcoded C:\_LOCALdata\...\Alpasfile\pl\
   GIS share path to a relative one for this bundle */
proc export outfile="./output/&TJ.Pipeline.csv"
data=&TJ.PL1
dbms=csv replace;
run;
