param([int]$Size = 1024, [string]$Out = "$PSScriptRoot\avatar\redteam-avatar.png")
# Avatar "operator": -Size w pikselach. Uruchamiac w Windows PowerShell 5.1 (z pwsh przelacza sie samo).
if ($PSVersionTable.PSEdition -eq 'Core') { & "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File $PSCommandPath -Size $Size -Out $Out; exit $LASTEXITCODE }
$ErrorActionPreference = 'Stop'
Add-Type -Path "$PSScriptRoot\holo\HoloWall.cs" -ReferencedAssemblies System.Drawing
New-Item -ItemType Directory -Force (Split-Path $Out) | Out-Null
[HoloWall]::Avatar($Size, $Out); "OK $Out"
