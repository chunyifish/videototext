# Agent Instructions

This repo extracts YouTube subtitles and converts each video transcript into one Markdown file.

## Mission

Given a CSV list of YouTube videos, download subtitles only, clean the subtitle text, and write one Markdown transcript per video.

## Standard Workflow

1. Read `config/videos.csv`.
2. Confirm `yt-dlp.exe` is available from the repo root, `tools/yt-dlp.exe`, or PATH.
3. Run `scripts/download-subtitles.ps1` to download subtitles into `subtitles/`.
4. Run `scripts/build-markdown.ps1` to convert subtitles into Markdown files in `output/`.
5. Verify that each video row has either one Markdown transcript or an explicit no-subtitle note.

## Subtitle Rules

Prefer Traditional Chinese subtitles in this order:

1. `zh-TW`
2. `zh-Hant`
3. `zh`
4. `zh.*`

Use `--skip-download`, `--write-subs`, and `--write-auto-subs`.

Never download full video or audio unless the user explicitly asks.

## Output Format

Each video should produce one Markdown file:

```text
YYYYMMDD_VIDEOID_TITLE.md
```

Each Markdown file should contain:

```md
# Title

Published: YYYY-MM-DD

Video: [URL](URL)

Subtitle source: `subtitles/source-file.vtt`

## Transcript

Cleaned transcript text.
```

## Cleaning Rules

Remove:

- VTT headers and metadata
- timestamp lines
- cue numbers
- HTML tags
- empty lines
- consecutive duplicate caption lines

Group short caption lines into readable paragraphs.

## Editing Rules

Keep changes surgical and predictable:

1. Update `config/videos.csv` for new video lists.
2. Update scripts only when behavior needs to change.
3. Do not overwrite user-edited output unless asked.
4. Keep generated raw subtitles in `subtitles/`.
5. Keep generated Markdown in `output/`.
6. Do not commit `yt-dlp.exe`, downloaded videos, or large generated media.

## Completion Report

When finished, report:

- how many subtitles were downloaded
- how many Markdown files were produced
- where the output folder is
- any videos without usable subtitles
