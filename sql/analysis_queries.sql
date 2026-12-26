-- AI Annotation QA Audit Analysis
-- Run these against ai_annotation_qa_audits.csv (import into SQLite / MySQL / any SQL tool)

-- 1. Overall pass rate
SELECT
  COUNT(*) AS total_audits,
  SUM(CASE WHEN status = 'Pass' THEN 1 ELSE 0 END) AS passed,
  ROUND(100.0 * SUM(CASE WHEN status = 'Pass' THEN 1 ELSE 0 END) / COUNT(*), 2) AS pass_rate_pct
FROM audits;

-- 2. Pass rate by annotator (find your best & worst performers)
SELECT
  annotator_id,
  COUNT(*) AS total_audits,
  ROUND(AVG(accuracy_score) * 100, 2) AS avg_accuracy_pct,
  ROUND(100.0 * SUM(CASE WHEN status = 'Pass' THEN 1 ELSE 0 END) / COUNT(*), 2) AS pass_rate_pct
FROM audits
GROUP BY annotator_id
ORDER BY pass_rate_pct ASC;

-- 3. Pass rate by image category (find the hardest categories)
SELECT
  image_category,
  COUNT(*) AS total_audits,
  ROUND(AVG(accuracy_score) * 100, 2) AS avg_accuracy_pct,
  ROUND(AVG(review_time_mins), 2) AS avg_review_time_mins
FROM audits
GROUP BY image_category
ORDER BY avg_accuracy_pct ASC;

-- 4. Most common error types among failed audits
SELECT
  error_type,
  COUNT(*) AS occurrences
FROM audits
WHERE status = 'Fail'
GROUP BY error_type
ORDER BY occurrences DESC;

-- 5. Monthly accuracy trend (is quality improving over time?)
SELECT
  strftime('%Y-%m', date) AS month,
  ROUND(AVG(accuracy_score) * 100, 2) AS avg_accuracy_pct,
  COUNT(*) AS total_audits
FROM audits
GROUP BY month
ORDER BY month;

-- 6. Regional performance comparison
SELECT
  region,
  ROUND(AVG(accuracy_score) * 100, 2) AS avg_accuracy_pct,
  ROUND(100.0 * SUM(CASE WHEN status = 'Pass' THEN 1 ELSE 0 END) / COUNT(*), 2) AS pass_rate_pct
FROM audits
GROUP BY region
ORDER BY pass_rate_pct DESC;

-- 7. Relationship between review time and accuracy (are rushed reviews less accurate?)
SELECT
  CASE
    WHEN review_time_mins < 4 THEN 'Under 4 min'
    WHEN review_time_mins < 7 THEN '4-7 min'
    ELSE 'Over 7 min'
  END AS time_bucket,
  ROUND(AVG(accuracy_score) * 100, 2) AS avg_accuracy_pct,
  COUNT(*) AS total_audits
FROM audits
GROUP BY time_bucket
ORDER BY avg_accuracy_pct DESC;

-- 8. Bottom 20 lowest-scoring audits worth a closer look
SELECT audit_id, date, annotator_id, image_category, accuracy_score, error_type
FROM audits
ORDER BY accuracy_score ASC
LIMIT 20;
