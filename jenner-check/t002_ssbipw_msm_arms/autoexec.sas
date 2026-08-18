/* cap input rows for the captured run */
options obs=100;

/* Original script builds `stabw` (the stabilized IPW weight) upstream
   through a chain of PROC LOGISTIC censoring/treatment models fit
   against `libname SSB "\\DON\hanchiu"; set ssb.ssbworkshop;` -- a
   private network share holding a longitudinal cohort panel we cannot
   ship. This synthetic panel carries the same downstream columns
   (treatment-history indicators Rt_f1..Rt_6y, baseline covariates,
   a plausible `stabw`, and the continuous outcome BMIZ_ET) so the
   MSM regression and arm-contrast logic below run unmodified. */

data bytimesuse;
  _sample_ = 0;
  input
    id cen6 Rt_f1 Rt_f2 Rt_3y Rt_4y Rt_5y Rt_6y
    gt70k pabmicat_1 pabmicat_2 bmicat_1 bmicat_2 coll_grad smoke_3 white
    stabw BMIZ_ET
  ;
  datalines;
1 0 1 0 1 0 0 0 1 0 1 0 0 0 0 0 1.22 -0.039
2 0 1 0 0 0 0 1 0 0 0 0 0 0 0 1 1.49 0.121
3 0 0 0 0 1 0 0 0 0 1 0 0 1 1 1 1.588 0.343
4 0 1 0 0 0 0 1 1 1 0 0 1 1 0 1 0.56 -0.032
5 0 1 0 1 1 0 0 1 1 0 0 1 1 1 1 0.451 -0.186
6 0 1 1 0 0 1 1 1 0 1 1 0 1 0 1 0.67 -0.333
7 1 0 0 1 0 0 1 1 1 0 0 0 0 1 1 0.911 -0.143
8 0 1 1 1 1 1 0 0 0 0 0 0 0 0 1 0.327 0.551
9 1 0 1 1 0 0 1 1 0 1 0 1 1 0 1 2.39 0.375
10 0 0 1 1 1 1 1 0 1 0 0 1 1 0 0 2.466 0.161
11 1 0 1 0 0 0 0 0 1 0 0 1 0 0 0 1.128 0.524
12 0 1 1 1 0 0 1 1 1 0 1 0 1 0 0 1.949 0.29
13 0 1 0 0 0 1 0 0 0 1 1 0 0 0 1 2.298 0.076
14 0 0 1 0 0 0 1 0 0 0 0 1 1 0 1 2.477 0.51
15 0 1 1 0 1 1 1 1 0 0 0 0 0 0 1 1.043 0.033
16 0 0 1 1 0 0 1 0 1 0 0 0 1 0 0 1.319 0.463
17 1 0 0 0 0 0 0 1 0 1 0 0 1 0 0 1.506 -0.089
18 1 0 0 1 0 0 0 1 0 0 1 0 0 0 1 1.222 0.021
19 0 1 1 1 0 0 0 1 0 0 0 1 0 0 0 1.342 0.445
20 0 0 1 1 0 0 0 0 1 0 0 0 0 1 1 1.972 0.802
21 0 1 1 0 1 1 1 0 0 1 0 1 1 0 1 1.217 -0.058
22 0 1 0 0 1 0 0 1 0 0 0 0 1 0 1 2.429 -0.06
23 0 0 1 1 0 0 0 1 0 1 1 0 1 1 0 1.001 0.612
24 0 0 1 1 1 0 1 1 0 1 0 1 1 0 0 2.438 -0.175
;
run;
