/* Adapted from SNF_Discontinuity_Data_Set_Creation_Public_Use.sas
   (rwerner-upenn / Chatterjee et al., JAMA Intern Med 2019).
   The author detects a "break" between consecutive SNF stays with a
   PROC SQL self-join: pair each stay with a later stay of the same
   beneficiary whose admission falls within 30 days of the first stay's
   discharge. Restricted CMS MedPAR data is replaced by a small mock
   keyed on bene_id / medpar_id / admit / discharge; the self-join is
   the author's, unchanged. */

data medpar1216_snf_eligible_2;
  length BENE_ID $4 medpar_id $6;
  input BENE_ID $ medpar_id $ admsndt dschrgdt;
  datalines;
A001 M00001 19000 19010
A001 M00002 19030 19038
A001 M00003 19200 19208
A002 M00010 19050 19061
A002 M00011 19075 19082
A003 M00020 19300 19312
;
run;

*Pair stays that resume within 30 days of a prior discharge;
proc sql; create table SNF_break as
select a.*, b.medpar_id as medpar_id_2, b.admsndt as admsndt_2, b.dschrgdt as dschrgdt_2 from
medpar1216_snf_eligible_2 as a inner join medpar1216_snf_eligible_2 as b
on a.bene_id=b.bene_id and 0<=b.admsndt-a.dschrgdt<30 and a.medpar_id^=b.medpar_id;
quit;

proc print data=SNF_break; run;
