/* Adapted from SNF_Discontinuity_Data_Set_Creation_Public_Use.sas
   (rwerner-upenn / Chatterjee et al., JAMA Intern Med 2019).
   The author builds a one-row-per-beneficiary cohort by sorting SNF
   claims and keeping the first stay (if first.bene_id). The CMS MedPAR
   source data is restricted, so a small mock with the same key columns
   stands in; the BY-group logic below is the author's, unchanged. */

data medpar1216_snf;
  input BENE_ID $ ADMSNDT DSCHRGDT LOSCNT UTIL_DAY PRVDR_NUM $;
  datalines;
A001 19000 19010 10 10 305001
A001 19200 19208 8 8 305001
A001 19400 19405 5 5 306022
A002 19050 19061 11 11 305555
A002 19090 19097 7 7 305555
A003 19300 19312 12 12 306060
A004 19120 19126 6 6 305777
A004 19500 19510 10 10 305777
A004 19700 19705 5 5 305777
A005 19150 19158 8 8 306099
;
run;

proc sort data=medpar1216_snf; by bene_id admsndt dschrgdt; run;

*Create a data set which only includes the first SNF stay for each beneficiary;
data medpar1216_snf_first;
set medpar1216_snf;
by bene_id admsndt dschrgdt;
if first.bene_id;
run;

proc print data=medpar1216_snf_first; run;
