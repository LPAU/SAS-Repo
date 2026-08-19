/* Adapted from LPAU/SAS-Repo MD_Bighorn_382.sas, lines 138-216.
   These PROC FORMAT blocks (property-type group descriptions/units and
   well status code lookups) are copied verbatim from the source program -
   they are pure format definitions with no dependency on the ALPAS Oracle
   libname. We exercise them here against a small mock dataset of property
   records shaped like the LpauID/PtCode/WELL_STATUS_FLUID columns the
   original SrOtPropAsmnt / WlPropAsmnt SQL steps produce. */

PROC FORMAT;
VALUE $ACC_GROUP_DESC
'01PL'   = 'PIPELINES'
'02WL'   = 'WELLS'
'03GEN'  = 'POWER GENERATION'
'04SST'  = 'SUB-STATION_LPAUIDS'
'05ESL'  = 'Street Lighting'
'06ET'   = 'Electrical Transmission'
'07EDS'  = 'Electrical Distribution'
'08FIBR' = 'FIBER OPTICS'
'09COPR' = 'COPPER WIRE'
'10TWR'  = 'CELL TOWER'
'11CELL' = 'CELL SITE'
'12COAX' = 'COAX'
OTHER  = 'UNKNOWN';

VALUE $ACC_GROUP_UNIT
'01PL'   = 'KILOMETERS'
'02WL'   = 'COUNT OF WELLS'
'03GEN'  = 'COUNT OF POWER PLANTS'
'04SST'  = 'COUNT_OF_SUB-STATIONS_LPAUIDS'
'05ESL'  = 'COUNT OF POLES'
'06ET'   = 'KILOMETERS'
'07EDS'  = 'COUNT OF HOOKUPS/DROPS'
'08FIBR' = 'KILOMETERS'
'09COPR' = 'KILOMETERS'
'10TWR'  = 'COUNT OF TOWERS'
'11CELL' = 'COUNT OF CELL SITES'
'12COAX'='KILOMETERS'
  OTHER  = 'UNKNOWN';
RUN;
QUIT;

/* Well Status Fluid Table */
PROC FORMAT;
VALUE $WS_Fluid_Desc
'01'   = 'CRUDE OIL'
'02'   = 'GAS'
'03'   = 'OIL'
'04'   = 'GAS-WATER'
'05'   = 'UNDESIGNATED'
'06'   = 'GAS-WATER'
'07'   = 'BRINE'
'08'   = 'WASTE'
'09'   = 'SOLVENT'
'10'   = 'STEAM'
'11'   = 'AIR'
'12'   = 'SYNTHETIC CRUDE'
'13'   = 'CARBON DIOXIDE'
'14'   = 'POLYMER'
'15'   = 'NITROGEN'
'16'   = 'LIQUID PETROLEUM GAS'
'17'   = 'CRUDE BITUMEN'
'18'   = 'CONDENSATE'
'19'   = 'OXYGEN'
'50'   = 'ANYHYDROUS AMMONIA'
'51'   = 'CRUDE OIL/BITUMEN'
'52'   = 'NAPTHA'
OTHER  = 'UNKNOWN';

/* Well Status Mode Table */
PROC FORMAT;
VALUE $WS_Mode_Desc
'01'   = 'SUSPENDED'
'02'   = 'ABANDONED'
'03'   = 'ABANDONED ZONE'
'04'   = 'ABANDONED AND RE-ENTERED'
'05'   = 'CAPPED'
'06'   = 'POTENTIAL'
'07'   = 'DRILLED AND CASED'
'08'   = 'JUNKED AND ABANDONED'
'09'   = 'CLOSED'
'10'   = 'FLOWING'
'11'   = 'PUMPING'
'12'   = 'GAS LIFT'
'13'   = 'TESTING'
'14'   = 'ABANDONED AND WHIPSTOCKED'
OTHER  = 'UNKNOWN';
RUN;
QUIT;

/* Mock property records shaped like the ACC / WELL_STATUS_FLUID / MODE
   columns the original SrOtPropAsmnt and WlPropAsmnt SQL steps select
   (see Acc, WELL_STATUS_FLUID, WELL_STATUS_MODE in MD_Bighorn_382.sas). */
data mock_properties;
  length LpauID 8 Acc $6 WELL_STATUS_FLUID $2 WELL_STATUS_MODE $2;
  input LpauID Acc $ WELL_STATUS_FLUID $ WELL_STATUS_MODE $;
  datalines;
7831101 01PL 01 10
7831102 02WL 02 02
7831103 06ET 03 11
7831104 08FIBR . .
7831105 99ZZZZ 99 99
;
run;

proc print data=mock_properties label;
  var LpauID Acc WELL_STATUS_FLUID WELL_STATUS_MODE;
  format Acc $ACC_GROUP_DESC. WELL_STATUS_FLUID $WS_Fluid_Desc. WELL_STATUS_MODE $WS_Mode_Desc.;
  label Acc = 'AccGroup' WELL_STATUS_FLUID = 'Fluid' WELL_STATUS_MODE = 'Mode';
  title 'MD Bighorn property-type / well-status format check';
run;
