@echo off
setlocal
pushd "%~dp0"
set "ENGINE=%GODOT_EXE%"
if not "%~1"=="" set "ENGINE=%~1"
if not defined ENGINE set "ENGINE=D:\m\New folder\godot\Godot_v4.7.2-stable_win64.exe"
if not exist "%ENGINE%" for %%G in (godot.exe godot4.exe) do for %%P in (%%G) do if not "%%~$PATH:P"=="" set "ENGINE=%%~$PATH:P"
if not exist "%ENGINE%" (
 echo Godot 4 runtime not found. Drag Godot.exe onto PLAY-WILDHAVEN.cmd or set GODOT_EXE.
 pause
 popd
 exit /b 1
)
start "" "%ENGINE%" --path .
popd

