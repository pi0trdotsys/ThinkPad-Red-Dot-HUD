# Top 8 procesow wg pamieci (grupowane po nazwie). Wolany przez skin Rainmeter RedTeam\Top co 10 s.
# Zapisuje wynik do procs.txt (linie: nazwa;MB;procent_wzgledem_najwiekszego); skin czyta plik przez WebParser.
$top = Get-Process |
  Group-Object ProcessName |
  ForEach-Object { New-Object PSObject -Property @{ N = $_.Name; M = ($_.Group | Measure-Object WorkingSet64 -Sum).Sum } } |
  Sort-Object M -Descending |
  Select-Object -First 8
$max = [double]($top | Select-Object -First 1).M
$sb = New-Object System.Text.StringBuilder
foreach ($p in $top) {
  $n = ($p.N -replace '[^\w\.\- ]', '')
  if ($n.Length -gt 18) { $n = $n.Substring(0, 18) }
  $mb = [int][math]::Round($p.M / 1MB)
  $pct = [int][math]::Round($p.M / $max * 100)
  [void]$sb.Append("$n;$mb;$pct`n")
}
$file = Join-Path $PSScriptRoot 'procs.txt'
$tmp = "$file.tmp"
[IO.File]::WriteAllText($tmp, $sb.ToString(), [Text.UTF8Encoding]::new($false))
Move-Item -LiteralPath $tmp -Destination $file -Force
