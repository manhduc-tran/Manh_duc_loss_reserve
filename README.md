# Non-Life Insurance Loss Reserving & Reserve Adequacy Analysis

### A Paid Chain Ladder Case Study of State Farm Mutual Group

## 1. Project Overview

This personal actuarial project focuses on loss reserving in non-life insurance using the **Paid Chain Ladder Method**.

The study analyzes the Private Passenger Automobile insurance portfolio of State Farm Mutual Group using historical claims data from the Casualty Actuarial Society (CAS) Loss Reserving Database.

The project covers data screening and preparation, reserve estimation, IBNR analysis, reserve adequacy assessment, reserve backtesting and one-year-ahead rolling backtesting in R.

**Repository status:** The README describes the updated analysis. The original Excel workbook and report are currently available in this repository; the revised workbooks, R script and updated report are pending upload.

## 2. Project Objectives

- Assess data quality and select a suitable insurance group.
- Analyze historical loss development patterns.
- Estimate ultimate losses and outstanding claim reserves using the Paid Chain Ladder Method.
- Distinguish case reserves from estimated Bulk/IBNR reserves.
- Compare model-based estimates with the insurer's booked reserves.
- Evaluate reserve estimates against observed subsequent claim payments.
- Assess model performance through one-year-ahead rolling backtesting in R.

## 3. Data Source

| Item | Description |
|---|---|
| Data provider | Casualty Actuarial Society (CAS) |
| Original source | NAIC Schedule P |
| Dataset | `ppauto_pos98-07.csv` |
| Line of business | Private Passenger Automobile Insurance |
| Original dataset | 13,250 observations |
| Number of insurers | 143 |
| Selected insurer | State Farm Mutual Group |
| Company code | 1767 |
| Accident years | 1998–2007 |
| Development lags | 1–10 |
| Valuation date | 31 December 2007 |

