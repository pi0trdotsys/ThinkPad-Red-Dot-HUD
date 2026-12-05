# Top 7 procesów wg pamięci (grupowane po nazwie). Wołany przez skin Rainmeter RedTeam\Top co 10 s.
Get-Process |
  Group-Object ProcessName |
  ForEach-Object { New-Object PSObject -Property @{ N = $_.Name; M = ($_.Group | Measure-Object WorkingSet64 -Sum).Sum } } |
  Sort-Object M -Descending |
  Select-Object -First 7 |
  ForEach-Object { '{0,-26} {1,7:F0} MB' -f $_.N, ($_.M / 1MB) }
