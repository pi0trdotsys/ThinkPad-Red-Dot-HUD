# Generuje tapete holograficzna. Uzycie: make-wallpaper-holo.ps1 -Width 3440 -Height 1440 -Out plik.png [-Layout wide|center]
# Bez -Layout: "wide" dla ekranow >= 2:1 (hologram po lewej, projektor pod skin Core po prawej), inaczej "center".
param([int]$Width = 1920, [int]$Height = 1080, [string]$Out = "$PSScriptRoot\wallpapers\holo-1920x1080.png", [string]$Layout = '', [string]$Slot = '')   # Slot: x,y,szer,wys obszaru dashboardow w pikselach
$ErrorActionPreference = 'Stop'
if ($PSVersionTable.PSEdition -eq 'Core') {   # GDI+ i kompilacja C# w Windows PowerShell 5.1
  $a = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $PSCommandPath, '-Width', $Width, '-Height', $Height, '-Out', $Out)
  if ($Layout) { $a += '-Layout', $Layout }; if ($Slot) { $a += '-Slot', $Slot }
  & "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe" @a; exit $LASTEXITCODE
}
if (-not $Layout) { $Layout = if ($Width / $Height -ge 2) { 'wide' } elseif ($Slot) { 'desk' } else { 'center' } }
Add-Type -Path "$PSScriptRoot\holo\HoloWall.cs" -ReferencedAssemblies System.Drawing
New-Item -ItemType Directory -Force (Split-Path $Out) | Out-Null
[HoloWall]::Render($Width, $Height, $Layout, $Out, "$env:LOCALAPPDATA\Microsoft\Windows\Fonts\JetBrainsMonoNerdFontMono-Regular.ttf", $(if ($Slot) { [float[]]($Slot.Split(',')) } else { $null }))
"OK $Width x $Height ($Layout) -> $Out"
