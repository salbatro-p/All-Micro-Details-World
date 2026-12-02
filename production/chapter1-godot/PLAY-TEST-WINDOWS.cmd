@echo off
setlocal
set "GAME_ROOT=%~dp0"
if not "%~1"=="" (
  set "GODOT_BIN=%~1"
  goto check
)
if defined GODOT_EXE (
  set "GODOT_BIN=%GODOT_EXE%"
  goto check
)
for %%G in (godot.exe godot4.exe) do for %%P in (%%G) do if not "%%~$PATH:P"=="" (
  set "GODOT_BIN=%%~$PATH:P"
  goto launch
)
goto missing
:check
if not exist "%GODOT_BIN%" goto missing
:launch
pushd "%GAME_ROOT%"
start "" "%GODOT_BIN%" --path . --script res://tests/solid_world_review.gd -- --qa-fresh --qa-menu
popd
exit /b
:missing
echo Godot was not found. Drag your Godot 4 executable onto this file.
pause
exit /b 1

