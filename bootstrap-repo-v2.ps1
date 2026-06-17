# bootstrap-repo-v2.ps1
# Scaffold llama-cpp-local-launcher as a formal local repo.
#
# Fix from v1:
# - Avoids using Join-Path directly with comma-separated expressions inside array literals.
# - Path arrays are now built from plain string paths to avoid ChildPath binding errors in Windows PowerShell.
#
# Default source layout expected:
#   C:\Users\11505340\Project\local-LLM
#   ?? llama\
#   ?? ?? llama-b9672-bin-win-cpu-x64.zip
#   ?? ?? llama-b9672-bin-win-vulkan-x64.zip
#   ?? ?? llama-b9672-bin-win-cpu-x64\
#   ?? ?? llama-b9672-bin-win-vulkan-x64\
#   ?? Models\
#   ?? ?? qwen2.5-3b-instruct-q4_k_m.gguf
#   ?? llama-cpp-local-launcher\
#
# Usage:
#   cd C:\Users\11505340\Project\local-LLM\llama-cpp-local-launcher
#   powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\bootstrap-repo-v2.ps1
#
# Optional:
#   powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\bootstrap-repo-v2.ps1 -InitGit
#   powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\bootstrap-repo-v2.ps1 -OverwriteLocalConfig

param(
    [string]$BaseDir = "C:\Users\11505340\Project\local-LLM",
    [string]$RepoName = "llama-cpp-local-launcher",
    [switch]$OverwriteLocalConfig,
    [switch]$InitGit
)

$ErrorActionPreference = "Stop"

function Write-Section {
    param([string]$Title)
    Write-Host ""
    Write-Host "=== $Title ==="
}

function Ensure-Directory {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) {
        New-Item -ItemType Directory -Force -Path $Path | Out-Null
    }
}

$RepoRoot = "$BaseDir\$RepoName"

Write-Section "llama-cpp-local-launcher bootstrap"
Write-Host "BaseDir  = $BaseDir"
Write-Host "RepoRoot = $RepoRoot"

if (-not (Test-Path -LiteralPath $BaseDir)) {
    throw "BaseDir not found: $BaseDir"
}

if (-not (Test-Path -LiteralPath $RepoRoot)) {
    throw "Repo root not found: $RepoRoot"
}

# ---------------------------------------------------------------------
# 1. Create repo directories
# ---------------------------------------------------------------------

Write-Section "Create repo directories"

$Dirs = @(
    "configs",
    "scripts",
    "vendor\llama.cpp\archives",
    "vendor\llama.cpp\extracted",
    "models",
    "docs",
    "logs"
)

foreach ($dir in $Dirs) {
    $path = "$RepoRoot\$dir"
    Ensure-Directory $path
    Write-Host "OK: $path"
}

New-Item -ItemType File -Force -Path "$RepoRoot\vendor\llama.cpp\archives\.gitkeep" | Out-Null
New-Item -ItemType File -Force -Path "$RepoRoot\vendor\llama.cpp\extracted\.gitkeep" | Out-Null
New-Item -ItemType File -Force -Path "$RepoRoot\models\.gitkeep" | Out-Null

# ---------------------------------------------------------------------
# 2. Copy llama.cpp release artifacts and model
# ---------------------------------------------------------------------

Write-Section "Copy llama.cpp artifacts and model"

$ArchiveSources = @(
    "$BaseDir\llama\llama-b9672-bin-win-cpu-x64.zip",
    "$BaseDir\llama\llama-b9672-bin-win-vulkan-x64.zip"
)

$ExtractedSources = @(
    "$BaseDir\llama\llama-b9672-bin-win-cpu-x64",
    "$BaseDir\llama\llama-b9672-bin-win-vulkan-x64"
)

$ModelSource = "$BaseDir\Models\qwen2.5-3b-instruct-q4_k_m.gguf"

$ArchiveDest = "$RepoRoot\vendor\llama.cpp\archives"
$ExtractedDest = "$RepoRoot\vendor\llama.cpp\extracted"
$ModelDest = "$RepoRoot\models"

foreach ($src in $ArchiveSources) {
    if (Test-Path -LiteralPath $src) {
        Write-Host "Copy archive: $src"
        Copy-Item -Force -LiteralPath $src -Destination $ArchiveDest
    } else {
        Write-Warning "Archive source not found: $src"
    }
}

foreach ($src in $ExtractedSources) {
    if (Test-Path -LiteralPath $src) {
        Write-Host "Copy extracted folder: $src"
        Copy-Item -Recurse -Force -LiteralPath $src -Destination $ExtractedDest
    } else {
        Write-Warning "Extracted source not found: $src"
    }
}

if (Test-Path -LiteralPath $ModelSource) {
    Write-Host "Copy model: $ModelSource"
    Copy-Item -Force -LiteralPath $ModelSource -Destination $ModelDest
} else {
    Write-Warning "Model source not found: $ModelSource"
}

# ---------------------------------------------------------------------
# 3. Write .gitignore
# ---------------------------------------------------------------------

Write-Section "Write .gitignore"

@'
# Local config
configs/llama-config.local.cmd

