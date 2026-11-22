# Links the shared VN engine into the game as game/vn_engine (res://vn_engine/).
# The engine lives in its own repo; this makes a folder link, it copies nothing.
#   powershell -File tools/link_engine.ps1            (make the link)
#   powershell -File tools/link_engine.ps1 -Remove    (remove the link only)
# Set $env:VN_ENGINE to use an engine checkout somewhere other than ../_vn-engine.
param([switch]$Remove)
$root = Split-Path -Parent $PSScriptRoot
$engine = if ($env:VN_ENGINE) { $env:VN_ENGINE } else { Join-Path (Split-Path -Parent $root) "_vn-engine" }
$script = Join-Path $engine "tools\link.ps1"
if (-not (Test-Path $script)) { Write-Error "VN engine repo not found at $engine (clone it there, or set `$env:VN_ENGINE)."; exit 1 }
$linkArgs = @("-NoProfile", "-File", $script, "-Project", (Join-Path $root "game"))
if ($Remove) { $linkArgs += "-Remove" }
& powershell @linkArgs
exit $LASTEXITCODE
