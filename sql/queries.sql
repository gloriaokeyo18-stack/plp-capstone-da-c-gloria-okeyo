-- ============================================================================
-- Fetal Health Cardiotocography (CTG) Clinical Analysis Queries
-- Database: data/fetal_health.db
-- Author: Gloria Okeyo (Track C - Public Health)
-- ============================================================================

-- Query 1 (Multi-Table JOIN): Clinical KPI Summary Across Fetal Health Classes
-- Joins signal metrics, histogram metrics, and triage labels to compare class averages.
SELECT
    t.fetal_health AS class_code,
    t.risk_label,
    t.triage_priority,
    COUNT(s.record_id) AS total_cases,
    ROUND(COUNT(s.record_id) * 100.0 / (SELECT COUNT(*) FROM ctg_clinical_signals), 1) AS cohort_share_pct,
    ROUND(AVG(s.baseline_value), 1) AS avg_baseline_fhr_bpm,
    ROUND(AVG(s.abnormal_short_term_variability), 1) AS avg_abnormal_stv_pct,
    ROUND(AVG(s.percentage_of_time_with_abnormal_long_term_variability), 1) AS avg_abnormal_ltv_pct,
    ROUND(AVG(s.prolongued_decelerations) * 1000, 2) AS prolonged_decel_per_1k,
    ROUND(AVG(h.histogram_variance), 1) AS avg_histogram_variance
FROM ctg_clinical_signals s
JOIN clinical_triage_reference t ON s.fetal_health = t.fetal_health
JOIN ctg_histogram_metrics h ON s.record_id = h.record_id
GROUP BY t.fetal_health, t.risk_label, t.triage_priority
ORDER BY t.fetal_health;


-- Query 2 (GROUP BY with HAVING): High-Risk Audit Batches Requiring Escalation Review
-- Identifies audit dates with at least 3 recordings where average abnormal STV exceeds 55%.
SELECT
    s.audit_batch_date,
    t.risk_label,
    COUNT(s.record_id) AS batch_case_count,
    ROUND(AVG(s.abnormal_short_term_variability), 1) AS batch_avg_abnormal_stv,
    ROUND(MAX(s.prolongued_decelerations) * 1000, 2) AS peak_prolonged_decel_per_1k
FROM ctg_clinical_signals s
JOIN clinical_triage_reference t ON s.fetal_health = t.fetal_health
GROUP BY s.audit_batch_date, t.risk_label
HAVING COUNT(s.record_id) >= 3
   AND AVG(s.abnormal_short_term_variability) > 55.0
ORDER BY batch_avg_abnormal_stv DESC
LIMIT 15;


-- Query 3 (Window Function): Within-Class Risk Ranking & Deviation from Class Average
-- Uses RANK() and AVG() OVER (PARTITION BY ...) to rank individual tracings within each class.
SELECT
    s.record_id,
    t.risk_label,
    s.abnormal_short_term_variability AS patient_abnormal_stv,
    ROUND(AVG(s.abnormal_short_term_variability) OVER (PARTITION BY t.risk_label), 1) AS class_avg_stv,
    ROUND(
        s.abnormal_short_term_variability
        - AVG(s.abnormal_short_term_variability) OVER (PARTITION BY t.risk_label),
        1
    ) AS diff_from_class_avg,
    ROUND(s.prolongued_decelerations * 1000, 2) AS prolonged_decel_per_1k,
    RANK() OVER (
        PARTITION BY t.risk_label
        ORDER BY s.abnormal_short_term_variability DESC, s.prolongued_decelerations DESC
    ) AS severity_rank_in_class
FROM ctg_clinical_signals s
JOIN clinical_triage_reference t ON s.fetal_health = t.fetal_health
ORDER BY t.fetal_health DESC, severity_rank_in_class ASC
LIMIT 20;


-- Query 4 (Clinical Alert Threshold Segmentation): Dual Variability Alert Flag Evaluation
-- Evaluates how a combined rule (Abnormal STV >= 60% AND Abnormal LTV >= 20%) isolates high-risk cases.
SELECT
    t.risk_label,
    CASE
        WHEN s.abnormal_short_term_variability >= 60
             AND s.percentage_of_time_with_abnormal_long_term_variability >= 20
        THEN 'Dual Variability Alert'
        ELSE 'Standard Monitoring'
    END AS alert_tier,
    COUNT(s.record_id) AS case_count,
    ROUND(
        COUNT(s.record_id) * 100.0
        / SUM(COUNT(s.record_id)) OVER (PARTITION BY t.risk_label),
        1
    ) AS pct_within_risk_class
FROM ctg_clinical_signals s
JOIN clinical_triage_reference t ON s.fetal_health = t.fetal_health
GROUP BY t.risk_label, alert_tier
ORDER BY t.fetal_health, alert_tier;


-- Query 5 (Deceleration & Histogram Dispersion Profile): Comparing Mild vs. Severe Distress Signals
-- Joins clinical signals and histogram metrics to contrast deceleration types and FHR spread.
SELECT
    t.risk_label,
    COUNT(s.record_id) AS total_cases,
    ROUND(AVG(s.accelerations) * 1000, 2) AS accelerations_per_1k,
    ROUND(AVG(s.light_decelerations) * 1000, 2) AS light_decel_per_1k,
    ROUND(AVG(s.severe_decelerations) * 1000, 2) AS severe_decel_per_1k,
    ROUND(AVG(s.prolongued_decelerations) * 1000, 2) AS prolonged_decel_per_1k,
    ROUND(AVG(h.histogram_width), 1) AS avg_histogram_width,
    ROUND(AVG(h.histogram_variance), 1) AS avg_histogram_variance
FROM ctg_clinical_signals s
JOIN clinical_triage_reference t ON s.fetal_health = t.fetal_health
JOIN ctg_histogram_metrics h ON s.record_id = h.record_id
GROUP BY t.fetal_health, t.risk_label
ORDER BY t.fetal_health;
