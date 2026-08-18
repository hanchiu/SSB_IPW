/*******************************************************************
Censoring-weight numerator model — adapted from the first PROC LOGISTIC
block of ssbipw_6.13.2021.sas ("Fit numerator of censoring weight
models"). The full script chains six of these (one per follow-up wave,
each feeding the next as its input dataset) to build stabilized
inverse-probability-of-censoring weights; this bundle runs the wave-1
model exactly as written.

Original script opened its cohort panel via:
  libname SSB "\\DON\hanchiu";
  data bytimesuse; set ssb.ssbworkshop; run;
That points at a private network share and a longitudinal cohort
dataset (individual-level SSB-intake / BMI-Z / covariate panel) we
cannot ship. The inline panel below matches the variable dictionary
documented in the header comments of ssbipw_6.13.2021.sas (binary
0/1 indicator + tertile-dummy schema, six waves of censoring and
treatment indicators, continuous BMIZ_ET outcome) so the model
statement further down runs unmodified against it.
*******************************************************************/

data bytimesuse;
  input
    id cen1 cen2 cen3 cen4 cen5 cen6 Rt_f1
    Rt_f2 Rt_3y Rt_4y Rt_5y Rt_6y gt70k pabmicat_1 pabmicat_2
    bmicat_1 bmicat_2 coll_grad smoke_3 white qssb_f1d1 qssb_f1d2 qcalor_f11
    qcalor_f12 qssb_cumavgM1 qssb_cumavgM2 qcalor_cumavgM1 qcalor_cumavgM2 qbwz1 qbwz2 qcalor_ch21
    qcalor_ch22 TV_3ycat_1 ssb_3ycat_1 qBMIZ_3y1 qBMIZ_3y2 qcalor_cumavgC1 qcalor_cumavgC2 qTV_cumavg_4y1
    qTV_cumavg_4y2 ssb_cumavg_4y_1 qTV_cumavg_5y1 qTV_cumavg_5y2 ssb_cumavg_5y_1 qTV_cumavg_6y1 qTV_cumavg_6y2 BMIZ_ET
  ;
  datalines;
