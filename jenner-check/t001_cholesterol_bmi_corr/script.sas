*SAS Codes_sample 1;
*Statistical analysis on blood cholesterol broken down by education status and gender;
*Adapted from Sreejithamk/data_management: "Correlations and longitudinal data.sas" (Sample 1);
*Original PROC IMPORT of an Access DB (dem.mdb) and 3 CSVs (Demographics/BloodLipids/VitaminC)
 from hardcoded /folders/myfolders/SAS paths is replaced with inline DATALINES that mirror the
 exact columns the rest of the script reads - demographics get ID EDUC Sex Marital Smoke
 Weight feet inch, blood lipids get ID Choltot HDL LDL Trig LDLHDL CHOL_HDL, vitamin panel
 gets ID VitE. Everything from the sort-merge onward is the original logic, unmodified.;

data demog;
  input ID EDUC Sex Marital Smoke Weight feet inch;
  datalines;
1 3 1 1 0 180 5 10
2 6 2 1 0 142 5 4
3 2 1 0 1 205 6 1
4 5 2 2 2 160 5 6
5 1 1 3 1 220 5 11
6 7 2 1 0 135 5 3
7 4 1 1 2 190 5 9
8 6 2 2 0 150 5 5
9 3 1 0 1 210 6 0
10 5 2 1 0 148 5 4
;
run;

data blood;
  input ID Choltot HDL LDL Trig LDLHDL CHOL_HDL;
  datalines;
1 210 45 130 175 2.89 4.67
2 185 60 100 125 1.67 3.08
3 260 38 165 285 4.34 6.84
4 198 52 118 140 2.27 3.81
5 240 33 155 260 4.70 7.27
6 175 65 92 90 1.42 2.69
7 220 41 140 195 3.41 5.37
8 190 58 105 135 1.81 3.28
9 255 36 160 275 4.44 7.08
10 180 62 98 100 1.58 2.90
;
run;

data vitc;
  input ID VitE;
  datalines;
1 12.4
2 15.1
3 9.8
4 13.6
5 8.9
6 16.3
7 11.2
8 14.5
9 9.1
10 15.8
;
run;

*Match-merge the three data sets by the common ID variable;
proc sort data=Demog; by ID; run;
proc sort data=Blood; by ID; run;
proc sort data=VitC; by ID; run;

data mix;
 merge Demog Blood VitC;
 by ID;
 if Choltot =. then delete;
run;
proc print; run;

*Define formats for EDUC, gender, marital and smoking status, and bmi;
proc format;
 value     EDUC 1-4 = "Some or less"
			    5-7 = "College graduate";
 value        Sex 1 = "Male"
 		          2 = "Female";
 value    Marital 0 = "Never married"
 		  		  1 = "Married"
 				  2 = "Widowed"
 				  3 = "Divorced/separated";
 value 	    Smoke 0 = "Never"
	        	  1 = "Past"
		     	  2 = "Current";
 value  bmi     low-<25 = "Normal"
 		    25-<30  = "Overweight"
 		    30-high = "Obese";
run;

*Means, SDs and counts of total cholesterol,
broken down by gender and education;
proc tabulate data=mix;
 format EDUC EDUC. Sex Sex.;
 class EDUC Sex;
 var CHOLTOT;
 table EDUC = '', Sex * CHOLTOT = '' * (N mean StdDev) / box= 'Education'; run;

*Categorize BMI;
Data Probmi; set mix;
  BMI = (Weight * 0.4536) / ((feet*12+inch)*0.0254)**2; run;
proc print; run;

*Frequency table on BMI;
proc freq;
 format bmi bmi.;
 table bmi; run;

*Means and SDs of blood cholesterols by BMI categories;
proc tabulate data=probmi;
 format bmi bmi.;
 class bmi ;
 var CHOLTOT HDL LDL TRIG LDLHDL CHOL_HDL;
 table (CHOLTOT HDL LDL TRIG LDLHDL CHOL_HDL) * (mean StdDev) ,  bmi / box= 'Cholesterol'; run;

*Correlations between blood vitamin E and cholesterol variables;
ods trace on;
proc corr data=probmi;
 var VitE;
 with CHOLTOT HDL LDL TRIG LDLHDL CHOL_HDL;
ods output PearsonCorr=PCorr; run;
ods trace off;
proc print data=PCorr; run;
