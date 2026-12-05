# Status WSL dla skinu Rainmeter Sys. Nie uruchamia dystrybucji: patrzy tylko na proces maszyny wirtualnej.
$p = Get-Process -Name vmmemWSL, vmmem -ErrorAction SilentlyContinue | Sort-Object WorkingSet64 -Descending | Select-Object -First 1
$docker = if (Get-Process -Name 'Docker Desktop' -ErrorAction SilentlyContinue) { 'docker: UP' } else { 'docker: off' }
if ($p) { 'UP   {0:N1} GB RAM   {1}' -f ($p.WorkingSet64 / 1GB), $docker } else { "DOWN   $docker" }
