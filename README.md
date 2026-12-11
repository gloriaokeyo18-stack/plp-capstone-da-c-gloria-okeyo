# Fetal Health Cardiotocography (CTG) Triage Analysis

**Track:** Track C — Public Health (Maternal & Neonatal Care)  
**Live Interactive Dashboard:** [View Looker Studio CTG Triage Report](https://datastudio.google.com/reporting/263bed5e-a91d-4df5-a198-8b954d64b417)

![Looker Studio Dashboard Preview](reports/dashboard.png)

---

## 1. Business Problem
In busy maternity units, continuous electronic fetal monitoring via Cardiotocography (CTG) generates high volumes of heart-rate and uterine contraction tracings. Without clear quantitative escalation thresholds, clinicians face two competing risks: delayed obstetric intervention for fetuses experiencing acute hypoxia (**Pathological** tracings) or unnecessary emergency cesarean/instrumental deliveries for healthy fetuses (**Normal** tracings).

* **Primary Stakeholder:** Obstetricians, labor-ward midwives, and maternal-health quality improvement teams.
* **Decision Supported:** Establishing objective CTG alert rules to prioritize **Suspect** and **Pathological** cases for immediate obstetric review while maintaining routine monitoring for **Normal** cases.
* **Analytical Questions:**
  1. How are CTG recordings distributed across **Normal**, **Suspect**, and **Pathological** fetal health classes?
  2. Which heart-rate variability and deceleration indicators most strongly differentiate high-risk outcomes from normal baseline tracings?
  3. Does a combined short- and long-term abnormal variability rule effectively isolate high-risk tracings for clinical escalation?

---

## 2. Key Findings
* **Cohort Breakdown (`n = 2,113` unique tracings):** **77.9%** (`1,646`) Normal, **13.8%** (`292`) Suspect, and **8.3%** (`175`) Pathological.
* **Baseline Heart Rate Alone Is Insufficient:** Average baseline FHR is nearly identical between **Normal (`132.0` bpm)** and **Pathological (`131.7` bpm)** cases, proving wards cannot rely on baseline FHR alone to catch critical fetal distress.
* **Abnormal Short-Term Variability (STV) Flags Early Risk:** Median abnormal STV jumps from **41.0%** (Normal) to **63.0%** (Suspect) and **65.0%** (Pathological).
* **Prolonged Decelerations Separate Pathological Emergencies:** Prolonged decelerations surge to **1.28 per 1,000s** in Pathological tracings—over **25x higher** than Normal (`0.05`) and **12.8x higher** than Suspect (`0.10`)—paired with wide histogram variance (**`51.0`** vs. `7.3` in Suspect).
* **Statistical Validation:**
  * **Kruskal-Wallis Test (All 3 Classes):** $H = 525.45$, $p = 7.95 \times 10^{-115}$
  * **Mann-Whitney U Test (Normal vs. Pathological):** $U = 40,280.5$, $p = 1.77 \times 10^{-55}$

---

## 3. Tools & Technologies
* **Python (`pandas`, `numpy`, `scipy`, `matplotlib`, `seaborn`, `openpyxl`):** Data auditing, reusable cleaning pipeline, statistical hypothesis testing, and EDA visualizations.
* **SQLite (`sqlite3`):** Normalized 3-table relational database (`ctg_clinical_signals`, `ctg_histogram_metrics`, `clinical_triage_reference`) and multi-table SQL queries (`JOIN`, `GROUP BY ... HAVING`, window functions).
* **Google Colab & Jupyter Notebooks:** Reproducible modular workflow across cleaning, EDA, and statistical analysis notebooks.
* **Google Looker Studio:** Interactive 1-page clinical triage dashboard with dynamic class filtering.
* **GitHub:** Version control and project documentation.

---

## 4. Repository Structure
```text
plp-capstone-c-gloria-okeyo/
├── README.md                          # Main project overview, findings, setup, and dashboard link
├── requirements.txt                   # Python dependencies for reproducing all notebooks
├── data/
│   ├── README.md                      # Data source, license, access date, and Ethics & Privacy Statement
│   ├── fetal_health.csv               # Raw SisPorto 2.0 CTG dataset (2,126 records)
│   └── fetal_health.db                # Cleaned 3-table relational SQLite database (2,113 unique records)
├── src/
│   └── cleaning.py                    # Reusable cleaning function returning (cleaned_df, cleaning_log)
├── notebooks/
│   ├── 01_cleaning.ipynb              # Six-dimension data quality audit, cleaning log, and SQLite load
│   ├── 02_eda.ipynb                   # Univariate, bivariate, and segmentation analysis with charts
│   └── 03_analysis.ipynb              # SQL queries via pd.read_sql, KPI scorecard, and statistical tests
├── sql/
│   └── queries.sql                    # Five commented SQL queries (JOIN, HAVING, window function)
└── reports/
    ├── executive_summary.md           # 1–2 page executive summary (Big Idea, findings, impact, limitations)
    ├── dashboard.png                  # Screenshot of the interactive Looker Studio dashboard
    ├── stakeholder_summary.xlsx       # Filterable Excel summary workbook for clinical stakeholders
    └── slides.pdf                     # Demo Day presentation deck (max 10 slides)
```

---

## 5. How to Run
1. **Clone the repository:**
   ```bash
   git clone [https://github.com/gloriaokeyo18-stack/plp-capstone-c-gloria-okeyo.git](https://github.com/gloriaokeyo18-stack/plp-capstone-c-gloria-okeyo.git)
   cd plp-capstone-c-gloria-okeyo
   ```
2. **Install required Python libraries:**
   ```bash
   pip install -r requirements.txt
   ```
3. **Run the notebooks in order:**
   * `notebooks/01_cleaning.ipynb` — Audits `data/fetal_health.csv`, runs `src/cleaning.py`, and builds `data/fetal_health.db`.
   * `notebooks/02_eda.ipynb` — Generates univariate, bivariate, and segmentation charts from the clean dataset.
   * `notebooks/03_analysis.ipynb` — Executes SQL queries via `pd.read_sql`, prints the KPI scorecard, and runs Kruskal-Wallis and Mann-Whitney U tests.

---

## 6. Author Details
* **Author:** Gloria Okeyo
* **Program & Track:** PLP Data Analytics Capstone — Track C (Public Health)
* **GitHub:** [@gloriaokeyo18-stack](https://github.com/gloriaokeyo18-stack)