# llama.cpp release artifacts
vendor/llama.cpp/archives/*
!vendor/llama.cpp/archives/.gitkeep

vendor/llama.cpp/extracted/*
!vendor/llama.cpp/extracted/.gitkeep

# Model files
models/*
!models/.gitkeep
*.gguf
*.safetensors
*.bin

# Runtime logs
logs/
*.log

# Windows temporary files
Thumbs.db
Desktop.ini
'@ | Set-Content -Encoding UTF8 "$RepoRoot\.gitignore"

# ---------------------------------------------------------------------
# 4. Write config example and local config
# ---------------------------------------------------------------------

Write-Section "Write config files"

$ConfigExamplePath = "$RepoRoot\configs\llama-config.example.cmd"
$ConfigLocalPath = "$RepoRoot\configs\llama-config.local.cmd"

@'
@echo off
rem Example config.
rem Copy to llama-config.local.cmd and edit through scripts\llama-configure.cmd.

set "LLAMA_DIR=%REPO_ROOT%\vendor\llama.cpp\extracted\llama-b9672-bin-win-vulkan-x64"
set "MODEL=%REPO_ROOT%\models\qwen2.5-3b-instruct-q4_k_m.gguf"
set "CTX_SIZE=4096"
set "GPU_LAYERS=auto"
set "TEMP=0.7"
set "TOP_P=0.9"
set "REPEAT_PENALTY=1.05"
set "EXTRA_ARGS=--perf"
'@ | Set-Content -Encoding ASCII $ConfigExamplePath

if ($OverwriteLocalConfig -or -not (Test-Path -LiteralPath $ConfigLocalPath)) {
    Copy-Item -Force -LiteralPath $ConfigExamplePath -Destination $ConfigLocalPath
    Write-Host "Wrote local config: $ConfigLocalPath"
} else {
    Write-Host "Preserved existing local config: $ConfigLocalPath"
}

# ---------------------------------------------------------------------
# 5. Write scripts\llama-chat.cmd
# ---------------------------------------------------------------------

Write-Section "Write scripts\llama-chat.cmd"

@'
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
'@ | Set-Content -Encoding ASCII "$RepoRoot\scripts\llama-chat.cmd"

# ---------------------------------------------------------------------
# 6. Write scripts\llama-configure.cmd
# ---------------------------------------------------------------------

Write-Section "Write scripts\llama-configure.cmd"

@'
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
'@ | Set-Content -Encoding ASCII "$RepoRoot\scripts\llama-configure.cmd"

# ---------------------------------------------------------------------
# 7. Write README and docs
# ---------------------------------------------------------------------

Write-Section "Write README and docs"

@'
# llama-cpp-local-launcher

A local Windows launcher repo for daily llama.cpp usage.

## Layout

- `configs/`: config example and local config.
- `scripts/`: launcher and config editor.
- `vendor/llama.cpp/archives/`: llama.cpp release zip files.
- `vendor/llama.cpp/extracted/`: extracted llama.cpp release folders.
- `models/`: local GGUF models.
- `docs/`: usage and troubleshooting notes.

## Start chat

```cmd
scripts\llama-chat.cmd
```

## Modify config

```cmd
scripts\llama-configure.cmd
```

## Bootstrap

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\bootstrap-repo-v2.ps1
```
'@ | Set-Content -Encoding UTF8 "$RepoRoot\README.md"

@'
# Usage

1. Put llama.cpp release zip files under `vendor/llama.cpp/archives/`.
2. Put extracted release folders under `vendor/llama.cpp/extracted/`.
3. Put GGUF models under `models/`.
4. Edit config with:

```cmd
scripts\llama-configure.cmd
```

5. Start interactive chat with:

```cmd
scripts\llama-chat.cmd
```
'@ | Set-Content -Encoding UTF8 "$RepoRoot\docs\usage.md"

@'
# Troubleshooting

## llama-cli.exe not found

Check `LLAMA_DIR` in:

```cmd
configs\llama-config.local.cmd
```

## model not found

Check `MODEL` in:

```cmd
configs\llama-config.local.cmd
```

## Trend Micro alert

Do not bypass company security tooling. Record:

- detection name
- file path
- SHA256 hash
- full command
- screenshot

## SHA256

```powershell
Get-FileHash ".\vendor\llama.cpp\extracted\llama-b9672-bin-win-vulkan-x64\llama-cli.exe" -Algorithm SHA256
```
'@ | Set-Content -Encoding UTF8 "$RepoRoot\docs\troubleshooting.md"

# ---------------------------------------------------------------------
# 8. Optional Git init
# ---------------------------------------------------------------------

if ($InitGit) {
    Write-Section "Git init"

    Push-Location $RepoRoot

    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        Write-Warning "git not found in PATH. Skipping git init."
    } else {
        if (-not (Test-Path -LiteralPath ".git")) {
            git init
        }

        git add .gitignore README.md configs\llama-config.example.cmd scripts docs vendor\llama.cpp\archives\.gitkeep vendor\llama.cpp\extracted\.gitkeep models\.gitkeep
        git status

        Write-Host ""
        Write-Host "Git initialized. Commit manually after review:"
        Write-Host '  git commit -m "Initial llama.cpp local launcher scaffold"'
    }

    Pop-Location
}

# ---------------------------------------------------------------------
# 9. Final output
# ---------------------------------------------------------------------

Write-Section "Done"
Write-Host "RepoRoot: $RepoRoot"
Write-Host ""
Write-Host "Next commands:"
Write-Host "  cd `"$RepoRoot`""
Write-Host "  cmd /c scripts\llama-chat.cmd"
Write-Host ""
Write-Host "To modify config:"
Write-Host "  cmd /c scripts\llama-configure.cmd"

