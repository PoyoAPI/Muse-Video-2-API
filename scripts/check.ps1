Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")

Write-Host "Checking Node.js syntax"
Get-ChildItem -LiteralPath $Root -Recurse -Filter *.mjs -File | Where-Object { $_.FullName -notmatch "[\\/](node_modules|\.git)[\\/]" } | ForEach-Object {
  & node --check $_.FullName
  if ($LASTEXITCODE -ne 0) { throw "Node syntax failed: $($_.FullName)" }
}

Write-Host "Checking missing-key behavior (Node)"
$oldKey = $env:POYO_API_KEY
Remove-Item Env:\POYO_API_KEY -ErrorAction SilentlyContinue
try {
  $previousErrorAction = $ErrorActionPreference
  $ErrorActionPreference = "Continue"
  $output = (& node (Join-Path $Root "node/index.mjs") 2>&1 | Out-String)
  $nodeExitCode = $LASTEXITCODE
  $ErrorActionPreference = $previousErrorAction
  if ($nodeExitCode -eq 0 -or $output -notmatch "POYO_API_KEY") { throw "Node example must fail safely without POYO_API_KEY" }
} finally {
  $ErrorActionPreference = "Stop"
  if ($null -ne $oldKey) { $env:POYO_API_KEY = $oldKey }
}

Write-Host "Checking request payloads"
$allowedModels = @("muse-video-2")
$allowedResolutions = @("720p")
$allowedRatios = @("16:9", "9:16", "1:1", "4:3", "3:4", "21:9")
Get-ChildItem -LiteralPath (Join-Path $Root "payloads") -Recurse -Filter *.json -File | ForEach-Object {
  $payload = Get-Content -LiteralPath $_.FullName -Raw | ConvertFrom-Json
  $in = $payload.input
  $names = @($in.PSObject.Properties.Name)
  if ($allowedModels -notcontains $payload.model) { throw "Unexpected model in $($_.Name): $($payload.model)" }
  if (-not ($names -contains "prompt") -or -not $in.prompt.Trim()) {
    throw "prompt is required in $($_.Name)"
  }
  if ($names -contains "image_urls" -and @($in.image_urls).Count -ne 1) {
    throw "image_urls must have exactly 1 URL in $($_.Name)"
  }
  if ($names -contains "reference_image_urls" -and (@($in.reference_image_urls).Count -lt 1 -or @($in.reference_image_urls).Count -gt 20)) {
    throw "reference_image_urls must have 1-20 URLs in $($_.Name)"
  }
  if ($names -contains "reference_audio_urls" -and (@($in.reference_audio_urls).Count -lt 1 -or @($in.reference_audio_urls).Count -gt 5)) {
    throw "reference_audio_urls must have 1-5 URLs in $($_.Name)"
  }
  if ($names -contains "reference_video_urls" -and (@($in.reference_video_urls).Count -lt 1 -or @($in.reference_video_urls).Count -gt 5)) {
    throw "reference_video_urls must have 1-5 URLs in $($_.Name)"
  }
  if ($names -contains "duration") {
    if ($in.duration -isnot [int] -and $in.duration -isnot [long]) { throw "duration must be an integer in $($_.Name)" }
    if ($in.duration -lt 4 -or $in.duration -gt 30) { throw "duration must be 4-30 in $($_.Name)" }
  }
  if ($names -contains "resolution" -and $allowedResolutions -notcontains $in.resolution) { throw "Unexpected resolution in $($_.Name)" }
  if ($names -contains "aspect_ratio" -and $allowedRatios -notcontains $in.aspect_ratio) { throw "Unexpected aspect_ratio in $($_.Name)" }
}

Write-Host "Checking Python example"
& python -m py_compile (Join-Path $Root "python/generate.py")
if ($LASTEXITCODE -ne 0) { throw "Python syntax failed" }
$oldKey = $env:POYO_API_KEY
Remove-Item Env:\POYO_API_KEY -ErrorAction SilentlyContinue
try {
  $ErrorActionPreference = "Continue"
  $output = (& python (Join-Path $Root "python/generate.py") 2>&1 | Out-String)
  $pythonExitCode = $LASTEXITCODE
  $ErrorActionPreference = "Stop"
  if ($pythonExitCode -eq 0 -or $output -notmatch "POYO_API_KEY") { throw "Python example must fail safely without POYO_API_KEY" }
} finally {
  $ErrorActionPreference = "Stop"
  if ($null -ne $oldKey) { $env:POYO_API_KEY = $oldKey }
}

Write-Host "Scanning for committed secrets"
$files = Get-ChildItem -LiteralPath $Root -Recurse -File | Where-Object { $_.FullName -notmatch "[\\/](node_modules|\.git)[\\/]" }
foreach ($file in $files) {
  $text = [IO.File]::ReadAllText($file.FullName)
  if ($text -match "poyo_[A-Za-z0-9_-]{20,}") { throw "Possible API key in $($file.FullName)" }
}
Write-Host "All checks passed."
exit 0