**Data source:** [CAS Loss Reserving Data Pulled from NAIC Schedule P](https://www.casact.org/publications-research/research/research-resources/loss-reserving-data-pulled-naic-schedule-p)

## 4. Company Screening

A systematic screening process was conducted to select an insurance group with complete and suitable historical paid-loss data.

| Screening stage | Selection criterion | Remaining insurers |
|---|---|---:|
| Original dataset | All insurers | 143 |
| Insurer type | Single = 0 (insurance groups) | 36 |
| Data completeness | 100 observations | 27 |
| Monotonicity | No decrease in cumulative paid losses | 5 |
| Positive paid losses | No zero or negative paid losses | 3 |
| Final selection | Largest net earned premium | 1 |

State Farm Mutual Group satisfied all screening criteria and had the largest net earned premium among the three eligible groups. These screening criteria are specific to this case study, not mandatory requirements of the Chain Ladder Method.

## 5. Methodology

### 5.1. Loss Development Pattern

Historical cumulative paid losses were analyzed across accident years and development periods. The full dataset was used for retrospective visualization, while only observations available at the valuation date were used to estimate development factors.

### 5.2. Paid Chain Ladder Method

A 10 × 10 cumulative paid loss matrix was constructed. The model was calibrated on the upper triangle of 55 observations available at 31 December 2007.

1. Construct the cumulative paid loss triangle.
2. Calculate volume-weighted Loss Development Factors (LDFs) using matched observations.
3. Calculate Cumulative Development Factors (CDFs).
4. Estimate ultimate losses for each accident year.
5. Estimate total unpaid claim reserves.

```text
LDF = Sum of next-lag cumulative paid losses / Sum of current-lag cumulative paid losses
Ultimate Loss = Latest Cumulative Paid Loss × CDF
Unpaid Reserve = Estimated Ultimate Loss − Latest Cumulative Paid Loss
```

A tail factor of 1.000 was assumed at Development Lag 10.

### 5.3. IBNR Reserve Analysis

The estimated unpaid reserve was decomposed into case reserves and estimated Bulk/IBNR using the insurer's recorded incurred losses and bulk reserves.

| Variable | Calculation |
|---|---|
| Case Reserve | Incurred Loss − Paid Loss − Booked Bulk/IBNR |
| Reported Loss | Incurred Loss − Booked Bulk/IBNR |
| Estimated Unpaid Reserve | Estimated Ultimate Loss − Paid Loss |
| Estimated Bulk/IBNR | Estimated Ultimate Loss − Reported Loss |
| IBNR Difference | Estimated Bulk/IBNR − Booked Bulk/IBNR |

This analysis assumes that existing case reserve estimates remain unchanged. The available data do not allow pure IBNR to be separated from other bulk reserve components, including IBNER.

### 5.4. Reserve Adequacy Analysis

The estimated reserves obtained from the Paid Chain Ladder Method were compared with the insurer's booked reserves.

```text
Booked Reserve = Incurred Loss − Cumulative Paid Loss
Reserve Difference = Estimated Reserve − Booked Reserve
Relative Reserve Difference = Reserve Difference / Booked Reserve
Reserve Coverage Ratio = Booked Reserve / Estimated Reserve
```

This analysis assesses the booked reserves relative to model-based estimates; it is not a regulatory or solvency assessment.

### 5.5. Reserve Backtesting

A retrospective assessment compares booked and estimated reserves with subsequent payments observed through Development Lag 10.

```text
Observed Runoff = Observed Paid Loss at Lag 10 − Latest Paid Loss
Reserve Error = Estimated Reserve − Observed Runoff
Relative Reserve Error (%) = Reserve Error / Observed Runoff × 100
```

This approach evaluates reserve estimation performance separately from ultimate loss prediction performance. Relative errors are undefined when observed runoff is zero.

### 5.6. Rolling Backtesting in R

A one-year-ahead rolling backtesting framework was implemented in R.

| Valuation year | Testing year | Valid predictions |
|---:|---:|---:|
| 2003 | 2004 | 5 |
| 2004 | 2005 | 6 |
| 2005 | 2006 | 7 |
| 2006 | 2007 | 8 |
| 2007 | 2008 | 9 |
| **Total** | | **35** |

At each valuation date:

1. Construct a training triangle using only available historical observations.
2. Recalculate volume-weighted development factors.
3. Predict incremental claim payments for the following year.
4. Compare predictions with actual incremental payments.
5. Calculate forecast errors and performance metrics.

Observations without sufficient historical information to estimate development factors were excluded. The expanding-window design prevents future claim observations from entering the estimation of historical development factors.

## 6. Key Results

### 6.1. Loss Reserve Estimation

| Metric | Result |
|---|---:|
| Latest Cumulative Paid Loss | 101,400,750 |
| Booked Incurred Loss | 115,590,174 |
| Estimated Ultimate Loss | 114,523,246 |
| Booked Reserve | 14,189,424 |
| Estimated Unpaid Reserve | 13,122,496 |
| Case Reserve | 5,978,297 |
| Booked Bulk/IBNR | 8,211,127 |
| Estimated Bulk/IBNR | 7,144,199 |
| Observed Paid Loss at Lag 10 | 114,859,454 |
| Ultimate Prediction Error | −0.29% |

*Monetary amounts throughout this README are expressed in the original units of the dataset, pending reconciliation of the workbook units with the original source. Values are rounded for presentation.*

### 6.2. Reserve Adequacy Results

| Metric | Result |
|---|---:|
| Booked Reserve | 14,189,424 |
| Estimated Reserve | 13,122,496 |
| Reserve Difference | −1,066,928 |
| Relative Reserve Difference | −7.52% |
| Reserve Coverage Ratio | 108.13% |
| Relative Bulk/IBNR Difference | −12.99% |

The Paid Chain Ladder Method estimates a total unpaid reserve approximately 7.52% lower than the insurer's booked reserve. This difference alone does not establish that the insurer is over-reserved.

### 6.3. Reserve Backtesting Results

| Metric | Booked Reserve | Paid Chain Ladder |
|---|---:|---:|
| Reserve Amount | 14,189,424 | 13,122,496 |
| Observed Runoff to Lag 10 | 13,458,704 | 13,458,704 |
| Reserve Error | +730,720 | −336,208 |
| Relative Reserve Error | +5.43% | −2.50% |
| Coverage of Observed Runoff | 105.43% | 97.50% |

At the aggregate portfolio level, the Chain Ladder estimate produces a smaller absolute error than the booked reserve when compared with observed runoff through Development Lag 10. Nevertheless, the model underestimates subsequent payments across all nine accident years with observable positive runoff.

### 6.4. Rolling Backtesting Results

| Evaluation metric | Result |
|---|---:|
| Number of predictions | 35 |
| Mean Absolute Error (MAE) | 42,162 |
| Root Mean Squared Error (RMSE) | 71,798 |
| Mean Absolute Percentage Error (MAPE) | 6.12% |
| Weighted Absolute Percentage Error (WAPE) | 4.63% |
| Average Bias | +20,908 |
| Aggregate Prediction Error | +2.30% |

**Performance by valuation year**

| Valuation year | MAE | RMSE | WAPE |
|---:|---:|---:|---:|
| 2003 | 95,707 | 140,975 | 7.63% |
| 2004 | 60,520 | 82,702 | 5.85% |
| 2005 | 31,629 | 55,020 | 3.55% |
| 2006 | 27,964 | 39,285 | 3.47% |
| 2007 | 20,988 | 26,825 | 2.81% |

WAPE decreases from 7.63% in 2003 to 2.81% in 2007. Differences in the number of predictions and development-lag composition should be considered when interpreting this improvement. Forecast errors are defined as predicted minus actual payments.

## 7. Key Actuarial Insights

- The Paid Chain Ladder Method provides a relatively close approximation of observed cumulative paid losses through Development Lag 10.
- Ultimate loss prediction errors can conceal larger relative errors in outstanding reserve estimates.
- The insurer's booked reserve is higher than the model-based reserve estimate.
- The model produces a smaller aggregate reserve error against observed runoff, although this does not establish its general superiority over the insurer's reserving approach.
- Rolling backtesting provides additional evidence of short-term forecasting performance.
- Relative prediction errors tend to be higher at later development lags, where historical observations and incremental payments are more limited.

## 8. Technical Skills and Tools

| Tool | Application |
|---|---|
| Microsoft Excel | Data preparation, company screening and reserve estimation |
| Excel formulas | SUMIFS, COUNTIFS, INDEX, MATCH and logical functions |
| PivotTables | Data aggregation and loss development analysis |
| R | Statistical programming and rolling backtesting |
| R functions | Custom functions, loops, conditional statements and matrix operations |
| readxl | Importing insurance data |
| writexl | Exporting backtesting results |
| Data visualization | Model performance and reserve comparison |
| Microsoft Word | Actuarial report writing |
| GitHub | Project documentation and version control |

## 9. Project Deliverables

### Currently in the repository

| File | Description |
|---|---|
| [PP_Auto_Data_Clean.xlsx](./PP_Auto_Data_Clean.xlsx) | Original analysis workbook |
| [Loss_Reserve_Report.docx](./Loss_Reserve_Report.docx) | Original actuarial report |
| [README.md](./README.md) | Updated project documentation |

### Updated deliverables pending upload

| File | Description |
|---|---|
| `Company_Screening_Revised.xlsx` | Revised company screening and data quality assessment |
| `PP_Auto_Data_Reserve_Backtesting.xlsx` | Paid Chain Ladder, IBNR, Reserve Adequacy and Reserve Backtesting |
| `Rolling_Backtesting.R` | Custom R implementation of one-year-ahead rolling backtesting |
| `StateFarm_Backtesting.xlsx` | Detailed predictions and model evaluation results |
| Updated actuarial report | Revised methodology, results and limitations |

## 10. Reproducing the Analysis

Once the updated workbook and R script are uploaded, install the required R packages:

```r
install.packages(c("readxl", "writexl"))
```

Run the rolling backtesting script using the State Farm dataset in the `Data_statefarm` worksheet. Update the input file path to match the location of the workbook.

The implementation includes full loss triangle construction, dynamic training triangle generation, volume-weighted LDF estimation, one-year-ahead payment prediction, rolling backtesting, evaluation by valuation year and development lag, and export of results to Excel.

## 11. Assumptions and Limitations

- The Chain Ladder Method assumes that historical loss development patterns remain reasonably stable.
- The analysis focuses on a single insurance group and a single line of business.
- Company screening uses the complete historical dataset, which may introduce retrospective selection bias.
- The tail factor is assumed to be 1.000 at Development Lag 10. Payments occurring after this period are not captured.
- The estimated Bulk/IBNR reserve assumes that existing case reserves remain unchanged.
- The deterministic Chain Ladder Method provides point estimates without directly quantifying reserve uncertainty.
- One-year-ahead rolling backtesting evaluates short-term payment forecasts rather than the accuracy of the entire ultimate reserve.
- Differences between booked reserves and model-based estimates do not necessarily establish actual reserve insufficiency or excess.

## 12. Conclusion

This project demonstrates the practical application of actuarial reserving techniques to real non-life insurance claims data. The Paid Chain Ladder Method is used not only to estimate ultimate losses and outstanding claim reserves but also to investigate reserve adequacy and evaluate forecasting performance through retrospective and rolling backtesting.

By combining insurance knowledge, Excel-based actuarial modeling and statistical programming in R, this project provides a structured approach to understanding loss reserving and its practical limitations.

## 13. References

1. Casualty Actuarial Society. [Loss Reserving Data Pulled from NAIC Schedule P](https://www.casact.org/publications-research/research/research-resources/loss-reserving-data-pulled-naic-schedule-p).
2. Friedland, J. (2010). *Estimating Unpaid Claims Using Basic Techniques*. Casualty Actuarial Society.
3. National Association of Insurance Commissioners (NAIC). Schedule P – Analysis of Losses and Loss Expenses.

## Author

**Trần Mạnh Đức** — Actuarial Student

Research interests: Non-Life Insurance, Loss Reserving, Actuarial Modeling and Statistical Analysis.

Email: manhducctr@gmail.com

## Data Attribution

This project uses publicly available insurance claims data provided by the Casualty Actuarial Society for educational and research purposes. Refer to the data provider for applicable terms of use.

This is an independent academic project and is not affiliated with State Farm Mutual Group.
