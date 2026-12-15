# Project 02: Dioxins and heart disease

**Brandon Tran · DATA 385**

[Report (PDF)](report.pdf) · [Report with R code](report.html) · [Data prep (PDF)](data_management.pdf) · [Website](website/index.qmd)

I put my data prep and analysis together in [report.qmd](report.qmd), where I started with the blood test results the way [NHANES](https://www.cdc.gov/nchs/nhanes/about/index.html) reported them. In Part 2 I went back to see how many of those results were substitutes and whether changing them would change my answer.

## A few terms first

**[Dioxins and furans](https://www.who.int/news-room/fact-sheets/detail/dioxins-and-their-effects-on-human-health)** are two related groups of chemicals that can form during industrial processes or when waste burns. They build up in animal fat. Most people are exposed through food.

**[NHANES](https://www.cdc.gov/nchs/nhanes/about/index.html)** (National Health and Nutrition Examination Survey) combines interviews, physical exams and lab tests. I could match someone's answers about their health to their blood test, but only some people had their blood tested for these chemicals.

**[PCBs](https://www.epa.gov/pcbs/learn-about-polychlorinated-biphenyls)** (polychlorinated biphenyls) are chemicals once used in electrical equipment. Some act like dioxins. [PCB-169](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2003/DataFiles/L28DFP_C.htm#LBXHXCLA) is the one I looked at separately.

## 1. Problem statement

I started out looking for data on Agent Orange use in Vietnam. I could find records of how much was sprayed and generally where, but I couldn't match them to anyone's health outcomes years later.

What caught my attention was that [Agent Orange contained traces of TCDD](https://www.publichealth.va.gov/exposures/agentorange/basics.asp), a type of dioxin. So I figured if I couldn't match the spraying records to anyone's health outcomes, maybe I could at least look at what happened to people who had their blood tested for TCDD. That's how I came across NHANES, where I could match those blood tests to death records.

I used a [TEQ](https://pmc.ncbi.nlm.nih.gov/articles/PMC2290740/#P3) (toxic equivalent) score to combine 6 dioxins and 9 related chemicals called furans, but I also wanted to know how much that score would tell a public health team beyond what they already knew from someone's age and smoking history.

## 2. Research question

Among the US adults in my NHANES sample, were higher reported blood levels of dioxins and furans, combined as a TEQ score, associated with higher odds of dying from heart disease within 15 years?

I expected the odds to go up as the score went up.

I'm looking at adults in the US who were at least 20 and answered `No` to the 5 questions I used to check for cardiovascular disease when they were interviewed. I don't know where they were exposed, so I can't use this data to answer my original question about Vietnam.

## 3. Data acquisition

I downloaded the [NHANES survey and lab data](https://wwwn.cdc.gov/nchs/nhanes/default.aspx) from 1999 through 2004 and the [mortality files through 2019](https://www.cdc.gov/nchs/linked-data/mortality-files/index.html). Both are free and available to the public.

The National Center for Health Statistics (NCHS) interviews people, does physical exams and collects lab samples to study health and nutrition in the US. They also match eligible participants to the National Death Index.

- **1999–2000:** [DEMO](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/1999/DataFiles/DEMO.xpt), [SMQ](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/1999/DataFiles/SMQ.xpt), [BMX](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/1999/DataFiles/BMX.xpt), [MCQ](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/1999/DataFiles/MCQ.xpt), [LAB28POC](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/1999/DataFiles/LAB28POC.xpt), [Deaths](https://ftp.cdc.gov/pub/Health_Statistics/NCHS/datalinkage/linked_mortality/NHANES_1999_2000_MORT_2019_PUBLIC.dat)
- **2001–2002:** [DEMO_B](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2001/DataFiles/DEMO_B.xpt), [SMQ_B](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2001/DataFiles/SMQ_B.xpt), [BMX_B](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2001/DataFiles/BMX_B.xpt), [MCQ_B](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2001/DataFiles/MCQ_B.xpt), [L28POC_B](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2001/DataFiles/L28POC_B.xpt), [Deaths](https://ftp.cdc.gov/pub/Health_Statistics/NCHS/datalinkage/linked_mortality/NHANES_2001_2002_MORT_2019_PUBLIC.dat)
- **2003–2004:** [DEMO_C](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2003/DataFiles/DEMO_C.xpt), [SMQ_C](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2003/DataFiles/SMQ_C.xpt), [BMX_C](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2003/DataFiles/BMX_C.xpt), [MCQ_C](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2003/DataFiles/MCQ_C.xpt), [L28DFP_C](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2003/DataFiles/L28DFP_C.xpt), [Deaths](https://ftp.cdc.gov/pub/Health_Statistics/NCHS/datalinkage/linked_mortality/NHANES_2003_2004_MORT_2019_PUBLIC.dat)

Lab codebooks: [1999 and 2000](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/1999/DataFiles/LAB28POC.htm) · [2001 and 2002](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2001/DataFiles/L28POC_B.htm) · [2003 and 2004](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2003/DataFiles/L28DFP_C.htm)

[2019 mortality dictionary](https://www.cdc.gov/nchs/data/datalinkage/public-use-linked-mortality-files-data-dictionary.pdf) · [Earlier downloads and supporting files](#earlier-downloads-not-in-my-models)

### Variables of interest

**Response**

`heart_death_15yr` is categorical. I counted a `Yes` if someone died from heart disease (code 001) within 180 months of their interview. I counted a `No` if they lived at least that long or died from another known cause first. If I couldn't tell, I left it missing.

**Exposure**

`exposure_score` is quantitative. It's a partial TEQ since I only included the 15 chemicals I could match across all 3 surveys, where NHANES reported the results in pg/g lipid (picograms per gram of blood fat). I matched each [NHANES lab column](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2003/DataFiles/L28DFP_C.htm#LBXTCDLA) to its [2005 World Health Organization toxicity factor in Table 1](https://pmc.ncbi.nlm.nih.gov/articles/PMC2290740/#T1). I followed the [review's formula](https://pmc.ncbi.nlm.nih.gov/articles/PMC2290740/#P3): multiply each person's blood levels by the corresponding factors and add the 15 results. The [report](report.qmd#how-to-read-the-nhanes-codes) lists each chemical and its factor.

I kept `pcb169` (the amount of PCB-169 in the same blood sample) separate. My question was about dioxins and furans. If I included PCB-169 in the score, I couldn't compare the same score with and without PCB-169 as a separate predictor. I saved its [detection flag](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2003/DataFiles/L28DFP_C.htm#LBDHXCLC) as `pcb_flag` so I could check that result separately too.

**Other variables**

My other quantitative variables are `age` in years, `bmi` (body mass index, a measure of weight relative to height) in kg/m² and `income_ratio`, which is family income divided by the poverty threshold. NHANES records [ages of 85 and up](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2003/DataFiles/DEMO_C.htm#RIDAGEYR) as 85 and [income ratios of 5 and up](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2003/DataFiles/DEMO_C.htm#INDFMPIR) as 5.

My categorical variables are `sex`, `race` (the NHANES race and ethnicity category), `education`, `ever_smoked` (whether someone smoked at least 100 cigarettes in their lifetime) and `cycle` (which survey they were in).

`no_history` is categorical. I only counted someone as having no history of cardiovascular disease if they answered `No` to all 5 questions about heart failure, coronary heart disease, angina (chest pain from low blood flow to the heart), heart attack and stroke.

I used `SEQN` (participant ID) to match people and check for duplicates. The [lab weight](https://wwwn.cdc.gov/nchs/nhanes/tutorials/Weighting.aspx) tells me roughly how many people each participant represents. I checked that it was positive but counted each person once. My results describe the 2,643 people I kept, not the US population.

## 4. Data example and how I ran the code

I started with 3,323 adults who had results for all 18 chemicals. After I checked their medical history, matched the death records and dropped people with missing information, I had 2,643 rows and 55 columns in my data management notebook, including the 15 results and flags for my score, plus PCB-169 and its own flag. Each row represents one person.

[Data management notebook](data_management.qmd) · [PDF with `glimpse()` and the counts at each step](data_management.pdf) · [Report source](report.qmd)

I kept the linked analysis dataset off GitHub. The original CDC public-use downloads are in `data/`. To run the code, use `DEMO` (demographics), `SMQ` (smoking questionnaire), `BMX` (body measurements) and `MCQ` (medical conditions questionnaire) for each survey. I also used one `NHANES_YYYY_YYYY_MORT_2019_PUBLIC.dat` file per survey from [NCHS](https://ftp.cdc.gov/pub/Health_Statistics/NCHS/datalinkage/linked_mortality/).

I put the files for 1999 and 2000 (no suffix, plus `LAB28POC.xpt`) and 2001 and 2002 (`_B`, plus `L28POC_B.xpt`) in `data/nhanes_99_02/`. The files for 2003 and 2004 (`_C`, plus `L28DFP_C.xpt`) go in `data/`. Each mortality file goes with its survey.

From the project folder, set `NHANES_DATA` to the folder containing `nhanes_99_02` for this session.

I used R and Quarto and needed LaTeX for the PDFs. The R packages I used are `tidyverse`, `tibble`, `haven`, `tidymodels`, `gtsummary`, `gt`, `knitr` and `rmarkdown`.

From the main project folder, run:

```sh
export NHANES_DATA="$PWD/data"
quarto render data_management.qmd
quarto render report.qmd --to all
quarto render website
```

I kept the prep code in the report so you don't need to run the notebook first. Open `report.html` to see the R code. Rendering the website copies `report.html`, both project PDFs and my source notes into `website/docs/`. The Browse data page uses `website/file-summary.json`, not participant records. To refresh the summaries with all 51 original datasets in place, run `Rscript website/summarize-files.R` from the project folder before rendering the site. This step also uses `jsonlite`. The website uses saved copies of the graphs. If the analysis changes, save the 5 graphs from `report.html` in order as `website/score-distribution.png`, `website/heart-deaths.png`, `website/roc-curves.png`, `website/lab-limits.png` and `website/score-trends.png`. Update the numbers in the text and tables before rendering the website.

## 5. EDA (exploratory data analysis)

I used `read_xpt()` for the survey files and `read_fwf()` for the mortality files. I matched people with `left_join()` and used `count()` to see how many people in each survey died from heart disease within 15 years. I needed those first 2 functions because NHANES uses SAS transport files (`.xpt`) and NCHS puts each field in a specific spot on a line (`.dat`).

The first thing I noticed in my `tbl_summary()` table was the difference in age. The median was 73 for the people who died from heart disease and 43 for everyone else. Of the 471 people who died within 15 years, 120 died from cancer and 103 from heart disease. The notebook shows all 10 cause categories.

I made histograms to see how the scores varied across surveys, then split everyone into 4 groups by score. What caught my attention was that 69 of the 103 heart disease deaths were in the highest group, but the median age went from 31 in the lowest group to 65 in the highest.

## 6. Modeling

### Part 1. What did I get with the reported scores?

Since my outcome was a `Yes` or a `No`, I used logistic regression like we did in AE11. I took `log2()` of the score so I could compare the odds each time it doubled.

With just the score I got an odds ratio of 3.25, but once I accounted for age and the other background variables that dropped to 1.48. When I added PCB-169 it dropped again to 1.18. I used the same 2,643 people each time.

Going off that first comparison I figured the blood test would help quite a bit with prediction. I fit both models on the first 2 surveys and tried them on the 1,019 people from 2003 and 2004. Adding the score helped me rank people a little better ([AUC](https://yardstick.tidymodels.org/reference/roc_auc.html) went from 0.849 to 0.859).

### Part 2. What did those numbers actually mean?

I had a TCDD result for everyone, but when I checked [the flag that goes with it](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2003/DataFiles/L28DFP_C.htm#LBDTCDLC) I found out the lab didn't detect TCDD in 2,073 of those 2,643 people. NHANES had already [put in a substitute](https://www.cdc.gov/environmental-exposure-report/php/about-the-data/limit-of-detection.html), so I went back and checked all 15 chemicals. The median share of the score from substitutes went from 66.0% to 38.9% to 12.9% across the 3 surveys, without weights.

I got adjusted odds ratios of 1.38 when I halved the substitutes, 1.54 when I raised them to about the lab limit and 1.42 when I left TCDD out. With just the 2 chemicals detected in at least 60% of each survey I got 0.94, but that's a different mixture.

I didn't even need to put in zeros to reverse the trend. The reported medians went from 13.71 to 12.42 to 11.17 across surveys. Just halving the substitutes gave me 9.21, 9.72 and 10.56. I left every result the lab detected alone.

PCB-169 was below the limit for 648 people (24.5%). Keeping the original score and changing only those PCB substitutes gave me odds ratios of 1.21 when I halved them and 1.17 at about the limit.

Then I left PCB-169 as reported and changed the score. Putting in zeros left 82 people with a score of zero, so I added 1 to all 3 scores before taking logs. With PCB-169 in the model, the odds ratios per doubling of the score plus 1 were 1.18 using reported values, 1.12 when I halved the substitutes and 1.04 with zeros. That doesn't tell me which version is right.

### Who was I comparing?

For the original score, leaving income out of the model changed the adjusted odds ratio from 1.48 to 1.46. That let me add back 214 people who were missing only income, and then I got 1.29. In a separate check I kept income but left out the 52 people recorded as 85. I got 1.56. Neither check gives me the missing incomes or exact ages.

### Would the blood test change who got a call?

I tried all those scores on the same last survey, so those extra comparisons don't give me new test groups. Only 48 people in that survey died from heart disease within 15 years.

I also tried sorting the predictions like I sorted residuals in HW05. If a public health team could call 100 people, 96 of them would've gotten a call either way. Each list included 28 people who died from heart disease. I'd check both models on a new group at the team's actual cutoff before recommending another blood test.

### Where I used the class code

I used the Week 6 joins and `pivot_longer()` to match each chemical to its flag, then Week 10's `map_dbl()` to try the different scores. For the models I followed Week 14 and AE11, using `logistic_reg()`, `fit()` and `tidy()` for the odds ratios and `augment()`, `roc_curve()` and `roc_auc()` for prediction. I split by survey year instead of randomly so I could check the predictions on people who came in later.

## 7. Communication

The [presentation](website/index.qmd) follows the report in order. The other tabs have the [Vietnam photos and credits](website/vietnam.qmd), [data, methods and sources](website/about.qmd), [Part 1 model results](website/part1.qmd) and [Part 2 lab checks](website/part2.qmd). After rendering, open `website/docs/index.html` and keep the other pages in the same folder.

## 8. LLM (large language model) disclaimer

I originally planned to use ChatGPT and Codex to find sources, translate Vietnamese if I needed it, explain the statistics and troubleshoot my R code. I also used them to match the files, try survey weights before narrowing the question to my sample, write and check the R code, check the lab flags and downloads, revise my writing and make the website. I used GPT, Claude and Gemini to compare short examples of my writing and code with my exam. I also had AI reviewers compare the report, notebook and presentation with my coursework before revising them.

I kept the linked analysis dataset out of AI prompts and off GitHub.

### Earlier downloads (not in my models)

I also checked the files from when I was looking at other questions. These 32 survey files and the DNA file aren't needed to run the report.

- **1999–2000:** [BPQ](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/1999/DataFiles/BPQ.xpt) · [BPX](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/1999/DataFiles/BPX.xpt) · [CFQ](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/1999/DataFiles/CFQ.xpt) · [DIQ](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/1999/DataFiles/DIQ.xpt) · [LAB16](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/1999/DataFiles/LAB16.xpt) · [LAB18](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/1999/DataFiles/LAB18.xpt) · [LEXABPI](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/1999/DataFiles/LEXABPI.xpt) · [LEXPN](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/1999/DataFiles/LEXPN.xpt) · [PFQ](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/1999/DataFiles/PFQ.xpt)
- **2001–2002:** [BPQ_B](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2001/DataFiles/BPQ_B.xpt) · [BPX_B](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2001/DataFiles/BPX_B.xpt) · [CFQ_B](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2001/DataFiles/CFQ_B.xpt) · [DIQ_B](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2001/DataFiles/DIQ_B.xpt) · [L16_B](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2001/DataFiles/L16_B.xpt) · [L40_B](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2001/DataFiles/L40_B.xpt) · [LEXAB_B](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2001/DataFiles/LEXAB_B.xpt) · [LEXPN_B](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2001/DataFiles/LEXPN_B.xpt) · [PFQ_B](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2001/DataFiles/PFQ_B.xpt)
- **2003–2004:** [BAX_C](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2003/DataFiles/BAX_C.xpt) · [BPQ_C](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2003/DataFiles/BPQ_C.xpt) · [BPX_C](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2003/DataFiles/BPX_C.xpt) · [DIQ_C](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2003/DataFiles/DIQ_C.xpt) · [L10_C](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2003/DataFiles/L10_C.xpt) · [L16_C](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2003/DataFiles/L16_C.xpt) · [L24PP_C](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2003/DataFiles/L24PP_C.xpt) · [L25_C](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2003/DataFiles/L25_C.xpt) · [L28NPB_C](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2003/DataFiles/L28NPB_C.xpt) · [L28OCP_C](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2003/DataFiles/L28OCP_C.xpt) · [L40_C](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2003/DataFiles/L40_C.xpt) · [LEXAB_C](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2003/DataFiles/LEXAB_C.xpt) · [LEXPN_C](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2003/DataFiles/LEXPN_C.xpt) · [PFQ_C](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2003/DataFiles/PFQ_C.xpt)
- **1999–2002:** [DNA methylation data](https://wwwn.cdc.gov/Nchs/data/nhanes/dnam/dnmepi.sas7bdat) · [Documentation](https://wwwn.cdc.gov/Nchs/Nhanes/DNAm/Default.aspx)

I checked the file contents and SHA-256 hashes against CDC downloads. All 18 inputs above, these 33 other data files and the [NCHS R example](https://ftp.cdc.gov/pub/Health_Statistics/NCHS/datalinkage/linked_mortality/R_ReadInProgramAllSurveys.R) matched. My copy of `L16_C.xpt` ends in `.XPT`, and the R example is named `lmf_readin.R` locally. The other file, `mort_read.R`, is a saved 404 error page. I couldn't verify its original URL. Neither script runs in my report.

See the [current linkage notes](https://www.cdc.gov/nchs/linked-data/mortality-files/index.html), [file description](https://www.cdc.gov/nchs/data/datalinkage/public-use-linked-mortality-file-description.pdf), [2019 dictionary](https://www.cdc.gov/nchs/data/datalinkage/public-use-linked-mortality-files-data-dictionary.pdf) and [2003–04 demographics codebook](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2003/DataFiles/DEMO_C.htm).
