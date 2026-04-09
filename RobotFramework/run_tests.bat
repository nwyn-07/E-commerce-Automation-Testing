@echo off
if exist results rmdir /s /q results
python -m robot --outputdir results test_login
python beautify.py
python apply_gray.py