1 0 0 0 1 0 0 0 0 0 0 0 0 0 0 0 0 1 1 0 0 0 1 0 0 0 1 0 1 0 1 0 1 1 0 1 0 0 1 1 0 0 0 0 1 1 0 0.133
2 0 0 0 0 1 0 0 1 0 1 1 0 0 1 0 0 0 0 1 0 0 1 0 0 0 0 0 1 0 0 1 0 0 0 0 0 1 0 1 0 1 0 1 1 0 0 0.244
3 0 0 1 0 0 0 1 1 0 1 0 0 0 0 1 1 0 0 0 1 0 0 1 0 1 0 1 0 0 0 0 0 1 0 0 1 1 0 1 0 1 0 0 1 0 0 -0.104
4 0 0 1 0 0 0 0 0 0 0 0 1 1 0 1 0 1 1 1 1 0 1 0 0 1 0 1 0 0 1 1 0 1 0 0 1 0 1 0 0 1 0 1 1 0 0 -0.048
5 0 0 0 0 0 0 0 1 1 0 0 1 0 1 0 0 0 1 0 1 1 0 0 0 0 0 0 0 0 1 0 0 0 1 0 0 0 1 0 0 0 0 1 1 0 1 -0.202
6 0 1 0 0 0 0 1 0 0 0 0 1 1 0 0 0 1 0 0 1 0 0 0 1 0 1 0 0 0 1 0 0 0 0 0 1 0 1 0 0 0 0 0 0 1 0 -0.515
7 0 1 0 0 0 0 0 1 1 0 0 0 0 1 0 0 1 1 0 1 0 1 1 0 1 0 1 0 1 0 1 0 0 0 0 0 1 0 0 1 1 0 0 0 0 0 0.028
8 0 0 1 0 0 0 0 0 0 0 0 0 1 0 0 1 0 0 0 1 1 0 1 0 1 0 0 0 1 0 0 0 0 1 0 0 1 0 1 0 1 1 0 1 0 1 0.949
9 0 0 0 0 1 0 0 0 0 0 0 0 1 0 0 0 0 1 0 0 0 1 0 0 1 0 0 0 0 1 0 0 0 0 1 0 0 1 0 1 1 1 0 0 0 1 0.659
10 0 0 0 1 0 0 0 0 0 1 0 1 0 1 0 1 0 0 0 1 0 0 0 0 1 0 1 0 0 0 1 0 1 0 0 1 0 1 1 0 0 0 0 1 0 0 0.668
11 0 1 0 0 0 0 1 0 0 1 1 0 0 1 0 1 0 0 0 0 0 0 1 0 0 0 0 1 1 0 0 0 1 1 0 1 0 0 0 0 0 0 1 0 0 1 -0.357
12 0 0 0 0 0 0 0 0 1 1 0 0 1 0 1 0 1 0 1 0 0 0 0 0 1 0 0 0 0 0 0 1 1 1 0 1 0 1 0 0 1 0 0 0 1 0 0.847
13 0 0 0 0 1 0 1 1 0 1 1 1 1 0 0 0 0 1 0 1 0 1 0 1 1 0 0 0 0 0 1 0 0 1 0 0 0 0 0 1 1 1 0 1 1 0 0.127
14 1 0 0 0 0 0 0 0 1 1 0 1 0 1 0 0 1 0 0 0 0 1 1 0 0 1 0 0 0 1 1 0 1 1 1 0 1 0 0 1 1 0 1 0 0 0 0.105
15 0 0 0 0 1 0 1 1 1 1 0 1 1 0 1 0 1 0 0 1 0 1 0 0 0 1 0 0 1 0 0 1 1 0 0 0 0 1 1 0 0 0 0 0 0 0 -0.545
16 0 1 0 0 0 0 1 1 0 0 0 0 1 0 1 0 0 1 1 1 1 0 0 0 0 0 0 1 0 1 1 0 0 0 0 0 1 0 0 0 1 0 1 1 1 0 0.335
17 0 0 0 1 0 0 0 1 1 0 1 0 1 0 1 1 0 0 1 1 1 0 1 0 1 0 0 1 0 0 0 0 0 0 1 0 0 1 0 0 0 0 0 1 1 0 0.197
18 0 1 0 0 0 0 1 0 1 1 1 1 1 1 0 0 0 0 1 1 0 1 0 1 0 1 0 1 0 1 0 0 1 0 1 0 1 0 1 0 0 1 0 1 0 1 0.215
19 0 1 0 0 0 0 0 0 1 0 1 0 1 0 1 0 0 1 0 1 0 0 1 0 1 0 1 0 0 0 1 0 1 1 1 0 1 0 1 0 1 0 0 1 0 0 0.699
20 0 0 0 0 0 0 1 0 0 1 1 1 0 1 0 0 0 0 0 0 0 0 0 1 0 1 0 1 0 1 0 0 0 1 0 0 0 1 0 0 1 0 1 1 1 0 0.53
21 0 0 0 0 1 0 1 0 1 0 1 1 0 0 0 0 1 0 0 1 0 0 1 0 1 0 0 1 1 0 0 1 0 1 0 0 0 1 0 1 1 0 1 1 1 0 -0.077
22 0 1 0 0 0 0 1 1 0 1 1 0 1 1 0 0 0 0 0 1 1 0 0 0 1 0 1 0 1 0 1 0 1 0 0 1 0 0 0 0 0 0 1 1 1 0 0.266
23 0 0 0 1 0 0 0 1 1 1 1 1 0 0 1 1 0 1 1 0 0 1 0 1 1 0 1 0 0 1 1 0 1 1 1 0 0 0 0 0 0 1 0 0 0 1 0.243
24 0 0 0 0 0 0 0 1 0 0 1 0 0 0 0 0 0 1 0 1 0 0 0 1 1 0 0 1 0 0 0 1 1 0 0 0 0 1 1 0 1 1 0 1 1 0 0.021
;
run;

%* Fit numerator of censoring weight models;
        proc logistic data=bytimesuse  ;
	    model cen1 =  gt70k   pabmicat_1 pabmicat_2  bmicat_1 bmicat_2  coll_grad   smoke_3 white  Rt_f1   ;
	    output out=cweightn1 p=pcn1;
	    run;

proc print data=cweightn1(obs=10) ;
  var id cen1 Rt_f1 pcn1;
run;

proc means data=cweightn1 n mean min max;
  var pcn1;
run;
