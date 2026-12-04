@echo off
rem Installs the latest browsy for Windows (x64), from Command Prompt:
rem   curl -fsSLo "%TEMP%\browsy-install.cmd" https://raw.githubusercontent.com/codepoint-vc/wubly-releases/main/install.cmd && "%TEMP%\browsy-install.cmd"
rem Uses curl.exe and certutil, which come with Windows 10 (1803) and later: no PowerShell. Downloads the newest
rem release's installer, checks its sha256 against the .sha256 file beside it, and runs it (current user, no admin).
setlocal EnableExtensions
set "REPO=codepoint-vc/wubly-releases"

where curl.exe >nul 2>&1 || (echo curl.exe is missing: browsy needs Windows 10 version 1803 or later. & exit /b 1)

echo Looking up the latest browsy...
set "URL="
for /f "delims=" %%U in ('curl.exe -fsSL -o nul -w "%%{url_effective}" https://github.com/%REPO%/releases/latest') do set "URL=%%U"
if not defined URL (echo Couldn't reach GitHub. & exit /b 1)
rem URL ends in /tag/v<version>
for %%T in ("%URL%") do set "TAG=%%~nxT"
if not "%TAG:~0,1%"=="v" (echo Couldn't find the latest release ^(got %URL%^). & exit /b 1)
set "VER=%TAG:~1%"
set "NAME=browsy_%VER%_x64-setup.exe"
set "BASE=https://github.com/%REPO%/releases/download/%TAG%"

set "DIR=%TEMP%\browsy-install-%RANDOM%%RANDOM%"
mkdir "%DIR%" || exit /b 1

echo Downloading %NAME%...
curl.exe -fL --progress-bar -o "%DIR%\%NAME%" "%BASE%/%NAME%" || (echo Download failed. & goto fail)
curl.exe -fsSL -o "%DIR%\%NAME%.sha256" "%BASE%/%NAME%.sha256" || (echo Checksum download failed. & goto fail)

set "EXPECTED="
for /f "usebackq tokens=1" %%H in ("%DIR%\%NAME%.sha256") do if not defined EXPECTED set "EXPECTED=%%H"
set "ACTUAL="
for /f "skip=1 delims=" %%H in ('certutil -hashfile "%DIR%\%NAME%" SHA256') do if not defined ACTUAL set "ACTUAL=%%H"
set "ACTUAL=%ACTUAL: =%"
if /i not "%ACTUAL%"=="%EXPECTED%" (echo Checksum mismatch: expected %EXPECTED%, got %ACTUAL%. Not installing. & goto fail)

echo Installing browsy %TAG%...
start "" /wait "%DIR%\%NAME%"
if errorlevel 1 (echo The installer exited with code %ERRORLEVEL%. & goto fail)
echo browsy is installed. Open it from the Start menu.
rmdir /s /q "%DIR%" 2>nul
exit /b 0

:fail
rmdir /s /q "%DIR%" 2>nul
exit /b 1
