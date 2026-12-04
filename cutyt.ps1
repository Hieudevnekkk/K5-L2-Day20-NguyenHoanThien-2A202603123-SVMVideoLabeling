# Download only a short section of a YouTube video, then cut 20 JPG frames (4 s, 5 fps, 1280 px wide).
# Usage: .\cutyt.ps1 -Url "https://www.youtube.com/watch?v=ID" -Start 00:01:32 -Clip c01 -Team teamA
param(
    [Parameter(Mandatory = $true)][string]$Url,
    [Parameter(Mandatory = $true)][ValidatePattern('^(\d{1,2}:)?\d{1,2}:\d{2}$')][string]$Start,
    [Parameter(Mandatory = $true)][ValidatePattern('^c\d{2}$')][string]$Clip,
    [string]$Team = "teamA"
)

$ErrorActionPreference = "Stop"

# Pick up tools installed after this terminal was opened
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')

foreach ($tool in "yt-dlp", "ffmpeg") {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
        throw "$tool not found. Install it with winget, then open a new terminal."
    }
}

$outDir = Join-Path $PSScriptRoot "frames\$Clip"
New-Item -ItemType Directory -Force $outDir | Out-Null
if (Get-ChildItem -LiteralPath $outDir -Filter *.jpg) {
    throw "$outDir already has JPG files. Delete or move them first."
}

# "mm:ss" or "hh:mm:ss" -> seconds
$seconds = 0
foreach ($part in $Start.Split(':')) { $seconds = $seconds * 60 + [int]$part }
$section = "*$seconds-$($seconds + 5)"   # 1 s margin after the 4 s needed

$tmp = Join-Path $env:TEMP ("cutyt_" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory $tmp | Out-Null
try {
    yt-dlp --no-playlist -f "bv*[height<=1080][height>=720]" --download-sections $section --force-keyframes-at-cuts -o (Join-Path $tmp "section.%(ext)s") $Url
    if ($LASTEXITCODE -ne 0) { throw "yt-dlp failed (exit code $LASTEXITCODE)" }

    $video = Get-ChildItem -LiteralPath $tmp -File | Select-Object -First 1
    if (-not $video) { throw "yt-dlp produced no file" }

    $pattern = Join-Path $outDir "${Team}_${Clip}_%03d.jpg"
    ffmpeg -hide_banner -loglevel error -i $video.FullName -vf "fps=5,scale=1280:-2" -frames:v 20 -q:v 2 $pattern
    if ($LASTEXITCODE -ne 0) { throw "ffmpeg failed (exit code $LASTEXITCODE)" }
}
finally {
    Remove-Item -LiteralPath $tmp -Recurse -Force
}

$count = @(Get-ChildItem -LiteralPath $outDir -Filter *.jpg).Count
if ($count -ne 20) { throw "Only $count/20 frames. Check the start time." }

# Add or update this clip in sources.csv
$csv = Join-Path $PSScriptRoot "sources.csv"
$rows = @()
if (Test-Path -LiteralPath $csv) { $rows = @(Import-Csv -LiteralPath $csv -Encoding UTF8) }
$columns = @("clip_id", "video_file", "url_or_owner", "start_time")
if ($rows.Count) { $columns = @($rows[0].PSObject.Properties.Name) + $columns | Select-Object -Unique }
$rows = @($rows | Select-Object -Property $columns)
$row = $rows | Where-Object { $_.clip_id -eq $Clip } | Select-Object -First 1
if (-not $row) {
    $row = "" | Select-Object -Property $columns
    $rows += $row
}
$row.clip_id = $Clip
$row.video_file = "(section only)"
$row.url_or_owner = $Url
$row.start_time = $Start
$rows | Export-Csv -LiteralPath $csv -NoTypeInformation -Encoding UTF8

Write-Host "OK: 20 frames -> $outDir"
