# RedTeam - profil PowerShella (Windows PowerShell 5.1 i pwsh 7), odpowiednik ~/.zshrc z Debiana.
# Paleta: #E2231A (TrackPoint red)  #FF2A1F (alarm)  #7A1210 (ramki)  #D9D9D9 (tekst)  #FFB000 (ostrzezenia)
# Wczytywany z profili przez blok "redteam". Wylaczenie powitania: $env:RT_NO_FETCH = 1

# tylko interaktywna konsola (nie -Command / -File / -NonInteractive)
if ($Host.Name -ne 'ConsoleHost') { return }
$rtArgs = [Environment]::GetCommandLineArgs()
if ($rtArgs | Where-Object { $_ -match '^-(c|command|f|file|noni|noninteractive|encodedcommand|e|ec)$' }) { return }

try { [Console]::OutputEncoding = [Text.Encoding]::UTF8; $global:OutputEncoding = [Console]::OutputEncoding } catch {}
$global:RtDir = Join-Path $env:LOCALAPPDATA 'RedTeam'
$e = [char]27

# --- fzf (czerwony, jak w zsh) ------------------------------------------------
$env:FZF_DEFAULT_OPTS = '--height=40% --layout=reverse --border --color=bg+:#1a0a0a,fg:#d9d9d9,fg+:#ffffff,hl:#e2231a,hl+:#ff2a1f --color=pointer:#e2231a,prompt:#e2231a,info:#7a1210,border:#7a1210,marker:#ffb000,spinner:#e2231a'

# --- bat i fd (jak w Debianie): fd jako zrodlo plikow dla fzf, bat z motywem terminala ---
if (Get-Command bat -ErrorAction SilentlyContinue) { $env:BAT_THEME = 'ansi' }
if (Get-Command fd -ErrorAction SilentlyContinue) { $env:FZF_DEFAULT_COMMAND = 'fd --type f --hidden --exclude .git'; $env:FZF_CTRL_T_COMMAND = $env:FZF_DEFAULT_COMMAND }

# --- aliasy (te same nazwy co w zsh) ------------------------------------------
Remove-Item Alias:gl -Force -ErrorAction SilentlyContinue   # gl = Get-Location, przeslania funkcje
function ..   { Set-Location .. }
function ...  { Set-Location ..\.. }
function ll   { Get-ChildItem -Force @args }
function gs   { git status -sb @args }
function gl   { git log --oneline --graph --decorate -20 @args }
function e    { explorer.exe . }
function which { param([Parameter(Mandatory)][string]$Name) Get-Command $Name -All | ForEach-Object { if ($_.Source) { $_.Source } else { $_.Definition } } }

# --- PSReadLine: historia, predykcja, kolory ----------------------------------
if (Get-Module PSReadLine) {
    try { Set-PSReadLineOption -HistoryNoDuplicates -HistorySearchCursorMovesToEnd -MaximumHistoryCount 50000 -BellStyle None } catch {}
    try { Set-PSReadLineOption -PredictionSource History -PredictionViewStyle InlineView } catch {}   # PSReadLine >= 2.1
    try { Set-PSReadLineKeyHandler -Key UpArrow   -Function HistorySearchBackward } catch {}
    try { Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward } catch {}
    $rl = @{
        Command = "$e[38;2;226;35;26m"; Keyword = "$e[38;2;255;42;31m"; Parameter = "$e[38;2;217;217;217m"
        String = "$e[38;2;255;176;0m"; Number = "$e[38;2;217;217;217m"; Variable = "$e[38;2;255;42;31m"
        Operator = "$e[38;2;107;107;107m"; Type = "$e[38;2;217;217;217m"; Member = "$e[38;2;217;217;217m"
        Comment = "$e[38;2;122;18;16m"; Error = "$e[38;2;255;42;31m"; Default = "$e[38;2;217;217;217m"
        InlinePrediction = "$e[38;2;122;18;16m"; Selection = "$e[48;2;58;18;16m"
    }
    foreach ($k in $rl.Keys) { try { Set-PSReadLineOption -Colors @{ $k = $rl[$k] } } catch {} }

    # Ctrl+R: historia przez fzf (jak w zsh)
    try {
        Set-PSReadLineKeyHandler -Key Ctrl+r -ScriptBlock {
            $hist = (Get-PSReadLineOption).HistorySavePath
            if (-not (Get-Command fzf -ErrorAction SilentlyContinue) -or -not (Test-Path -LiteralPath $hist)) {
                [Microsoft.PowerShell.PSConsoleReadLine]::ReverseSearchHistory(); return
            }
            $lines = [System.IO.File]::ReadAllLines($hist); [array]::Reverse($lines)
            $sel = $lines | Select-Object -Unique | fzf --no-sort --tiebreak=index --prompt='hist> '
            [Microsoft.PowerShell.PSConsoleReadLine]::RevertLine()
            if ($sel) { [Microsoft.PowerShell.PSConsoleReadLine]::Insert($sel) }
        }
    } catch {}
}

