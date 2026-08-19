/* Adapted from LPAU/SAS-Repo MD_Bighorn_382.sas, lines 32-91 and 116-120.
   The original PROC SQL block joins three ALPAS Oracle views
   (ALGV_SIMS_STKHLDR_COMPCODE, ALGV_SIMS_STKHLDR, ALGV_SIMS_CURRENTSTKHLDR)
   to build four CNTLIN control tables ($EUBname, $SIMSco, SIMSname,
   SIMtype), each with a manually-inserted 'Unknown'/'9999' catch-all row,
   then feeds them straight into PROC FORMAT CNTLIN=. That CREATE TABLE /
   INSERT INTO / PROC FORMAT CNTLIN= logic is copied verbatim below; only
   the three ALPAS.* source views are replaced with small mock tables
   carrying the same columns the original SELECT list reads
   (COMP_CODE/STKHLDR_ID/STKHLDR_NAME/STKHLDR_TYPE_CODE), standing in for
   the live Oracle connection this program otherwise requires. */

data ALGV_SIMS_STKHLDR_COMPCODE;
  length COMP_CODE $5 STKHLDR_ID 8;
  input COMP_CODE $ STKHLDR_ID;
  datalines;
01PL  1001
02WL  1002
06ET  1003
;
run;

data ALGV_SIMS_STKHLDR;
  length STKHLDR_ID 8 STKHLDR_NAME $50;
  input STKHLDR_ID STKHLDR_NAME $ 10-59;
  datalines;
1001      TransAlta Pipelines Ltd
1002      Bighorn Resources Inc
1003      AltaLink Electrical Co
1004      Unassigned Stakeholder
;
run;

data ALGV_SIMS_CURRENTSTKHLDR;
  length STKHLDR_ID 8 STKHLDR_TYPE_CODE $4;
  input STKHLDR_ID STKHLDR_TYPE_CODE $;
  datalines;
1001 COMP
1002 COMP
1003 UTIL
1004 IND
;
run;

proc sql noprint;
/* SIMS data linking AEUB BA code, SIMS code, SIMS name */
    create table SIMSJoin as
        select p.COMP_CODE as AEUBcode Label = 'AEUBcode',
               p.STKHLDR_ID as SIMScode Label = 'SIMScode',
               c.STKHLDR_NAME as SIMSname Label = 'SIMSname'
        from ALGV_SIMS_STKHLDR_COMPCODE as p
        left join ALGV_SIMS_STKHLDR as c
		    on  p.STKHLDR_ID = c.STKHLDR_ID;
/* table linking AEUB BA code and SIMS name */
    create table EUBname
    as  select
        AEUBcode as start FORMAT = $CHAR5.,
        SIMSname as label FORMAT = $CHAR50.,
        ' ' as HLO format=$char1.,
        '$EUBname' as fmtname
    from SIMSJoin;
    insert into EUBname
        set start = ' ',
            label = 'Unknown',
            HLO = 'O',
            fmtname = '$EUBname';
/* table linking AEUB BA code and SIMS code */
    create table SIMScode as
        select AEUBcode as start FORMAT = $CHAR5.,
               SIMScode as label FORMAT = 8.,
               ' ' as hlo,
               '$SIMSco' as fmtname
        from SIMSJoin;
    insert into SIMScode
        set start = ' ',
            label = 99999,
            hlo = 'O',
            fmtname = '$SIMSco';
 /* table linking SIMS code and SIMS name */
    create table SIMSname as
        select  STKHLDR_ID as start FORMAT = 8.,
                STKHLDR_NAME as label FORMAT = $CHAR50.,
               ' ' as hlo,
               'SIMSname' as fmtname
        from ALGV_SIMS_STKHLDR
        order by STKHLDR_ID;
    insert into SIMSname
        set start = .,
            label = 'Unknown',
            hlo = 'O',
            fmtname = 'SIMSname';
/* SIMS Stakeholder type*/
    create table SIMtype as
    select  STKHLDR_ID as start FORMAT = 8.,
            STKHLDR_TYPE_CODE as label FORMAT = $CHAR4.,
           ' ' as hlo,
           'SIMtype' as fmtname
from ALGV_SIMS_CURRENTSTKHLDR;
    insert into SIMtype
        set start = .,
            label = '9999',
            hlo = 'O',
            fmtname = 'SIMtype';
quit;

proc format cntlin=EUBName;quit;
proc format cntlin=SIMScode;quit;
proc format cntlin=SIMSname;quit;
proc format cntlin=SIMtype;quit;

/* exercise the CNTLIN-built formats, the way the later SrOtPropAsmnt /
   WlPropAsmnt SQL steps use put(..., SIMSname.) / put(..., SIMtype.) */
data stkhldr_lookup;
  length StkhldrID 8;
  input StkhldrID;
  StkhldrName = put(StkhldrID, SIMSname.);
  StkhldrType = put(StkhldrID, SIMtype.);
  datalines;
1001
1002
1003
9999
;
run;

proc print data=stkhldr_lookup label;
  var StkhldrID StkhldrName StkhldrType;
  title 'MD Bighorn SIMS CNTLIN format lookups';
run;
