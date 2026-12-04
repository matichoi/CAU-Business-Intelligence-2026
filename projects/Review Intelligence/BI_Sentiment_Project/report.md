# Customer Review Sentiment Analysis for Business Decision Support

**Team:** Review Intelligence  
**Course deliverable:** Final project report  

## Abstract

This project turns customer reviews into decision support for e-commerce product managers and customer experience teams. Using the Women's E-Commerce Clothing Reviews dataset, the team prepared a cleaned, stratified dataset, trained a TF-IDF and Logistic Regression classifier, analyzed customer satisfaction by product category and product, and integrated the results into a six-page Streamlit dashboard.

The target is whether a customer recommends a product. Because the business goal is to find dissatisfied customers, “not recommended” (Recommended IND = 0) is treated as the positive class. On the held-out test set of 2,264 reviews, the selected model at a decision threshold of 0.29 achieved 0.911 accuracy, 0.716 precision, 0.844 recall, 0.775 F1, and 0.860 Macro-F1. It detected 346 of 410 not-recommended reviews. The threshold was selected using validation data to balance precision and recall for the project goal; the dashboard also provides the 0.50 default threshold for comparison.

The analysis points to product-specific follow-up on fit and shape, fabric and construction quality, and differences between product images and received items. Results are signals for investigation, not proof of root causes. The project includes source code, data, model files, analysis outputs, tests, setup instructions, and a demonstration video as separate project materials.

## 1. Business problem and objective

Online retailers receive more customer reviews than staff can efficiently read one by one. Important complaints can be obscured by large review volumes, and a single overall satisfaction score does not show which products or categories need attention.

The project objective is to build a machine-learning system that predicts whether a review indicates a customer would recommend the product, then presents review-level predictions and satisfaction patterns in a dashboard. The intended decision-makers are e-commerce product managers and customer experience teams. They can use the results to prioritize products and categories for investigation, improve product information or quality checks, and route potentially dissatisfied customers for review.

The system supports these decisions. It does not determine the cause of a complaint or make product changes automatically.

## 2. Dataset and preparation

### 2.1 Source and fields

