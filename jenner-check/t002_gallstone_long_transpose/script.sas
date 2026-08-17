*SAS Codes_sample 2;
* Data is from the National Cooperative Gallstone study to evaluate the effect of the drug
  chenodiol for the treatment of cholesterol gallstones. Forty-one patients received the
  placebo, while 62 patients received the drug. Serum cholesterol was measured in all
  patients at baseline and month 6, 12, 20 and 24.;
*Adapted from Sreejithamk/data_management: "Correlations and longitudinal data.sas" (Sample 2);
*Original INFILE of a hardcoded /folders/myfolders/SAS/Data Files/NCGS cholesterol.dat is
 replaced with an inline DATALINES block matching the same fixed layout the original INPUT
 statement expects (Group PatientID Month0 Month6 Month12 Month20 Month24). The VAR Month:
 colon-wildcard in the first PROC TABULATE is spelled out as the five Month variables it
 expands to - same variables, explicit list. Everything from the ID computation onward is
 the original logic, unmodified, including the wide-to-long PROC TRANSPOSE pipeline and the
 SGPLOT/SGPANEL profile plots.;

data New;
 input Group PatientID Month0 Month6 Month12 Month20 Month24;
 ID= (Group * 100) + PatientID;
 datalines;
1 1 210 205 198 190 185
1 2 245 238 230 220 215
1 3 198 195 190 185 180
2 4 260 250 240 228 220
2 5 230 222 215 205 198
2 6 275 265 252 240 232
1 7 205 200 194 188 182
2 8 240 232 224 214 206
;
run;

*Frequency table of patients by group;
proc freq data=new;
 tables group; run;

*Compute mean serum cholesterol over months by group;
proc tabulate data=New;
 class Group;
 var Month0 Month6 Month12 Month20 Month24;
 table Group * (Month0 Month6 Month12 Month20 Month24 )* mean; run;

*Convert the wide-format data into a long-format data;
proc sort data=new;
 by ID Group; run;
proc transpose data=New out=TransNewLong;
 by ID Group;
 var month0 month6 month12 month20 month24; run;
proc print;run;

*Compute mean serum cholesterol over months by group;
data TransNewLong;
 set TransNewLong (rename = (col1=chol));
 month=substr (_name_, 6) + 0;
 drop _name_; run;
 proc print; run;

 proc tabulate data=TransNewLong;
 class group month;
 var chol;
 table group, month * chol * mean; run;

*Create a profile plot of cholesterol over time to see the trend;
proc sort data=TransNewLong; by ID group; run;
proc sgplot data=TransNewLong; series x = month y = chol / group = ID; run;

*Create a smooth line plot by group;
proc sort data=TransNewLong; by ID month; run;
proc sgpanel data=TransNewLong; panelby group / columns=2 rown=1;
 series x = month y = chol / group = ID lineattrs=(color=lightgray patern=1);
 pbspline x = month y = chol / group=group nomarkers lineattrs=(thickness=5);
run;
