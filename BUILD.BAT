@ECHO OFF
REM ========================================================================
REM  Operation: Overkill II v1.20 - Plain DOS Build Script
REM  Requires: Turbo Pascal 7.0 (TPC.EXE + TURBO.TPL) and TASM 3.0 on PATH
REM ========================================================================
IF NOT EXIST OUT MD OUT

CD SRC
ECHO Assembling ASYNC.ASM and FASTTTT5.ASM...
TASM ASYNC.ASM
IF ERRORLEVEL 1 GOTO FAIL
TASM FASTTTT5.ASM
IF ERRORLEVEL 1 GOTO FAIL

ECHO Building OOII.EXE + OOII.OVR...
TPC /B /GD /L OOII.PAS
IF ERRORLEVEL 1 GOTO FAIL
COPY /Y OOII.EXE ..\OUT\ >NUL
COPY /Y OOII.OVR ..\OUT\ >NUL

FOR %%P IN (MAINTOO OOSETUP OOINFO) DO (
  ECHO Building %%P.EXE...
  TPC /B /GD /L %%P.PAS
  IF ERRORLEVEL 1 GOTO FAIL
  COPY /Y %%P.EXE ..\OUT\ >NUL
)
CD ..

ECHO Done! All 5 outputs are in OUT\.
GOTO END
:FAIL
ECHO *** BUILD FAILED ***
:END
