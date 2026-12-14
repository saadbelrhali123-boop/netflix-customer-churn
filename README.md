Netflix Customer Churn & Engagement — Data Analytics & Machine Learning

 Project Overview
 
End-to-end Netflix subscriber churn and engagement project combining:
- SQL: data exploration, analytical queries, and dataset preparation.
- Python (`pandas`, `scikit-learn`): data cleaning, automatic target detection, preprocessing (`ColumnTransformer`, `SimpleImputer`, `OneHotEncoder`), `RandomForestClassifier` (`class_weight="balanced"`), and score export (`churn_predictions.csv`).
- Power BI (`.pbix`): KPI tracking (subscribers, churn rate, average lifetime value, tenure) and segment analysis.

 Repository Contents
 
- `README.md`: project overview, deliverables, and workflow.
- Python notebook (`.ipynb`) and `.html` export: data prep, modeling, evaluation, and predictions export.
- `churn_predictions.csv`: dataset enriched with `churn_proba` and `churn_pred`.
- Power BI report (`.pbix`): interactive dashboard and preview screenshot.

 Workflow
 
1.Extraction, cleaning & prep: SQL queries, loading Netflix data, numeric/currency conversion, and missing value handling.
2. Modeling: train/test split, `RandomForestClassifier` training, and performance evaluation.
3. Reporting: exporting `churn_predictions.csv` and visualizing key metrics in Power BI.
