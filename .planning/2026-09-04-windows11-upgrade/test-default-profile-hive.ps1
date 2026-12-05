$ErrorActionPreference = 'Stop'
$logPath = 'D:\Windows11-upgrade-20260904\test-default-profile-hive.log'
$mountName = 'HKU\CodexDefaultHiveCheck'
$hivePath = 'D:\Windows11-upgrade-20260904\default-profile-diagnostic\NTUSER.DAT.original-copy'

Start-Transcript -LiteralPath $logPath -Append | Out-Null

if (-not (Test-Path -LiteralPath $hivePath)) {
    throw "Hive does not exist: $hivePath"
}

if (Test-Path -LiteralPath 'Registry::HKEY_USERS\CodexDefaultHiveCheck') {
    throw "Diagnostic mount already exists: $mountName"
}

& reg.exe load $mountName $hivePath
$loadExitCode = $LASTEXITCODE
$queryExitCode = $null
$unloadExitCode = $null

if ($loadExitCode -eq 0) {
    & reg.exe query $mountName *> $null
    $queryExitCode = $LASTEXITCODE
    [gc]::Collect()
    [gc]::WaitForPendingFinalizers()
    & reg.exe unload $mountName
    $unloadExitCode = $LASTEXITCODE
}

[pscustomobject]@{
    HivePath = $hivePath
    LoadExitCode = $loadExitCode
    QueryExitCode = $queryExitCode
    UnloadExitCode = $unloadExitCode
} | ConvertTo-Json

Stop-Transcript | Out-Null
if ($loadExitCode -ne 0 -or $queryExitCode -ne 0 -or $unloadExitCode -ne 0) {
    exit 1
}
