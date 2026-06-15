param(
  [string]$ConfigPath = ".\config\videos.csv",
  [string]$SubtitleDir = ".\subtitles",
  [string]$OutputDir = ".\output"
)

$ErrorActionPreference = "Stop"

function Convert-VttToText($path) {
  $lines = Get-Content -LiteralPath $path -Encoding UTF8
  $captions = New-Object System.Collections.Generic.List[string]
  $previous = ""

  foreach ($line in $lines) {
    $text = $line.Trim()

    if ($text -eq "" -or $text -eq "WEBVTT" -or $text -match "^Kind:" -or $text -match "^Language:" -or $text -match "^NOTE" -or $text -match "^STYLE") {
      continue
    }

    if ($text -match "-->" -or $text -match "^\d+$") {
      continue
    }

    $text = $text -replace "<[^>]+>", ""
    $text = [System.Net.WebUtility]::HtmlDecode($text).Trim()

    if ($text -eq "" -or $text -eq $previous) {
      continue
    }

    $captions.Add($text)
    $previous = $text
  }

  $paragraphs = New-Object System.Collections.Generic.List[string]
  $buffer = New-Object System.Collections.Generic.List[string]

  foreach ($caption in $captions) {
    $buffer.Add($caption)
    if ($buffer.Count -ge 8) {
      $paragraphs.Add(($buffer -join " "))
      $buffer.Clear()
    }
  }

  if ($buffer.Count -gt 0) {
    $paragraphs.Add(($buffer -join " "))
  }

  return ($paragraphs -join "`r`n`r`n")
}

function Get-DatePrefix($dateValue) {
  if ([string]::IsNullOrWhiteSpace($dateValue)) {
    return "undated"
  }

  return ($dateValue -replace "[^0-9]", "")
}

function Get-SafeFilePart($value, $fallback) {
  if ([string]::IsNullOrWhiteSpace($value)) {
    $value = $fallback
  }

  $safe = $value -replace '[\\/:*?"<>|]', ''
  $safe = $safe.Trim()

  if ($safe.Length -gt 80) {
    $safe = $safe.Substring(0, 80)
  }

  if ([string]::IsNullOrWhiteSpace($safe)) {
    return $fallback
  }

  return $safe
}

function Find-SubtitleFile($video, $datePrefix) {
  $files = Get-ChildItem -LiteralPath $SubtitleDir -File -Filter "*.vtt" -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -like "*$($video.id)*" }

  if (-not $files) {
    $files = Get-ChildItem -LiteralPath $SubtitleDir -File -Filter "*.vtt" -ErrorAction SilentlyContinue |
      Where-Object { $_.Name -like "$datePrefix*" -and $_.Name -like "*$($video.title.Substring(0, [Math]::Min(12, $video.title.Length)))*" }
  }

  return $files |
    Sort-Object @{Expression={ if ($_.Name -like "*.zh-TW.vtt") { 0 } elseif ($_.Name -like "*.zh-Hant.vtt") { 1 } else { 2 } }}, Name |
    Select-Object -First 1
}

New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null

$videos = Import-Csv -LiteralPath $ConfigPath -Encoding UTF8
$results = New-Object System.Collections.Generic.List[object]

foreach ($video in $videos) {
  $datePrefix = Get-DatePrefix $video.date
  $safeTitle = Get-SafeFilePart $video.title $video.id
  $outPath = Join-Path $OutputDir "$datePrefix`_$($video.id)_$safeTitle.md"
  $subtitleFile = Find-SubtitleFile $video $datePrefix

  $markdown = New-Object System.Collections.Generic.List[string]
  $markdown.Add("# $($video.title)")
  $markdown.Add("")
  $markdown.Add("Published: $($video.date)")
  $markdown.Add("")
  $markdown.Add("Video: [$($video.url)]($($video.url))")
  $markdown.Add("")

  if ($subtitleFile) {
    $markdown.Add("Subtitle source: ``subtitles/$($subtitleFile.Name)``")
    $markdown.Add("")
    $markdown.Add("## Transcript")
    $markdown.Add("")
    $markdown.Add((Convert-VttToText $subtitleFile.FullName))
    $status = "created"
  } else {
    $markdown.Add("Subtitle source: not found")
    $markdown.Add("")
    $markdown.Add("## Transcript")
    $markdown.Add("")
    $markdown.Add("No usable subtitle file was found for this video.")
    $status = "missing subtitle"
  }

  $markdown.Add("")
  Set-Content -LiteralPath $outPath -Value $markdown -Encoding UTF8
  $results.Add([pscustomobject]@{Status=$status; File=(Split-Path -Leaf $outPath)})
}

$results | Sort-Object File | Format-Table -AutoSize
