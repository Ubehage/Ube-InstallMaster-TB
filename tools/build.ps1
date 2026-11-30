<#
Builds the Ube InstallMaster programs and reports real compiler diagnostics.

    .\tools\build.ps1                    build Runner, Setup and Studio
    .\tools\build.ps1 -Project Runner    build one program
    .\tools\build.ps1 -CheckOnly         compile and report diagnostics, no exe

The .twin and .tbform files under src are the source. For each program the
script stages its folders, packs them into src\<Program>.twinproj, and
compiles that with twinBASIC's tbbuild harness, which drives the IDE and reads
its diagnostics. Run tools\bootstrap.ps1 once to fetch the harness. Built
programs land in .build\bin.

src\<Program>.twinproj can be opened in the twinBASIC IDE to use the designer
and debugger. Changes saved there live only inside the .twinproj until
tools\export.ps1 writes them back to the source files. This script refuses to
regenerate a project that was changed in the IDE and not exported; -Force
regenerates it anyway and discards those changes.
#>
[CmdletBinding()]
param(
    [ValidateSet('All', 'Runner', 'Setup', 'Studio')]
    [string] $Project = 'All',
    [string] $TwinBasicRoot = 'C:\Users\Ubehage\Downloads\twinBASIC_IDE_BETA_1046',
    [switch] $CheckOnly,
    [switch] $Force
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'projects.ps1')

$tools = Join-Path $repo '.build\tools'
$node = Join-Path $tools 'node\node.exe'
$tbbuild = Join-Path $tools 'tbdocs\scripts\tbbuild.mjs'
$ide = Join-Path $TwinBasicRoot 'twinBASIC.exe'
$packer = Join-Path $TwinBasicRoot 'bin\twinBASIC_win32.exe'
$stageRoot = Join-Path $repo '.build\stage'
$bin = Join-Path $repo '.build\bin'

foreach ($required in @($node, $tbbuild, $ide, $packer)) {
    if (!(Test-Path -LiteralPath $required -PathType Leaf)) {
        throw "Missing $required. Run tools\bootstrap.ps1, or pass -TwinBasicRoot."
    }
}

$names = if ($Project -eq 'All') { @('Runner', 'Setup', 'Studio') } else { @($Project) }

# Check every project before touching any of them.
if (!$Force) {
    $changed = @($names | Where-Object { Test-ProjectChangedInIde $_ })
    if ($changed.Count -gt 0) {
        foreach ($name in $changed) {
            Write-Output "src\$name.twinproj was changed in the twinBASIC IDE. Run: tools\export.ps1 -Project $name"
        }
        Write-Output 'Nothing was built. Use -Force to discard the IDE changes instead.'
        exit 1
    }
}

$failed = @()

foreach ($name in $names) {
    $stage = Join-Path $stageRoot $name
    $projectFile = Get-ProjectFile $name
    if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force }
    if (Test-Path -LiteralPath $projectFile) { Remove-Item -LiteralPath $projectFile -Force }

    # Settings and resources come from projects\<name>; sources from src.
    Copy-Item -LiteralPath (Join-Path $repo "projects\$name") -Destination $stage -Recurse
    $sources = Join-Path $stage 'Sources'
    New-Item -ItemType Directory -Path $sources | Out-Null
    foreach ($folder in $sourceFolders[$name]) {
        Copy-Item -LiteralPath (Join-Path $repo "src\$folder") -Destination $sources -Recurse
    }

    $importLog = & $packer import $projectFile $stage 2>&1 | Out-String
    if (!(Test-Path -LiteralPath $projectFile -PathType Leaf)) {
        Write-Output $importLog
        throw "twinBASIC could not import $stage."
    }
    Save-ProjectStamp $name

    $arguments = @($tbbuild, $projectFile, '--ide', $ide, '--arch', 'win64', '--compile-timeout', '120')
    if (!$CheckOnly) { $arguments += @('--build', '--build-timeout', '180') }

    # The harness can share IDE instances through a broker service. It is not
    # needed for one build at a time.
    $env:TB_BROKER = 'off'
    $output = & $node @arguments 2>&1 | ForEach-Object { "$_" }
    $exitCode = $LASTEXITCODE

    Write-Output "== $name"
    $output | Where-Object { $_ -notmatch '^\s*$' } | Write-Output

    if ($exitCode -ne 0) {
        $failed += $name
        continue
    }
    if ($CheckOnly) { continue }

    $built = $output | Where-Object { $_ -match '^built: (.+)$' } | Select-Object -Last 1
    if (!$built) {
        Write-Output "No 'built:' line in the harness output for $name."
        $failed += $name
        continue
    }
    $artifact = ($built -replace '^built: ', '').Trim()
    New-Item -ItemType Directory -Path $bin -Force | Out-Null
    $target = Join-Path $bin "Ube$name.exe"
    Copy-Item -LiteralPath $artifact -Destination $target -Force
    Write-Output "-> $target"
}

if ($failed.Count -gt 0) {
    Write-Output "FAILED: $($failed -join ', ')"
    exit 1
}
exit 0
