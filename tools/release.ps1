<#
Builds the three programs, runs every test, and copies the programs to dist\.

    .\tools\release.ps1

dist\ is the folder that is committed for people who want to run Ube
InstallMaster without building it. Nothing is copied unless the build has no
errors and all tests pass, so dist\ never holds an untested build.
#>
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$bin = Join-Path $repo '.build\bin'
$dist = Join-Path $repo 'dist'

function Invoke-Step([string] $name, [string] $script) {
    Write-Output "== $name"
    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot $script)
    if ($LASTEXITCODE -ne 0) { throw "$name failed. dist\ was not changed." }
}

Invoke-Step 'Build' 'build.ps1'
Invoke-Step 'Interpreter tests' 'test.ps1'
Invoke-Step 'Packaged Setup test' 'test-package.ps1'

New-Item -ItemType Directory -Path $dist -Force | Out-Null
foreach ($program in 'UbeStudio.exe', 'UbeSetup.exe', 'UbeRunner.exe') {
    Copy-Item -LiteralPath (Join-Path $bin $program) -Destination (Join-Path $dist $program) -Force
    $hash = (Get-FileHash -LiteralPath (Join-Path $dist $program) -Algorithm SHA256).Hash
    Write-Output "$program  $hash"
}
Write-Output "Released to $dist"
