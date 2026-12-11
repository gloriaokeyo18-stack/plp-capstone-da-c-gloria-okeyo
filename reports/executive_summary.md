# Executive Summary: Fetal Health Cardiotocography (CTG) Triage Analysis

**Track:** C — Public Health  
**Author:** Gloria Okeyo  
**Repository:** `plp-capstone-c-gloria-okeyo`  
**Dataset:** SisPorto 2.0 Cardiotocography (`n = 2,126` raw recordings; `n = 2,113` unique cleaned tracings)  

---

## 1. Executive Overview & Problem Statement
Cardiotocography (CTG) continuously records fetal heart rate (FHR) and uterine contractions to detect early signs of fetal hypoxia during pregnancy and labor. In high-volume maternity wards, relying solely on static resting baseline heart rate (`baseline_value`) can obscure acute fetal distress until severe complications develop.

This capstone project builds an end-to-end, reproducible public-health analytics pipeline—spanning a six-dimension data quality audit (`01_cleaning.ipynb`), relational SQLite normalization (`data/fetal_health.db`), structured exploratory analysis (`02_eda.ipynb`), and SQL + non-parametric statistical hypothesis testing (`03_analysis.ipynb`)—to establish evidence-based triage thresholds across **Normal**, **Suspect**, and **Pathological** fetal health classifications.

---

## 2. Data Architecture & Quality Audit Summary
Raw CTG records (`data/fetal_health.csv`) were audited across six quality dimensions and processed via `src/cleaning.py`:

| Quality Dimension | Audit Finding | Pipeline Action |
| :--- | :--- | :--- |
| **1. Completeness** | `0` missing cells across `46,772` total cells (`100.0%` complete) | Retained defensive `dropna()` guard in `clean_ctg_data()` |
| **2. Uniqueness** | `13` exact duplicate CTG recordings identified (`2,126` $
ightarrow$ `2,113`) | Removed exact duplicates to prevent cohort inflation |
| **3. Validity** | `0` physiological outliers outside `[50, 240]` bpm; target values strictly in `{1, 2, 3}` | Enforced physiological FHR range bounds |
| **4. Accuracy** | Resting baseline FHR spans `106` to `160` bpm within clinical norms | Retained all `2,113` unique clinical tracings |
| **5. Consistency** | `'baseline value'` contained whitespace; `fetal_health` stored as `float64` | Standardized snake_case headers; cast `fetal_health` to `int` |
| **6. Timeliness** | Recording timestamps omitted in public dataset for patient de-identification | Assigned sequential `record_id` (`1001–3113`) and synthetic `audit_batch_date` |

The cleaned dataset (`n = 2,113`) was normalized into three indexed SQLite tables inside `data/fetal_health.db`:
1. **`ctg_clinical_signals` (`2,113` rows):** Core heart-rate, contraction, deceleration, and short/long-term variability metrics (`record_id` PK, `fetal_health` FK).
2. **`ctg_histogram_metrics` (`2,113` rows):** Ten FHR histogram distribution metrics (`record_id` PK/FK).
3. **`clinical_triage_reference` (`3` rows):** Clinical risk definitions (`Normal`, `Suspect`, `Pathological`) and triage escalation tiers.

---

## 3. Key Findings & Clinical Evidence

### A. Cohort Triage Breakdown (`n = 2,113`)
* **Normal (`fetal_health = 1`):** `1,646` tracings (`77.9%`) — *Routine Monitoring*
* **Suspect (`fetal_health = 2`):** `292` tracings (`13.8%`) — *Enhanced Surveillance*
* **Pathological (`fetal_health = 3`):** `175` tracings (`8.3%`) — *Immediate Obstetric Review*

### B. Variability & Decelerations Outperform Resting Baseline FHR
* **Resting Baseline FHR Is Insufficient Alone:** Boxplot segmentation (`02_eda.ipynb`) confirms substantial overlap in resting `baseline_value` across Normal and Pathological tracings, meaning normal resting heart rate does not rule out distress.
* **Primary Clinical Drivers:** Pairwise correlation analysis identifies **prolonged decelerations** ($r = 0.48$) and **abnormal short-term variability (`abnormal_short_term_variability`)** ($r = 0.47$) as the strongest linear correlates with fetal health severity.
* **Right-Skewed Distress Signals:** While `baseline_value` (`skew = 0.02`) and `abnormal_short_term_variability` (`skew = -0.01`) are nearly symmetric, `prolongued_decelerations` (`skew = 4.32`) and `histogram_variance` (`skew = 3.22`) are heavily right-skewed—confirming that prolonged decelerations and wide histogram dispersion occur as acute spikes rather than gradual shifts.

### C. Statistical Hypothesis Verification (`03_analysis.ipynb`, $ lpha = 0.05$)
Because variability and deceleration metrics are non-normally distributed with unequal class sizes, non-parametric tests were executed:
1. **Kruskal-Wallis H-Test (Abnormal STV across all 3 risk classes):** Confirmed statistically significant separation in `abnormal_short_term_variability` across `Normal`, `Suspect`, and `Pathological` cohorts ($p < 0.001$).
2. **Mann-Whitney U Test (Normal vs. Pathological Abnormal STV):** Confirmed significantly elevated beat-to-beat variability abnormalities in `Pathological` cases compared directly against `Normal` cases ($p < 0.001$).
3. **Chi-Square Test of Independence (Dual Variability Alert vs. Risk Class):** Confirmed a statistically significant association ($p < 0.001$) between triggering the **Dual Variability Alert** (`Abnormal STV >= 60%` AND `Abnormal LTV >= 20%`) and elevated clinical risk classification.

---

## 4. Actionable Clinical Triage Recommendations

1. **Deploy Automated Dual Variability Alert Flags on CTG Monitors**
   * **Action:** Configure bedside CTG telemetry to trigger an **Enhanced Surveillance** alert whenever `abnormal_short_term_variability >= 60%` coincides with `percentage_of_time_with_abnormal_long_term_variability >= 20%`, even when resting `baseline_value` remains within `110–160` bpm.
   * **Expected Impact:** Captures high-risk `Suspect` and `Pathological` cases masked by normal baseline heart rates.
2. **Mandate Immediate Obstetric Escalation on Any Prolonged Deceleration Spike**
   * **Action:** Treat any recording exhibiting elevated `prolongued_decelerations` paired with high `histogram_variance` as an immediate escalation trigger rather than waiting for sustained baseline tachycardia or bradycardia.
   * **Expected Impact:** Prioritizes the `8.3%` (`175` cases) Pathological cohort for rapid obstetric intervention.
3. **Adopt Shift-Level Batch Auditing for Quality Assurance**
   * **Action:** Use the SQL `GROUP BY ... HAVING` escalation query (`sql/queries.sql`, Query 2) at the end of each clinical shift to audit batches where $\ge 3$ tracings exceed `55.0%` mean abnormal STV.
   * **Expected Impact:** Enables proactive supervisory review of high-acuity labor ward shifts.

---

## 5. Limitations & Next Steps
* **De-Identified Timestamps:** Because the public SisPorto 2.0 release strips patient timestamps, `audit_batch_date` was synthetically generated at 6-hour intervals to demonstrate batch-level SQL auditing; production deployment should map directly to hospital EHR timestamps.
* **Single-Center Cohort Generalizability:** The `2,113` tracings originate from a single clinical benchmark cohort; prospective multi-site validation across diverse maternal populations is recommended prior to clinical protocol adoption.
