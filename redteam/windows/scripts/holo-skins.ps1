# Warstwa holo na skinach Top/Fetch/Sys: dziala na zainstalowanych plikach, zaraz po scale-skins.ps1. skin-base zostaje bez zmian.
# Kolory: ciemna czerwien -> czerwien -> goraca biel; bursztyn tylko dla alarmow.
$ErrorActionPreference = 'Stop'
$skins = 'C:\Users\piotr\OneDrive\Dokumenty\Rainmeter\Skins\RedTeam'
foreach ($n in 'Top', 'Fetch', 'Sys') {
  $f = "$skins\$n\$n.ini"; $t = [IO.File]::ReadAllText($f, [Text.Encoding]::Unicode)
  if ($t.Contains('[HoloCorners]')) { continue }
  # bateria: pelna = najjasniejsza (odwrotnie niz zajetosc)
  $t = [regex]::Replace($t, '(?m)^Shape\d*=.*\[mBat\].*$', { param($m) $m.Value.Replace('Fill Color #Red#', 'Fill Color 176,27,22').Replace('Fill Color #Amber#', 'Fill Color 255,42,31').Replace('Fill Color #Green#', 'Fill Color 255,176,150') })
  # paski (trzy strefy) i wykresy
  $t = $t.Replace('Fill Color #Red#', 'Fill Color 255,176,150').Replace('Fill Color #Amber#', 'Fill Color 255,42,31').Replace('Fill Color #Cyan#', 'Fill Color 176,27,22').Replace('Fill Color #Green#', 'Fill Color 176,27,22')
  $t = $t.Replace('0,229,255"', '255,205,190"')
  # zmienne palety
  $t = $t -replace '(?m)^Cyan=.*?(\r?)$', 'Cyan=255,205,190$1' -replace '(?m)^Amber=.*?(\r?)$', 'Amber=255,140,112$1' -replace '(?m)^Green=.*?(\r?)$', 'Green=255,84,58$1' -replace '(?m)^Dim=.*?(\r?)$', 'Dim=165,28,24$1' -replace '(?m)^Bone=.*?(\r?)$', 'Bone=255,225,215$1' -replace '(?m)^Red=.*?(\r?)$', 'Red=255,42,31$1'
  # szklo zamiast czerni
  $t = $t.Replace('Fill Color 10,7,8,228', 'Fill Color 14,4,6,176').Replace('Fill Color 38,10,12,255', 'Fill Color 92,12,12,150').Replace('Fill Color 24,8,10 ', 'Fill Color 40,8,9,170 ').Replace('SolidColor=24,8,10,255', 'SolidColor=40,8,9,120').Replace('LineColor=60,14,16,255', 'LineColor=120,20,18,110')
  if ($n -eq 'Fetch') {     # probki kolorow -> rampa hologramu
    $i = $t.IndexOf('[MeterColors]'); $j = $t.IndexOf("`n[", $i + 5); $k = 0
    $seg = [regex]::Replace($t.Substring($i, $j - $i), 'Fill Color \d+,\d+,\d+', { param($m) $q = $script:k++; $v = ($q % 8) / 7.0; $b = [math]::Floor($q / 8) * 0.18; 'Fill Color {0},{1},{2}' -f [int][math]::Min(255, 70 + 200 * $v + 120 * $b), [int][math]::Min(255, 10 + 190 * [math]::Pow($v, 2.2) + 90 * $b), [int][math]::Min(255, 10 + 170 * [math]::Pow($v, 2.2) + 80 * $b) })
    $t = $t.Substring(0, $i) + $seg + $t.Substring($j)
  }
  # odchudzenie: Update 100 ms -> 1000 ms, podzielniki /10 (te same odstepy); pisanie pierwszej linii robi ActionTimer i potem milknie
  $hide = [regex]::Match($t, '(?m)^Hide1=(\d+)').Groups[1].Value
  $t = [regex]::Replace($t, '(?m)^((?:Default)?UpdateDivider)=(\d+)', { param($m) $m.Groups[1].Value + '=' + [math]::Max(1, [int][math]::Floor([int]$m.Groups[2].Value / 10)) })
  $t = $t -replace '(?m)^Update=100(\r?)$', "Update=1000`r`nOnRefreshAction=[!CommandMeasure mType `"Execute 1`"]`$1"
  $steps = ([int]$hide - 1)..0      # gotowe wartosci w krokach: ActionTimer czyta #zmienne# tylko przy odswiezeniu miary
  $act = "[mType]`r`nMeasure=Plugin`r`nPlugin=ActionTimer`r`nActionList1=" + (($steps | ForEach-Object { "S$_" }) -join ' | Wait 100 | ') + "`r`n" + (($steps | ForEach-Object { "S$_=[!SetVariable Hide1 $_][!UpdateMeter MeterPrompt1][!Redraw]" }) -join "`r`n") + "`r`n"
  $t = [regex]::Replace($t, '(?s)\[mType\]\r?\n.*?(?=\r?\n\[)', { param($m) $act })
  $a = 26; $w = 3
  $c = @('0,0,{0},{1}', '0,0,{1},{0}', '(#W#-{0}),0,{0},{1}', '(#W#-{1}),0,{1},{0}', '0,(#H#-{1}),{0},{1}', '0,(#H#-{0}),{1},{0}', '(#W#-{0}),(#H#-{1}),{0},{1}', '(#W#-{1}),(#H#-{0}),{1},{0}')
  $t = $t.TrimEnd() + "`r`n`r`n[HoloCorners]`r`nMeter=Shape`r`nX=0`r`nY=0`r`nUpdateDivider=-1`r`n"
  for ($q = 0; $q -lt 8; $q++) { $t += "Shape$(if ($q) { $q + 1 })=Rectangle " + ($c[$q] -f $a, $w) + " | Fill Color 255,42,31 | StrokeWidth 0`r`n" }
  # ramki, etykiety i inne metry bez danych rysuja sie raz: nie licz ich od nowa co sekunde (!UpdateMeter dziala mimo to)
  $t = [regex]::Replace($t, '(?ms)^\[[^\]\r\n]+\]\r?\n(?:(?!^\[).)*', { param($m) $x = $m.Value
      if ($x -match '(?m)^Meter=(String|Shape|Image)\r?$' -and $x -notmatch '(?m)^(MeasureName|UpdateDivider|DynamicVariables)\d*=' -and ($x -replace '^\[[^\]]+\]', '') -notmatch '\[m[A-Z]' -and $x -notmatch '#Hide1#') { $x -replace '(?m)^(Meter=\w+)(\r?)$', "`$1`r`nUpdateDivider=-1`$2" } else { $x } })
  [IO.File]::WriteAllText($f, $t, [Text.UnicodeEncoding]::new($false, $true))
  "${n}: holo"
}
