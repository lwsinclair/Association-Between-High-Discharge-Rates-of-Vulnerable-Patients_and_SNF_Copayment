/* Adapted from SNF_Discontinuity_Data_Set_Creation_Public_Use.sas
   (rwerner-upenn / Chatterjee et al., JAMA Intern Med 2019).
   The author tabulates the long-term-care and nursing-home prior-stay
   indicators with PROC FREQ using the parenthesized variable-list TABLES
   form. Restricted CMS data is replaced by a small mock carrying the two
   0/1 indicator columns; the PROC FREQ call is the author's, unchanged. */

data medpar1216_hospsnf_elig_18;
  length BENE_ID $4;
  input BENE_ID $ LTC_Prior100 NH_Stay_Prior100;
  datalines;
A001 0 0
A001 1 1
A002 1 0
A002 0 1
A003 0 0
A004 1 1
A005 0 1
A006 1 0
A007 0 0
A008 1 1
;
run;

proc freq data=medpar1216_hospsnf_elig_18;
tables (LTC_Prior100 NH_Stay_Prior100);
run;
