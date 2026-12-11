# Subtitle Finder

Two Bash scripts identify local subtitle files whose names no longer match the videos in the same folder. This can happen after Radarr or Sonarr replaces a video during an upgrade.

## Choose a script

| Library | Script | Default media directory |
| --- | --- | --- |
| Movies | [`movie_sub_finder.sh`](movie_sub_finder.sh) | `/mnt/user/data/media/movies` |
| TV | [`tv_sub_finder.sh`](tv_sub_finder.sh) | `/mnt/user/data/media/tv` |

The defaults suit a [TRaSH Guides](https://trash-guides.info/) style media layout on Unraid. Set `MEDIA_DIR` to the actual library path visible from the shell or container that runs the script.

## Preview and clean up

1. Open the appropriate script, set `MEDIA_DIR`, and leave `DRY_RUN=true`. Use Bash 4 or later (`mapfile` is used by the TV script) and standard shell utilities including `find`, `head`, `basename`, and `rm`.
2. From the repository root, run the appropriate command and review each `[DRY RUN] Would delete:` line.

   ```bash
   bash movie_sub_finder.sh
   bash tv_sub_finder.sh
   ```

3. To remove the listed files, set `DRY_RUN=false` in the reviewed script and rerun it with an account that can delete files in those directories. The script rescans the library and deletes candidates directly with `rm`. Set `DRY_RUN=true` again when finished.

## How files are matched

- The scripts walk the library recursively and compare files within each directory. A directory without a supported video is skipped.
- Supported video extensions are `.mkv`, `.mp4`, and `.avi`. Supported subtitle extensions are `.srt`, `.ass`, and `.sub`. Extension detection is case-insensitive.
- A subtitle is kept if its filename starts with the video's filename without the extension. The prefix check is case-sensitive. For example, `Movie.en.srt` is kept alongside `Movie.mkv`.
- The movie script checks the first video it finds in each folder and assumes one video per folder. Review multi-version folders carefully before enabling deletion. The TV script checks against every supported video in the folder.
- The scripts read paths line by line. If your library uses filenames containing backslashes, newlines, or leading or trailing whitespace, check the results carefully before enabling deletion.
