<#
Fetches the build tools into .build\tools. Nothing is installed system-wide.

  node\     Portable Node.js from nodejs.org, verified against its published
            SHA-256. It runs the twinBASIC build harness.
  tbdocs\   The twinBASIC documentation repository. scripts\tbbuild.mjs in it
            compiles a project through the IDE and prints its diagnostics,
            which the IDE's own --buildAndExit flags do not.
#>
[CmdletBinding()]
param(
    [string] $NodeLine = 'latest-v22.x'
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$repo = Split-Path -Parent $PSScriptRoot
$tools = Join-Path $repo '.build\tools'
New-Item -ItemType Directory -Path $tools -Force | Out-Null

$nodeFolder = Join-Path $tools 'node'
if (!(Test-Path -LiteralPath (Join-Path $nodeFolder 'node.exe'))) {
    $base = "https://nodejs.org/dist/$NodeLine"
    $sums = (Invoke-WebRequest -Uri "$base/SHASUMS256.txt" -UseBasicParsing).Content
    $line = ($sums -split "`n") | Where-Object { $_ -match 'node-v[\d.]+-win-x64\.zip' } | Select-Object -First 1
    if (!$line) { throw "No Windows x64 zip listed at $base." }
    $expected, $zipName = ($line.Trim() -split '\s+')
    $zip = Join-Path $tools $zipName
    Invoke-WebRequest -Uri "$base/$zipName" -OutFile $zip -UseBasicParsing
    $actual = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash
    if ($actual -ne $expected) {
        Remove-Item -LiteralPath $zip
        throw "Checksum mismatch for $zipName."
    }
    Expand-Archive -LiteralPath $zip -DestinationPath $tools
    Remove-Item -LiteralPath $zip
    Rename-Item -LiteralPath (Join-Path $tools ($zipName -replace '\.zip$', '')) -NewName 'node'
}

$docs = Join-Path $tools 'tbdocs'
if (!(Test-Path -LiteralPath (Join-Path $docs 'scripts\tbbuild.mjs'))) {
    git clone --depth 1 https://github.com/twinbasic/documentation.git $docs
}

Write-Output "Node: $(& (Join-Path $nodeFolder 'node.exe') --version)"
Write-Output "Harness: $(Join-Path $docs 'scripts\tbbuild.mjs')"
