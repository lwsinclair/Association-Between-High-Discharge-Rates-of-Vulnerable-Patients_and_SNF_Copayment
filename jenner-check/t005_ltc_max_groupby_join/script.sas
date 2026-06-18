/* Adapted from SNF_Discontinuity_Data_Set_Creation_Public_Use.sas
   (rwerner-upenn / Chatterjee et al., JAMA Intern Med 2019).
   For each beneficiary benefit period the author takes the maximum
   long-term-care-in-prior-100-days flag (group-by max), then merges it
   back onto the stay-level records with a labeled left join. Restricted
   CMS data is replaced by a small mock keyed on bene_id / bene_period;
   the aggregation and merge-back are the author's, unchanged. */

data medpar1216_hospsnf_elig_17;
  length BENE_ID $4;
  input BENE_ID $ bene_period admsndt dschrgdt LTC_Prior100;
  datalines;
A001 1 19000 19010 0
A001 1 19030 19038 1
A001 2 19200 19208 0
A002 1 19050 19061 1
A002 1 19075 19082 0
A003 1 19300 19312 0
;
run;

*Get the maximum value of LTC_Prior100 for each beneficiary's each benefit period;
proc sql; create table medpar1216_hospsnf_elig_17_nh as
select bene_id, bene_period, max(LTC_Prior100) as LTC_Prior100_max
from medpar1216_hospsnf_elig_17
group by bene_id, bene_period;
quit;

*Merge LTC_Prior100_max value into data set;
proc sql; create table medpar1216_hospsnf_elig_18 as
select a.*, b.LTC_Prior100_max as LTC_Prior100 label="Long Term Care in Prior 100 Days"
from medpar1216_hospsnf_elig_17(drop=LTC_Prior100) as a
left join medpar1216_hospsnf_elig_17_nh as b on a.bene_id=b.bene_id and a.bene_period=b.bene_period;
quit;

proc print data=medpar1216_hospsnf_elig_18 label; run;
