# Lossless Merger Script
A script using FFMpeg to losslessly merge multiple video files into one. This is particularly useful when ripped movies come in multiple parts, or have a large amount of staggered videos, and you want them as a continuous video file quickly. 
It is reccommended you use MKV source files to ensure maximum data retention.
- Retains & Merges Video Tracks
- Retains & Merges Audio Tracks 
- Retains & Merges Subtitle Tracks
- **Retains & Applies Correct Offset on Chapter Timestamps** <- This is the main reason the script exists. FFMpeg does not ship with a simple argument to mux chapters, typically requiring manual correction. The script contains offset logic that automates this tedious process.

## Compatibility
This script was designed for Windows (Running WSL), Linux, and MacOS, but has only been tested on WSL. Let me know in an issue if you use this script on native Linux or MacOS and it doesn't work.

## Pre-Requisites
1) If on Windows, install [WSL](https://learn.microsoft.com/en-us/windows/wsl/install).
2) Install [FFMpeg](https://ffmpeg.org/download.html) and make sure it is added to your path so it can be referenced directly via `ffmpeg`.

## Usage
1) Download or clone the entire repo and put it anywhere on your computer.
2) Delete the files called DELETE_THIS_DOCUMENT.txt in /chapters_info/, /input/, and /output/.
3) Place video file parts in the input folder. Name them in alphabetical order (I.e PT1.mkv, PT2.mkv, PT3.mkv, etc).
4) If on Windows, run windows-run.bat.
5) If on Linux or MacOS, execute `chmod +x run.bash` to give the script execute permissions, then run `./run.bash`. 
6) When the script finishes, the final file will appear in the output folder as "merged.mkv"

## Tips
- You can use tools like MediaInfo to easily ensure that all data was retained.
- BluRay and BluRay UHD discs typically have their chapter names as "Chapter 1, Chapter 2, ... ". The merged chapter names will be the same. The chapter names can be changed directly with a free tool called [Drax](https://www.videohelp.com/software/Drax). If you use Handbrake for encoding, you can also simply set the names before encoding.
- Feel free to do anything with this small program. I made it just for a few use cases I had and decided to make it public.
