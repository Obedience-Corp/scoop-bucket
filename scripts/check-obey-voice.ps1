# Install Obey Voice from this bucket the way a person would, and check what is left behind.
#   verify  this checkout, updating from the version on main when there is one
#   public  the published bucket
param([Parameter(Mandatory)][ValidateSet("verify", "public")][string]$Mode)

$ErrorActionPreference = "Stop"
$repo = Split-Path $PSScriptRoot
$app = "obedience/obey-voice"

# Scoop reports many failures as text, so every step checks its result.
function Assert($condition, $problem) { if (-not $condition) { throw $problem } }

function Assert-Installed($manifest) {
    $version = (Get-Content -Raw $manifest | ConvertFrom-Json).version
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
    scoop bucket add obedience https://github.com/Obedience-Corp/scoop-bucket
    $bucket = "$HOME\scoop\buckets\obedience"
    Assert ((Get-FileHash "$bucket\obey-voice.json").Hash -eq (Get-FileHash "$repo\obey-voice.json").Hash) "the published bucket has another manifest"
    scoop install $app
} else {
    $bucket = "$HOME\scoop\buckets\obedience"
    New-Item -ItemType Directory -Force $bucket | Out-Null
    git -C $repo show origin/main:obey-voice.json 2>$null | Set-Content "$bucket\obey-voice.json" -Encoding Ascii
    $old = (Get-Item "$bucket\obey-voice.json").Length -gt 0
    if ($old) {
        scoop install $app
        Assert-Installed "$bucket\obey-voice.json"
    }
    $same = $old -and (Get-Content -Raw "$bucket\obey-voice.json" | ConvertFrom-Json).version -eq (Get-Content -Raw "$repo\obey-voice.json" | ConvertFrom-Json).version
    Copy-Item "$repo\obey-voice.json" "$bucket\obey-voice.json" -Force
    if (-not $old) { scoop install $app }
    elseif (-not $same) { scoop update obey-voice }
}
Assert-Installed "$repo\obey-voice.json"
& obey-voice doctor --help | Out-Null
Assert ($LASTEXITCODE -eq 0) "obey-voice does not run through Scoop's shim"

scoop uninstall obey-voice
Assert (-not (Get-Command obey-voice -ErrorAction SilentlyContinue)) "obey-voice is still on PATH after uninstall"
Assert ((Get-Content $kept) -eq "mine") "uninstall removed the user's own files"
Write-Host "Passed."
