$ErrorActionPreference = 'Stop'
$source = 'D:\Windows11-upgrade-20260904\media\sources\install.esd'
$destination = 'D:\Windows11-upgrade-20260904\default-profile-diagnostic\windows11-pro-export.wim'
$dismPath = 'D:\Windows11-upgrade-20260904\media\sources\dism.exe'
$logPath = 'D:\Windows11-upgrade-20260904\export-win11-pro-image.log'

Start-Transcript -LiteralPath $logPath -Append | Out-Null
if (Test-Path -LiteralPath $destination) {
    throw "Destination already exists: $destination"
}

& $dismPath /Export-Image "/SourceImageFile:$source" /SourceIndex:4 "/DestinationImageFile:$destination" /Compress:max /CheckIntegrity
$exitCode = $LASTEXITCODE
if ($exitCode -ne 0) {
    throw "DISM export failed with exit code $exitCode"
}

[pscustomobject]@{
    Destination = $destination
    Bytes = (Get-Item -LiteralPath $destination).Length
    SHA256 = (Get-FileHash -LiteralPath $destination -Algorithm SHA256).Hash
} | ConvertTo-Json
Stop-Transcript | Out-Null
