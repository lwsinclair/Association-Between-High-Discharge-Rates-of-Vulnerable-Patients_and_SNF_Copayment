/* Adapted from SNF_Discontinuity_Data_Set_Creation_Public_Use.sas
   (rwerner-upenn / Chatterjee et al., JAMA Intern Med 2019).
   The author flags continuous Part A enrollment by walking 60 monthly
   BUYIN codes with parallel arrays and deriving an eligibility flag.
   Restricted CMS Denominator data is replaced by a small mock with the
   same BUYIN1-BUYIN60 / DEATH_DT shape; the array + DO-loop derivation
   below is the author's, unchanged. */

data denom_mock;
  length BENE_ID $4 BUYIN1-BUYIN60 $1;
  input BENE_ID $ DEATH_DT BUYIN1-BUYIN60;
  datalines;
B001 . 1 1 1 1 1 1 1 1 1 1 1 1 3 3 3 3 3 3 3 3 3 3 3 3 C C C C C C C C C C C C 1 1 1 1 1 1 1 1 1 1 1 1 3 3 3 3 3 3 3 3 3 3 3 3
B002 . 1 1 1 1 1 1 1 1 1 1 1 1 0 0 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
B003 20100 1 1 1 1 1 1 1 1 1 1 1 1 3 3 3 3 3 3 3 3 3 3 3 3 . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .
;
run;

*Include only beneficiaries that continually enrolled in Part A (with or without part B) until discharge;
data Denom1216_part_a_4;
set denom_mock;
format death_dt date9.;
array buyin{60} BUYIN1-BUYIN60;
array elig_indicator{60} elig_indicator_1-elig_indicator_60;
array occur_indicator{60} occur_indicator_1-occur_indicator_60;
if death_dt^=. then total_period=(year(death_dt)-2012)*12+month(death_dt);
else if death_dt=. then total_period=60;
do i=1 to total_period;
	* BUYIN: 1 means Part A only, 3 means Part A and B and C means Part A and B, state buy-in;
	if buyin(i) in ('1','3','C') then elig_indicator(i)=1;  else elig_indicator(i)=0;
    if buyin(i)^=" " then occur_indicator(i)=i; else occur_indicator(i)=.;
end;
drop i;
initial_occur=min(of occur_indicator_1-occur_indicator_60);
elig_sum=sum(of elig_indicator_1-elig_indicator_60);
if elig_sum=total_period-initial_occur+1 then elig_bene=1;
keep bene_id death_dt initial_occur total_period elig_sum elig_bene;
run;

proc print data=Denom1216_part_a_4; run;
