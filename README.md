# Non-Life Insurance Loss Reserving & Reserve Adequacy Analysis

### A Paid Chain Ladder Case Study of State Farm Mutual Group

## 1. Project Overview

This personal actuarial project focuses on loss reserving in non-life insurance using the **Paid Chain Ladder Method**.

The study analyzes the Private Passenger Automobile insurance portfolio of State Farm Mutual Group using historical claims data from the Casualty Actuarial Society (CAS) Loss Reserving Database.

The project covers data screening and preparation, loss development analysis, reserve estimation, IBNR analysis and reserve adequacy assessment.

## 2. Project Objectives

- Assess data quality and select a suitable insurance group.
- Analyze historical loss development patterns.
- Estimate ultimate losses and outstanding claim reserves using the Paid Chain Ladder Method.
- Distinguish case reserves from estimated Bulk/IBNR reserves.
- Compare model-based estimates with the insurer's booked reserves.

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

## 7. Key Actuarial Insights

- The Paid Chain Ladder Method provides a structured estimate of outstanding claim liabilities from historical paid-loss development.
- Separating case reserves from estimated Bulk/IBNR clarifies the composition of total unpaid reserves.
- The insurer's booked reserve is higher than the model-based reserve estimate.
- Reserve coverage ratios measure the relationship between booked and estimated reserves, rather than regulatory adequacy.
- The estimated reserve depends on the stability of development factors and the selected tail factor.

## 8. Technical Skills and Tools

| Tool | Application |
|---|---|
| Microsoft Excel | Data preparation, company screening and reserve estimation |
| Excel formulas | SUMIFS, COUNTIFS, INDEX, MATCH and logical functions |
| PivotTables | Data aggregation and loss development analysis |
| Data visualization | Loss development patterns and reserve comparison |
| GitHub | Project documentation and version control |

## 9. Project Deliverables

| File | Description |
|---|---|
| [Company_Screening.xlsx](./Company_Screening.xlsx) | Company screening and data quality assessment |
| [Loss_reserving_backtesting.xlsx](./Loss_reserving_backtesting.xlsx) | Paid Chain Ladder, IBNR and Reserve Adequacy analysis workbook |
| [README.md](./README.md) | Project documentation |

## 10. Reproducing the Analysis

1. Open the company screening workbook to review the selection criteria and the eligible insurance groups.
2. Open the loss reserving workbook and review the State Farm data and cumulative paid loss triangle.
3. Review the development factors, estimated ultimate losses and unpaid reserves at the valuation date of 31 December 2007.
4. Review the IBNR decomposition and comparison of booked and estimated reserves.

## 11. Assumptions and Limitations

- The Chain Ladder Method assumes that historical loss development patterns remain reasonably stable.
- The analysis focuses on a single insurance group and a single line of business.
- Company screening uses the complete historical dataset, which may introduce retrospective selection bias.
- The tail factor is assumed to be 1.000 at Development Lag 10. Payments occurring after this period are not captured.
- The estimated Bulk/IBNR reserve assumes that existing case reserves remain unchanged.
- The deterministic Chain Ladder Method provides point estimates without directly quantifying reserve uncertainty.
- Differences between booked reserves and model-based estimates do not necessarily establish actual reserve insufficiency or excess.

## 12. Conclusion

This project demonstrates the practical application of actuarial reserving techniques to real non-life insurance claims data. The Paid Chain Ladder Method is used to estimate ultimate losses and outstanding claim reserves, distinguish case reserves from Bulk/IBNR, and investigate reserve adequacy relative to the insurer's booked reserves.

By combining insurance knowledge and Excel-based actuarial modeling, this project provides a structured approach to understanding loss reserving and its practical limitations.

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
