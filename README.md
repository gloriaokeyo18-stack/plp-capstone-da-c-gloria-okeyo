# Fetal Health Cardiotocography (CTG) Triage Analysis

**Track:** Track C — Public Health (Maternal & Neonatal Care)  
**Interactive Dashboard:** [View Live Looker Studio Report](https://datastudio.google.com/reporting/263bed5e-a91d-4df5-a198-8b954d64b417)

![Looker Studio Dashboard Preview](dashboard_preview.png)

---

## 1. Project Brief & Scope
* **Business Question:** Which Cardiotocography (CTG) fetal heart-rate variability and deceleration indicators most strongly differentiate **Normal**, **Suspect**, and **Pathological** fetal outcomes, and how can maternity units prioritize high-risk triage?
* **Primary Stakeholder:** Obstetricians, labor-ward midwives, and maternal-health quality improvement teams.
* **Decision Supported:** Establishing objective CTG alert thresholds to escalate **Suspect** and **Pathological** tracings for rapid obstetric intervention while avoiding unnecessary emergency interventions on **Normal** tracings.
* **Success Criteria:**
  * Auditable Python cleaning pipeline normalizing raw CTG data into a 3-table relational SQLite database (`fetal_health.db`).
  * Multi-table SQL KPI queries quantifying prevalence, variability, and deceleration rates across risk classes.
  * Statistically significant non-parametric hypothesis tests ($p < 0.05$) validating clinical differences across risk groups.
  * Reproducible public GitHub repository paired with a 1-page Looker Studio visual report and executive summary.

---

## 2. Dataset & Privacy Governance
* **Source:** SisPorto 2.0 Cardiotocography Dataset (Ayres-de-Campos et al., 2000; public CSV mirror of 2,126 fetal heart-rate and uterine contraction records across 21 diagnostic features).
* **Privacy & Methodological Notes:**
  * All records are fully de-identified (no patient names, hospital IDs, or personal identifiers), aligning with medical data privacy standards under the Kenya Data Protection Act.
  * Because patient timestamps were stripped prior to public release, a documented `audit_batch_date` column (`2025-01-01` onward at 6-hour review intervals) and unique `record_id` primary keys (`1001`–`3113`) were generated during cleaning to support relational indexing and time-series grouping.

---

## 3. Database Schema (`fetal_health.db`)
After removing **13 exact duplicate rows** (leaving **2,113 unique CTG recordings** with **0 missing values**), the dataset was normalized into three relational SQLite tables:

| Table Name | Rows | Primary / Foreign Keys | Description |
| :--- | :---: | :--- | :--- |
| `ctg_clinical_signals` | 2,113 | `record_id` (PK), `fetal_health` (FK) | Baseline FHR, accelerations, contractions, decelerations, short/long-term variability, and `audit_batch_date`. |
| `ctg_histogram_metrics` | 2,113 | `record_id` (PK/FK) | 10 FHR histogram distribution metrics (`histogram_width`, `histogram_mean`, `histogram_variance`, etc.). |
| `clinical_triage_reference` | 3 | `fetal_health` (PK) | Lookup table mapping codes (`1`, `2`, `3`) to `risk_label` (`Normal`, `Suspect`, `Pathological`) and `triage_priority`. |

---

## 4. Key Analytical Findings
* **Cohort Distribution (`n = 2,113`):** **77.9%** (`1,646`) Normal, **13.8%** (`292`) Suspect, and **8.3%** (`175`) Pathological.
* **Baseline Heart Rate Alone Is Insufficient:** Average baseline FHR is nearly identical for **Normal (`132.0` bpm)** and **Pathological (`131.7` bpm)** tracings, meaning wards cannot rely on baseline heart rate alone to spot critical distress.
* **Abnormal Short-Term Variability (STV) Flags Early Risk:** Median abnormal STV jumps from **41.0%** (Normal) to **63.0%** (Suspect) and **65.0%** (Pathological).
* **Prolonged Decelerations Separate Pathological Cases:** Prolonged decelerations surge to **1.28 per 1,000s** in Pathological tracings—over **25x higher** than Normal (`0.05`) and **12.8x higher** than Suspect (`0.10`)—accompanied by wide histogram variance (**`51.0`** vs. `7.3` in Suspect).
* **Statistical Significance:**
  * **Kruskal-Wallis Test (All 3 Classes):** $H = 525.45$, $p = 7.95 \times 10^{-115}$
  * **Mann-Whitney U Test (Normal vs. Pathological):** $U = 40,280.5$, $p = 1.77 \times 10^{-55}$

---

## 5. Repository Structure
```text
├── README.md                         # Project overview, schema, findings, and dashboard link
├── executive_summary.md              # 1-page clinical executive summary for stakeholders
├── fetal_health_sprint.ipynb         # Reproducible Google Colab notebook (audit, clean, SQL, EDA, stats)
├── analysis_queries.sql              # Standalone multi-table SQLite queries
├── fetal_health.db                   # Normalized 3-table SQLite database
├── looker_fetal_health_records.csv   # Joined dataset powering the Looker Studio dashboard
├── looker_fetal_health_kpis.csv      # Aggregated class-level KPI summary table
├── ctg_eda_charts.png                # 3-panel Python EDA visualization
└── dashboard_preview.png             # Screenshot of the Looker Studio visual report
```

## 6. How to Reproduce
1. Open `fetal_health_sprint.ipynb` in **Google Colab** (or Jupyter Notebook).
2. Run all cells top-to-bottom (`Runtime -> Run all`) to fetch the raw CSV, run the data quality audit, execute `clean_ctg_data()`, build `fetal_health.db`, run the SQL KPI queries, generate `ctg_eda_charts.png`, and run the Kruskal-Wallis and Mann-Whitney U tests.
