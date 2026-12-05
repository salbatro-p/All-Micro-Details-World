@echo off
rem Compatibility alias only: not a second game or version.
if "%~1"=="" (
  call "%~dp0PLAY-WILDHAVEN.cmd" --coastal
) else (
  call "%~dp0PLAY-WILDHAVEN.cmd" %*
)
exit /b %ERRORLEVEL%
