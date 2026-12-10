@echo off
setlocal
pushd "%~dp0"
where py.exe >nul 2>nul
if errorlevel 1 goto python_fallback
py -3 "%~dp0production\chapter1-godot\tools\play_unified.py" %*
goto finish
:python_fallback
where python.exe >nul 2>nul
if errorlevel 1 goto baseline
python "%~dp0production\chapter1-godot\tools\play_unified.py" %*
goto finish
:baseline
echo Python not found. Starting built-in game without private art.
if /i "%~x1"==".exe" (call "%~dp0production\chapter1-godot\PLAY-WILDHAVEN.cmd" "%~1") else (call "%~dp0production\chapter1-godot\PLAY-WILDHAVEN.cmd")
:finish
set "RESULT=%ERRORLEVEL%"
if not "%RESULT%"=="0" pause
popd
exit /b %RESULT%
