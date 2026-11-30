<#
End-to-end test of a packaged Setup.exe.

Builds tests\package\package.uis into a Setup.exe with the console runner,
runs it silently from another directory, and checks the installed files byte
for byte, the exit code, and that a file used by two script lines is packed
once. Needs .build\bin\UbeRunner.exe and .build\bin\UbeSetup.exe.
#>
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$runner = Join-Path $repo '.build\bin\UbeRunner.exe'
$stub = Join-Path $repo '.build\bin\UbeSetup.exe'
$source = Join-Path $repo 'tests\package'
$work = Join-Path $repo '.build\package-test'
$installed = Join-Path $env:TEMP 'UbeInstallMasterPackageTest'

foreach ($required in @($runner, $stub)) {
    if (!(Test-Path -LiteralPath $required)) { throw "Missing $required. Run tools\build.ps1 first." }
}
foreach ($folder in @($work, $installed)) {
    if (Test-Path -LiteralPath $folder) { Remove-Item -LiteralPath $folder -Recurse -Force }
}
New-Item -ItemType Directory -Path $work | Out-Null

# Generated payloads: an empty file, and one large enough to need many
# compression blocks, half compressible and half random.
$empty = Join-Path $source 'empty.bin'
$large = Join-Path $source 'large.bin'
[IO.File]::WriteAllBytes($empty, [byte[]]::new(0))
$bytes = [byte[]]::new(3MB)
$random = [byte[]]::new(1500KB)
[Random]::new(42).NextBytes($random)
[Array]::Copy($random, 0, $bytes, 0, $random.Length)
[IO.File]::WriteAllBytes($large, $bytes)

$failures = @()
function Check([bool] $condition, [string] $what) {
    if ($condition) { Write-Output "pass  $what" } else { Write-Output "FAIL  $what"; $script:failures += $what }
}
function Hash([string] $path) { (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash }

$setup = Join-Path $work 'Setup.exe'
$buildOutput = & $runner build (Join-Path $source 'package.uis') $stub $setup 2>&1 | Out-String
Check ($LASTEXITCODE -eq 0 -and (Test-Path -LiteralPath $setup)) "build succeeds: $($buildOutput.Trim())"
Check ($buildOutput -match '3 files') 'a file installed by two lines is packed once'

if (Test-Path -LiteralPath $setup) {
    $process = Start-Process -FilePath $setup -ArgumentList '/S' -WorkingDirectory $env:SystemRoot -PassThru -Wait
    Check ($process.ExitCode -eq 3) "Setup /S returns the script's exit code (got $($process.ExitCode))"

    $hello = Join-Path $repo 'tests\payload\hello.txt'
    foreach ($pair in @(
            @('hello.txt', $hello), @('again\hello-again.txt', $hello),
            @('empty.bin', $empty), @('large.bin', $large))) {
        $target = Join-Path $installed $pair[0]
        Check ((Test-Path -LiteralPath $target) -and (Hash $target) -eq (Hash $pair[1])) "$($pair[0]) is installed byte for byte"
    }
    $ini = Join-Path $installed 'result.ini'
    Check ((Test-Path -LiteralPath $ini) -and ((Get-Content -LiteralPath $ini) -contains "Inst=$work")) 'INST is the directory of Setup.exe'
    Check ((Get-Item -LiteralPath $setup).Length -lt 2.5MB + (Get-Item -LiteralPath $stub).Length) 'the compressible half of large.bin was compressed'
}

# The bare stub has no script. It must say so and not run anything; silent
# mode makes that observable without a message box.
$bare = Start-Process -FilePath $stub -ArgumentList '/S' -PassThru
if (!$bare.WaitForExit(15000)) { $bare.Kill(); Check $false 'the bare stub exits on its own' }

Remove-Item -LiteralPath $empty, $large -Force
if (Test-Path -LiteralPath $installed) { Remove-Item -LiteralPath $installed -Recurse -Force }

if ($failures.Count -gt 0) { Write-Output "$($failures.Count) check(s) failed."; exit 1 }
exit 0
