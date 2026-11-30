# Usage: powershell -ExecutionPolicy Bypass -File install.ps1 [--dry-run]
$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $ScriptDir "lib\common.ps1") -Arguments $args

Write-Output "=== dotfiles installer ==="
Write-Output "OS: Windows"
$AppArgs = @()
if ($script:DryRun) {
    Write-Output "Mode: dry-run (nothing will be changed)"
    $AppArgs = @("--dry-run")
}
Write-Output ""

# List of app directories with install scripts
$Apps = @("git", "vim", "vscode", "claude")

# Add-Change in lib\common.ps1 adds to this list
$DotfilesChangeLog = New-Object System.Collections.Generic.List[string]

foreach ($App in $Apps) {
    $Installer = Join-Path $ScriptDir "apps\$App\install.ps1"
    if (Test-Path $Installer) {
        Write-Output "--- $App ---"
        & $Installer @AppArgs
        Write-Output ""
    } else {
        Write-Output "--- $App --- (skipped: no install.ps1 found)"
    }
}

if ($script:DryRun) {
    Write-Output "=== Done (dry-run): $($DotfilesChangeLog.Count) change(s) planned ==="
} else {
    Write-Output "=== Done: $($DotfilesChangeLog.Count) change(s) ==="
}

