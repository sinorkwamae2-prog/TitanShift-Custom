@echo off
setlocal
cd /d "%~dp0"
call "%~dp0vcvars.cmd"
if errorlevel 1 goto fail
where cl >nul 2>nul
if errorlevel 1 goto fail
if not exist "movement_lab_build" mkdir "movement_lab_build"
if exist "movement_lab_build\TitanShift_MovementLab.dll" del /q "movement_lab_build\TitanShift_MovementLab.dll"
rc /nologo /fo movement_lab_build\version.res src\version.rc
if errorlevel 1 goto fail
cl /nologo /EHsc /O2 /MT /LD /W3 /DTITAN_RELEASE /DTS_PURE_EXPERIMENT /DTS_PURE_MOVEMENT_EXPERIMENT /Fe:movement_lab_build\TitanShift_MovementLab.dll src\dllmain.cpp movement_lab_build\version.res /Fo:movement_lab_build\ /link user32.lib gdi32.lib psapi.lib
if errorlevel 1 goto fail
if not exist "movement_lab_build\TitanShift_MovementLab.dll" goto fail
echo Compilation completed. Experimental DLL, not a replacement for your existing installation. DO NOT install.
pause
exit /b 0
:fail
echo Build failed. No game files were changed. Visual Studio 2022 Desktop development with C++ is required.
pause
exit /b 1
