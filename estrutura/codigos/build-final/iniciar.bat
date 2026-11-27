@echo off
chcp 65001 >nul
cd /d "%~dp0"
title Team Shannon - Motor de busca

set "RSCRIPT="
where Rscript >nul 2>&1 && set "RSCRIPT=Rscript"
if not defined RSCRIPT if exist "%ProgramFiles%\R\R-4.6.1\bin\Rscript.exe" set "RSCRIPT=%ProgramFiles%\R\R-4.6.1\bin\Rscript.exe"
if not defined RSCRIPT if exist "%ProgramFiles%\R\R-4.5.1\bin\Rscript.exe" set "RSCRIPT=%ProgramFiles%\R\R-4.5.1\bin\Rscript.exe"
if not defined RSCRIPT if exist "%ProgramFiles%\R\R-4.4.1\bin\Rscript.exe" set "RSCRIPT=%ProgramFiles%\R\R-4.4.1\bin\Rscript.exe"

if not defined RSCRIPT (
  for /d %%D in ("%ProgramFiles%\R\R-*") do (
    if exist "%%D\bin\Rscript.exe" set "RSCRIPT=%%D\bin\Rscript.exe"
  )
)

if not defined RSCRIPT (
  echo [ERRO] Rscript nao encontrado.
  echo Instale o R ou adicione-o ao PATH.
  echo.
  pause
  exit /b 1
)

:menu
cls
echo ============================================================
echo   Team Shannon  -  Motor final  (hibrido + proximidade)
echo ============================================================
echo.
echo   1  Demo das 3 consultas da ficha
echo   2  Digitar uma consulta livre
echo   3  Sair
echo.
set /p op=Escolha [1-3]: 

if "%op%"=="1" goto demo
if "%op%"=="2" goto livre
if "%op%"=="3" exit /b 0
goto menu

:demo
cls
echo Rodando demo...
echo.
"%RSCRIPT%" demo.R
echo.
pause
goto menu

:livre
cls
set /p q=Consulta: 
if "%q%"=="" goto menu
echo.
"%RSCRIPT%" buscar.R "%q%"
echo.
pause
goto menu
