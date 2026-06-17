@echo off
setlocal EnableExtensions

for %%I in ("%~dp0..") do set "REPO_ROOT=%%~fI"
set "CONFIG=%REPO_ROOT%\configs\llama-config.local.cmd"
set "EXAMPLE=%REPO_ROOT%\configs\llama-config.example.cmd"

if not exist "%CONFIG%" (
  if exist "%EXAMPLE%" (
    copy /Y "%EXAMPLE%" "%CONFIG%" >nul
  ) else (
    echo ERROR: example config not found:
    echo   %EXAMPLE%
    pause
    exit /b 1
  )
)

call "%CONFIG%"

echo === Current llama.cpp config ===
echo [1] LLAMA_DIR      = %LLAMA_DIR%
echo [2] MODEL          = %MODEL%
echo [3] CTX_SIZE       = %CTX_SIZE%
echo [4] GPU_LAYERS     = %GPU_LAYERS%
echo [5] TEMP           = %TEMP%
echo [6] TOP_P          = %TOP_P%
echo [7] REPEAT_PENALTY = %REPEAT_PENALTY%
echo [8] EXTRA_ARGS     = %EXTRA_ARGS%
echo.
echo Choose one item to modify, or Q to quit.
set /p "CHOICE=> "

if /I "%CHOICE%"=="Q" exit /b 0

if "%CHOICE%"=="1" (
  set /p "LLAMA_DIR=New LLAMA_DIR> "
) else if "%CHOICE%"=="2" (
  set /p "MODEL=New MODEL> "
) else if "%CHOICE%"=="3" (
  set /p "CTX_SIZE=New CTX_SIZE> "
) else if "%CHOICE%"=="4" (
  set /p "GPU_LAYERS=New GPU_LAYERS auto/all/0/N> "
) else if "%CHOICE%"=="5" (
  set /p "TEMP=New TEMP> "
) else if "%CHOICE%"=="6" (
  set /p "TOP_P=New TOP_P> "
) else if "%CHOICE%"=="7" (
  set /p "REPEAT_PENALTY=New REPEAT_PENALTY> "
) else if "%CHOICE%"=="8" (
  set /p "EXTRA_ARGS=New EXTRA_ARGS> "
) else (
  echo Invalid choice.
  pause
  exit /b 2
)

(
  echo @echo off
  echo set "LLAMA_DIR=%LLAMA_DIR%"
  echo set "MODEL=%MODEL%"
  echo set "CTX_SIZE=%CTX_SIZE%"
  echo set "GPU_LAYERS=%GPU_LAYERS%"
  echo set "TEMP=%TEMP%"
  echo set "TOP_P=%TOP_P%"
  echo set "REPEAT_PENALTY=%REPEAT_PENALTY%"
  echo set "EXTRA_ARGS=%EXTRA_ARGS%"
) > "%CONFIG%"

echo.
echo Saved:
echo   %CONFIG%
pause
exit /b 0
