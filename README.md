# AI Annotation Data Quality Analysis

Analysis of QA audit results from an image-annotation pipeline, built with **SQL** and **Excel**. The project looks at where data quality is strong, where it is weak, and what to do about it.

> **Note on data:** the dataset is **simulated**. I built it to reflect the shape of real AI-annotation QA work, because real client data is confidential. The script that generates it is in `scripts/generate_data.py`.

## Business Problem
AI models are only as good as the labelled data they learn from. A QA team audits annotators' work and scores each audit for accuracy (pass mark: 85%). This project answers:

1. What is the overall data quality (pass rate)?
2. Which annotators and image categories need the most support?
3. What types of errors occur most often?
4. Is quality improving over time?
5. Do region or review time make a difference?

## Dataset
`data/ai_annotation_qa_audits.csv`: 1,200 audit records, Jan to Jun 2025.

| Column | Description |
|---|---|
| audit_id | Unique audit ID |
| date | Audit date |
| annotator_id | Annotator who did the labelling (20 annotators) |
| region | North / South / East / West |
| image_category | Type of image (8 categories) |
| accuracy_score | QA accuracy score, 0 to 1 |
| review_time_mins | Minutes the QA reviewer spent on the audit |
| error_type | Error found, or `None` |
| status | Pass if accuracy is 0.85 or higher, otherwise Fail |

## Tools
- **SQL (SQLite):** aggregation, grouping, CASE logic, date functions (`sql/analysis_queries.sql`)
- **Excel:** Tables, Pivot Tables, Pivot Charts, Slicers
- **Python (pandas):** only to generate the simulated dataset

## Approach
1. Loaded the CSV into SQLite and checked row counts, nulls and value ranges.
2. Wrote 8 SQL queries, one for each business question.
3. Rebuilt the main views in Excel with pivot tables and charts, and added a region slicer.
4. Compared SQL and Excel results to confirm they matched.

## Key Findings
- **Overall quality:** 87.6% of audits passed (1,051 of 1,200), with an average accuracy of 91.1%.
- **Weakest categories:** Street Signs (89.5% average accuracy, 80.5% pass rate) and People (89.9%, 83.9%). The strongest are Nature (92.3%) and Buildings (92.1%).
- **Annotator gap:** pass rates range from 54% (A014) to 100% (A004, A005). A014, A001 and A008 are the three lowest, at 54%, 63% and 67%.
- **Improving trend:** the monthly pass rate rose from 80.9% in January to 92.0% in June.
- **Errors:** there are 149 failed audits, and errors are spread fairly evenly (Wrong Label 34, Incorrect Boundary 34, Duplicate Annotation 30, Missed Object 27, Wrong Attribute 24). No single error type dominates.
- **Region:** pass rates vary only from 86.1% to 89.1%, so region is not a major driver.
- **Review time:** audits that took over 7 minutes average 88.8% accuracy, against 92.5% for those under 4 minutes. This is probably because failed audits take longer to review, so it is a correlation and not proof that slow reviews cause errors.

## Recommendations
1. Run targeted guideline training for **Street Signs** and **People** images, the two weakest categories.
2. Coach the three lowest-performing annotators (A014, A001, A008) by pairing them with top performers, and re-audit them after 30 days.
3. Keep monitoring the monthly pass rate, since the upward trend suggests current processes are working.

## Excel Dashboard
![Dashboard](dashboard/excel_dashboard.png)

## Repository Structure
```
data/        simulated audit data (CSV)
sql/         analysis queries
scripts/     data generation script
dashboard/   dashboard screenshot
```

## What I'd Do Next
- Rebuild the dashboard in Power BI with a region and annotator drill-down.
- Add a significance test to check whether the category differences are statistically meaningful.
