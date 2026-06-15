param(
  [string]$ConfigPath = ".\config\videos.csv",
  [string]$SubtitleDir = ".\subtitles",
  [string]$OutputDir = ".\output"
)

$ErrorActionPreference = "Stop"

& (Join-Path $PSScriptRoot "download-subtitles.ps1") -ConfigPath $ConfigPath -SubtitleDir $SubtitleDir
& (Join-Path $PSScriptRoot "build-markdown.ps1") -ConfigPath $ConfigPath -SubtitleDir $SubtitleDir -OutputDir $OutputDir
