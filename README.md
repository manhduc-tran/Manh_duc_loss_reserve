# Manh_duc_loss_reserve
Loss reserve analysis
# Chain Ladder Loss Reserving Analysis — Private Passenger Auto

An actuarial reserving project estimating the IBNR (Incurred But Not Reported) reserve for a Private Passenger Automobile insurance book of business, using the Chain Ladder method — validated against known actual outcomes.

## Overview

This project applies the **Chain Ladder method**, the most widely used loss reserving technique in property-casualty actuarial practice, to estimate outstanding claim reserves for **State Farm Mutual Group** using ten years of historical paid-loss data (accident years 1998–2007).

Unlike most student exercises, this analysis goes one step further: because the underlying dataset also contains the *fully developed* loss values for every accident year, the model's projections are **backtested against known actual outcomes** — allowing the accuracy of the Chain Ladder method to be directly quantified rather than assumed.

**Key result:** The model projects a total IBNR reserve of **~US$13.1M** against a projected ultimate loss of ~US$114.5M, with an overall projection error of **0.29%** when compared to actual, fully developed results.

## Motivation

This project was built as a self-directed learning exercise to apply core actuarial reserving concepts (loss triangles, development factors, IBNR estimation) to a real, publicly available dataset — as preparation for actuarial exams (currently sitting Exam P) and P&C actuarial internship/entry-level roles.

## Data Source

- **Dataset:** [CAS Loss Reserving Database](https://www.casact.org/publications-research/research/research-resources/loss-reserving-data-pulled-naic-schedule-p) — compiled by the Casualty Actuarial Society (CAS) from Schedule P filings submitted to the NAIC by U.S. property-casualty insurers.
- **Line of business:** Private Passenger Automobile (`ppauto_pos98-07.csv`)
- **Period:** Accident years 1998–2007, developed through development lag 10
- **Company analyzed:** State Farm Mutual Group (GRCODE 1767), selected after screening all 143 companies in the dataset for data completeness, monotonicity, and premium volume.

> The dataset is publicly released by CAS for actuarial research and education. See the CAS website for terms of use.

## Repository Structure

```
├── PP_Auto_Data_Clean.xlsx      # Full analysis workbook (see sheet breakdown below)
├── Loss_Reserve_Report.docx     # Full write-up: methodology, results, validation
└── README.md
```

### Inside `PP_Auto_Data_Clean.xlsx`

| Sheet | Contents |
|---|---|
| `Data` | Full raw dataset (13,250 rows, all 143 companies), cleaned and reformatted from the original CAS CSV |
| `Company_List` | Summary statistics per company (row count, total incurred/paid losses, earned premium, zero-paid-loss count) |
| `sheet screening` | Automated screening of all 143 companies against selection criteria (data completeness, monotonicity), with `Qualify` flag (DAT / KHONG DAT) |
| `Triangle_statefarm` | Cumulative paid loss triangle for State Farm Mutual Group, age-to-age development factors, CDF to ultimate, and IBNR calculation |
| `Development pattern` | Pivot table and chart of the loss development pattern by accident year |
| `Sheet1` | Monotonicity check pivot (count of decreasing CumPaidLoss observations by company) |

## Methodology

1. **Data screening** — filtered 143 companies for data completeness (100/100 records), monotonically increasing cumulative paid losses, and sufficient premium volume.
2. **Loss triangle construction** — built a cumulative paid loss triangle, truncated to simulate a realistic evaluation date (end of accident year 2007).
3. **Age-to-age development factors** — calculated using the volume-weighted average method for each development period.
4. **Cumulative development factors (CDF)** — compounded factors forward to ultimate.
5. **Ultimate loss projection & IBNR** — applied CDFs to the latest known paid loss for each accident year to project ultimate losses and the resulting IBNR reserve.
6. **Model validation** — compared projected ultimate losses against the actual, fully developed values available in the dataset.

Full methodology, formulas, assumptions, and limitations are documented in [`Loss_Reserve_Report.docx`](./Loss_Reserve_Report.docx).

## Key Results

| Metric | Value |
|---|---|
| Total Latest Paid Loss | $101,400,750 |
| Total Projected Ultimate Loss | $114,523,246 |
| Total IBNR Reserve | $13,122,496 |
| Total Actual Ultimate Loss (known) | $114,859,454 |
| Overall Model Error | 0.29% |

## Tools Used

- **Microsoft Excel** — data cleaning, company screening (COUNTIF/COUNTIFS/SUMIFS formulas), loss triangle construction, development factor calculation, PivotTables and charts
- **Microsoft Word** — final report
- **Python** - checking data
## Limitations

The Chain Ladder method assumes stable development patterns and sufficient claim volume; it may be less reliable for long-tailed lines of business, newly established insurers, or companies undergoing rapid change. See the full report for a detailed discussion of assumptions and limitations.

## Future Work

- Apply the Bornhuetter-Ferguson method for comparison, particularly for the least mature accident years
- Repeat the analysis using Incurred Losses rather than Paid Losses
- Extend the screening and analysis to additional companies of varying size (e.g., United Services Automobile Association, New Jersey Manufacturers Group — both of which also passed the screening criteria) to assess how model accuracy varies with claims volume

## Author

Trần Mạnh Đức — Actuarial student.
manhducctr@gmail.com

## License / Data Attribution

This project uses publicly available data from the Casualty Actuarial Society's Loss Reserving Database, used here for educational purposes. All analysis and code in this repository are shared under the MIT License unless otherwise noted.
