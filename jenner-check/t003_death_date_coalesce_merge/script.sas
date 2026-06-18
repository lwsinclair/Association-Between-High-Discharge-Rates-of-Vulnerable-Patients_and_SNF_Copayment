/* Adapted from SNF_Discontinuity_Data_Set_Creation_Public_Use.sas
   (rwerner-upenn / Chatterjee et al., JAMA Intern Med 2019).
   The author assembles one denominator record per beneficiary by
   merging year-specific death-date columns, then coalesces them with a
   cascade of if/else (earliest non-missing wins). Restricted CMS
   Denominator files are replaced by mocks with the same per-year
   DEATH_DT_xx columns; the BY-merge and coalescing logic is the
   author's, unchanged. */

data Dn100mod_2012; input BENE_ID $ DEATH_DT_12; datalines;
C001 .
C002 20000
C003 .
C004 .
;
run;
data Dn100mod_2013; input BENE_ID $ DEATH_DT_13; datalines;
C001 .
C002 .
C003 20300
C004 .
;
run;
data Dn100mod_2014; input BENE_ID $ DEATH_DT_14; datalines;
C001 20500
C002 .
C003 .
C004 .
;
run;
data Dn100mod_2015; input BENE_ID $ DEATH_DT_15; datalines;
C001 .
C002 .
C003 .
C004 .
;
run;
data Dn100mod_2016; input BENE_ID $ DEATH_DT_16; datalines;
C001 .
C002 .
C003 .
C004 20900
;
run;

proc sort data=Dn100mod_2012; by BENE_ID; run;
proc sort data=Dn100mod_2013; by BENE_ID; run;
proc sort data=Dn100mod_2014; by BENE_ID; run;
proc sort data=Dn100mod_2015; by BENE_ID; run;
proc sort data=Dn100mod_2016; by BENE_ID; run;

data Denom1216_part_a_2;
merge Dn100mod_2012 Dn100mod_2013 Dn100mod_2014 Dn100mod_2015 Dn100mod_2016;
by BENE_ID;
run;

data Denom1216_part_a_2;
set Denom1216_part_a_2;
format DEATH_DT date9.;
DEATH_DT=DEATH_DT_12;
if DEATH_DT_12 eq . & DEATH_DT_13 ne . then DEATH_DT=DEATH_DT_13;
else if DEATH_DT_12 eq . & DEATH_DT_13 eq . & DEATH_DT_14 ne . then DEATH_DT=DEATH_DT_14;
else if DEATH_DT_12 eq . & DEATH_DT_13 eq . & DEATH_DT_14 eq . & DEATH_DT_15 ne . then DEATH_DT=DEATH_DT_15;
else if DEATH_DT_12 eq . & DEATH_DT_13 eq . & DEATH_DT_14 eq . & DEATH_DT_15 eq . & DEATH_DT_16 ne . then DEATH_DT=DEATH_DT_16;
run;

proc print data=Denom1216_part_a_2; var BENE_ID DEATH_DT; run;
