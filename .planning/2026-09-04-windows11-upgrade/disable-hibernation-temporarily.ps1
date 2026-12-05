$ErrorActionPreference = 'Stop'
$logPath = 'D:\Windows11-upgrade-20260904\disable-hibernation-temporarily.log'
Start-Transcript -LiteralPath $logPath -Append | Out-Null

& powercfg.exe /hibernate off
if ($LASTEXITCODE -ne 0) {
    throw "powercfg failed with exit code $LASTEXITCODE"
}

[pscustomobject]@{
    HiberfilPresent = Test-Path -LiteralPath 'C:\hiberfil.sys'
    CFreeGB = [math]::Round((Get-PSDrive C).Free / 1GB, 2)
} | ConvertTo-Json

Stop-Transcript | Out-Null
