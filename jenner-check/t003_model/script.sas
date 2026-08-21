/* Adapted from model.sas (SitianZhou/CHD_prediction).
   Original reads chd_tran, the output of data_clean.sas (not present in
   isolation). Substitution: chd_tran is rebuilt here with a small inline
   DATALINES sample carrying the same modeling columns used downstream
   (sex, currentSmoker, prevalentStroke, prevalentHyp, diabetes, BPMeds,
   age, sysBP_ln, diaBP, BMI, cigsPerDay, glucose_ln, heartRate_ln,
   totChol, TenYearCHD) so the logistic model below fits against real
   values. This bundle carries the source's "final model" PROC LOGISTIC
   call (the last of the four fitted in model.sas) unmodified — same
   CLASS/MODEL statement, same link/selection/slentry/slstay/STORE
   options. */

data chd_tran;
	length sex 8 currentSmoker 8 prevalentStroke 8 prevalentHyp 8 diabetes 8
		BPMeds 8 age 8 sysBP_ln 8 diaBP 8 BMI 8 cigsPerDay 8 glucose_ln 8
		heartRate_ln 8 totChol 8 TenYearCHD 8;
	input sex currentSmoker prevalentStroke prevalentHyp diabetes BPMeds
		age sysBP_ln diaBP BMI cigsPerDay glucose_ln heartRate_ln totChol TenYearCHD;
	datalines;
1 0 0 0 0 0 39 4.663 70 26.97 0  4.344 4.382 195 0
0 0 0 0 0 0 46 4.796 81 28.73 0  4.331 4.554 250 0
1 1 0 0 0 0 48 4.848 80 25.34 20 4.248 4.317 245 0
0 1 0 1 0 0 61 5.011 95 28.58 30 4.635 4.174 225 1
0 1 0 0 0 0 46 4.868 84 23.10 23 4.443 4.443 285 0
0 0 0 1 0 0 43 5.193 110 30.30 0 4.595 4.344 228 0
0 0 0 0 0 0 63 4.927 71 33.11 0 4.443 4.094 205 1
0 1 0 0 0 0 45 4.605 71 21.68 20 4.357 4.369 313 0
1 0 0 1 0 0 52 4.952 89 26.36 0 4.369 4.331 260 0
1 1 0 1 0 0 43 5.088 107 23.61 30 4.477 4.533 225 1
0 0 0 0 0 0 50 4.771 74 24.86 0 4.431 4.220 232 0
1 1 0 1 0 0 55 5.024 96 29.15 15 4.511 4.407 278 1
0 0 0 1 0 1 58 5.075 98 27.40 0 4.382 4.263 240 0
1 1 0 0 0 0 49 4.718 72 22.90 10 4.290 4.190 210 0
0 0 1 1 1 0 60 5.165 100 31.20 0 5.011 4.500 300 1
;
run;

* model 1 variables selected based on clinical findings;
* model 2 all predictors, no interaction;
* model 3 all predictors with 2-way interactions;
* models 1-3 omitted from this bundle - see final model below, unmodified from source;

* final model;
proc logistic data=chd_tran plots(only)=(roc effect);
	class sex
		/ param=glm;
	model TenYearCHD(event='1')=sex age sysBP_ln
		cigsPerDay glucose_ln totChol / link=glogit selection=stepwise slentry=0.05 slstay=0.05 lackfit outroc=roc
		hierarchy=single;
	store chd_logistic;
run;
