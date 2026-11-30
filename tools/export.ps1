<#
Writes changes made in the twinBASIC IDE back to the source files.

    .\tools\export.ps1 -Project Studio

Use it after saving src\<Program>.twinproj in the IDE. It unpacks the project
and copies its source folders over src\<folder>, and its settings and
resources over projects\<Program>.

src\Engine and src\Dialogs are shared between programs. Exporting one program
updates the shared folders too; rebuild afterwards so the other projects pick
the changes up. If two projects were changed in the IDE, export one, rebuild
the other with -Force only if you are sure its changes are not needed.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidateSet('Runner', 'Setup', 'Studio')]
    [string] $Project,
    [string] $TwinBasicRoot = 'C:\Users\Ubehage\Downloads\twinBASIC_IDE_BETA_1046'
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'projects.ps1')

$packer = Join-Path $TwinBasicRoot 'bin\twinBASIC_win32.exe'
$projectFile = Get-ProjectFile $Project
foreach ($required in @($packer, $projectFile)) {
    if (!(Test-Path -LiteralPath $required -PathType Leaf)) { throw "Missing $required." }
}

$unpacked = Join-Path $repo ".build\export\$Project"
if (Test-Path -LiteralPath $unpacked) { Remove-Item -LiteralPath $unpacked -Recurse -Force }
New-Item -ItemType Directory -Path $unpacked -Force | Out-Null
$log = & $packer export $projectFile $unpacked --overwrite 2>&1 | Out-String

# Refuse to touch src unless every expected folder came out of the project.
foreach ($folder in $sourceFolders[$Project]) {
    if (!(Test-Path -LiteralPath (Join-Path $unpacked "Sources\$folder") -PathType Container)) {
        Write-Output $log
        throw "The exported project has no Sources\$folder folder. Nothing was changed."
    }
}
if (!(Test-Path -LiteralPath (Join-Path $unpacked 'Settings') -PathType Leaf)) {
    Write-Output $log
    throw 'The exported project has no Settings file. Nothing was changed.'
}

# Replace each source folder with the project's copy, so files deleted or
# renamed in the IDE disappear from src as well.
foreach ($folder in $sourceFolders[$Project]) {
    $target = Join-Path $repo "src\$folder"
    Remove-Item -LiteralPath $target -Recurse -Force
    Copy-Item -LiteralPath (Join-Path $unpacked "Sources\$folder") -Destination $target -Recurse
    Write-Output "updated src\$folder"
}

$settingsTarget = Join-Path $repo "projects\$Project"
Copy-Item -LiteralPath (Join-Path $unpacked 'Settings') -Destination (Join-Path $settingsTarget 'Settings') -Force
$resources = Join-Path $unpacked 'Resources'
if (Test-Path -LiteralPath $resources -PathType Container) {
    $resourcesTarget = Join-Path $settingsTarget 'Resources'
    if (Test-Path -LiteralPath $resourcesTarget) { Remove-Item -LiteralPath $resourcesTarget -Recurse -Force }
    Copy-Item -LiteralPath $resources -Destination $resourcesTarget -Recurse
}
Write-Output "updated projects\$Project"

Save-ProjectStamp $Project
Remove-Item -LiteralPath $unpacked -Recurse -Force
Write-Output "src\$Project.twinproj and the source files agree. Review the changes, then run tools\build.ps1."
