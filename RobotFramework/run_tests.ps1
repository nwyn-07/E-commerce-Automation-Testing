Remove-Item -Recurse -Force results -ErrorAction SilentlyContinue
python -m robot --outputdir results test
python beautify.py
