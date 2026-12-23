# Install Obey Voice from this bucket the way a person would, and check what is left behind.
#   verify  this checkout, updating from the version on main when there is one
#   public  the published bucket
param([Parameter(Mandatory)][ValidateSet("verify", "public")][string]$Mode)

$ErrorActionPreference = "Stop"
$repo = Split-Path $PSScriptRoot
$app = "obedience/obey-voice"

# Scoop reports many failures as text, so every step checks its result.
function Assert($condition, $problem) { if (-not $condition) { throw $problem } }

function Read-Version($manifest) { (Get-Content -Raw $manifest | ConvertFrom-Json).version }

function Assert-Installed($manifest) {
    $version = Read-Version $manifest
    $shown = (& obey-voice --version) -join "`n"
    Assert ($LASTEXITCODE -eq 0) "obey-voice --version exited with $LASTEXITCODE"
    Assert ($shown -match "\bv$([regex]::Escape($version))\b") "expected version $version, got: $shown"
    Write-Host "Installed: $shown"
}

if (-not (Test-Path "$repo\obey-voice.json")) {
    Assert ($Mode -eq "verify") "obey-voice.json is not published"
    Write-Host "There is no obey-voice.json yet, so there is nothing to install."
    return
}

$data = New-Item -ItemType Directory -Force "$HOME\.obey\agents\voice\obey-voice"
$kept = Join-Path $data "scoop-check.txt"
Set-Content $kept "mine"

if ($Mode -eq "public") {
    scoop.cmd bucket add obedience https://github.com/Obedience-Corp/scoop-bucket
    $bucket = "$HOME\scoop\buckets\obedience"
    Assert ((Get-FileHash "$bucket\obey-voice.json").Hash -eq (Get-FileHash "$repo\obey-voice.json").Hash) "the published bucket has another manifest"
    scoop.cmd install $app
} else {
    $bucket = "$HOME\scoop\buckets\obedience"
    New-Item -ItemType Directory -Force $bucket | Out-Null
    $updating = $false
    if (git -C $repo ls-tree --name-only origin/main obey-voice.json) {
        git -C $repo show origin/main:obey-voice.json | Set-Content "$bucket\obey-voice.json" -Encoding Ascii
        scoop.cmd install $app
        Assert-Installed "$bucket\obey-voice.json"
        $updating = (Read-Version "$bucket\obey-voice.json") -ne (Read-Version "$repo\obey-voice.json")
    }
    Copy-Item "$repo\obey-voice.json" "$bucket\obey-voice.json" -Force
    if ($updating) { scoop.cmd update obey-voice }
    else { scoop.cmd install $app }
}
Assert-Installed "$repo\obey-voice.json"
& obey-voice doctor --help | Out-Null
Assert ($LASTEXITCODE -eq 0) "obey-voice does not run through Scoop's shim"

scoop.cmd uninstall obey-voice
Assert (-not (Get-Command obey-voice -ErrorAction SilentlyContinue)) "obey-voice is still on PATH after uninstall"
Assert ((Get-Content $kept) -eq "mine") "uninstall removed the user's own files"
Write-Host "Passed."
