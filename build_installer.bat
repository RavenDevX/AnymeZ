@echo off
setlocal

cd /d "%~dp0"

set APPARGS=
if /I "%~1"=="noapp" set APPARGS=--no-app

set RELEASE_DIR=build\windows\x64\runner\Release
set EXTRAS_DIR=%~dp0..\..\..\AnymeX-Windows
set TOOLS_DIR=build\windows\x64\installer\tools
set FULL_UNINS=%TOOLS_DIR%\Uninstall-AnymeZ-Full.exe
set ISS=build\windows\x64\installer\Release\inno-script.iss
set ISCC=%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe
if not exist "%ISCC%" set ISCC=%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe
if not exist "%ISCC%" set ISCC=%ProgramFiles%\Inno Setup 6\ISCC.exe
if not exist "%ISCC%" echo ISCC.exe not found, install Inno Setup 6 (winget install JRSoftware.InnoSetup). & exit /b 1

set CSC=%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\csc.exe
if not exist "%CSC%" echo csc.exe not found (.NET Framework 4.x required to build Uninstall-AnymeZ-Full.exe). & exit /b 1

if not exist "%TOOLS_DIR%" mkdir "%TOOLS_DIR%"
"%CSC%" /nologo /target:winexe /optimize+ /win32icon:anymex.ico /out:"%FULL_UNINS%" scripts\UninstallAnymeZFull.cs
if errorlevel 1 echo Failed to compile Uninstall-AnymeZ-Full.exe & exit /b 1

if exist "%RELEASE_DIR%\anymez.exe.WebView2" rmdir /S /Q "%RELEASE_DIR%\anymez.exe.WebView2"

if exist "%ISS%" del "%ISS%"

call dart run inno_bundle --no-installer %APPARGS%
if not exist "%ISS%" echo ISS script not found: %ISS% & exit /b 1

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\patch_inno_script.ps1" -IssPath "%ISS%" -ExtrasDir "%EXTRAS_DIR%" -FullUninstallerExe "%FULL_UNINS%"
if errorlevel 1 echo Failed patching ISS script & exit /b 1

"%ISCC%" "%ISS%"
if errorlevel 1 echo Inno compilation failed & exit /b 1

echo.
echo Installer ready in build\windows\x64\installer\Release\
