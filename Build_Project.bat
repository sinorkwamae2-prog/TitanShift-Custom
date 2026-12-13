@echo off
call "%~dp0Build_Candidate.bat" %*
exit /b %errorlevel%
