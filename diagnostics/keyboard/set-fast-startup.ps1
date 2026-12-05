param([Parameter(Mandatory=$true)][string]$ResultPath)
$ErrorActionPreference = 'Stop'
$result = [ordered]@{ Time = (Get-Date).ToString('o'); Success = $false }
try {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    $result.Identity = $identity.Name
    $result.Admin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    $key = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power'
    $result.Before = Get-ItemPropertyValue -LiteralPath $key -Name HiberbootEnabled
    Set-ItemProperty -LiteralPath $key -Name HiberbootEnabled -Value 0
    $result.After = Get-ItemPropertyValue -LiteralPath $key -Name HiberbootEnabled
    $result.Success = ($result.After -eq 0)
} catch {
    $result.Error = $_.Exception.Message
    $result.ErrorId = $_.FullyQualifiedErrorId
}
$result | ConvertTo-Json | Set-Content -LiteralPath $ResultPath -Encoding UTF8
if (-not $result.Success) { exit 1 }
