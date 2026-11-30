<#
Runs every test script under tests\ with the console runner and compares what
it prints, and its exit code, with the recorded expectation.

    .\tools\test.ps1             run all tests
    .\tools\test.ps1 -Update     record the current output as the expectation

A test is tests\<name>.uis. Optional companions:
    <name>.args       extra runner arguments, one per line
    <name>.command    the runner command to use instead of "run" (list, check)
    <name>.expected   the expected output, ending with a line "exit <code>"

Review the diff of every .expected file that -Update changes. An expectation
is only worth something if a person agreed it is correct.
#>
[CmdletBinding()]
param([switch] $Update)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$runner = Join-Path $repo '.build\bin\UbeRunner.exe'
$tests = Join-Path $repo 'tests'
if (!(Test-Path -LiteralPath $runner)) { throw "Build the runner first: tools\build.ps1 -Project Runner" }

$failed = 0
foreach ($script in Get-ChildItem -LiteralPath $tests -Filter '*.uis' | Sort-Object Name) {
    $base = Join-Path $tests $script.BaseName
    $command = if (Test-Path -LiteralPath "$base.command") { (Get-Content -LiteralPath "$base.command" -TotalCount 1).Trim() } else { 'run' }
    # The outer @() matters: without it a single argument would arrive as a
    # bare string, and splatting a string passes its characters one by one.
    $extra = @(if (Test-Path -LiteralPath "$base.args") { Get-Content -LiteralPath "$base.args" | Where-Object { $_ } })

    Push-Location $tests
    try {
        $output = @(& $runner $command $script.Name @extra 2>&1 | ForEach-Object { "$_" })
        $actual = (($output + "exit $LASTEXITCODE") -join "`n") + "`n"
    } finally {
        Pop-Location
    }

    if ($Update) {
        [IO.File]::WriteAllText("$base.expected", $actual)
        Write-Output "recorded  $($script.BaseName)"
        continue
    }
    if (!(Test-Path -LiteralPath "$base.expected")) {
        Write-Output "NO EXPECTATION  $($script.BaseName)"
        $failed++
        continue
    }
    $expected = [IO.File]::ReadAllText("$base.expected") -replace "`r", ''
    if ($actual -eq $expected) {
        Write-Output "pass  $($script.BaseName)"
    } else {
        $failed++
        Write-Output "FAIL  $($script.BaseName)"
        Write-Output '  --- expected'
        $expected.TrimEnd("`n") -split "`n" | ForEach-Object { "  $_" }
        Write-Output '  --- actual'
        $actual.TrimEnd("`n") -split "`n" | ForEach-Object { "  $_" }
    }
}

if ($failed -gt 0) {
    Write-Output "$failed test(s) failed."
    exit 1
}
exit 0
