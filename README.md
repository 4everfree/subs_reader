# Simple Subtitle Helper & Sync Tool

A single-file, browser-based tool for reading, aligning and practising with several subtitle files side by side, with phrase-by-phrase audio playback. No installation, no server, no internet connection: open `index.html` and work.

---

## 🌟 What is this for?
- **Language practice:** Show the same episode in several languages, blur the ones you're learning, listen to a phrase, then click to check yourself.
- **Fixing sync:** If a translation doesn't line up with the original, drag the phrase to the right row.
- **Making multi-language subs:** Combine several languages into one `.srt` file.
- **Flashcards:** Export the rows to Anki or Quizlet.

---

## ✅ What you need

**To read and align subtitles (always):**
* this tool's folder, or just `index.html`;
* a recent desktop browser: **Chrome, Edge or Firefox**. Nothing to install, no internet needed;
* one or more **`.srt` subtitle files** for the same episode, named `<name>.<lang>.srt` (`Show.E01.es.srt`, `Show.E01.en.srt`…). The part before `.srt` becomes the column title.

**To hear phrases (optional):**
* an **audio file with exactly the same name** as its subtitle file, ending in `.ogg` instead of `.srt` (`Show.E01.es.ogg`), in the **same folder**;
* best format: **Ogg Opus**. Other formats (`.m4a`, `.flac`, `.wav`) also play, but less precisely. Avoid `.mp3`;
* headphones or speakers, and a mouse (▶ appears when you hover a phrase).

