# YouTube Subtitle Agent Kit

這個 repo 用來把 YouTube 影片字幕抓下來，並將每支影片整理成一個 Markdown 檔。

目前範例資料是「三師爸 Sense Bar」與 Codex 相關影片，但流程可以替換成任何 YouTube 影片清單。

## 功能

- 只下載字幕，不下載影片或音訊
- 優先抓繁體中文字幕
- 保留原始 `.vtt` 字幕檔
- 每支影片輸出一個 `.md` 檔
- 移除 VTT 時間碼、標記、HTML 標籤與連續重複字幕行

## 目錄

```text
.
├─ AGENTS.md
├─ README.md
├─ config/
│  ├─ videos.csv
│  └─ videos.example.csv
├─ scripts/
│  ├─ download-subtitles.ps1
│  ├─ build-markdown.ps1
│  └─ run.ps1
├─ subtitles/
├─ output/
└─ tools/
```

## 需求

- Windows PowerShell
- `yt-dlp.exe`

`yt-dlp.exe` 可以放在以下任一位置：

1. repo 根目錄
2. `tools/yt-dlp.exe`
3. 系統 PATH

## 快速使用

完整流程：

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\run.ps1
```

只下載字幕：

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\download-subtitles.ps1
```

只把字幕轉成 Markdown：

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\build-markdown.ps1
```

## 影片清單格式

編輯 `config/videos.csv`：

```csv
date,id,title,url
2026-04-25,0IKrl7nNIM0,Video title,https://www.youtube.com/watch?v=0IKrl7nNIM0
```

欄位說明：

- `date`：發布日期，建議使用 `YYYY-MM-DD`
- `id`：YouTube 影片 ID
- `title`：輸出 Markdown 使用的標題
- `url`：YouTube 影片網址

## 輸出

- 原始字幕：`subtitles/`
- Markdown：`output/`

Markdown 檔名格式：

```text
YYYYMMDD_VIDEOID_TITLE.md
```

## 注意

YouTube 有時會對大量字幕請求回傳 429。遇到這種情況時，稍等一段時間後重新執行即可；已下載的字幕檔不會因此失效。
