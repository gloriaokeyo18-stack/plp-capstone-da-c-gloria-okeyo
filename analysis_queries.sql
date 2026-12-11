-- Fetal Health CTG Clinical Analysis Queries
-- Database: fetal_health.db

-- Query 1: Clinical KPI Summary by Risk Class

SELECT
    t.fetal_health AS class_code,
    t.risk_label,
    t.triage_priority,
    COUNT(s.record_id) AS total_cases,
    ROUND(COUNT(s.record_id) * 100.0 / (SELECT COUNT(*) FROM ctg_clinical_signals), 1) AS cohort_share_pct,
    ROUND(AVG(s.baseline_value), 1) AS avg_baseline_fhr,
    ROUND(AVG(s.abnormal_short_term_variability), 1) AS avg_abnormal_stv_pct,
    ROUND(AVG(s.percentage_of_time_with_abnormal_long_term_variability), 1) AS avg_abnormal_ltv_pct,
    ROUND(AVG(s.prolongued_decelerations) * 1000, 2) AS prolonged_decel_per_1k,
    ROUND(AVG(h.histogram_variance), 1) AS avg_histogram_variance
FROM ctg_clinical_signals s
JOIN clinical_triage_reference t ON s.fetal_health = t.fetal_health
JOIN ctg_histogram_metrics h ON s.record_id = h.record_id
GROUP BY t.fetal_health, t.risk_label, t.triage_priority
ORDER BY t.fetal_health;


-- Query 2: Full Joined Analytical View

SELECT
    s.record_id,
    s.audit_batch_date,
    t.risk_label,
    t.triage_priority,
    s.baseline_value,
    s.accelerations,
    s.uterine_contractions,
    s.light_decelerations,
    s.severe_decelerations,
    s.prolongued_decelerations,
    s.abnormal_short_term_variability,
    s.mean_value_of_short_term_variability,
    s.percentage_of_time_with_abnormal_long_term_variability,
    s.mean_value_of_long_term_variability,
    h.histogram_width,
    h.histogram_mean,
    h.histogram_variance
FROM ctg_clinical_signals s
JOIN clinical_triage_reference t ON s.fetal_health = t.fetal_health
JOIN ctg_histogram_metrics h ON s.record_id = h.record_id;

