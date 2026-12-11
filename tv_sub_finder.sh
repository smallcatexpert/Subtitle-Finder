#!/bin/bash
set -euo pipefail

DRY_RUN=true
MEDIA_DIR="/mnt/user/data/media/tv"

# Give relative paths an explicit prefix so find treats them as paths.
case "$MEDIA_DIR" in
    "") printf 'MEDIA_DIR must name a directory.\n' >&2; exit 1 ;;
    /*) ;;
    *) MEDIA_DIR="./$MEDIA_DIR" ;;
esac

find "$MEDIA_DIR" -type d -print0 | while IFS= read -r -d '' dir; do
    find "$dir" -maxdepth 1 -type f \( -iname "*.mkv" -o -iname "*.mp4" -o -iname "*.avi" \) -print0 | {
        videos=()
        while IFS= read -r -d '' video; do
            vidbase="${video##*/}"
            videos+=("${vidbase%.*}")
        done
        [ "${#videos[@]}" -gt 0 ] || exit 0

        find "$dir" -maxdepth 1 -type f \( -iname "*.srt" -o -iname "*.ass" -o -iname "*.sub" \) -print0 |
            while IFS= read -r -d '' sub; do
                subbase="${sub##*/}"
                match_found=false
                for vidname in "${videos[@]}"; do
                    if [[ "$subbase" == "$vidname"* ]]; then
                        match_found=true
                        break
                    fi
                done
                if [ "$match_found" = false ]; then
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
