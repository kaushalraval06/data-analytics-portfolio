# Online Shopper Purchase Prediction (Python, scikit-learn)

A machine learning project that predicts whether an online shopping session ends in a purchase, and groups visitors into behaviour segments. Built for the SkillVersed ML Phase 6 assessment.

**Headline finding:** a random forest identifies buyers with 90.2% accuracy and 0.756 precision, against an 84.4% "nobody buys" baseline. Page value (how valuable the pages a visitor views are) is by far the strongest signal of a purchase.

## Dataset

Online Shoppers Purchasing Intention Dataset (UCI Machine Learning Repository): 12,330 sessions, 17 features (pages visited, time on pages, bounce and exit rates, page value, month, visitor type, weekend) and the target `Revenue` (purchase yes/no). Only 15.5% of sessions end in a purchase, so the classes are imbalanced.

## Method

1. **Exploration:** class balance, distributions, correlations (heatmap), purchase rate by month and visitor type
2. **Preparation:** one-hot encoding of categorical columns, stratified 80/20 train-test split, scaling fitted on the training data only
3. **Baseline:** a dummy classifier that always predicts "no purchase" (84.4% accuracy), to show why accuracy alone is misleading here
4. **Models compared:** logistic regression, decision tree and random forest, judged on precision, recall and F1 as well as accuracy
5. **Segmentation:** K-Means clustering on 10 scaled behaviour features, k = 3 chosen with the elbow method and silhouette score (0.456), visualised with PCA

## Results

| Model | Accuracy | Precision | Recall | F1 |
|---|---|---|---|---|
| Baseline (always "no") | 0.844 | n/a | 0 | n/a |
| Logistic regression | 0.888 | 0.755 | 0.419 | 0.539 |
| Decision tree | 0.859 | 0.547 | 0.581 | 0.563 |
| **Random forest (chosen)** | **0.902** | **0.756** | **0.552** | **0.638** |

Random forest confusion matrix on the test set: 1,991 true negatives, 68 false positives, 171 false negatives, 211 true positives.

| Segment | Sessions | Purchase rate |
|---|---|---|
| Quick Leavers | 932 | 0.6% |
| Casual Browsers | 9,647 | 15.0% |
| Engaged Researchers | 1,626 | 27.8% |

## Recommendations

- Use the model to flag high-intent sessions for timely offers or live chat
- Focus marketing on Engaged Researchers, who buy at almost twice the average rate
- Improve the pages that carry the most page value, since they are the strongest purchase signal

## Files

- `KaushalRaval_ML_Phase6.ipynb`: the full notebook (exploration, models, clustering)
- `KaushalRaval_PGDA0326_ML_Phase6_Report.docx`: written report
- `online_shoppers_intention.csv`: the dataset
