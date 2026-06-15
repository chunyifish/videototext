param(
  [string]$ConfigPath = ".\config\videos.csv",
  [string]$SubtitleDir = ".\subtitles"
)

$ErrorActionPreference = "Stop"

function Resolve-YtDlp {
  $candidates = @(
    (Join-Path (Get-Location) "yt-dlp.exe"),
    (Join-Path (Get-Location) "tools\yt-dlp.exe")
  )

  foreach ($candidate in $candidates) {
    if (Test-Path -LiteralPath $candidate) {
      return $candidate
    }
  }

  $command = Get-Command yt-dlp -ErrorAction SilentlyContinue
  if ($command) {
    return $command.Source
  }

  throw "yt-dlp.exe was not found. Put it in the repo root, tools\yt-dlp.exe, or PATH."
}

function Get-DatePrefix($dateValue) {
  if ([string]::IsNullOrWhiteSpace($dateValue)) {
    return "undated"
  }

  return ($dateValue -replace "[^0-9]", "")
}

New-Item -ItemType Directory -Force -Path $SubtitleDir | Out-Null

$ytDlp = Resolve-YtDlp
$videos = Import-Csv -LiteralPath $ConfigPath -Encoding UTF8

foreach ($video in $videos) {
  if ([string]::IsNullOrWhiteSpace($video.url)) {
    Write-Warning "Skipping row with empty URL."
    continue
  }

  $datePrefix = Get-DatePrefix $video.date
  $template = Join-Path $SubtitleDir "$datePrefix`_%(id)s_%(title).80B.%(ext)s"

  & $ytDlp `
    --skip-download `
    --write-subs `
    --write-auto-subs `
    --sub-langs "zh-TW,zh-Hant,zh,zh.*" `
    --output $template `
    $video.url
}
