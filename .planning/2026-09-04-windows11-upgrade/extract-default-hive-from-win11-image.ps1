$ErrorActionPreference = 'Stop'
$imagePath = 'D:\Windows11-upgrade-20260904\default-profile-diagnostic\windows11-pro-export.wim'
$mountPath = 'D:\Windows11-upgrade-20260904\win11-image-readonly-mount'
$destination = 'D:\Windows11-upgrade-20260904\default-profile-diagnostic\NTUSER.DAT.win11-clean'
$logPath = 'D:\Windows11-upgrade-20260904\extract-default-hive-from-win11-image.log'
$dismPath = 'D:\Windows11-upgrade-20260904\media\sources\dism.exe'

Start-Transcript -LiteralPath $logPath -Append | Out-Null

if (Test-Path -LiteralPath $mountPath) {
    throw "Mount path already exists: $mountPath"
}
if (Test-Path -LiteralPath $destination) {
    throw "Destination already exists: $destination"
}

New-Item -ItemType Directory -Path $mountPath | Out-Null
$mounted = $false
try {
    & $dismPath /Mount-Image "/ImageFile:$imagePath" /Index:1 "/MountDir:$mountPath" /ReadOnly
    if ($LASTEXITCODE -ne 0) { throw "DISM mount failed with exit code $LASTEXITCODE" }
    $mounted = $true

    $source = Join-Path $mountPath 'Users\Default\NTUSER.DAT'
    if (-not (Test-Path -LiteralPath $source)) { throw "Default hive not found in mounted image: $source" }
    Copy-Item -LiteralPath $source -Destination $destination

    [pscustomobject]@{
        Source = $source
        Destination = $destination
        Bytes = (Get-Item -LiteralPath $destination).Length
        SHA256 = (Get-FileHash -LiteralPath $destination -Algorithm SHA256).Hash
    } | ConvertTo-Json
}
finally {
    if ($mounted) {
        & $dismPath /Unmount-Image "/MountDir:$mountPath" /Discard
        if ($LASTEXITCODE -ne 0) { throw "DISM unmount failed with exit code $LASTEXITCODE" }
    }
    if (Test-Path -LiteralPath $mountPath) {
        Remove-Item -LiteralPath $mountPath -Force
    }
    Stop-Transcript | Out-Null
}
