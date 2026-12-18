# Project 02 Proposal: Agent Orange and Blood Pressure in Vietnam

**Team members:** Brandon Tran

See the [Project 02 instructions](https://data385.github.io/project/proj02_wholegame.html) for what goes in each section. Bullet points are great. Put any images in an `img/` folder.

## 1. Problem statement

_Who has the problem, what decision or need it involves, why it matters, and what you expect to find._

Dioxin (2,3,7,8-TCDD) is the contaminant of greatest health concern in Agent Orange. Communities exposed during the Vietnam War, and public health researchers studying them, need better evidence on whether dioxin exposure raises blood pressure. The Vietnam survey that measured blood pressure has no public microdata, so the individual-level link cannot be tested in that population with accessible data.

NHANES 2003–2004 measures serum dioxin and blood pressure in the same adults, which lets me test the exposure–outcome association directly. If higher dioxin is associated with higher systolic blood pressure, that supports further study of Agent Orange–exposed populations and gives a benchmark for the size of the association within the observed US background range. I expect a small positive association, possibly stronger in women, but will report the result even if it is weak or absent. This is an observational association and cannot establish that dioxin caused an individual's blood pressure.
## 2. Research question

_A clear association between a response and at least one predictor variable._

Is higher serum dioxin exposure associated with higher systolic blood pressure in US adults aged 20 and older, after accounting for age, sex, race/ethnicity, smoking, body mass index, education and income?

## 3. Data acquisition

_In 1-2 sentences, describe the data you intend to collect and how you will get it._

I will use the public NHANES 2003–2004 files: measured blood pressure, serum dioxin congeners, urinary 2,4,5-trichlorophenol, HbA1c, diabetes and liver-enzyme results, kidney function, self-reported cancer, and the demographic, body-measure, smoking and blood-pressure questionnaire files, linked by respondent sequence number.

### a. Confirm viability

_Scraping: summarize the "Before You Scrape" checklist. Downloading: citation, link to the documentation, and how the data were originally collected. Collecting it yourself: how you are collecting it and where you are storing it._

Candidate sources and documentation:

- **Health survey:** conducted by Vietnam's Ministry of Health and General Statistics Office. [Do (2009)](https://documents.worldbank.org/curated/en/389811468124759683/pdf/WPS5041.pdf) describes its collection and geographic information.
- **Measured blood pressure:** [Gospodinov and Nguyen (2015)](https://www.canadiancentreforhealtheconomics.ca/wp-content/uploads/2015/12/GospodinovNguyen.pdf) confirms that the survey included objective blood-pressure readings.
- **Spraying records:** the [Agent Orange Data Warehouse](https://www.workerveteranhealth.org/milherbs/new/datalayers.php) documents military spraying records and geographic exposure information.
- **Matching precedent:** [Le, Pham and Polachek (2022)](https://doi.org/10.1016/j.worlddev.2022.105813), with an [open working-paper version](https://docs.iza.org/dp14782.pdf), links commune exposure estimates to survey health records. Its blood-pressure outcome is a disease indicator, so our proposed numerical outcome would be a different analysis.

**Still to verify:** 
-access and reuse conditions for the exact files
-availability of numerical blood-pressure fields with usable location codes 
-compatibility of the geographic identifiers 
-200 usable observations with six substantive variables. 

### b. Variables of interest

_If you do not have the data yet, list the variables you plan to collect and the exact question text. Include 1) the variable name, 2) data type 3) description. Use bullet points._

These are the main variables in the extract:

| Variable | Type | Description |
|---|---|---|
| systolic_bp | Quantitative | Mean of up to four systolic readings in mmHg (`BPXSY1`–`BPXSY4`) |
| dioxin_teq | Quantitative | Lipid-adjusted serum dioxin TEQ in pg/g lipid, computed from the PCDD, PCDF and coplanar PCB congeners |
| tcp_245 | Quantitative | Urinary 2,4,5-trichlorophenol in µg/L (`URX1TB`), as a secondary exposure |
| age | Quantitative | Age in years at the exam (`RIDAGEYR`) |
| sex | Categorical | Sex (`RIAGENDR`) |
| race_ethnicity | Categorical | Race/ethnicity group (`RIDRETH1`) |
| ever_smoked | Categorical | Whether the respondent has smoked at least 100 cigarettes (`SMQ020`) |
| bmi | Quantitative | Body mass index in kg/m² (`BMXBMI`) |
| education | Categorical | Highest education level (`DMDEDUC2`) |
| income_ratio | Quantitative | Family income as a ratio to the poverty threshold (`INDFMPIR`) |
| treated_hypertension | Categorical | Currently taking prescribed medicine for high blood pressure (`BPQ050A`), used to adjust treated readings |
| hba1c | Quantitative | Glycated hemoglobin in percent (`LBXGH`), the main secondary outcome |
| diabetes | Categorical | Diagnosed diabetes from `DIQ010` (yes versus no; borderline and refused set to missing) |
| ggt | Quantitative | Gamma-glutamyl transferase in U/L (`LBXSGTSI`), a liver-enzyme marker |
| fib4 | Quantitative | FIB-4 fibrosis index, computed from age, AST, ALT and platelets |
| egfr | Quantitative | Estimated glomerular filtration rate (CKD-EPI 2021), mL/min/1.73 m2 |
| cancer | Categorical | Ever told had cancer (`MCQ220`), excluding non-melanoma skin cancer |

## 4. Data example

_Scraping: a URL and an annotated screenshot. Downloading: a link to your rendered `data_management.pdf` with `glimpse()`. Collecting: a screenshot of one example row._

The final pooled NHANES 1999–2004 extract has **3,323 rows and 33 columns**. Each row represents one adult aged 20 or older with a complete 18-congener exposure panel. The extract includes 3,319 adults eligible for mortality follow-up. The original 2003–2004 blood-pressure proposal used 1,146 adults.

[View the data preparation and the final `glimpse()` output](data_management.pdf)

## 5. EDA

_The techniques and functions you plan to use to import, wrangle, visualize, and explore the data, and why each is needed._

- Import the files with `haven::read_dta()` or `readr::read_csv()`, depending on their format.
- Use `count()`, `anti_join()` and `left_join()` to check duplicates, unmatched locations and the geographic merge.
- Summarize missingness and count eligible adults and distinct communes.
- Create a `gtsummary::tbl_summary()` table describing the analysis variables.
- Use histograms and boxplots to inspect blood pressure and exposure distributions.
- Use scatterplots and grouped summaries to explore blood pressure against exposure, age and the categorical predictors.

The final sample will be restricted to geographic areas that can be matched reliably. I will examine actual data related to child births and residency information if those fields are available.

## 6. Modeling

_The models you plan to use, your response and predictor variables, and why the models fit your research question._

My main method will be **multiple linear regression**, because the proposed response is numerical blood pressure.

```text
systolic_bp ~ herbicide_exposure + age + sex + ever_smoked
              + education + household_wealth + bombing_intensity
```

I will compare a simple exposure-only model with the adjusted model. The exposure coefficient will describe the difference in predicted systolic pressure associated with doubling of dioxin TEQ, while holding the included variables constant.

Respondents who report current antihypertensive medication (`BPQ050A`) will have 10 mmHg added to their systolic value before fitting, because treatment actually lowers measured pressure. I'll repeat the model excluding treated respondents and also fit the model without the correction and with treatment as a covariate to see how sensitive the estimate is to that choice.

I'm also going to fit 5 secondary outcomes: 

- HbA1c (pre-specified as the main secondary outcome), 
- diagnosed diabetes, 
- GGT and FIB-4, 
- kidney function (eGFR), 
- and self-reported cancer

all with the same design and covariates, and report them as exploratory with a multiple-testing caution. I'll also link the public NCHS mortality file and report all-cause and cardiovascular mortality as exploratory outcomes.

The survey design will be built on the full `DEMO_C` file with `WTSC2YR` (zero for people outside the dioxin subsample) and then subset the design, rather than filtering rows before `svydesign()`. ]

