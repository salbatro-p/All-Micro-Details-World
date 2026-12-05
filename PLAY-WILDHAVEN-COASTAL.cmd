@echo off
setlocal
pushd "%~dp0"
where py.exe >nul 2>nul
if errorlevel 1 goto python_fallback
py -3 "%~dp0production\chapter1-godot\tools\play_coastal.py" %*
goto finish
:python_fallback
python "%~dp0production\chapter1-godot\tools\play_coastal.py" %*
:finish
set "RESULT=%ERRORLEVEL%"
if not "%RESULT%"=="0" pause
popd
exit /b %RESULT%
