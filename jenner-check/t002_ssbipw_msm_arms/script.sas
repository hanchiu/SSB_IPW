/*******************************************************************
Weighted marginal structural model + counterfactual-arm contrasts —
adapted from the back half of ssbipw_6.13.2021.sas ("%*MSM model;"
through the final `proc print data=results;`). The original script
builds `stabw` (the stabilized IPW weight) upstream through a chain of
PROC LOGISTIC censoring/treatment models; this bundle starts from the
point where that weight is already attached to the analysis panel
(see autoexec.sas — a synthetic panel carrying a plausible `stabw`
column in place of the private `libname SSB "\\DON\hanchiu"` cohort
read) so the MSM regression and all four counterfactual-arm contrasts
below run exactly as the author wrote them.
*******************************************************************/

data bytimesuse;
set bytimesuse;
array avar  Rt_f1  Rt_f2   Rt_3y Rt_4y  Rt_5y Rt_6y gt70k   pabmicat_1 pabmicat_2  bmicat_1 bmicat_2  coll_grad   smoke_3 white;
dimoutc=dim(avar);
call symput('dimoutc',trim(left(put(dimoutc,8.))) );
run;

  %*MSM model;
	 proc reg  data=bytimesuse outest=outc   ;
	 where cen6=0;
     model BMIZ_ET =  Rt_f1  Rt_f2   Rt_3y Rt_4y  Rt_5y Rt_6y gt70k   pabmicat_1 pabmicat_2  bmicat_1 bmicat_2  coll_grad   smoke_3 white;
     weight stabw;
     run;

%*take the coefficients of MSM model;
    data outc2;
    set outc;
    if _type_='PARMS';
	array avar intercept   Rt_f1  Rt_f2   Rt_3y Rt_4y  Rt_5y Rt_6y gt70k   pabmicat_1 pabmicat_2  bmicat_1 bmicat_2  coll_grad   smoke_3 white;
	array abeta boutc00-boutc&dimoutc;
    do i=1 to dim(avar);
    abeta(i)=avar(i);
    end;
    _sample_ = 0;
    keep  _sample_  boutc00-boutc&dimoutc;
    run;

    proc sort data=outc2; by _sample_; run;

    data bytimesuse ;
    merge bytimesuse outc2  ;
	by _sample_;
    run;


%* Arm1:  set rbar function values in MSM under "r_bar=(1,1,1,1,1,1)" ;
 data intmean ;
 set bytimesuse;
 array avar uno   Rt_f1  Rt_f2   Rt_3y Rt_4y  Rt_5y Rt_6y gt70k   pabmicat_1 pabmicat_2  bmicat_1 bmicat_2  coll_grad   smoke_3 white;
 array aboutc boutc00-boutc&dimoutc;
 uno = 1;
 Rt_f1=1;
 Rt_f2=1;
 Rt_3y=1;
 Rt_4y=1;
 Rt_5y=1;
 Rt_6y=1;
 do i=1 to dim(aboutc);
 meanbmi=sum(meanbmi,aboutc(i)*avar(i));
 end;
keep  id Rt_f1  Rt_f2   Rt_3y Rt_4y  Rt_5y Rt_6y gt70k   pabmicat_1 pabmicat_2  bmicat_1 bmicat_2  coll_grad   smoke_3 white  meanbmi  ;
run;

proc means data = intmean N Nmiss ;
var  meanbmi  ;
output out = intmeanm mean = meanbmifinal      ;
run;


%* Arm2: set rbar function values in MSM under "r_bar=(0,0,0,0,0,0)" ;

data intmean0 ;
set bytimesuse;
array avar uno   Rt_f1  Rt_f2   Rt_3y Rt_4y  Rt_5y Rt_6y gt70k   pabmicat_1 pabmicat_2  bmicat_1 bmicat_2  coll_grad   smoke_3 white;
array aboutc boutc00-boutc&dimoutc;
uno = 1;
 Rt_f1=0;
 Rt_f2=0;
 Rt_3y=0;
 Rt_4y=0;
 Rt_5y=0;
 Rt_6y=0;
