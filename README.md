# Lossless Merger Script
A script using FFMpeg to losslessly merge multiple video files into one. This is particularly useful when ripped movies come in multiple parts and you want them as a continuous file. 
It is reccommended you use MKV source files to ensure maximum data retention.
- Retains & Merges Video Tracks
- Retains & Merges Audio Tracks 
- Retains & Merges Subtitle Tracks
- Retains & Merges Chapter Timestamp Metadata

## Usage
- Place video file parts in the input folder. Name them in alphabetical order (I.e PT1, PT2, PT3).
- Run the script and wait for it to finish.
- The final file will appear in the output as "merged.mkv"

## Tip
- You can use tools like MediaInfo to easily ensure that all data was retained.
