# Dashboard Setup BI

This package contains Sanya’s original Streamlit dashboard work and the prepared inputs needed to run it. The data splits, saved model, model settings, and complaint-theme table are included as runtime inputs. The original project folder on your computer is unchanged.

## Run the dashboard on Windows

1. Extract this ZIP file.
2. Open the extracted `Dashboard setup BI` folder in Visual Studio or another editor.
3. Open Developer PowerShell or a terminal in that folder.
4. Create a virtual environment and install the required packages:

   ```powershell
   py -3.13 -m venv .venv
   .\.venv\Scripts\python.exe -m pip install -r requirements.txt
   ```

   If Python 3.13 is unavailable, Python 3.12 is also supported; use `py -3.12` in the first command. Alternatively, double-click `run_dashboard.bat` to create the environment, install the packages, and start the app.

5. To start it manually, run:

   ```powershell
   .\.venv\Scripts\python.exe -m streamlit run app.py
   ```

6. Open the local address Streamlit prints, usually <http://localhost:8501>.

Keep the command window open while using the dashboard. Close it to stop the app.

## Dashboard files

- `app.py`, `dashboard_core.py`, `charts.py`, and `theme.py` are the dashboard application, data/model logic, charts, and visual styling.
- `data/train.csv`, `data/validation.csv`, and `data/test.csv` are the prepared data splits loaded by the dashboard.
- `models/team_model.joblib` and `models/model_settings.json` are the saved model and its settings.
- `evaluation_output/tables/complaint_themes.csv` supplies the complaint-theme analysis shown in Business Insights.
- `requirements.txt` lists the Python packages; `run_dashboard.bat` is the Windows launcher; `.streamlit/config.toml` sets Streamlit's appearance.
- `tests/` and `docs/TEST_REPORT.md` contain Sanya's dashboard checks and test record. They are optional for launching the app.

The raw Kaggle file, data-preparation and model-training scripts, and analysis notebook are not needed to launch this dashboard. This package includes the prepared runtime inputs, so follow the steps above; you do not need to regenerate the data or model first.

## Dashboard controls

The dashboard has six pages: Dashboard, Reviews Analysis, Model Performance, Business Insights, Try a Review, and About Project. The threshold slider starts at 0.50; the sidebar button switches to the team-selected threshold of 0.29.

## Requirements

Python 3.13 is the version used for the saved model; Python 3.12 is also supported by the included launcher. The `.venv` folder is created locally by the setup steps and is not bundled in this ZIP. `.gitignore` excludes `.venv`, Python cache files, and editor-generated files from Git; this does not delete anything from your computer.
