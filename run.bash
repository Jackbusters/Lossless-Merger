#!/usr/bin/env bash
set -euo pipefail

# PHASE 1 | FFMpeg Setup
# Makes sure FFMpeg is accounted for

# Get target directory in a cross-OS compatible manner.
abspath() {
    local target="$1"
    if command -v realpath >/dev/null 2>&1; then
        realpath "$target"
    else
        local dir
        dir=$(cd "$(dirname "$target")" && pwd -P)
        echo "$dir/$(basename "$target")"
    fi
}

# Default to mac/linux/WSL installation of FFMpeg, otherwise, try to find windows installed version.
if command -v ffmpeg >/dev/null 2>&1; then
    FFMPEG="ffmpeg"
elif command -v ffmpeg.exe >/dev/null 2>&1 && command -v wslpath >/dev/null 2>&1; then
    FFMPEG="ffmpeg.exe"
else # If FFMpeg can not be located, user is directed to install it.
    echo "Error: ffmpeg is not installed or not found in PATH."
    echo "Install it with:"
    echo "  Linux/WSL : sudo apt update && sudo apt install ffmpeg"
    echo "  macOS     : brew install ffmpeg"
    exit 1
fi

echo "Using: $FFMPEG"
echo

# PHASE 2 | INPUT FILES
# Collecting the input files in alphabetical order.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# If input directory does not exist, error and exit.
if [[ ! -d input ]]; then
    echo "Error: 'input' directory not found."
    exit 1
fi

# Collect files alphabetical order
mapfile -t INPUT_FILES < <(find input -maxdepth 1 -type f | sort)

if [[ ${#INPUT_FILES[@]} -eq 0 ]]; then
    echo "Error: no files found in 'input/'."
    exit 1
fi

# PHASE 3 | The Merge List
# FFMpeg video file merging requires a text document with file names separated by line. Each line should appear as: file '{file name with extension}'

echo "Creating merge-list.txt..."
: > merge-list.txt

for f in "${INPUT_FILES[@]}"; do
    if [[ "$FFMPEG" == "ffmpeg.exe" ]]; then
        # Convert to a Windows path that ffmpeg.exe understands
        winpath=$(wslpath -w "$f")
        # Escape any single quotes for the concat demuxer
        winpath="${winpath//\'/\'\\\'\'}"
        echo "file '$winpath'" >> merge-list.txt
    else
        fullpath=$(abspath "$f")
        # Escape single quotes
        fullpath="${fullpath//\'/\'\\\'\'}"
        echo "file '$fullpath'" >> merge-list.txt
    fi
done

echo "merge-list.txt created."
echo

# PHASE 4 | Chapter Metadata Extraction
# FFMpeg has no built-in argument for muxing chapter timestamps losslessly, so custom logic is needed.
# This phase extracts the chapter timestamps into files for each video
mkdir -p chapters_info
rm -f chapters_info/*

echo "Extracting chapters from files in 'input' folder..."
echo

for f in "${INPUT_FILES[@]}"; do
    filename=$(basename "$f")
    name="${filename%.*}"

    echo "Generating chapter file for $filename ..."
    "$FFMPEG" -hide_banner -loglevel error -i "$f" \
        -f ffmetadata "chapters_info/${name}.txt" -y
done

echo
echo "Chapter files generated successfully."

# Phase 5 | Merging The Chapters
# Applies an accurate offset to the chapter timestamps and places them in a single file called "merged-chapters.txt". This phase is the entire reason for the script.
# This merged-chapters.txt can be used by FFMpeg to apply chapter timestamps to the merged video.

CHAPTERS_DIR="chapters_info"
OUTPUT="merged-chapters.txt"

echo ";FFMETADATA1" > "$OUTPUT"

offset=0

# Process in the same sorted order
mapfile -t CHAPTER_FILES < <(find "$CHAPTERS_DIR" -maxdepth 1 -type f -name '*.txt' | sort)

for file in "${CHAPTER_FILES[@]}"; do
    echo "Processing: $(basename "$file")"

    max_end=0

    while IFS= read -r line || [[ -n "$line" ]]; do
        case "$line" in
            \[CHAPTER\])
                echo "[CHAPTER]" >> "$OUTPUT"
                echo "TIMEBASE=1/1000000000" >> "$OUTPUT"
                ;;
            START=*)
                start=${line#START=}
                new_start=$((start + offset))
                echo "START=$new_start" >> "$OUTPUT"
                ;;
            END=*)
                end=${line#END=}
                new_end=$((end + offset))
                echo "END=$new_end" >> "$OUTPUT"
                if (( new_end > max_end )); then
                    max_end=$new_end
                fi
                ;;
            title=*)
                echo "$line" >> "$OUTPUT"
                ;;
        esac
    done < "$file"

    if (( max_end > offset )); then
        offset=$max_end
    fi
done

echo
echo "Done! Created: $OUTPUT"

# PHASE 6 | MERGED VIDEO
# Finally, just calls the standard FFMpeg program and commands it to merge. Passes OUTPUT, which references the merged-chapters.txt built in PHASE 5

mkdir -p output

echo "Starting final merge..."
echo

"$FFMPEG" -hide_banner -loglevel error \
    -safe 0 -f concat -i merge-list.txt \
    -i "$OUTPUT" \
    -map 0 -map_metadata 1 -map_chapters 1 \
    -c copy "output/merged.mkv"

echo
echo "Done! Final file created: output/merged.mkv"