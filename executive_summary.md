# Executive Summary: Cardiotocography (CTG) Triage Prioritization for High-Risk Fetal Outcomes

**Prepared for:** Obstetricians, Labor-Ward Midwives & Maternal Health Quality Improvement Teams  
**Dataset:** 2,113 Unique De-Identified Cardiotocography (CTG) Recordings  
**Interactive Visual Report:** [Looker Studio CTG Triage Dashboard](https://datastudio.google.com/reporting/263bed5e-a91d-4df5-a198-8b954d64b417)

---

## 1. Problem & Clinical Context
In busy maternity units, continuous electronic fetal monitoring via Cardiotocography (CTG) generates high volumes of heart-rate and uterine contraction signals. Without clear quantitative escalation criteria, clinicians face two competing risks: delayed intervention for fetuses experiencing acute hypoxia (**Pathological** tracings) or unnecessary emergency cesarean/instrumental deliveries for healthy fetuses (**Normal** tracings). This analysis evaluates **2,113 unique CTG recordings** to identify which diagnostic indicators most reliably separate **Normal**, **Suspect**, and **Pathological** outcomes.

## 2. Methodology
1. **Data Audit & Cleaning:** Audited 2,126 raw records (0 missing values), removed 13 exact duplicate tracings (`n = 2,113`), standardized schema naming, and assigned unique `record_id` keys.
2. **Relational SQL Modeling:** Normalized the dataset into a 3-table SQLite database (`fetal_health.db`) joining clinical signal metrics, histogram distribution metrics, and clinical triage priority tiers.
3. **Statistical Validation:** Because clinical signal distributions are right-skewed and imbalanced across classes, non-parametric **Kruskal-Wallis** and **Mann-Whitney U** tests were used to verify whether observed differences across risk groups were statistically significant ($\alpha = 0.05$).

## 3. Key Findings

| Fetal Health Class | Triage Priority | Cases (% Cohort) | Avg Baseline FHR (bpm) | Median Abnormal STV (%) | Avg Abnormal LTV (%) | Prolonged Decel. (per 1,000s) | Avg Histogram Variance |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Normal (1)** | Routine Monitoring | 1,646 (77.9%) | 132.0 | 41.0% | 5.1% | 0.05 | 17.6 |
| **Suspect (2)** | Enhanced Surveillance | 292 (13.8%) | 141.7 | 63.0% | 28.8% | 0.10 | 7.3 |
| **Pathological (3)** | Immediate Obstetric Review | 175 (8.3%) | 131.7 | 65.0% | 22.6% | 1.28 | 51.0 |

* **Baseline Heart Rate Masks Pathological Risk:** Average baseline FHR in **Pathological** cases (`131.7` bpm) is indistinguishable from **Normal** cases (`132.0` bpm), confirming that baseline FHR cannot serve as a standalone screening metric.
* **Abnormal Short-Term Variability (STV) Is the Primary Early Warning Signal:** Median abnormal STV increases by **+22.0 percentage points** from Normal (`41.0%`) to Suspect (`63.0%`) and reaches **`65.0%`** in Pathological cases. Both the 3-group Kruskal-Wallis test ($H = 525.45, p = 7.95 \times 10^{-115}$) and head-to-head Mann-Whitney U test ($U = 40,280.5, p = 1.77 \times 10^{-55}$) confirm these differences are highly significant.
* **Prolonged Decelerations & Histogram Variance Distinguish Pathological Emergencies:** While **Suspect** tracings exhibit elevated abnormal variability paired with low histogram variance (`7.3`), **Pathological** tracings show a **25.6x surge in prolonged decelerations** (`1.28` vs. `0.05` per 1,000s in Normal) and a **7x jump in histogram variance** (`51.0` vs. `7.3` in Suspect).

## 4. Limitations
* **Class Imbalance:** Pathological cases represent `8.3%` (`175` recordings) of the cohort; clinical thresholds derived from retrospective data require prospective sensitivity/specificity validation before deployment.
* **De-Identified Scope:** The public dataset excludes maternal age, gestational age, parity, and neonatal Apgar/cord-pH outcomes, preventing adjustment for maternal comorbidities.

## 5. Actionable Recommendations
1. **Implement a Two-Tier CTG Escalation Protocol:** Flag any tracing with **Abnormal STV $\ge 60\%$** for mandatory **Enhanced Surveillance** (repeat CTG within 30 minutes and maternal repositioning/hydration), and trigger **Immediate Obstetric Review** whenever elevated abnormal STV is accompanied by **prolonged decelerations** or **histogram variance $> 40$**.
2. **Deprioritize Baseline FHR Alone in Triage Checklists:** Train labor-ward staff to evaluate short-term variability and deceleration patterns alongside baseline heart rate rather than relying on normal baseline FHR (`110–160` bpm) for reassurance.
3. **Integrate Outcome Tracking:** Link CTG monitoring logs with delivery outcomes (Apgar scores and NICU admissions) in future facility audits to track false-positive and false-negative triage rates over time.
