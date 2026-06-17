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
