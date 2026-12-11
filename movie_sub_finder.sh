#!/bin/bash
set -euo pipefail

DRY_RUN=true
MEDIA_DIR="/mnt/user/data/media/movies"

# Give relative paths an explicit prefix so find treats them as paths.
case "$MEDIA_DIR" in
    "") printf 'MEDIA_DIR must name a directory.\n' >&2; exit 1 ;;
    /*) ;;
    *) MEDIA_DIR="./$MEDIA_DIR" ;;
esac

find "$MEDIA_DIR" -type d -print0 | while IFS= read -r -d '' dir; do
    # Use the first supported video in each folder.
    find "$dir" -maxdepth 1 -type f \( -iname "*.mkv" -o -iname "*.mp4" -o -iname "*.avi" \) -print0 -quit | {
        IFS= read -r -d '' video || exit 0
        vidbase="${video##*/}"
        vidname="${vidbase%.*}"

        find "$dir" -maxdepth 1 -type f \( -iname "*.srt" -o -iname "*.ass" -o -iname "*.sub" \) -print0 |
            while IFS= read -r -d '' sub; do
                subbase="${sub##*/}"
                if [[ "$subbase" != "$vidname"* ]]; then
                    if [ "$DRY_RUN" = true ]; then
                        printf '[DRY RUN] Would delete: %q\n' "$sub"
                    else
                        printf 'Deleting: %q\n' "$sub"
                        rm -- "$sub"
                    fi
                fi
            done
    }
done
