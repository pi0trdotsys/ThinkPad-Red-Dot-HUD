# Generuje tapete RedTeam (HUD) w dowolnej rozdzielczosci. Uzycie: make-wallpaper.ps1 -Width 1920 -Height 1080 -Out plik.png
# Wszystkie wymiary skaluja sie z wysokoscia obrazu (wzorzec: 1080 px). Zgodne z Windows PowerShell 5.1.
param([int]$Width = 1920, [int]$Height = 1080, [string]$Out = 'C:\Users\piotr\RedTeam\wallpaper.png')
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$u = $Height / 1080.0
function U([double]$v) { [float]($v * $u) }

$bmp = New-Object System.Drawing.Bitmap $Width, $Height, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.Clear([System.Drawing.Color]::FromArgb(7, 4, 6))

# delikatna czerwona poswiata troche na prawo od srodka
$cx = $Width * 0.547; $cy = $Height * 0.48; $rx = $Width * 0.32; $ry = $Height * 0.5
$gp = New-Object System.Drawing.Drawing2D.GraphicsPath
$gp.AddEllipse([float]($cx - $rx), [float]($cy - $ry), [float](2 * $rx), [float](2 * $ry))
$glow = New-Object System.Drawing.Drawing2D.PathGradientBrush $gp
$glow.CenterPoint = New-Object System.Drawing.PointF ([float]$cx), ([float]$cy)
$glow.CenterColor = [System.Drawing.Color]::FromArgb(255, 22, 10, 13)
$glow.SurroundColors = @([System.Drawing.Color]::FromArgb(0, 7, 4, 6))
$g.FillEllipse($glow, [float]($cx - $rx), [float]($cy - $ry), [float](2 * $rx), [float](2 * $ry))

# siatka kropek
$dot = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(28, 120, 20, 18))
$pitch = [math]::Max(8, [int](24 * $u))
for ($y = $pitch; $y -lt $Height; $y += $pitch) { for ($x = $pitch; $x -lt $Width; $x += $pitch) { $g.FillRectangle($dot, $x, $y, 1, 1) } }

# linie skanowania + winieta (pod ramka HUD, zeby jej nie przyciemniac)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::None
$scan = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(26, 0, 0, 0)), 1
$step = [math]::Max(2, [int](3 * $u))
for ($y = 0; $y -lt $Height; $y += $step) { $g.DrawLine($scan, 0, $y, $Width, $y) }
$vp = New-Object System.Drawing.Drawing2D.GraphicsPath
$vp.AddEllipse([float](-$Width * 0.25), [float](-$Height * 0.35), [float]($Width * 1.5), [float]($Height * 1.7))
$vg = New-Object System.Drawing.Drawing2D.PathGradientBrush $vp
$vg.CenterColor = [System.Drawing.Color]::FromArgb(0, 0, 0, 0)
$vg.SurroundColors = @([System.Drawing.Color]::FromArgb(170, 0, 0, 0))
$g.FillRectangle($vg, 0, 0, $Width, $Height)

# ramka HUD: cienka linia + narozniki
$inset = [int](14 * $u); $arm = [int](48 * $u); $th = [math]::Max(2, [int](3 * $u))
$line = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(255, 100, 18, 15)), 1
$g.DrawRectangle($line, $inset, $inset, $Width - 2 * $inset, $Height - 2 * $inset)
$br = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 215, 34, 24))
foreach ($c in 0, 1, 2, 3) {
  $right = ($c % 2 -eq 1); $bottom = ($c -ge 2)
  $x0 = if ($right) { $Width - $inset - $arm } else { $inset }
  $y0 = if ($bottom) { $Height - $inset - $th } else { $inset }
  $g.FillRectangle($br, $x0, $y0, $arm, $th)                                        # ramie poziome
  $vx = if ($right) { $Width - $inset - $th } else { $inset }
  $vy = if ($bottom) { $Height - $inset - $arm } else { $inset }
  $g.FillRectangle($br, $vx, $vy, $th, $arm)                                        # ramie pionowe
}

# znaczniki skali przy lewej krawedzi
$tick = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(70, 226, 35, 26)), 1
$ts = [math]::Max(14, [int](30 * $u)); $k = 0
for ($y = [int](90 * $u); $y -lt $Height - [int](90 * $u); $y += $ts) {
  $len = if ($k % 5 -eq 0) { [int](14 * $u) } else { [int](7 * $u) }
  $g.DrawLine($tick, [int](20 * $u), $y, [int](20 * $u) + $len, $y); $k++
}

# podpisy HUD (czcionka z pliku, jesli jest; inaczej Consolas)
$fontFile = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts\JetBrainsMonoNerdFontMono-Regular.ttf'
$px = [single][math]::Max(10, 18 * $u)
if (Test-Path $fontFile) {
  $pfc = New-Object System.Drawing.Text.PrivateFontCollection; $pfc.AddFontFile($fontFile)
  $font = New-Object System.Drawing.Font $pfc.Families[0], $px, ([System.Drawing.FontStyle]::Regular), ([System.Drawing.GraphicsUnit]::Pixel)
} else { $font = New-Object System.Drawing.Font 'Consolas', $px, ([System.Drawing.FontStyle]::Regular), ([System.Drawing.GraphicsUnit]::Pixel) }
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$tb = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(200, 140, 22, 19))
$ty = [single]($Height - 130 * $u)
$g.DrawString('thinkpad  |  t14s gen1  |  wsl2.up', $font, $tb, [single](70 * $u), $ty)
$right = 'tty1  |  red team  |  sys.ok'
$sz = $g.MeasureString($right, $font)
$g.DrawString($right, $font, $tb, [single]($Width - 70 * $u - $sz.Width + 6), $ty)

$g.Dispose()
New-Item -ItemType Directory -Force -Path (Split-Path $Out) | Out-Null
$bmp.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
"OK $Width x $Height -> $Out"
