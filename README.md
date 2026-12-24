# Mobile Customer Churn: Early Warning Signs and a Retention Plan

**[한국어 요약](README.ko.md)**

A mobile operator loses **28.8% of its customers**, about **$849K of monthly revenue**.
This project answers four business questions with Python, SQL and statistics:
**when do customers leave, what are the early warning signs, who should the retention team call first,
and does a retention campaign pay off?**

![The one-year cliff](outputs/01_tenure_cliff.png)

## Key findings

| # | Finding |
|---|---|
| 1 | **The one-year cliff.** Churn is 17.0% in months 6–10, then jumps to **42.7% at months 11–12** (2.5× higher), most likely when 12-month contracts end. |
| 2 | **Old phones drive churn.** Customers with a phone older than 2 years churn at **36.0%**, compared with **23.0%** for phones under 6 months old. Phone age is the model's strongest signal. |
| 3 | **Falling usage is an early warning.** Customers whose minutes fell by 300+ churn at **34.0%**, compared with 26.4% for customers whose usage grew. |
| 4 | **Current retention offers are not working.** **45.0%** of customers who called the retention team still left, and 41.0% of customers who *accepted* an offer churned anyway. |
| 5 | **No single driver is strong.** All effect sizes are small, so churn has to be predicted by combining many signals. |
| 6 | A **gradient boosting** model (ROC-AUC 0.69) finds **2× more churners than random calls** in the top 10% riskiest customers. |
| 7 | **A targeted campaign pays off** if it saves about **15%** of the churners it reaches (with clearly stated cost assumptions). |
| 8 | The model scores **20,000 new customers** and produces a **call list of 3,922 high-risk customers**, each with its main warning signal. |

![Warning signs](outputs/02_warning_signs.png)

## Recommendations

1. **Contact customers at months 9–10** with a renewal offer, before the one-year anniversary.
2. **Offer phone upgrades** to customers with phones older than 18 months.
3. **Set an alert for sharply falling usage.**
4. **Redesign the retention offer**, and treat any call to the retention team as high risk.
5. **Use the risk score to choose who to call**, and **test new offers with an A/B test** before roll-out.

![Gains chart](outputs/03_model_gains.png)

## Methods

| Step | Tools and methods |
|---|---|
| Data cleaning | pandas: missing values, impossible values (age = 0, negative revenue), Yes/No conversion; one reusable `clean()` function for both files |
| Exploratory analysis | churn by tenure, phone age, usage change and service contacts; matplotlib |
| Statistical testing | Mann–Whitney U with **rank-biserial effect size**, chi-square with **Cramér's V** (drivers ranked by effect size, not p-value) |
| SQL | SQLite: `CASE WHEN`, `HAVING`, **CTEs**, **window functions** (`LAG`, `RANK`); results checked against pandas |
| Modelling | logistic regression vs **gradient boosting** (scikit-learn), stratified split, ROC-AUC, **lift and gains chart**, permutation importance |
| Business case | campaign scenario table and **break-even success rate** |
| Deployment-style output | scoring of a new customer file → prioritised call list |

## Project structure

```
telecom-churn-early-warning/
├── data/
│   ├── cell2celltrain.csv        # 51,047 customers with known outcome
│   ├── cell2cellholdout.csv      # 20,000 customers without outcome ("this month's list")
│   └── README.md
├── sql/
│   └── churn_queries.sql         # 4 business questions in SQL
├── outputs/                      # charts, customers_scored.csv, call_list_this_month.csv
├── churn_early_warning.ipynb     # main analysis
├── requirements.txt
├── README.md
└── README.ko.md
```

## How to run

```bash
pip install -r requirements.txt
jupyter notebook churn_early_warning.ipynb
```

## Limitations

- Data from a US mobile operator in the early 2000s: the **method** transfers to other subscription businesses, the exact numbers do not.
- There is no contract column, so the one-year cliff is an interpretation.
- All findings are associations; only an A/B test can show that an offer *causes* customers to stay.
- Campaign economics use assumed costs and success rates.

## Data

Cell2Cell churn dataset, Teradata Center for Customer Relationship Management, Fuqua School of Business,
Duke University. Used here for non-commercial, educational purposes.

## Acknowledgements

Developed with the help of an AI assistant (Claude) for coding and documentation. Data selection, review of results and conclusions are my own.
