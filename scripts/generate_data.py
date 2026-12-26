"""Generate the simulated AI-annotation QA audit dataset.

Run:  python generate_data.py
Output: ../data/ai_annotation_qa_audits.csv

The data is simulated. Annotators have different skill levels, image categories
differ in difficulty, and quality improves slightly over time, so there are real
patterns to find with SQL and Excel.
"""
import numpy as np
import pandas as pd

np.random.seed(7)
n = 1200
annotators = [f"A{str(i).zfill(3)}" for i in range(1, 21)]
categories = ["Vehicles", "People", "Animals", "Street Signs", "Buildings",
              "Nature", "Indoor Objects", "Text/Signage"]
error_types = ["Wrong Label", "Missed Object", "Incorrect Boundary",
               "Duplicate Annotation", "Wrong Attribute"]
regions = ["North", "South", "East", "West"]
dates = pd.date_range("2025-01-01", "2025-06-30", freq="D")

skill = {a: np.random.uniform(0.88, 0.99) for a in annotators}
# a lower factor means a harder category
cat_factor = {"People": 0.945, "Street Signs": 0.95, "Indoor Objects": 0.955,
              "Animals": 0.965, "Buildings": 0.97, "Text/Signage": 0.97,
              "Vehicles": 0.98, "Nature": 0.985}

rows = []
for i in range(n):
    d = np.random.choice(dates)
    a = np.random.choice(annotators)
    c = np.random.choice(categories)
    r = np.random.choice(regions)
    frac = (pd.Timestamp(d) - dates[0]).days / len(dates)
    base = min(0.995, skill[a] * cat_factor[c] + frac * 0.02)
    acc = float(np.clip(np.random.normal(base, 0.04), 0.5, 1.0))
    passed = acc >= 0.85
    err = "None" if passed else np.random.choice(error_types)
    # reviewers spend longer on harder categories and on audits that fail
    t = np.random.normal(5.0 + (0.985 - cat_factor[c]) * 40 + (0 if passed else 1.5), 1.3)
    rows.append({
        "audit_id": f"AUD{i + 1:05d}",
        "date": pd.Timestamp(d).strftime("%Y-%m-%d"),
        "annotator_id": a,
        "region": r,
        "image_category": c,
        "accuracy_score": round(acc, 3),
        "review_time_mins": round(float(np.clip(t, 1.5, 15)), 1),
        "error_type": err,
        "status": "Pass" if passed else "Fail",
    })

pd.DataFrame(rows).to_csv("../data/ai_annotation_qa_audits.csv", index=False)
print("Saved", n, "rows")
