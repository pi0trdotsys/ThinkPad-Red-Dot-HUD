# Przelicza skiny Rainmeter (RedTeam\Fetch, RedTeam\Top) z wersji bazowej 1x na zadaną skalę.
# Potrzebne, bo Rainmeter.exe ma ustawioną flagę HIGHDPIAWARE (ostry tekst przy skalowaniu Windows 150%).
# Użycie: pwsh -File scale-skins.ps1 -Scale 1.5   (Scale 1 = bez skalowania)
param([double]$Scale = 1.5)
$ErrorActionPreference = 'Stop'
$inv  = [Globalization.CultureInfo]::InvariantCulture
$base = Join-Path $PSScriptRoot 'skin-base'
$skins = 'C:\Users\piotr\OneDrive\Dokumenty\Rainmeter\Skins\RedTeam'

function ScaleN([double]$v) { [string][math]::Round($v * $Scale) }
function Num([string]$t) { [double]::Parse($t, $inv) }

function Convert-Skin([string]$text) {
  $out = foreach ($line in ($text -split "`r?`n")) {
    if ($line -match '^(W|H)=(\d+)$') {
      $k = $Matches[1]; $v = Num $Matches[2]; "$k=$(ScaleN $v)"
    }
    elseif ($line -match '^LineWidth=(\d+(\.\d+)?)$') {
      $v = Num $Matches[1]; "LineWidth=$(($v * $Scale).ToString('0.##', $inv))"
    }
    elseif ($line -match '^FontSize=(\d+(\.\d+)?)$') {
      $v = Num $Matches[1]; "FontSize=$(ScaleN $v)"
    }
    elseif ($line -match '^(X|Y)=(-?\d+(\.\d+)?)(R?)$') {
      $k = $Matches[1]; $v = Num $Matches[2]; $r = $Matches[4]; "$k=$(ScaleN $v)$r"
    }
    elseif ($line -match '^(X|Y)=\(#W#-(\d+)\)$') {
      $k = $Matches[1]; $v = Num $Matches[2]; "$k=(#W#-$(ScaleN $v))"
    }
    elseif ($line -match '^(Shape\d*)=Rectangle ([^|]+)\|(.*)$') {
      $name = $Matches[1]; $argv = $Matches[2].Trim().Split(','); $rest = $Matches[3]
      $new = @()
      for ($i = 0; $i -lt $argv.Count; $i++) {
        $a = $argv[$i].Trim()
        if ($a -match '^\(.*\*([0-9.]+)\)$') {            # formuła typu ([m]*1.38)
          $kf = (Num $Matches[1]) * $Scale
          $a = $a -replace '\*[0-9.]+\)$', ('*' + $kf.ToString('0.###', $inv) + ')')
        }
        elseif ($a -match '^-?\d+(\.\d+)?$') {
          $v = Num $a
          if ($i -lt 2 -and $v -le 2) { $a = $a } else { $a = ScaleN $v }   # offsety 0/1 zostają
        }
        $new += $a
      }
      if ($argv[1].Trim() -eq '1' -and $new[3] -match '^\d+$') {
        $new[3] = [string]([int]$new[3] + 1)                # wypełnienie paska: +1 px
      }
      "$name=Rectangle $($new -join ',') |$rest"
    }
    else { $line }
  }
  $out -join "`r`n"
}

foreach ($n in 'Fetch', 'Top', 'Sys') {
  $src = [IO.File]::ReadAllText((Join-Path $base "$n.ini"), [Text.UTF8Encoding]::new($false))
  $res = if ($Scale -eq 1) { $src } else { Convert-Skin $src }
  $dir = Join-Path $skins $n
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  [IO.File]::WriteAllText((Join-Path $dir "$n.ini"), $res, [Text.UnicodeEncoding]::new($false, $true))   # UTF-16 LE z BOM
  "{0}: zapisano (skala {1})" -f $n, $Scale
}
