# Shared by build.ps1 and export.ps1: where things are, and which folders
# under src make up each program.

$repo = Split-Path -Parent $PSScriptRoot

# The folders under src that make up each program.
$sourceFolders = @{
    Runner = @('Engine', 'Runner')
    Setup  = @('Engine', 'Dialogs', 'Setup')
    Studio = @('Engine', 'Dialogs', 'Studio')
}

# The twinBASIC project of a program. It is generated from the source
# folders by build.ps1 and can be opened in the twinBASIC IDE.
function Get-ProjectFile([string] $name) {
    Join-Path $repo "src\$name.twinproj"
}

# Records the state of a project file that agrees with the source folders.
# build.ps1 compares against it to notice changes made in the IDE.
function Get-StampFile([string] $name) {
    Join-Path $repo ".build\stage\$name.stamp"
}

function Get-ProjectStamp([string] $name) {
    $file = Get-Item -LiteralPath (Get-ProjectFile $name)
    "$($file.Length) $($file.LastWriteTimeUtc.Ticks)"
}

function Save-ProjectStamp([string] $name) {
    $stamp = Get-StampFile $name
    New-Item -ItemType Directory -Path (Split-Path -Parent $stamp) -Force | Out-Null
    Set-Content -LiteralPath $stamp -Value (Get-ProjectStamp $name) -Encoding ASCII
}

# True when the project file was changed since build.ps1 or export.ps1 last
# brought it in step with the source folders.
function Test-ProjectChangedInIde([string] $name) {
    $stamp = Get-StampFile $name
    if (!(Test-Path -LiteralPath (Get-ProjectFile $name)) -or !(Test-Path -LiteralPath $stamp)) { return $false }
    (Get-Content -LiteralPath $stamp -TotalCount 1).Trim() -ne (Get-ProjectStamp $name)
}
