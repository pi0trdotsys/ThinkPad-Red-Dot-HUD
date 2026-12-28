# Obrotowy pierscien reaktora (Core i BootHolo) jako ksztalty wektorowe: ta sama geometria co core-rot.png w HoloCore.cs.
# Obracany obrazek (Rotator lub TransformationMatrix) kosztuje ok. 0,1-0,2 s procesora na klatke, wektor ulamek tego.
function Get-HoloRing([double]$X, [double]$Y, [double]$S, [string]$Rad, [string]$Color = '255,42,31') {   # srodek w px, skala, wyrazenie kata w radianach
  $ci = [Globalization.CultureInfo]::InvariantCulture; $script:ringK = 0; $r = 238 * $S
  $n = { param([double]$v) $v.ToString('0.###', $ci) }
  $pt = { param([double]$deg) $a = & $n ($deg * [math]::PI / 180); "($(& $n $X)+$(& $n $r)*Cos($a+$Rad)),($(& $n $Y)+$(& $n $r)*Sin($a+$Rad))" }
  $out = { param([string]$d) $script:ringK++; "Shape$(if ($script:ringK -gt 1) { $script:ringK })=$d" }
  '[Rot]'; 'Meter=Shape'; 'DynamicVariables=1'; 'X=0'; 'Y=0'
  $st = 0, 74, 128, 200, 262, 318; $sw = 58, 40, 60, 46, 44, 30
  for ($i = 0; $i -lt 6; $i++) {
    $w = $(if ($i % 2) { 2 } else { 5 }) * $S; $al = if ($i % 2) { 150 } else { 210 }; $arc = "Arc $(& $pt $st[$i]),$(& $pt ($st[$i] + $sw[$i])),$(& $n $r),$(& $n $r),0,0,0,0 | Fill Color 0,0,0,0"
    foreach ($k in 9, 5, 2.6) { & $out "$arc | StrokeWidth $(& $n ($w + $k * $w / 1.6)) | Stroke Color $Color,$([int][math]::Floor($al * 0.09))" }
    & $out "$arc | StrokeWidth $(& $n $w) | Stroke Color $Color,$al"
  }
  foreach ($d in 66, 186, 306) { $q = & $pt $d; & $out "Ellipse $q,$(& $n (8 * $S)) | Fill Color $Color,60 | StrokeWidth 0"; & $out "Ellipse $q,$(& $n (3 * $S)) | Fill Color 255,200,185 | StrokeWidth 0" }
  ''
}