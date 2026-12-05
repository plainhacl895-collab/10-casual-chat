$ErrorActionPreference = 'Stop'
$base = 'D:\claude-projects\10-casual-chat'
$resultPath = Join-Path $base 'component-store-verification.json'
$steps = [System.Collections.Generic.List[object]]::new()

function Run-Step {
    param([string]$Name, [string]$FilePath, [string[]]$Arguments, [string]$OutputName)
    $stdout = Join-Path $base ($OutputName + '.out.txt')
    $stderr = Join-Path $base ($OutputName + '.err.txt')
    Remove-Item -LiteralPath $stdout,$stderr -Force -ErrorAction SilentlyContinue
    $p = Start-Process -FilePath $FilePath -ArgumentList $Arguments -Wait -PassThru -WindowStyle Hidden -RedirectStandardOutput $stdout -RedirectStandardError $stderr
    $steps.Add([pscustomobject]@{
        Name = $Name
        ExitCode = $p.ExitCode
        Stdout = $stdout
        Stderr = $stderr
    })
}

Run-Step 'AnalyzeComponentStore' 'dism.exe' @('/Online','/Cleanup-Image','/AnalyzeComponentStore') 'dism-analyze-component-store'
Run-Step 'CheckHealth' 'dism.exe' @('/Online','/Cleanup-Image','/CheckHealth') 'dism-check-health'
Run-Step 'SFC VerifyOnly' 'sfc.exe' @('/verifyonly') 'sfc-verify-only'

[pscustomobject]@{
    IsAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    Steps = $steps
} | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $resultPath -Encoding utf8
