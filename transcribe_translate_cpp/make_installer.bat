@echo off
rem ===========================================================================
rem  Builds the Windows installer:
rem    installer\output\TranscribeTranslate-<version>-setup.exe
rem  (older TranscribeTranslate-*-setup.exe files there are removed once it is built).
rem
rem  Needs Inno Setup 6 or 7 (free):  winget install JRSoftware.InnoSetup
rem  Runs build_all.bat first if dist\ hasn't been built yet.
rem  FFmpeg is offered as a component when dist\ffmpeg.exe exists (build_all.bat
rem  copies installer\redist\ffmpeg.exe, or ..\transcribe_cpp\installer\redist\ffmpeg.exe).
rem ===========================================================================
setlocal
cd /d "%~dp0"

set "ISCC="
for %%p in ("%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe" "%ProgramFiles%\Inno Setup 6\ISCC.exe" "%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe" "%ProgramFiles(x86)%\Inno Setup 7\ISCC.exe" "%ProgramFiles%\Inno Setup 7\ISCC.exe" "%LOCALAPPDATA%\Programs\Inno Setup 7\ISCC.exe") do (
    if exist "%%~p" set "ISCC=%%~p"
)
if not defined ISCC for /f "delims=" %%i in ('where ISCC.exe 2^>nul') do set "ISCC=%%i"
if not defined ISCC (
    echo [ERROR] Inno Setup not found. Install it with:  winget install JRSoftware.InnoSetup
    exit /b 1
)

if not exist dist\transcribe_translate.exe (
    echo [INFO] dist\ not built yet - running build_all.bat ...
    call build_all.bat || exit /b 1
)
for %%f in (transcribe_translate.exe tt_engine.exe tt_translate.dll) do (
    if not exist dist\%%f (echo [ERROR] dist\%%f is missing - run build_all.bat. & exit /b 1)
)

echo [INFO] Compiling the installer (compressing takes a few minutes) ...
"%ISCC%" /Qp installer\transcribe_translate.iss
if errorlevel 1 (echo [ERROR] Inno Setup failed. & exit /b 1)

rem Only the new installer is kept: older TranscribeTranslate-*-setup.exe files go
rem (after a successful build, so a failed one never leaves you without any).
set "VER="
for /f "tokens=3 delims= " %%v in ('findstr /b /c:"#define AppVersion" installer\transcribe_translate.iss') do set "VER=%%~v"
if defined VER (
    for %%f in (installer\output\TranscribeTranslate-*-setup.exe) do (
        if /i not "%%~nxf"=="TranscribeTranslate-%VER%-setup.exe" (
            echo [INFO] Removing the older installer %%~nxf
            del /q "%%f"
        )
    )
)

echo.
for %%f in (installer\output\*.exe) do echo [SUCCESS] %%~ff  (%%~zf bytes)
