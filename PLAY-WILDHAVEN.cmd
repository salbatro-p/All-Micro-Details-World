@echo off
setlocal
pushd "%~dp0"
rem One public entry point. Private owner v1.1 art is selected in the canonical game when its exact ZIP is available.
set "KIT=WILDHAVEN_Coastal_Art_Kit_v1.1.zip"
set "ROOT=%~dp0"
if /i "%~1"=="--baseline" goto baseline_explicit
if /i "%~x1"==".zip" goto coastal
if /i "%~1"=="--coastal" goto coastal
if /i "%~x1"==".exe" set "GODOT_EXE=%~1"
if exist "%USERPROFILE%\Downloads\%KIT%" goto coastal_auto
if exist "%ROOT%%KIT%" goto coastal_auto
echo Coastal v1.1 private kit not installed. Opening improved built-in coastal art and normal saves.
echo For enhanced art, download the exact v1.1 ZIP to Downloads and use this same launcher.
goto baseline
:coastal_auto
call :python
goto finish
:coastal
if /i "%~1"=="--coastal" (
  call :python
) else (
  call :python "%~1"
)
goto finish
:baseline_explicit
echo Built-in coastal art explicitly selected; normal saves.
:baseline
call "%ROOT%production\chapter1-godot\PLAY-WILDHAVEN.cmd"
goto finish
:python
where py.exe >nul 2>nul
if errorlevel 1 goto python_fallback
py -3 "%ROOT%production\chapter1-godot\tools\play_coastal.py" %*
exit /b %ERRORLEVEL%
:python_fallback
python "%ROOT%production\chapter1-godot\tools\play_coastal.py" %*
exit /b %ERRORLEVEL%
:finish
set "RESULT=%ERRORLEVEL%"
if not "%RESULT%"=="0" pause
popd
exit /b %RESULT%
