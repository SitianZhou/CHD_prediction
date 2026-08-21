/* Adapted from eda.sas (SitianZhou/CHD_prediction).
   Original reads chd_clean, the output of data_clean.sas (not present in
   isolation). Substitution: chd_clean is rebuilt here with a small inline
   DATALINES sample carrying the same post-cleaning column set (sex, age,
   education, cigsperday, diabetes, tenyearchd, ...) so the EDA plots below
   run unmodified against real values. PROC CONTENTS / SGPLOT / SORT /
   BOXPLOT statements and options are exactly as in the source file. */

data chd_clean;
	length sex 8 age 8 education 8 currentsmoker 8 cigsperday 8 diabetes 8 tenyearchd 8;
	input sex age education currentsmoker cigsperday diabetes tenyearchd;
	datalines;
1 39 4 0 0 0 0
0 46 2 0 0 0 0
1 48 1 1 20 0 0
0 61 3 1 30 0 1
0 46 3 1 23 0 0
0 43 2 0 0 0 0
0 63 1 0 0 0 1
0 45 2 1 20 0 0
1 52 1 0 0 0 0
1 43 1 1 30 0 0
0 50 2 0 0 0 0
1 55 3 1 15 0 1
0 58 1 0 0 0 0
1 49 2 1 10 0 0
0 60 4 0 0 1 1
;
run;

* EDA;
proc contents data=chd_clean;
run;

* distribution of each variable;
title "Distribution of education levels";
	proc sgplot data=chd_clean;
	vbar education / datalabel missing;
	label education = "Education level";
run;


title "Distribution of sex";
	proc sgplot data=chd_clean;
	vbar sex / datalabel missing;
	label sex = "Sex";
run;

title "Distribution of CHD response";
	proc sgplot data=chd_clean;
	vbar tenyearchd / datalabel missing;
	label tenyearchd = "CHD";
run;

* variables against outcome;
title "CHD vs Sex";
	proc sgplot data=chd_clean pctlevel=group;
	vbar sex / group=tenyearchd stat=percent missing;
	label sex = "Sex";
run;

title "CHD vs Smoking";
	proc sgplot data=chd_clean pctlevel=group;
	vbar cigsperday / group=tenyearchd stat=percent missing;
	label cigsperday = "# cigarette per day";
run;

title "CHD vs diabete";
	proc sgplot data=chd_clean pctlevel=group;
	vbar diabetes / group=tenyearchd stat=percent missing;
	label diabetes = "Diabete";
run;

* boxplots;
proc sort data=chd_clean out=chd_std;
	by tenyearchd descending age;
run;

proc boxplot data=chd_std;
	plot Age*tenyearchd;
run;
