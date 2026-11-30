# Common utility functions for dotfiles installers
#
# Usage: . common.ps1 -Arguments $args
#
# Policy (same as common.sh):
#   - Do nothing if the target is already in the desired state
#   - Back up existing files, links and directories. Never overwrite existing backups
#   - Never delete anything
#   - With --dry-run (or DOTFILES_DRY_RUN=1), only show what would change

param([string[]]$Arguments)

$script:DryRun = ($env:DOTFILES_DRY_RUN -eq "1") -or ($Arguments -contains "--dry-run") -or ($Arguments -contains "-n")

# Record one (planned) change. The root install.ps1 defines $DotfilesChangeLog and counts them.
function Add-Change {
    param([string]$Change)

    if ($null -ne $DotfilesChangeLog) {
        $DotfilesChangeLog.Add($Change)
    }
}

# True if something exists at the path itself. Unlike Test-Path, also true for broken links.
function Test-Existing {
    param([string]$Path)

    try {
        [System.IO.File]::GetAttributes($Path) | Out-Null
        return $true
    } catch [System.IO.FileNotFoundException], [System.IO.DirectoryNotFoundException] {
        return $false
    }
}

# True if Target is a symbolic link to Source.
# Use Target because LinkTarget does not exist in Windows PowerShell 5.1, where Target is a collection.
function Test-LinkedTo {
    param(
        [string]$Source,
        [string]$Target
    )

    $Item = New-Object System.IO.FileInfo($Target)
    return ($Item.LinkType -eq "SymbolicLink") -and (@($Item.Target)[0] -eq $Source)
}

# The backup is <path>.bak, then <path>.bak.<timestamp>, then <path>.bak.<timestamp>.<n>.
function Get-BackupPath {
    param([string]$Path)

    $Candidate = "${Path}.bak"
    if (Test-Existing $Candidate) {
        $Base = "${Path}.bak.$(Get-Date -Format 'yyyyMMddHHmmss')"
        $Candidate = $Base
        $N = 1
        while (Test-Existing $Candidate) {
            $Candidate = "${Base}.${N}"
            $N++
        }
    }
    return $Candidate
}

# Move the existing path to its backup without deleting anything
function Backup-Existing {
    param(
        [string]$Path,
        [string]$Label
    )

    $Backup = Get-BackupPath $Path
    if ($script:DryRun) {
        Write-Output "[$Label] (dry-run) back up $Path -> $Backup"
        return
    }

    # Move() moves a link itself and fails if the destination exists
    if ([System.IO.File]::GetAttributes($Path).HasFlag([System.IO.FileAttributes]::Directory)) {
        [System.IO.Directory]::Move($Path, $Backup)
    } else {
        [System.IO.File]::Move($Path, $Backup)
    }
    Write-Output "[$Label] Backed up $Path -> $Backup"
}

# Install-SymbolicLink -Source <path> -Target <path> -Label <string>
#   Creates a symbolic link from Target -> Source.
#   Does nothing if Target already points to Source.
#   Anything else at Target (file, directory, link to elsewhere, broken link) is backed up first.
function Install-SymbolicLink {
    param(
        [string]$Source,
        [string]$Target,
        [string]$Label
    )

    if (Test-LinkedTo -Source $Source -Target $Target) {
        Write-Output "[$Label] OK $Target"
        return
    }

    if (-not (Test-Path -LiteralPath $Source)) {
        throw "[$Label] Source not found: $Source"
    }

    if (Test-Existing $Target) {
        Backup-Existing -Path $Target -Label $Label
    }

    Add-Change "link $Target"
    if ($script:DryRun) {
        Write-Output "[$Label] (dry-run) link $Target -> $Source"
        return
    }

    New-Item -ItemType Directory -Path (Split-Path -Parent $Target) -Force | Out-Null
    New-Item -ItemType SymbolicLink -Path $Target -Target $Source | Out-Null
    Write-Output "[$Label] Linked $Target -> $Source"
}