# --- naglowek statusu: IP | pub | ping | vpn (cache, odswiezany w tle) --------
# Wartosci trafiaja do zmiennych RT_*, a rysuje je pierwsza linia promptu starship (starship.toml).
$global:RtCache = Join-Path $global:RtDir 'qs-status'
$global:RtJob = $null

function global:Update-RtHeader {
    try {
        if (Test-Path -LiteralPath $global:RtCache) {
            $p = ([IO.File]::ReadAllText($global:RtCache)).Trim().Split('|')
            if ($p.Count -ge 4) { $env:RT_PRIV = $p[0]; $env:RT_PUB = $p[1]; $env:RT_PING = $p[2]; $env:RT_VPN = $p[3] }
        }
    } catch {}
}

function global:Start-RtRefresh {
    try {
        if ($global:RtJob -and -not $global:RtJob.Handle.IsCompleted) { return }
        if ($global:RtJob) { try { $global:RtJob.Ps.Dispose() } catch {}; $global:RtJob = $null }
        if (Test-Path -LiteralPath $global:RtCache) {
            if (((Get-Date) - (Get-Item -LiteralPath $global:RtCache).LastWriteTime).TotalSeconds -lt 30) { return }
        }
        $ps = [powershell]::Create()
        $null = $ps.AddScript({
            param($cache)
            $ProgressPreference = 'SilentlyContinue'
            $priv = 'n/a'; $pub = 'offline'; $pg = '-'; $vpn = 'off'
            try {
                $c = Get-NetIPConfiguration -ErrorAction Stop | Where-Object { $_.IPv4DefaultGateway -and $_.NetAdapter.Status -eq 'Up' } | Select-Object -First 1
                if ($c) { $priv = [string]$c.IPv4Address.IPAddress }
            } catch {}
            try { $pub = ([string](Invoke-RestMethod -Uri 'https://ifconfig.me/ip' -TimeoutSec 2)).Trim() } catch {}
            try {
                $r = (New-Object System.Net.NetworkInformation.Ping).Send('1.1.1.1', 1000)
                if ($r.Status -eq 'Success') { $pg = [string]$r.RoundtripTime }
            } catch {}
            try {
                $ts = Join-Path $env:ProgramFiles 'Tailscale\tailscale.exe'
                if (Test-Path $ts) { if (((& $ts status --json 2>$null) -join '') -match '"BackendState"\s*:\s*"Running"') { $vpn = 'TS' } }
            } catch {}
            $dir = Split-Path $cache
            if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
            [IO.File]::WriteAllText($cache, "$priv|$pub|$pg|$vpn")
        }).AddArgument($global:RtCache)
        $global:RtJob = [pscustomobject]@{ Ps = $ps; Handle = $ps.BeginInvoke() }
    } catch {}
}

# --- zoxide (z <fragment>, zi = interaktywnie) ---------------------------------
if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    try { Invoke-Expression (& { (zoxide init powershell | Out-String) }) } catch {}
}

# --- prompt: starship (linia 2) + naglowek (linia 1) ---------------------------
Update-RtHeader
Start-RtRefresh
if (Get-Command starship -ErrorAction SilentlyContinue) {
    if (-not $env:STARSHIP_CONFIG) {
        $cfg = Join-Path $HOME '.config\starship.toml'
        if (Test-Path $cfg) { $env:STARSHIP_CONFIG = $cfg }
    }
    try {
        Invoke-Expression (& starship init powershell --print-full-init | Out-String)
        $global:RtStarshipPrompt = (Get-Command prompt -CommandType Function).ScriptBlock
        function global:prompt {
            $out = & $global:RtStarshipPrompt        # pierwsza instrukcja: nie psuje $? ani kodu wyjscia
            Update-RtHeader                          # dla NASTEPNEGO promptu
            Start-RtRefresh
            $out
        }
    } catch {}
}

# --- powitanie: fastfetch w pierwszej powloce okna ------------------------------
if (-not $env:RT_NO_FETCH -and -not $env:RT_FETCHED -and $env:TERM_PROGRAM -ne 'vscode' -and (Get-Command fastfetch -ErrorAction SilentlyContinue)) {
    $env:RT_FETCHED = '1'
    fastfetch
}