The source is the [Women's E-Commerce Clothing Reviews dataset on Kaggle](https://www.kaggle.com/datasets/nicapotato/womens-ecommerce-clothing-reviews). It contains 23,486 review records and fields including review title and text, rating, recommendation label, product category, clothing ID, reviewer age, and positive feedback count.

### 2.2 Cleaning and split

The Data Engineer's preprocessing script removes records without usable review text and removes duplicate review texts to reduce the chance that essentially identical reviews appear across data splits. Missing Division, Department, and Class values are filled with “Unknown.” The final dataset has 22,634 reviews:

| Stage | Records |
|---|---:|
| Source records | 23,486 |
| Removed for missing or empty review text | 845 |
| Duplicate review texts removed | 7 |
| Final cleaned records | 22,634 |

The records were divided with stratified sampling and `random_state = 42`:

| Split | Reviews | Share |
|---|---:|---:|
| Training | 18,107 | 80% |
| Validation | 2,263 | 10% |
| Test | 2,264 | 10% |

The not-recommended share is approximately 18.1% in each split. The model settings and threshold were selected using the training and validation data. The test set was held out for final evaluation and was not used to select those settings.

The source file is included in `data/`, alongside the prepared split files. The preprocessing script is `src/preprocess_data.py`; data checks are described in the project README and `docs/TEST_REPORT.md`.

## 3. Modeling approach

### 3.1 Target and baseline

The label is `Recommended IND`. The project treats label 0 (“not recommended”) as the positive class because finding dissatisfied customers is the primary business objective. The majority-class baseline always predicts “recommended.” It provides a useful reference for an imbalanced dataset, where a high accuracy alone can hide failure to detect complaints.

### 3.2 TF-IDF and Logistic Regression

The main model is a scikit-learn pipeline with a TF-IDF text vectorizer and Logistic Regression. Its text input combines `Title` and `Review Text`; a missing title or text is handled as empty text. The selected configuration uses word unigrams and bigrams, a minimum document frequency of 3, a maximum document frequency of 0.95, sublinear term frequency, and no stop-word removal. Keeping words such as “not” is important because negation can change a review's meaning. Logistic Regression uses `C = 3`, no class weighting, and up to 2,000 iterations.

The team compared 32 configurations on the validation set: unigram versus unigram-and-bigram features, four regularization values, class weights on or off, and English stop words kept or removed. Validation F1 for the not-recommended class ranged from 0.702 to 0.758. The selected configuration achieved 0.758 validation F1. Removing English stop words reduced the best validation F1, consistent with the value of retaining negation terms.

### 3.3 Decision threshold

The model outputs the probability that a review is not recommended. A review is flagged when this probability is greater than or equal to the threshold. The threshold of 0.29 maximized validation F1 for the not-recommended class. Lowering the threshold from 0.50 to 0.29 increases recall and the number of complaints caught, while also increasing false alarms. The dashboard starts at 0.50 as specified in the project plan and includes a control to switch to the team-selected 0.29 threshold. Metrics and threshold-dependent charts update with the selected value.

## 4. Evaluation results

All final metrics below are from the held-out test set (`n = 2,264`), which contains 410 not-recommended and 1,854 recommended reviews. For the confusion matrix, not recommended is the positive class.

| Model / threshold | TP | FP | FN | TN | Accuracy | Precision | Recall | F1 | Macro-F1 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Majority-class baseline | 0 | 0 | 410 | 1,854 | 0.819 | 0.000 | 0.000 | 0.000 | 0.450 |
| TF-IDF + Logistic Regression / 0.50 | 257 | 44 | 153 | 1,810 | 0.913 | 0.854 | 0.627 | 0.723 | 0.836 |
| **TF-IDF + Logistic Regression / 0.29** | **346** | **137** | **64** | **1,717** | **0.911** | **0.716** | **0.844** | **0.775** | **0.860** |

The baseline's 0.819 accuracy comes from always selecting the majority class, but it detects none of the dissatisfied customers. At 0.29, the selected model detects 89 more not-recommended reviews than it does at 0.50 (346 versus 257), with 93 additional false alarms (137 versus 44). Accuracy remains similar. The selected threshold therefore fits a use case where missing fewer complaints is more important than minimizing the number of reviews sent for follow-up. Teams with limited review capacity may prefer a higher threshold.

The saved model, settings, comparison results, confusion matrices, validation search, and test predictions are included in `models/` and `results/`. More evaluation details are in `docs/MODEL_REPORT.md` and `docs/evaluation_results_section.md`.

## 5. Business analysis and findings

The category analysis covers all 22,634 cleaned reviews. Overall, 18.1% are not recommended. Category rates should be read together with review counts because smaller groups are less stable.

### 5.1 Categories

| Department | Reviews | Not-recommended rate | Average rating |
|---|---:|---:|---:|
| Trend | 118 | 25.4% | 3.84 |
| Dresses | 6,144 | 19.5% | 4.14 |
| Tops | 10,046 | 18.9% | 4.16 |
| Jackets | 1,002 | 16.7% | 4.25 |
| Intimate | 1,650 | 15.4% | 4.27 |
| Bottoms | 3,661 | 15.1% | 4.28 |

Trend has the highest department-level not-recommended rate, but its count is smaller than those of Dresses and Tops, so it merits monitoring and investigation rather than a conclusion based on rate alone. Dresses and Tops together account for a large share of reviews and complaints because they are the largest departments. Within classes, higher rates include Trend (25.4%), Swim (20.6%), and Sweaters (20.3%). Some categories have very few reviews and should not be ranked as though their rates were reliable.

### 5.2 Complaint themes and product signals

Text frequency, Logistic Regression coefficients, helpful-review counts, and product-level complaint rates point to several themes:

- **Fit and shape:** Reviews mention items that feel too large or small, boxy, or unflattering. General sizing words appear in both positive and negative reviews, so specific shape-related language is more informative than size words alone.
- **Fabric and construction:** Negative reviews more often mention fabric, material, quality, thinness, sheerness, or construction problems.
- **Product images and expectations:** Some reviews describe an item looking different from its photograph or differing from expectations.
- **Returns and disappointment:** Return intent and disappointment are strongly associated with not-recommended reviews in the analyzed text.

Among products with at least 30 reviews, several had not-recommended rates around 34–39%, including clothing IDs 986, 844, 937, 1088, 818, 1079, and 1087. These IDs are candidates for follow-up, not definitive evidence of a product defect. Product 868 is a high-volume example with 105 not-recommended reviews among 414 reviews (25.4%). High-feedback negative reviews describe specific concerns such as thin fabric, fit, wrinkling, and product images. These records can help teams decide what to inspect first.

### 5.3 Recommendations for business users

1. **Review higher-rate product IDs first.** Check return reasons, product specifications, quality records, and current listing information for products with elevated negative-review rates and enough reviews to support investigation. Include high-volume products in workload planning even when their rates are near average.
2. **Improve fit guidance.** Where reviews repeatedly describe items as too large, too small, or unflattering, compare garment measurements and size charts with customer feedback. Add clear “runs large/small” information when evidence supports it.
3. **Check fabric and construction complaints.** For repeated reports of thin, sheer, or damaged materials, inspect supplier and quality-control records. Make lining, fabric weight, and care expectations clear in product descriptions.
4. **Review product photography and expectations.** Compare images and descriptions with customer reports that items look different in person. Consider additional fabric detail and varied fit views where appropriate.
5. **Use prediction as a review queue aid.** The 0.29 threshold catches more dissatisfied reviews but creates additional false alarms. Staff should review flagged text before taking action. The threshold should reflect available follow-up capacity and the relative cost of missed complaints versus false alarms.
6. **Collect timestamps and structured return reasons.** These fields would support time-based monitoring and help distinguish product, sizing, and fulfillment issues. Recheck rates after changes to assess whether patterns improve.

## 6. Dashboard and system

The Streamlit application integrates the project data, saved model, evaluation results, and business analysis in six pages:

1. **Dashboard:** project KPIs, recommendation and rating distributions, department comparisons, model metrics, and review examples.
2. **Reviews Analysis:** Division, Department, and Class summaries, including counts, rates, ratings, and actual-versus-predicted comparisons; small categories are flagged.
3. **Model Performance:** baseline and model metrics, confusion matrices, and threshold analysis.
4. **Business Insights:** model terms, word-frequency analysis, complaint themes, helpful negative reviews, problem products, and misclassified examples.
5. **Try a Review:** accepts review text and displays a model prediction, probability, and influential terms; short or empty inputs are handled.
6. **About Project:** explains the objective, data, method, and limitations.

The dashboard uses Matplotlib and Seaborn for charts. The project test record reports 66 of 66 automated checks passed, covering the dashboard pages, controls, threshold behavior, input cases, metrics, and consistency with the team's analysis outputs. It also documents a local browser walkthrough. See `docs/TEST_REPORT.md` for the detailed record.

## 7. Limitations and responsible interpretation

- The data represents one women's clothing retailer and may not generalize to other retailers or product types.
- Not-recommended reviews are the minority class. At threshold 0.29, precision is 0.716, so some flagged reviews are not labeled not recommended.
- The recommendation label is self-reported and can conflict with the review text or rating. The model learns the available label, including its inconsistencies.
- TF-IDF with Logistic Regression uses surface word patterns and short phrases. It can miss context, mixed opinions, indirect complaints, and sarcasm.
- The dataset has no review dates, so the project cannot measure seasonality or changes over time.
- Category and product rates based on small counts are uncertain; the dashboard flags low-count categories, and the product analysis uses a minimum review count for rate comparisons.
- Keyword themes use approximate keyword matching. They can include irrelevant mentions and should be interpreted as exploratory signals.
- Reviews show associations, not causes. A high complaint rate or a word association does not establish a manufacturing, supplier, or listing problem.
- The model and dashboard are an academic prototype. Predictions should support human review, not be treated as verified facts about a customer or product.

## 8. Reproducing the project in Visual Studio on Windows

The folder name “BI_Sentiment_Project” and the archive name do not affect execution. GitHub is a place to store and share the project; it is not required to run the dashboard. The project runs locally from its folder in Visual Studio, as shown in the user's demonstration. `.gitignore` only tells Git which generated or machine-specific files to omit from version control (here, the virtual environment and Python cache files). It does not disable the application or change Python behavior.

1. Extract the ZIP file.
2. In Visual Studio, open the extracted `BI_Sentiment_Project` folder using **File → Open → Folder**. The project can also be opened in another editor that supports Python.
3. Open Developer PowerShell or a terminal with the project folder as the current directory.
4. Create an environment and install the listed packages:

   ```powershell
   py -3.13 -m venv .venv
   .\.venv\Scripts\python.exe -m pip install -r requirements.txt
   ```

5. Start the dashboard:

   ```powershell
   .\.venv\Scripts\python.exe -m streamlit run app.py
   ```

6. Open the local address printed by Streamlit, usually `http://localhost:8501`.

Alternatively, double-click `run_dashboard.bat` to create the environment, install dependencies, and start Streamlit. The project README includes macOS and Linux commands and additional notes. Python and package versions for the saved model are recorded in `models/model_settings.json`; use the pinned requirements for the most reproducible setup. The screenshot showing Streamlit running in Visual Studio is consistent with this local workflow.

### Optional: regenerate project outputs

The ZIP already includes prepared data, the trained model, and analysis outputs needed for the dashboard. To regenerate them, run these commands from the project folder:

```powershell
.\.venv\Scripts\python.exe src\preprocess_data.py
.\.venv\Scripts\python.exe src\train_team_model.py
.\.venv\Scripts\python.exe evaluation_analysis.py
```

The preprocessing script rebuilds the split files from the raw dataset. The model training script fits and evaluates the model, then writes model and result files. The evaluation script rebuilds the analysis tables and figures. These steps are optional for opening the included dashboard.

## 9. Project materials and data licensing

The project package includes the Streamlit source files, scripts, notebook, `requirements.txt`, Windows launcher, prepared and raw CSV files, saved model, evaluation tables and figures, validation and test results, documentation, and automated dashboard checks. The presentation and demonstration video are separate submission materials.

The Kaggle dataset listing identifies the source dataset as **CC0: Public Domain**. The dataset is attributed to its Kaggle source above; check the listing for any updates before redistribution. This project package does not declare a separate license for the team's code. Third-party packages remain subject to their respective licenses; consult their package metadata for details.

## 10. Team contributions

| Team member | Role | Main contribution |
|---|---|---|
| Choi Matia (최마티아) | Data Engineer | Dataset inspection, cleaning, stratified data preparation, and data-quality documentation. |
| Bhabali Khayala (바발리 하얄라) | Machine Learning Engineer | Baseline and TF-IDF + Logistic Regression model, validation configuration search, threshold selection, and model documentation. |
| Baixuelin | BI Analyst | Model evaluation, visualizations, category and text analysis, business insights, and recommendations. |
| Sanya (싼야) | Application Developer | Streamlit dashboard integration, visual presentation, system checks, run instructions, demo coordination, and final project materials. |

## References

- Kaggle dataset: [Women's E-Commerce Clothing Reviews](https://www.kaggle.com/datasets/nicapotato/womens-ecommerce-clothing-reviews)
- Project setup and file guide: `README.md`
- Model details: `docs/MODEL_REPORT.md`
- Evaluation and business-analysis details: `docs/evaluation_results_section.md`
- System verification record: `docs/TEST_REPORT.md`
