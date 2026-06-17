# llama-cpp-local-launcher

本 repo，為 Windows 本機 `llama.cpp` 啟動器。  
旨在：啟 `llama-cli.exe` 一次，入互動終端，日用本機 GGUF 模型。  
不為繞資安；只減重複啟動 exe 次數。

## 功能

- 讀 local config。
- 啟 Vulkan 版 `llama-cli.exe`。
- 入 conversation / multiline 模式。
- 可逐項改設定。
- 大檔、本機檔、外部 binary，不入 Git。

## 目錄

```text
llama-cpp-local-launcher/
├─ .gitignore
├─ README.md
├─ bootstrap-repo-v2.ps1
├─ configs/
│  ├─ llama-config.example.cmd
│  └─ llama-config.local.cmd        # local only, ignored
├─ docs/
│  ├─ troubleshooting.md
│  └─ usage.md
├─ logs/                            # ignored
├─ models/                          # ignored
├─ scripts/
│  ├─ llama-chat.cmd
│  └─ llama-configure.cmd
├─ temp/                            # ignored
└─ vendor/
   └─ llama.cpp/
      ├─ archives/                  # ignored
      └─ extracted/                 # ignored
```

## Git 所收

僅收 recipe，不收肉身 artifact。

應 commit：

```text
.gitignore
README.md
bootstrap-repo-v2.ps1
configs/llama-config.example.cmd
scripts/llama-chat.cmd
scripts/llama-configure.cmd
docs/usage.md
docs/troubleshooting.md
```

不 commit：

```text
configs/llama-config.local.cmd
models/
vendor/llama.cpp/archives/
vendor/llama.cpp/extracted/
logs/
temp/
```

## User 須自備檔

### 1. llama.cpp release zip

自行下載 Windows release zip，置於：

```text
vendor/llama.cpp/archives/
```

今例：

```text
vendor/llama.cpp/archives/llama-b9672-bin-win-cpu-x64.zip
vendor/llama.cpp/archives/llama-b9672-bin-win-vulkan-x64.zip
```

### 2. llama.cpp 解壓資料夾

將 zip 解壓至：

```text
vendor/llama.cpp/extracted/
```

今例：

```text
vendor/llama.cpp/extracted/llama-b9672-bin-win-cpu-x64/
vendor/llama.cpp/extracted/llama-b9672-bin-win-vulkan-x64/
```

啟動器今預期 Vulkan binary 在：

```text
vendor/llama.cpp/extracted/llama-b9672-bin-win-vulkan-x64/llama-cli.exe
```

### 3. GGUF 模型

自行下載 GGUF 模型，置於：

```text
models/
```

今例：

```text
models/qwen2.5-3b-instruct-q4_k_m.gguf
```

### 4. local config

由範本複製：

```cmd
copy configs\llama-config.example.cmd configs\llama-config.local.cmd
```

或用設定器：

```cmd
scripts\llama-configure.cmd
```

local config 範例：

```cmd
@echo off
set "LLAMA_DIR=%REPO_ROOT%\vendor\llama.cpp\extracted\llama-b9672-bin-win-vulkan-x64"
set "MODEL=%REPO_ROOT%\models\qwen2.5-3b-instruct-q4_k_m.gguf"
set "CTX_SIZE=4096"
set "GPU_LAYERS=auto"
set "TEMP=0.7"
set "TOP_P=0.9"
set "REPEAT_PENALTY=1.05"
set "EXTRA_ARGS=--perf"
```

`--color` 不列。其預設 auto。  
若寫 `--color --perf`，`--perf` 會被當成 `--color` 之值，遂錯。

## 啟動聊天

```cmd
scripts\llama-chat.cmd
```

啟動後顯示：

```text
REPO_ROOT
LLAMA_DIR
MODEL
CTX_SIZE
GPU_LAYERS
```

若路徑正，則入 `llama.cpp` CLI。

## 改設定

```cmd
scripts\llama-configure.cmd
```

可改：

```text
LLAMA_DIR
MODEL
CTX_SIZE
GPU_LAYERS
TEMP
TOP_P
REPEAT_PENALTY
EXTRA_ARGS
```

## temp 用途

`temp/` 為臨時地。置：

```text
debug logs
verify output
one-off test scripts
scratch files
```

`temp/` 不入 Git。

若某測試腳本變常用，移至：

```text
scripts/
```

或另建：

```text
tests/
```

## ignore 原則

`.gitignore` 應含：

```gitignore
# Local machine config
configs/llama-config.local.cmd

# User-provided model files
models/
*.gguf
*.safetensors
*.bin

# User-provided llama.cpp release artifacts
vendor/llama.cpp/archives/
vendor/llama.cpp/extracted/

# Runtime / debug / temporary workspace
logs/
temp/
*.log
*.tmp
*.bak
*.bad
*.new

# Windows temporary files
Thumbs.db
Desktop.ini
```

## 驗證 ignore

```powershell
git check-ignore -v `
  configs\llama-config.local.cmd `
  models\qwen2.5-3b-instruct-q4_k_m.gguf `
  vendor\llama.cpp\archives\llama-b9672-bin-win-vulkan-x64.zip `
  vendor\llama.cpp\extracted\llama-b9672-bin-win-vulkan-x64\llama-cli.exe `
  temp\verify-fixes.txt
```

以上皆應命中 `.gitignore`。

## 初始化 Git

```powershell
git init

git add .gitignore README.md bootstrap-repo-v2.ps1 `
  configs\llama-config.example.cmd `
  scripts\llama-chat.cmd `
  scripts\llama-configure.cmd `
  docs\usage.md `
  docs\troubleshooting.md

git status --short --ignored
```

確認 artifact 皆 `!!` ignored 後，再 commit：

```powershell
git commit -m "Initial llama.cpp local launcher scaffold"
```

## 注意

公司資安軟體跳警時，勿關閉、勿繞過、勿改名 exe。  
記錄 detection name、path、SHA256、command、截圖，交 IT / 資安判斷。
