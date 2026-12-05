param([string]$Out)
# Surowa, terminalowa tapeta: prawie czerń, siatka komórek terminala, skanlinie, cienka czerwona ramka.
# Treść "na żywo" rysuje skin Rainmeter (RedTeam\Fetch).
Add-Type -AssemblyName System.Drawing
$W=1920; $H=1080
$bmp = New-Object System.Drawing.Bitmap $W,$H
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode='AntiAlias'; $g.TextRenderingHint='AntiAliasGridFit'
function C($a,$r,$gr,$b){ [System.Drawing.Color]::FromArgb($a,$r,$gr,$b) }

# tło + winieta
$g.Clear((C 255 10 7 8))
$ell = New-Object System.Drawing.Drawing2D.GraphicsPath
$ell.AddEllipse(-$W*0.25,-$H*0.35,$W*1.5,$H*1.7)
$pg = New-Object System.Drawing.Drawing2D.PathGradientBrush $ell
$pg.CenterColor = C 255 20 10 12
$pg.SurroundColors = @((C 255 4 3 4))
$g.FillRectangle($pg,0,0,$W,$H)

# siatka komórek terminala (kropki co 24 px)
$dotBr = New-Object System.Drawing.SolidBrush (C 34 226 35 26)
for($y=24;$y -lt $H;$y+=24){ for($x=24;$x -lt $W;$x+=24){ $g.FillRectangle($dotBr,$x,$y,2,2) } }

# ramka
$frame = New-Object System.Drawing.Pen (C 120 226 35 26),1
$g.DrawRectangle($frame,14,14,$W-29,$H-29)
$corner = New-Object System.Drawing.Pen (C 230 226 35 26),3
$m=14; $L=48
foreach($pt in @(@($m,$m,1,1),@(($W-$m),$m,-1,1),@($m,($H-$m),1,-1),@(($W-$m),($H-$m),-1,-1))){
  $g.DrawLine($corner,$pt[0],$pt[1],$pt[0]+$L*$pt[2],$pt[1]); $g.DrawLine($corner,$pt[0],$pt[1],$pt[0],$pt[1]+$L*$pt[3])
}

# status w prawym dolnym rogu (nad paskiem zadań)
$f = New-Object System.Drawing.Font 'Consolas',14
$br = New-Object System.Drawing.SolidBrush (C 200 160 40 36)
$sep = [string][char]0x2502
$g.DrawString("tty1  $sep  red team  $sep  sys.ok",$f,$br,$W-370,$H-130)

# skanlinie CRT
$scan = New-Object System.Drawing.Pen (C 46 0 0 0),1
for($y=0;$y -lt $H;$y+=3){ $g.DrawLine($scan,0,$y,$W,$y) }

$g.Dispose()
New-Item -ItemType Directory -Force -Path (Split-Path $Out) | Out-Null
$bmp.Save($Out,[System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
"zapisano: $Out"
