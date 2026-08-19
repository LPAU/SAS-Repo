/* Adapted from LPAU/SAS-Repo MD_Bighorn_382.sas, lines 218-231.
   %MACRO Property builds the &pt property-type-code list used later by the
   ALPAS.ALGV_CT_PROP_TYPES lookup: either the full linear-property set
   (WL/PL/GDP/CBL/TEL/ELE/EPG) when &ptcode=ALL, or a single dequoted code
   otherwise. The macro body and %put trace lines are copied verbatim; only
   the run-time %let parameters it reads are supplied here so it can run
   without the Oracle ALPAS connection. We call it twice, once per branch,
   the same way the original program's %ptcode=ALL default and a specific
   run (e.g. &ptcode=WL) would each take a different branch. */

%let asmntyear1 = 2015;
%let vintage1 = ALL;
%let ptcode = ALL;

%MACRO Property;
	%if %upcase(&ptcode) = ALL %then %do;
		%let pt = 'WL','PL','GDP','CBL','TEL','ELE','EPG';
		%put Ptcode was ALL: &asmntyear1 &vintage1 &ptcode &pt;
	%end;
	%else %do;
	    %let pt = %sysfunc(dequote("'&ptcode'"));
		%put Ptcode WAS NOT ALL: &asmntyear1 &vintage1 &ptcode &pt;
	%end;
%MEND Property;

%Property;
%put 1: &asmntyear1 &vintage1;
%put 1: &ptcode &pt;

/* second call exercising the other branch, ptcode=WL as MD_Bighorn's own
   run parameters do when a single property type is targeted */
%let ptcode = WL;
%Property;
%put 2: &ptcode &pt;
%put NOTE-CHECK: pt resolved to &pt for ptcode=WL;
