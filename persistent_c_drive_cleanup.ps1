$ErrorActionPreference = 'Stop'
$resultPath = 'D:\claude-projects\10-casual-chat\persistent-cleanup-result.json'
$before = (Get-PSDrive C).Free
$results = [System.Collections.Generic.List[object]]::new()

function Record([string]$Name, [bool]$Success, [string]$Detail) {
    $script:results.Add([pscustomobject]@{ Name=$Name; Success=$Success; Detail=$Detail })
}

try {
    New-Item -ItemType Directory -Path 'D:\Cache\Temp','D:\Cache\pip','D:\Cache\npm','D:\Cache\uv','D:\Cache\xdg' -Force | Out-Null
    [Environment]::SetEnvironmentVariable('TEMP', 'D:\Cache\Temp', 'User')
    [Environment]::SetEnvironmentVariable('TMP', 'D:\Cache\Temp', 'User')
    [Environment]::SetEnvironmentVariable('PIP_CACHE_DIR', 'D:\Cache\pip', 'User')
    [Environment]::SetEnvironmentVariable('npm_config_cache', 'D:\Cache\npm', 'User')
    [Environment]::SetEnvironmentVariable('UV_CACHE_DIR', 'D:\Cache\uv', 'User')
    [Environment]::SetEnvironmentVariable('XDG_CACHE_HOME', 'D:\Cache\xdg', 'User')
    Record 'Persistent user cache redirection' $true 'TEMP, TMP, pip, npm, uv and XDG caches now point to D:\Cache'
}
catch {
    Record 'Persistent user cache redirection' $false $_.Exception.Message
}

try {
    $process = Start-Process -FilePath 'dism.exe' -ArgumentList '/Online','/Cleanup-Image','/StartComponentCleanup','/NoRestart' -Wait -PassThru -WindowStyle Hidden
    Record 'Windows component cleanup' ($process.ExitCode -eq 0) "DISM exit code $($process.ExitCode)"
}
catch {
    Record 'Windows component cleanup' $false $_.Exception.Message
}

$after = (Get-PSDrive C).Free
[pscustomobject]@{
    IsAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    FreeBeforeGB = [math]::Round($before/1GB,2)
    FreeAfterGB = [math]::Round($after/1GB,2)
    FreedGB = [math]::Round(($after-$before)/1GB,2)
    Results = $results
} | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $resultPath -Encoding utf8
