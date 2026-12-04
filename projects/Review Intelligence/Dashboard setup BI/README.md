# Dashboard setup BI

Customer Review Sentiment Analysis for Business Decision Support — Team Review Intelligence.

This folder contains the complete project package: the Streamlit dashboard, source and split data, model training and analysis scripts, saved model, results, tests, and project documentation. The virtual environment is not included; create it using the steps below.

## Run the dashboard

### Windows

1. Extract the ZIP.
2. Open the extracted `Dashboard setup BI` folder in Visual Studio Code or another Python editor.
3. Open a terminal in that folder and run:

```powershell
py -3.13 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -m streamlit run app.py
```

Open the local URL printed by Streamlit, usually <http://localhost:8501>. You can also double-click `run_dashboard.bat`; it creates the environment, installs the requirements, and starts the dashboard.

### macOS or Linux

From this folder, run:

```bash
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/python -m streamlit run app.py
```

The saved model was trained with Python 3.13.0 and the package versions recorded in `models/model_settings.json`. The core numerical and model packages are pinned in `requirements.txt`; Streamlit is specified with a minimum version (`streamlit>=1.40`). The dashboard tests in `docs/TEST_REPORT.md` were run on Python 3.12.16. Python 3.13.0 and the listed package versions are recommended, to match the model's recorded training environment when loading the saved model.

## Dashboard pages

| Page | What it contains |
|---|---|
| Dashboard | Summary indicators, review distributions, category views, and review examples |
| Reviews Analysis | Division, Department, and Class summaries, rates, and model comparison |
| Model Performance | Accuracy, precision, recall, F1, Macro-F1, confusion matrices, and threshold analysis |
| Business Insights | Model terms, word frequencies, exploratory themes, helpful negative reviews, product signals, and misclassified examples |
| Try a Review | Text input with prediction and probability |
| About Project | Objective, data, method, and limitations |

“Not recommended” (`Recommended IND = 0`) is treated as the positive class. The dashboard opens at threshold **0.50** and provides a control for **0.29**, the threshold selected on validation data. On the held-out test set, 0.29 gives F1 0.775 and Macro-F1 0.860; 0.50 gives F1 0.723 and Macro-F1 0.836. The lower threshold detects more not-recommended reviews and also generates more false alarms. Review flagged text before taking action.

## Data and model

The raw Kaggle file has 23,486 records. Preparation removes 845 records without usable review text and 7 duplicate review texts, leaving 22,634. The stratified split contains 18,107 training, 2,263 validation, and 2,264 test reviews. Missing Division, Department, and Class values are filled with `Unknown`; missing titles are retained and treated as empty by the model input step. The source Division value `Initmates` is preserved as found in the source file.

The model combines `Title` and `Review Text`, applies word TF-IDF features (unigrams and bigrams), and fits Logistic Regression. The selected configuration uses `C = 3`, `min_df = 3`, `max_df = 0.95`, sublinear TF, no stop-word removal, and no class weighting. See `docs/MODEL_REPORT.md` for the training and validation details and `Report.md` for the full project report.

## Project files

| Path | Contents |
|---|---|
| `app.py`, `dashboard_core.py`, `charts.py`, `theme.py`, `.streamlit/` | Streamlit pages, data/model integration, charts, styling, and configuration |
| `data/` | Raw source dataset and prepared `train.csv`, `validation.csv`, and `test.csv` |
| `src/preprocess_data.py`, `src/inspect_data.py` | Data inspection, cleaning, and split preparation |
| `src/train_team_model.py` | Baseline, validation search, final model training, and result generation |
| `models/` | Saved `team_model.joblib` and `model_settings.json` |
| `results/` | Data checks, validation search, model comparison, confusion matrices, and test predictions |
| `evaluation_analysis.py`, `model_evaluation_and_business_analysis.ipynb`, `evaluation_output/` | Business and model evaluation analysis, tables, and figures |
| `tests/`, `docs/TEST_REPORT.md` | Automated dashboard tests and recorded test results |
| `docs/MODEL_REPORT.md`, `docs/evaluation_results_section.md` | Model-development record and analysis results |
| `Report.md` | Full project report |
| `requirements.txt`, `run_dashboard.bat` | Dependencies and Windows launcher |

## Re-run project outputs

Run commands from the `Dashboard setup BI` directory after installing the requirements.

### Windows PowerShell

```powershell
.\.venv\Scripts\python.exe src\inspect_data.py
.\.venv\Scripts\python.exe src\preprocess_data.py
.\.venv\Scripts\python.exe src\train_team_model.py
.\.venv\Scripts\python.exe evaluation_analysis.py
.\.venv\Scripts\python.exe tests\test_dashboard.py
```

### macOS or Linux

```bash
.venv/bin/python src/inspect_data.py
.venv/bin/python src/preprocess_data.py
.venv/bin/python src/train_team_model.py
.venv/bin/python evaluation_analysis.py
.venv/bin/python tests/test_dashboard.py
```

The business-analysis script uses the saved model and project outputs as configured by the included files. Re-running training or analysis rewrites generated files under `models/`, `results/`, and `evaluation_output/`. The included `docs/TEST_REPORT.md` records 66/66 automated checks passed on Python 3.12.16. Floating-point values can vary slightly across library versions.

## Important interpretation notes

- The dataset contains no review dates, so the implemented project does not show a review-time trend.
- Category and product complaint rates are descriptive and may be unstable for small groups.
- Text themes and model terms are exploratory associations, not proof of a cause.
- Predictions are intended to prioritize human review, not replace it.

## Team records

- **Khayala — Machine Learning Engineer:** built the baseline and TF-IDF + Logistic Regression model, compared 32 configurations on validation data, selected the configuration and threshold, and documented model implementation and training. Deliverables are in `src/train_team_model.py`, `models/`, and `results/`.
- **Sanya — Application Developer and Dashboard Integration:** developed and integrated the six-page Streamlit dashboard, connected the prepared data and trained model, presented evaluation and business findings, prepared run instructions, and recorded system checks. Deliverables include the app modules, `tests/`, `docs/TEST_REPORT.md`, and this README.
- **Choi Matia — Data Engineer:** prepared and checked the cleaned stratified dataset and data preparation scripts in `data/` and `src/`.
- **Baixuelin — BI Analyst:** analyzed model results, product categories, and review text; outputs are in `evaluation_analysis.py`, the notebook, `evaluation_output/`, and `docs/evaluation_results_section.md`.

## Dataset source

[Women's E-Commerce Clothing Reviews on Kaggle](https://www.kaggle.com/datasets/nicapotato/womens-ecommerce-clothing-reviews). The original dataset is included under `data/` with attribution to its Kaggle source. Refer to the Kaggle listing for its current license information.
