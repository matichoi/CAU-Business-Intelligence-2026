@echo off
cd /d "%~dp0"
if not exist .venv (
  py -3.13 -m venv .venv || py -3.12 -m venv .venv
)
.venv\Scripts\python.exe -m pip install -r requirements.txt
.venv\Scripts\python.exe -m streamlit run app.py
pause
