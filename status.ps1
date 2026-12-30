$free = [int]((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory/1024)
$blockers = @()
if (Test-Path C:\dad\blockers.txt) { $blockers = @([System.IO.File]::ReadAllLines('C:\dad\blockers.txt') | Where-Object { $_.Trim() }) }
$jobs = @()
try {
  $raw = openclaw cron list --json | ConvertFrom-Json
  $jobs = @($raw.jobs | ForEach-Object {
    if ($_.schedule.kind -eq 'cron') { $sched = $_.schedule.expr }
    elseif ($_.schedule.everyMs) { $sched = 'every ' + [int]($_.schedule.everyMs/60000) + 'm' }
    else { $sched = $_.schedule.kind }
    [ordered]@{ name = $_.name; id = $_.id; schedule = $sched; enabled = $_.enabled }
  })
} catch { $jobs = @([ordered]@{ name = 'UNKNOWN - list failed'; id = $null; schedule = $null; enabled = $null }) }
[ordered]@{ generated = (Get-Date).ToString("s"); host = $env:COMPUTERNAME; freeMB = $free; blockers = $blockers; jobs = $jobs } | ConvertTo-Json -Depth 5 | Set-Content C:\dad\dad-space\status.json
