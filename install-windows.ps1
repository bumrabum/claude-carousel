# Copies the built app to its permanent place and starts it.
# Run from the project folder, in a normal PowerShell (not from inside the Claude app's sandbox).
$ErrorActionPreference = 'Stop'
$exe = Join-Path $PSScriptRoot 'src-tauri\target\release\claude-carousel.exe'
$dir = Join-Path $env:LOCALAPPDATA 'Programs\ClaudeCarousel'
Get-Process ClaudeCarousel -ErrorAction SilentlyContinue | Stop-Process
Start-Sleep -Seconds 1
New-Item -ItemType Directory -Force $dir | Out-Null
Copy-Item $exe (Join-Path $dir 'ClaudeCarousel.exe') -Force
Start-Process (Join-Path $dir 'ClaudeCarousel.exe')
Start-Sleep -Seconds 4
Get-Process ClaudeCarousel | Select-Object Id, Path
Get-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Run |
    Select-Object * -ExcludeProperty PS* | Format-List
