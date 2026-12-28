# Dane ze swiata dla zegara holo: prognoza na 14 dni (Open-Meteo, bez klucza), stan wlasnych repozytoriow i kalendarz kontrybucji (gh, tylko odczyt).
# Uruchamia go skin HoloClock po starcie, co 30 minut i po odzyskaniu sieci. Bez internetu zostaja poprzednie pliki.
# Miasto: hud-city.txt (nazwa;szerokosc;dlugosc). Do Open-Meteo ida tylko te wspolrzedne.
$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ci = [Globalization.CultureInfo]::InvariantCulture; $now = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
function Save([string]$name, [string[]]$lines) { $f = "$PSScriptRoot\$name"; [IO.File]::WriteAllText("$f.tmp", ($lines -join "`n") + "`n", (New-Object Text.UTF8Encoding($false))); Move-Item -LiteralPath "$f.tmp" -Destination $f -Force }
try {
  $n, $lat, $lon = ([IO.File]::ReadAllText("$PSScriptRoot\hud-city.txt")).Trim().Split(';')
  $w = (Invoke-RestMethod "https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&hourly=temperature_2m,precipitation_probability,weather_code&forecast_days=14&timeformat=unixtime" -TimeoutSec 15 -UserAgent 'hud').hourly
  $rows = for ($i = 0; $i -lt $w.time.Count; $i++) { [string]::Format($ci, '{0};{1};{2};{3}', $w.time[$i], $w.temperature_2m[$i], $w.precipitation_probability[$i], $w.weather_code[$i]) }
  if (@($rows).Count -ge 24) { Save 'net-weather.txt' (@("$now") + $rows) }
} catch { "pogoda: $($_.Exception.Message)" }
try {
  $q = 'query{viewer{contributionsCollection{contributionCalendar{totalContributions weeks{contributionDays{weekday contributionLevel}}}} repositories(first:20,ownerAffiliations:OWNER,isArchived:false,orderBy:{field:PUSHED_AT,direction:DESC}){nodes{name pullRequests(states:OPEN){totalCount} defaultBranchRef{target{... on Commit{statusCheckRollup{state}}}}}}}}'
  $ErrorActionPreference = 'Continue'; $j = & gh api graphql -f "query=$q" 2>$null; if ($LASTEXITCODE) { throw 'gh niedostepne' }; $ErrorActionPreference = 'Stop'
  $v = ($j | ConvertFrom-Json).data.viewer; $r = @($v.repositories.nodes); $prs = ($r | ForEach-Object { $_.pullRequests.totalCount } | Measure-Object -Sum).Sum
  $c = @($r | Where-Object { $_.defaultBranchRef.target.statusCheckRollup } | Select-Object -First 5); $bad = $c | Where-Object { $_.defaultBranchRef.target.statusCheckRollup.state -in 'FAILURE', 'ERROR' } | Select-Object -First 1; $run = $c | Where-Object { $_.defaultBranchRef.target.statusCheckRollup.state -in 'PENDING', 'EXPECTED' } | Select-Object -First 1
  Save 'net-git.txt' @("$now", "$([int]$prs);$(if ($bad) { "FAILED;$($bad.name)" } elseif ($run) { "RUNNING;$($run.name)" } elseif ($c.Count) { 'PASSING;' } else { 'NONE;' })")
  # kalendarz jako obrazek (4x wiekszy, skin go zmniejsza); nowa nazwa przy kazdej zmianie, zeby Rainmeter na pewno wczytal nowy
  $cal = $v.contributionsCollection.contributionCalendar; $weeks = @($cal.weeks); $lev = @{ NONE = '0'; FIRST_QUARTILE = '1'; SECOND_QUARTILE = '2'; THIRD_QUARTILE = '3'; FOURTH_QUARTILE = '4' }
  $key = ($weeks | ForEach-Object { $c = [char[]]'.......'; foreach ($d in $_.contributionDays) { $c[$d.weekday] = $lev[$d.contributionLevel] }; -join $c }) -join ''
  $old = "$PSScriptRoot\net-contrib.txt"; $prev = if (Test-Path $old) { [IO.File]::ReadAllLines($old) } else { @('', '') }
  if ($prev[1] -ne $key -or -not (Test-Path "$PSScriptRoot\$($prev[0].Split(';')[0])")) {
    Add-Type -AssemblyName System.Drawing; $p = 36; $s = 29; $b = New-Object Drawing.Bitmap ($weeks.Count * $p), (7 * $p); $g = [Drawing.Graphics]::FromImage($b)
    $col = @([Drawing.Color]::FromArgb(150, 74, 20, 24), [Drawing.Color]::FromArgb(255, 56, 104, 126), [Drawing.Color]::FromArgb(255, 72, 134, 158), [Drawing.Color]::FromArgb(255, 112, 184, 208), [Drawing.Color]::FromArgb(255, 188, 238, 252))
    for ($i = 0; $i -lt $key.Length; $i++) { if ($key[$i] -ne '.') { $br = New-Object Drawing.SolidBrush $col[[int][string]$key[$i]]; $g.FillRectangle($br, [int][math]::Floor($i / 7) * $p, ($i % 7) * $p, $s, $s); $br.Dispose() } }
    $g.Dispose(); $name = "contrib-$now.png"; $b.Save("$PSScriptRoot\$name", [Drawing.Imaging.ImageFormat]::Png); $b.Dispose()
    Save 'net-contrib.txt' @("$name;$($cal.totalContributions)", $key)
    Get-ChildItem "$PSScriptRoot\contrib-*.png" | Where-Object Name -match '^contrib-\d+\.png$' | Sort-Object Name -Descending | Select-Object -Skip 2 | Remove-Item
  }
} catch { "github: $($_.Exception.Message)" }