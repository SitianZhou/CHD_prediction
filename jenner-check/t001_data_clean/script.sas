/* Adapted from data_clean.sas (SitianZhou/CHD_prediction).
   Original: %let path = ~/heart_disease; proc import datafile="&path/chd.csv" dbms=csv ...
   Substitution: the external CSV read (hardcoded home-dir path) is replaced with
   an inline DATALINES block carrying the same Framingham-style column layout
   (male age education currentSmoker cigsPerDay BPMeds prevalentStroke
   prevalentHyp diabetes totChol sysBP diaBP BMI heartRate glucose TenYearCHD),
   including a few NA cells so the NA-to-missing array logic below still runs
   against real gaps. Everything from "* data preview;" on is unchanged. */

data chd;
	infile datalines dsd missover;
	length male $2 age 8 education $2 currentsmoker $2 cigsperday 8 bpmeds $2
		prevalentstroke $2 prevalenthyp $2 diabetes $2 totchol $2 sysbp 8
		diabp 8 bmi $2 heartrate 8 glucose $2 tenyearchd $2;
	input male $ age education $ currentsmoker $ cigsperday bpmeds $
		prevalentstroke $ prevalenthyp $ diabetes $ totchol $ sysbp
		diabp bmi $ heartrate glucose $ tenyearchd $;
	datalines;
1,39,4,0,0,0,0,0,0,195,106,70,26.97,80,77,0
0,46,2,0,0,0,0,0,0,250,121,81,28.73,95,76,0
1,48,1,1,20,0,0,0,0,245,127.5,80,25.34,75,70,0
0,61,3,1,30,0,0,1,0,225,150,95,28.58,65,103,1
0,46,3,1,23,0,0,0,0,285,130,84,23.1,85,85,0
0,43,2,0,0,0,0,1,0,228,180,110,30.3,77,99,0
0,63,1,0,0,0,0,0,0,205,138,71,33.11,60,85,1
0,45,2,1,20,0,0,0,0,313,100,71,21.68,79,78,0
1,52,1,0,0,0,0,1,0,260,141.5,89,26.36,76,79,0
1,43,1,1,30,0,0,1,0,225,162,107,23.61,93,88,0
NA,46,3,0,0,NA,0,0,0,NA,133,84,23.79,72,NA,0
0,63,1,0,0,0,0,0,0,NA,138,71,33.11,60,85,1
1,45,2,1,20,0,0,0,0,313,100,71,NA,79,78,0
0,52,1,0,0,0,0,1,0,260,141.5,89,26.36,76,79,0
1,43,1,1,30,0,0,1,0,225,162,107,23.61,93,88,1
0,50,2,0,0,0,0,0,0,232,118,74,24.86,68,84,0
1,55,3,1,15,0,0,1,0,278,152,96,29.15,82,91,1
0,58,1,0,0,1,0,1,0,240,160,98,27.4,71,80,0
1,49,2,1,10,0,0,0,0,210,112,72,22.9,66,73,0
0,60,4,0,0,0,1,1,1,300,175,100,31.2,90,150,1
;
run;

* data preview;
proc means data=chd;
run;

proc freq data=chd;
	tables male education currentsmoker bpmeds prevalentstroke
	prevalenthyp diabetes tenyearchd;
run;

* convert NA to missing values using array;
data chd;
	set chd;
	array a[*] $ _character_;
	do i=1 to dim(a);
		if a[i] = "NA" then a[i] = "";
	end;
	drop i;
run;

proc contents data=chd out=vars(keep=name type) noprint;
run;

data vars;
   set vars;
   if type=2;
   newname=trim(left(name))||"_n";
run;

proc sql noprint;
   select trim(left(name)), trim(left(newname)),
          trim(left(newname))||'='||trim(left(name))
          into :char separated by ' ', :num separated by ' ',
          :rename separated by ' '
          from vars;
quit;

data chd_clean(rename=(male = sex));
   set chd;
   array char[*] $ &char;
   array num[*] &num;
   do i = 1 to dim(char);
      num[i]=input(char[i], 32.);
   end;
   drop i &char;
   rename &rename;
run;

* remove missing values;
data chd_clean;
    set chd_clean;
    if cmiss(of _all_) then delete;
run;

proc print data=chd_clean(obs=5); run;

* data transformation;
proc sgplot data=chd_clean;
	histogram age;
run;

proc sgplot data=chd_clean;
	histogram totchol;
run;

proc sgplot data=chd_clean;
	histogram sysbp;
run;

proc sgplot data=chd_clean;
	histogram glucose;
run;

proc sgplot data=chd_clean;
	histogram cigsperday;
run;

proc sgplot data=chd_clean;
	histogram heartrate;
run;

data chd_tran;
	set chd_clean;
	heartrate_ln = log(heartrate);
	sysbp_ln = log(sysbp);
	glucose_ln = log(glucose);
run;

proc sgplot data=chd_tran;
	histogram glucose_ln;
run;