**To make that audio file from a video (only if you don't have one):**
* the episode's video file (`.mkv`, `.mp4`…) with the soundtrack in the right language;
* **ffmpeg** and **jq** installed (one command, see [step 0](#step-0-install-the-helper-programs-once));
* a terminal: Linux and macOS have one built in, Windows needs **WSL** (Ubuntu). macOS also needs a newer `bash` from Homebrew;
* then run `extract-audio.sh`. See [Getting the audio out of a video](#-getting-the-audio-out-of-a-video-step-by-step).

**Not needed:** an account, a server, internet, or installing the tool itself. Your files stay on your computer.

**Quick check before you start:**
```
my-episode/
├── Show.E01.en.srt
├── Show.E01.es.srt
└── Show.E01.es.ogg   ← same name as Show.E01.es.srt → the es column gets ▶
```
Open `index.html` → **Open folder** → pick `my-episode/`.

---

## 🚀 Features
* **As many columns as you have subtitles:** Open a folder and you get one column per `.srt` file next to a **Timecodes** column. Column titles come from the language suffix (`Show.E01.es.srt` → `es`).
* **Align by time:** All columns are lined up on one timeline: the column with audio clips, else the one with an audio file, else the one with the most lines. Each phrase from another language goes into the row it overlaps most in time. If two phrases land in the same row they are joined, and no text is lost.
* **Phrase-by-phrase audio:** In a column that has its own audio file, hover over a phrase and press ▶ to hear exactly that phrase. Playback stops by itself at the end of the phrase.
* **Drag & drop:** Move any phrase up or down with the handle (⠿) without affecting other columns. A phrase keeps its audio when you move it.
* **Replace one column:** Drop a single `.srt` onto a column to replace only that column. The other columns and your edits stay.
* **Smart blur:**
    * **Single click:** removes the blur and opens the cell for editing.
    * **Double click:** blurs the cell and locks it so you don't edit it by accident.
    * **Eye icon (header):** blurs or unblurs the whole column.
* **Resizable columns, sticky header, text formatting** (select text for **Bold** / *Italic* / <u>Underline</u>).
* **Fully offline:** The only library (SortableJS 1.15.0, MIT) is embedded in the page.

---

## 📁 Preparing a folder

Put the subtitles and the audio for one episode in one folder:

```
es/
├── Show.E01.en.srt       ← no audio file with this name: no ▶ in this column
├── Show.E01.es.srt
├── Show.E01.es.ogg       ← audio for Show.E01.es.srt
└── Show.E01.ru.srt       ← no ▶
```

**An audio file must have exactly the same name as its subtitle file**, with only the extension different: `Show.E01.es.srt` ↔ `Show.E01.es.ogg`. A subtitle file without a matching audio file gets no ▶ buttons. The same applies to a single `.srt` dropped onto a column. If several languages need audio, give each its own file (`Show.E01.en.ogg`, …).

**Recommended format: Ogg Opus.** A one-hour episode is about 45 MB. If you don't have such a file yet, make it from the video with `extract-audio.sh`, which comes with this tool. The steps below assume you have never used a terminal before.

### 🎧 Getting the audio out of a video, step by step

**What you need:**
* the video file of the episode: `.mkv`, `.mp4`, `.webm`, `.avi`, `.mov`… An audio file (`.m4a`, `.mp3`, `.flac`, `.wav`) also works;
* the subtitle file (`.srt`) in the language you want to hear;
* the folder of this tool (the one with `index.html` and `extract-audio.sh`).

A video file usually holds several **audio tracks**, for example the original Spanish voices and an English dub. The script copies **one** track into a separate `.ogg` file, which the tool then plays phrase by phrase.

#### Step 0. Install the helper programs (once)

The script uses three free programs: **ffmpeg** (it also installs **ffprobe**) and **jq**. Install them once, in the terminal (see step 1 for how to open it). Copy the line for your system, paste it into the terminal and press **Enter**. If it asks for a password, type your computer password (nothing appears while you type, that's normal) and press **Enter**.

| System | Command |
|---|---|
| Arch, CachyOS, Manjaro | `sudo pacman -S ffmpeg jq` |
| Ubuntu, Debian, Mint | `sudo apt install ffmpeg jq` |
| Fedora | `sudo dnf install ffmpeg jq` |
| macOS | first install [Homebrew](https://brew.sh) (one command from its site), then `brew install ffmpeg jq bash` |
| Windows | the script needs Linux tools. Install **WSL** once: open *PowerShell* as administrator, run `wsl --install`, restart the computer. Then open the **Ubuntu** app and run `sudo apt update && sudo apt install ffmpeg jq` |

> macOS: `bash` in the command is needed, because the `bash` built into macOS is too old for the script.

Check that it worked: type `ffmpeg -version` and press **Enter**. A few lines starting with `ffmpeg version …` mean everything is fine.

#### Step 1. Open a terminal

A terminal is a window where you type commands instead of clicking.

* **Linux:** press `Ctrl+Alt+T`, or find *Terminal* / *Konsole* in the app menu.
* **macOS:** press `Cmd+Space`, type `Terminal`, press **Enter**.
* **Windows:** open the **Ubuntu** app (installed in step 0).

**A useful trick:** you don't have to type file paths. Drag a file or folder from your file manager into the terminal window and its full path is pasted for you.

> Windows: your `C:` drive is at `/mnt/c` inside Ubuntu. If a path is pasted as `C:\Users\Anna\Videos\Show.E01.mkv`, write it as `/mnt/c/Users/Anna/Videos/Show.E01.mkv`.

#### Step 2. See which audio tracks the video has

Type `bash ` (with a space), drag `extract-audio.sh` into the terminal, type ` -l ` (space, minus, small L, space), drag the video file in, and press **Enter**. The line will look like this:

```bash
bash /home/anna/subs_reader/extract-audio.sh -l /home/anna/Videos/Show.E01.mkv
```

You'll see a list like:

```
== /home/anna/Videos/Show.E01.mkv
  0  spa  eac3   6ch  Spanish
  1  eng  ac3    6ch  English
```

Each line is one audio track. The first column is the **track number** (it starts at 0), the second is the **language** (`spa` Spanish, `eng` English, `rus` Russian, `fre` French, `ger` German…), the last is the track's name if it has one. Find the language you want to hear and remember its number.

> Sometimes the language mark is wrong, for example the Spanish voices are marked `eng`. If you're not sure, extract the track (step 3), play the `.ogg` in any media player and listen.

#### Step 3. Extract the track

Press the **↑** key: the previous command comes back. Change `-l` to `-s es 0`, where:
* `es` is the language code that ends your subtitle file's name. For `Show.E01.es.srt` it is `es`; for `Show.E01.en.srt` it is `en`;
* `0` is the track number from step 2.

```bash
bash /home/anna/subs_reader/extract-audio.sh -s es 0 /home/anna/Videos/Show.E01.mkv
```

Press **Enter**. A progress line runs for 10–30 seconds per hour of video, and then `Show.E01.es.ogg` appears **in the same folder as the video**. If nothing red was printed, it worked.

#### Step 4. Make the file names match

The tool finds the audio for a subtitle file **by name**. The two names must be identical except for the ending:

```
Show.E01.es.srt   ← subtitles
Show.E01.es.ogg   ← audio for them ✅
```

If the video was named differently from the subtitles (for example the video is `narcos_s01e01_1080p.mkv` and the subtitles are `Narcos.S01E01.es.srt`), rename the `.ogg` to `Narcos.S01E01.es.ogg`. Then move the `.ogg` into the folder with the `.srt` files (for example a folder `es/`).

#### Step 5. Open it in the tool

1. Open `index.html` in Chrome, Edge or Firefox (double-click it).
2. Click **Open folder** and pick the folder with the `.srt` and `.ogg` files.
3. The column for `Show.E01.es.srt` now has ▶ buttons. Point at a phrase and press ▶ to hear it.
4. If the first or last sound of a phrase is cut off, raise **Pad, s** in the top bar (for example to `0.3`).

#### A whole season at once

If all episodes have the right language at the same track number, you can do them in one go. `*.mkv` means "all `.mkv` files in this folder", and `-o` sets the folder where the `.ogg` files go:

```bash
cd /home/anna/Videos/Season1
bash /home/anna/subs_reader/extract-audio.sh -s es -o /home/anna/subs/es 0 *.mkv
```

(`cd` means "go to this folder"; you can type `cd ` and drag the folder in.) Check the names afterwards as in step 4.

#### If something goes wrong

| What you see | What to do |
|---|---|
| `need ffmpeg, ffprobe and jq` or `command not found` | Step 0 was not done or failed. Repeat it. |
| `No such file or directory`, `skip: no file …` | The path is wrong. Drag the file into the terminal instead of typing. If the name has spaces, put the whole path in quotes: `"/home/anna/My Videos/Show 1.mkv"` |
| `skip: track '2' not found` | There is no track with that number. Run step 2 again and look at the numbers. |
| `skip: … exists (use -f)` | The `.ogg` is already there. To make it again, add `-f`: `… -f -s es 0 …` |
| `skip: no audio tracks` | The file has no sound at all. |
| `warning: duration differs` | The audio is more than a second shorter or longer than the video. Usually harmless, but check that phrases play in the right place. |
| `declare: -A: invalid option` (macOS) | The old built-in `bash` was used. Run `brew install bash`, close and reopen the terminal. |
| ▶ buttons don't appear | The `.ogg` and `.srt` names differ (step 4), or they are in different folders. |
| You hear the wrong language | Wrong track number. Try another number from step 2 and add `-f`. |

**All options**, for reference: `bash extract-audio.sh -h`.
* `-l` list the audio tracks;
* `-s es` language code in the output name (without it, taken from the track's language mark, `und` if there is none);
* `-o FOLDER` where to save (default: next to the video);
* `-b 128k` sound quality (default `96k`, plenty for speech);
* `-f` overwrite an existing `.ogg`.

Instead of a number you can give a language: `… -s es spa Show.E01.mkv` takes the first track marked Spanish.

For those who know ffmpeg, the script does the same as:

```bash
ffmpeg -i Show.E01.mkv -map 0:a:0 -ac 2 -c:a libopus -b:a 96k Show.E01.es.ogg
```

**Pre-cut clips (alternative):** A subfolder with the same name as the subtitle file without `.srt` (`Show.E01.es/`), holding numbered files `0001.flac`, `0002.flac`, …. Clip *N* plays for phrase *N*. If both are present, the single audio file wins.

---

## 🔊 How playback works

The browser's normal media player starts badly right after a seek: the first sound can stutter or come out distorted. So the page doesn't use it for `.ogg`/`.opus` files. Instead:

1. When the folder loads, the page reads the Ogg file once and builds an index of every Opus packet and its exact time (≈0.2 s for an hour).
2. When you hover a phrase (or click it), the page takes only the packets for that phrase, plus 120 ms before it so the decoder can warm up. It decodes them in memory with WebCodecs and trims the result to the phrase's exact start and end.
3. The ready clip plays from memory through Web Audio, with an 8 ms fade in and out to avoid clicks. The audio context stays open, so the output device doesn't fall asleep between phrases.

The result matches an ffmpeg decode of the same interval sample for sample. Up to 300 cut phrases are kept in memory, so replays are instant.

**Pad, s** (top bar, default 0.15) adds that much audio before and after each phrase, so first and last syllables aren't clipped. Changes apply on the next play.

**Browsers:** In-browser cutting needs WebCodecs `AudioDecoder`, available in recent Chrome, Edge and Firefox. Without it, or for other formats (`.m4a`, `.mp3`, …), the page falls back to the normal player with seeking. Avoid MP3 there, because seeking in variable-bitrate MP3 is inaccurate. E-AC-3 / AC-3 tracks from video files are not playable in browsers, so convert them first.

---

## 🛠 How to use
1. **Open:** Click **Open folder** and pick the episode folder, or drag the folder onto the table. **Load files** opens individual `.srt` files (no audio).
2. **Listen:** Hover a phrase and press ▶ (■ stops). Pressing another phrase interrupts the current one.
3. **Align:** Leave **Align by time** on (it applies on the next load), then fix any remaining rows with the ⠿ handles.
4. **Edit and blur:** One click to reveal and type, double click to hide a phrase for practice.
5. **Save:** **Save result** downloads `project.srt`. Each block holds the texts of all columns separated by `---`. Open it in this tool again to get the columns back.
6. **Flashcards:** **Anki / Quizlet Export** downloads `flashcards_import.txt`, one row per line with columns separated by tabs (UTF-8).

---

## ⚠️ Known limitations
* `project.srt` uses the timeline column's timecodes for every row, and keeps formatting tags (`<b>`, `<i>`, `<br>`). It is meant for this tool rather than for video players.
* Manually moving cells shifts that column against the Timecodes column. Re-check alignment before saving.
* Hover-to-show ▶ needs a mouse. On touch screens the buttons are always visible.

---

## 🔒 Privacy
Your files never leave your computer. The page makes no network requests, and everything happens in your browser.
