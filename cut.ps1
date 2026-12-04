# Cut a 4 s segment at 5 fps into 20 JPG frames, 1280 px wide.
# Usage: .\cut.ps1 -Video "D:\raw\v01.mp4" -Start 00:01:32 -Clip c01 -Team teamA
param(
    [Parameter(Mandatory = $true)][string]$Video,
    [Parameter(Mandatory = $true)][string]$Start,
    [Parameter(Mandatory = $true)][ValidatePattern('^c\d{2}$')][string]$Clip,
    [string]$Team = "teamA"
)

$ErrorActionPreference = "Stop"

if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
    throw "ffmpeg not found. Run: winget install Gyan.FFmpeg  (then open a new terminal)"
}

$Video = $Video.Trim('"', "'", ' ')
if (-not (Test-Path -LiteralPath $Video -PathType Leaf)) { throw "Video not found: $Video" }
$Video = (Resolve-Path -LiteralPath $Video).ProviderPath

$outDir = Join-Path $PSScriptRoot "frames\$Clip"
New-Item -ItemType Directory -Force $outDir | Out-Null
if (Get-ChildItem -LiteralPath $outDir -Filter *.jpg) {
    throw "$outDir already has JPG files. Delete or move them first."
}

$pattern = Join-Path $outDir "${Team}_${Clip}_%03d.jpg"
ffmpeg -hide_banner -loglevel error -ss $Start -i $Video -vf "fps=5,scale=1280:-2" -frames:v 20 -q:v 2 $pattern
if ($LASTEXITCODE -ne 0) { throw "ffmpeg failed (exit code $LASTEXITCODE)" }

$count = @(Get-ChildItem -LiteralPath $outDir -Filter *.jpg).Count
if ($count -ne 20) {
    throw "Only $count/20 frames. Start time is too close to the end of the video, or is wrong."
}

# Add or update this clip in sources.csv
$csv = Join-Path $PSScriptRoot "sources.csv"
$rows = @()
if (Test-Path -LiteralPath $csv) { $rows = @(Import-Csv -LiteralPath $csv -Encoding UTF8) }
$row = $rows | Where-Object { $_.clip_id -eq $Clip } | Select-Object -First 1
if (-not $row) {
    if ($rows.Count) { $row = $rows[0] | Select-Object * } else {
        $row = [pscustomobject]@{ clip_id = ""; video_file = ""; start_time = "" }
    }
    foreach ($p in $row.PSObject.Properties) { $p.Value = "" }
    $rows += $row
}
$row.clip_id = $Clip
$row.video_file = Split-Path $Video -Leaf
$row.start_time = $Start
$rows | Export-Csv -LiteralPath $csv -NoTypeInformation -Encoding UTF8

Write-Host "OK: 20 frames -> $outDir"