do i=1 to dim(aboutc);
meanbmi=sum(meanbmi,aboutc(i)*avar(i));
end;
keep  id Rt_f1  Rt_f2   Rt_3y Rt_4y  Rt_5y Rt_6y gt70k   pabmicat_1 pabmicat_2  bmicat_1 bmicat_2  coll_grad   smoke_3 white  meanbmi  ;
run;



proc means data = intmean0  ;
var  meanbmi  ;
output out = intmeanm0 mean = meanbmifinal0     ;
run;


%* Arm3: set rbar function values in MSM under "mom=1, kid=0" ;
%* set rbar function values in MSM under "(1,1,0,0,0,0)" ;
 data intmean_mom;
 set bytimesuse;
  array avar uno Rt_f1  Rt_f2   Rt_3y Rt_4y  Rt_5y Rt_6y  gt70k   pabmicat_1 pabmicat_2  bmicat_1 bmicat_2  coll_grad   smoke_3 white ;
  array aboutc boutc00-boutc&dimoutc;
  uno = 1;
 Rt_f1=1;
 Rt_f2=1;
 Rt_3y=0;
 Rt_4y=0;
 Rt_5y=0;
 Rt_6y=0;

  do i=1 to dim(aboutc);
  meanbmi=sum(meanbmi,aboutc(i)*avar(i));
  end;
  keep  id Rt_f1  Rt_f2   Rt_3y Rt_4y  Rt_5y Rt_6y gt70k   pabmicat_1 pabmicat_2  bmicat_1 bmicat_2  coll_grad   smoke_3 white  meanbmi ;
  run;

proc means data = intmean_mom  ;
var  meanbmi   ;
output out = intmeanm_mom mean= meanbmifinal_mom      ;
run;

%* Arm4: set rbar function values in MSM under "mom=0, kid=1" ;
%* set rbar function values in MSM under "(0,0,1,1,1,1)" ;
 data intmean_kid;
 set bytimesuse;
  array avar uno   Rt_f1  Rt_f2   Rt_3y Rt_4y  Rt_5y Rt_6y gt70k   pabmicat_1 pabmicat_2  bmicat_1 bmicat_2  coll_grad   smoke_3 white;
  array aboutc boutc00-boutc&dimoutc;
  uno = 1;
 Rt_f1=0;
 Rt_f2=0;
 Rt_3y=1;
 Rt_4y=1;
 Rt_5y=1;
 Rt_6y=1;
  do i=1 to dim(aboutc);
  meanbmi=sum(meanbmi,aboutc(i)*avar(i));
  end;
  keep  id Rt_f1  Rt_f2   Rt_3y Rt_4y  Rt_5y Rt_6y gt70k   pabmicat_1 pabmicat_2  bmicat_1 bmicat_2  coll_grad   smoke_3 white  meanbmi   ;
  run;


proc means data = intmean_kid  ;
var  meanbmi   ;
output out = intmeanm_kid mean(meanbmi) = meanbmifinal_kid     ;
run;



proc sort data=intmeanm; by _type_;         /*r bar=(1,1,1,1,1,1)*/
proc sort data=intmeanm0; by _type_;        /*r bar=(0,0,0,0,0,0)*/
proc sort data=intmeanm_kid; by _type_;    /*rt for mom=0 amd for kid=1*/
proc sort data=intmeanm_mom; by _type_;    /*rt for mom=1 and for kid=0*/


  	 data results;
	 merge intmeanm intmeanm0   intmeanm_mom intmeanm_kid;
	 by _type_;
	 meanbmidiff=meanbmifinal-meanbmifinal0;
	 meanbmidiff_M=meanbmifinal_mom-meanbmifinal0;
	 meanbmidiff_k=meanbmifinal_kid-meanbmifinal0;
	 keep  meanbmifinal meanbmifinal0  meanbmidiff  meanbmidiff_M  meanbmidiff_k  ;
	 run;


proc print data=results;
run;
