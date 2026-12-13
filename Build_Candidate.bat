@echo off
setlocal EnableExtensions DisableDelayedExpansion
cd /d "%~dp0"
set "OUT=%CD%\candidate"
set "WORK=%CD%\candidate_work"
if not exist "%OUT%" mkdir "%OUT%"
if not exist "%WORK%" mkdir "%WORK%"
if not exist "%OUT%" exit /b 1
if not exist "%WORK%" exit /b 1
rem A failed build must never appear to have produced a usable DLL.
if exist "%OUT%\TitanShift.dll" del /q "%OUT%\TitanShift.dll"
if exist "%OUT%\TitanShift.dll" exit /b 1
if exist "%WORK%\TitanShift.dll" del /q "%WORK%\TitanShift.dll"
if exist "%WORK%\TitanShift.dll" exit /b 1
set "LOG=%OUT%\build.log"
>"%LOG%" echo Titan Shift Phase 15 development candidate - x64, release gate, no Pure Titan experiment flags
call "%~dp0vcvars.cmd" >>"%LOG%" 2>&1
if errorlevel 1 goto fail
where cl >>"%LOG%" 2>&1
if errorlevel 1 goto fail
where rc >>"%LOG%" 2>&1
if errorlevel 1 goto fail
where dumpbin >>"%LOG%" 2>&1
if errorlevel 1 goto fail
if /i not "%VSCMD_ARG_TGT_ARCH%"=="x64" goto fail
rem Preserve the upstream MSVC SEH settings and static CRT; never build dinput8.dll.
rc /nologo /fo "%WORK%\version.res" src\version.rc >>"%LOG%" 2>&1
if errorlevel 1 goto fail
cl /nologo /std:c++17 /EHsc /O2 /MT /LD /W3 /DTITAN_RELEASE /Fe:"%WORK%\TitanShift.dll" /Fo:"%WORK%\dllmain.obj" src\dllmain.cpp "%WORK%\version.res" /link /MACHINE:X64 /IMPLIB:"%WORK%\TitanShift.lib" user32.lib gdi32.lib psapi.lib >>"%LOG%" 2>&1
if errorlevel 1 goto fail
if not exist "%WORK%\TitanShift.dll" goto fail
dumpbin /headers "%WORK%\TitanShift.dll" >"%OUT%\headers.txt" 2>>"%LOG%"
if errorlevel 1 goto fail
findstr /i /c:"8664 machine" "%OUT%\headers.txt" >nul
if errorlevel 1 goto fail
dumpbin /exports "%WORK%\TitanShift.dll" >"%OUT%\exports.txt" 2>>"%LOG%"
if errorlevel 1 goto fail
findstr /c:"Aot3TitanTag" "%OUT%\exports.txt" >nul
if errorlevel 1 goto fail
findstr /c:"DirectInput8Create" "%OUT%\exports.txt" >nul
if errorlevel 1 goto fail
dumpbin /dependents "%WORK%\TitanShift.dll" >"%OUT%\dependents.txt" 2>>"%LOG%"
if errorlevel 1 goto fail
copy /y "%WORK%\TitanShift.dll" "%OUT%\TitanShift.dll" >>"%LOG%" 2>&1
if errorlevel 1 goto fail
>>"%LOG%" echo BUILD AND BASIC PE CHECKS PASSED. NOT GAMEPLAY TESTED. DO NOT INSTALL.
echo Candidate created in candidate\TitanShift.dll. Send the candidate and build.log for review. Do not install.
if /i not "%~1"=="--ci" pause
exit /b 0
:fail
if exist "%OUT%\TitanShift.dll" del /q "%OUT%\TitanShift.dll"
>>"%LOG%" echo BUILD FAILED OR BUILD TOOLS NOT AVAILABLE. No game files changed.
echo Build failed. Send candidate\build.log. See PHASE15_BUILD.md.
if /i not "%~1"=="--ci" pause
exit /b 1