The model will use `SDMVPSU`, `SDMVSTRA` and `WTSC2YR` with `svyglm()`. 

Because of the fact that the dioxin subsample leaves only 15 design degrees of freedom, I'll cheat and use t-based confidence intervals and p-values rather than normal approximations.

The final report will be the a weighted R-squared, a residual plot, and the coefficient across the crude, adjusted and sensitivity models.

Limitations: 
- the data are cross-sectional, so reverse causation is entirely possible
- a single serum measurement reflects recent and cumulative exposure imperfectly
- dioxin has a long half-life but body composition affects lipid-adjusted concentrations 
- unmeasured confounders such as diet, occupation, and general lifestyle are blissfully ignored as factors
- The result will only describe an association in the US population, not the actual cause and effect in Vietnam.

## 7. Communicate

_How you plan to present your results (website, poster, or short slide presentation)._

The presentation will be a simple Quarto website. 

Opening: compares the estimated volume of Agent Orange with other herbicides used in Vietnam. 
Chart: shows the US death rates and the adjusted models. 

Historical context: [Historical quantities, Table 1 (USDA archive)](https://www.nal.usda.gov/sites/default/files/agent-orange/01885.pdf#page=42) and [US Army photograph, National Archives 111-CC-42650](https://commons.wikimedia.org/wiki/File:VA042083_River_Bank_Defoliation.jpg).

## 8. LLM disclaimer

_Whether and how you will use AI tools: the specific tool, its use, and your data protection methods. If you won't use any, say so._

I will use the school's free ChatGPT/Codex to help locate sources from their native sites, translate Vietnamese text if needed, explain statistical methods and troubleshoot R code (I've only ever done Linear Regression in Python). I will verify source claims and check the code and interpretations myself.

I will share public documentation, code and permitted aggregate results with AI tools. Individual health records and identifying information will stay out of AI prompts and public GitHub files.
