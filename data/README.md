# Dataset Documentation & Privacy Statement

## 1. Data Source & Provenance
* **Dataset Name:** Cardiotocography (CTG) Fetal Health Classification Dataset (`fetal_health.csv`)
* **Original Source:** SisPorto 2.0 Automated Cardiotocography Dataset — Ayres-de-Campos et al. (2000), *Journal of Maternal-Fetal Medicine*, hosted via the UCI Machine Learning Repository and mirrored on GitHub (`SagarSharma4244/Fetal-Health`).
* **License:** Creative Commons Attribution 4.0 International (CC BY 4.0) / Public Academic Research Dataset.
* **Date Accessed:** December 11, 2026.
* **Dimensions:** 2,126 raw records × 22 features (21 continuous/discrete CTG measurements + 1 multi-class clinical target `fetal_health`).

## 2. Ethics & Privacy Statement
* **Personal & Sensitive Fields:** Clinical fetal heart-rate (FHR) and uterine contraction tracings represent sensitive maternal and neonatal health data. However, all direct personal identifiers—including patient names, hospital registration numbers, clinician IDs, facility names, and exact recording timestamps—were stripped prior to public release.
* **Pseudonymisation & De-Identification Applied:**
  * No personally identifiable information (PII) or protected health information (PHI) exists in `fetal_health.csv`.
  * During cleaning (`src/cleaning.py`), sequential synthetic keys (`record_id` `1001`–`3113`) and documented synthetic review dates (`audit_batch_date` starting `2025-01-01` at 6-hour intervals) were generated solely to support relational database indexing and time-series grouping.
* **Protection in Published Outputs:** All SQL summaries, Python charts, Excel stakeholder tables, and Looker Studio dashboards report aggregated class-level metrics or anonymous `record_id` values, ensuring zero risk of individual patient re-identification (consistent with Kenya Data Protection Act anonymization standards).
