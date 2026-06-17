@echo off
setlocal

for %%I in ("%~dp0..") do set "REPO_ROOT=%%~fI"
set "CONFIG=%REPO_ROOT%\configs\llama-config.local.cmd"

title llama.cpp local chat

if not exist "%CONFIG%" (
  echo ERROR: config not found:
  echo   %CONFIG%
  echo.
  echo Run scripts\llama-configure.cmd first, or copy configs\llama-config.example.cmd to configs\llama-config.local.cmd.
  pause
  exit /b 1
)

call "%CONFIG%"

echo === llama.cpp local chat ===
echo REPO_ROOT  = %REPO_ROOT%
echo LLAMA_DIR  = %LLAMA_DIR%
echo MODEL      = %MODEL%
echo CTX_SIZE   = %CTX_SIZE%
echo GPU_LAYERS = %GPU_LAYERS%
echo.

if not exist "%LLAMA_DIR%\llama-cli.exe" (
  echo ERROR: llama-cli.exe not found:
  echo   %LLAMA_DIR%\llama-cli.exe
  pause
  exit /b 2
)

if not exist "%MODEL%" (
  echo ERROR: model not found:
  echo   %MODEL%
  pause
  exit /b 3
)

pushd "%LLAMA_DIR%"

llama-cli.exe ^
  -m "%MODEL%" ^
  -cnv ^
  -mli ^
  -c %CTX_SIZE% ^
  -ngl %GPU_LAYERS% ^
  --temp %TEMP% ^
  --top-p %TOP_P% ^
  --repeat-penalty %REPEAT_PENALTY% ^
  %EXTRA_ARGS%

set "EXIT_CODE=%ERRORLEVEL%"
popd

echo.
echo llama-cli exited with code %EXIT_CODE%.
pause
exit /b %EXIT_CODE%
