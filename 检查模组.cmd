@echo off
setlocal
chcp 65001 >nul
pushd "%~dp0" || exit /b 2
set "UV_EXE=uv.exe"
where uv.exe >nul 2>nul
if errorlevel 1 set "UV_EXE=D:\Dev\uv\bin\uv.exe"
"%UV_EXE%" --cache-dir .local/uv-cache run --offline --locked python -X utf8 -B tools/check_runtime.py
set "RESULT=%errorlevel%"
popd
if /i not "%~1"=="--no-pause" pause
exit /b %RESULT%
