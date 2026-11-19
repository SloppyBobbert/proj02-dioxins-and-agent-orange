# Project 02 Proposal: Agent Orange and Blood Pressure in Vietnam

**Team members:** Brandon Tran

See the [Project 02 instructions](https://data385.github.io/project/proj02_wholegame.html) for what goes in each section. Bullet points are great. Put any images in an `img/` folder.

## 1. Problem statement

_Who has the problem, what decision or need it involves, why it matters, and what you expect to find._

Vietnamese communities and public health researchers need a better understanding of the lasting health effects associated with wartime herbicide exposure. I want to investigate whether people living in areas with greater historical spraying have higher blood pressure after accounting for other relevant factors.

This could help researchers identify questions for follow-up health and exposure studies. I expect a positive association, but will report the results even if the relationship is weak or absent. My analysis will examine association and cannot establish that Agent Orange caused an individual's health condition.

## 2. Research question

_A clear association between a response and at least one predictor variable._

Is greater historical wartime herbicide exposure associated with higher adult systolic blood pressure in Vietnam after accounting for age, sex, smoking, socioeconomic conditions and bombing intensity?


## 3. Data acquisition

_In 1-2 sentences, describe the data you intend to collect and how you will get it._

I'm planning on diving deeper into Vietnamese individual health and demographic records from the Vietnam National Health Survey 2001-2002 and historical exposure estimates derived from military spraying records.

### a. Confirm viability

_Scraping: summarize the "Before You Scrape" checklist. Downloading: citation, link to the documentation, and how the data were originally collected. Collecting it yourself: how you are collecting it and where you are storing it._

Candidate sources and documentation:

- **Health survey:** conducted by Vietnam's Ministry of Health and General Statistics Office. [Do (2009)](https://documents.worldbank.org/curated/en/389811468124759683/pdf/WPS5041.pdf) describes its collection and geographic information.
- **Measured blood pressure:** [Gospodinov and Nguyen (2015)](https://www.canadiancentreforhealtheconomics.ca/wp-content/uploads/2015/12/GospodinovNguyen.pdf) confirms that the survey included objective blood-pressure readings.
- **Spraying records:** the [Agent Orange Data Warehouse](https://www.workerveteranhealth.org/milherbs/new/datalayers.php) documents military spraying records and geographic exposure information.
- **Matching precedent:** [Le, Pham and Polachek (2022)](https://doi.org/10.1016/j.worlddev.2022.105813), with an [open working-paper version](https://docs.iza.org/dp14782.pdf), links commune exposure estimates to survey health records. Its blood-pressure outcome is a disease indicator, so our proposed numerical outcome would be a different analysis.

**Still to verify:** access and reuse conditions for the exact files, availability of numerical blood-pressure fields with usable location codes, compatibility of the geographic identifiers and at least 200 usable observations with six substantive variables. Public papers do not establish open access to the underlying records.

### b. Variables of interest

_If you do not have the data yet, list the variables you plan to collect and the exact question text. Include 1) the variable name, 2) data type 3) description. Use bullet points._

I still don't have the data yet, but these are the main variables I plan on collecting. 
| Variable | Type | Description |
|---|---|---|
| systolic_bp | Quantitative | Systolic blood pressure in mmHg, summarized from valid readings according to the survey protocol |
| herbicide_exposure | Quantitative | Commune-level historical spraying exposure score |
| age | Quantitative | Age in years at the survey |
| sex | Categorical | Sex recorded by the survey |
| ever_smoked | Categorical | Whether the respondent has smoked |
| education | Categorical | Recorded education level |
| household_wealth | Categorical | Recorded household wealth group |
| bombing_intensity | Quantitative | Wartime bombing exposure for the matched area |

## 4. Data example

_Scraping: a URL and an annotated screenshot. Downloading: a link to your rendered `data_management.pdf` with `glimpse()`. Collecting: a screenshot of one example row._

I only made a very quick example of the spraying totals from [Table 2 of the Agent Orange Data Warehouse](https://www.workerveteranhealth.org/milherbs/new/chemuse.php) before I invested too much time into scraping data I may not need. 

The example contains 10 annual records from 1962 through 1971. Each row represents one year, with columns showing the quantities of different herbicides sprayed in liters.

[View the data example](data_management.pdf)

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

I will compare a simple exposure-only model with the adjusted model. The exposure coefficient will describe the difference in predicted blood pressure associated with an additional exposure-score unit, holding the included variables constant.

I will check residual plots, nonlinear age patterns, influential observations and collinearity. I will report model fit and confidence intervals. Survey weights and uncertainty calculations will follow the survey documentation, including dependence among people sharing communes.

Migration, nonrandom spraying locations and unmeasured factors limit causal interpretation. Education and wealth may also reflect past exposure, so adjusting for them changes the association being estimated.

If only a yes/no disease indicator is obtainable, the outcome and model choice will need revision before analysis.

## 7. Communicate

_How you plan to present your results (website, poster, or short slide presentation)._

I plan to present the results through a short slide presentation supported by the written report. I will show the main exposure-outcome plot, adjusted model results and the most important limitations. Any recommendation will focus on further research and will reflect the uncertainty in my findings.

## 8. LLM disclaimer

_Whether and how you will use AI tools: the specific tool, its use, and your data protection methods. If you won't use any, say so._

I will use ChatGPT/Codex to help locate sources from their native sites, translate Vietnamese text if needed, explain statistical methods and troubleshoot R code (I've only ever done Linear Regression in Python). I will verify source claims and check the code and interpretations myself.

I will share public documentation, code and permitted aggregate results with AI tools. Individual health records and identifying information will stay out of AI prompts and public GitHub files.
