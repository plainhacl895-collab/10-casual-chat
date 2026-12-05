$ErrorActionPreference = 'Continue'
$logPath = 'D:\Windows11-upgrade-20260904\readonly-system-health-checks.log'
$resultPath = 'D:\Windows11-upgrade-20260904\readonly-system-health-checks-results.json'
Start-Transcript -LiteralPath $logPath -Append | Out-Null

$results = @()

Write-Host 'Running DISM CheckHealth...'
& dism.exe /Online /Cleanup-Image /CheckHealth
$results += [pscustomobject]@{ Check = 'DISM CheckHealth'; ExitCode = $LASTEXITCODE }

Write-Host 'Running DISM ScanHealth...'
& dism.exe /Online /Cleanup-Image /ScanHealth
$results += [pscustomobject]@{ Check = 'DISM ScanHealth'; ExitCode = $LASTEXITCODE }

Write-Host 'Running SFC VerifyOnly...'
& sfc.exe /verifyonly
$results += [pscustomobject]@{ Check = 'SFC VerifyOnly'; ExitCode = $LASTEXITCODE }

Write-Host 'Running CHKDSK online scan...'
& chkdsk.exe C: /scan
$results += [pscustomobject]@{ Check = 'CHKDSK C scan'; ExitCode = $LASTEXITCODE }

$results | ConvertTo-Json | Set-Content -LiteralPath $resultPath -Encoding UTF8
$results | Format-Table -AutoSize
Stop-Transcript | Out-Null
