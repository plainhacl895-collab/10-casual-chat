$ErrorActionPreference = 'Continue'
$logPath = 'D:\Windows11-upgrade-20260904\windows11-image-info.log'
$imagePath = 'D:\Windows11-upgrade-20260904\media\sources\install.esd'
Start-Transcript -LiteralPath $logPath -Append | Out-Null
& dism.exe /English /Get-WimInfo "/WimFile:$imagePath"
$exitCode = $LASTEXITCODE
Stop-Transcript | Out-Null
exit $exitCode
