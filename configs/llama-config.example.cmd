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
