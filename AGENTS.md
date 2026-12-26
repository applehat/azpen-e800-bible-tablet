# AGENTS.md

Read `README.md` first. Notes for whoever works on this next.

## Rules

- Never commit an APK, a Bible text or a signing key.
- Do not uninstall Lectern or clear its data without asking: Bibles the reader added live only on the tablet. Update with `adb install -r`.
- Turn vendor apps off with `pm disable-user`, never remove them. Anything `setup.sh` changes, `--undo` must put back.
- After `pm disable-user`, wait about 12 seconds before a restart. Android saves the change late, and an early restart loses it.
- Changes to the Bible reader belong in `solafide-dev/lectern`, not here.

## What was learned

- The quick settings list can't be empty: Android 13 puts its six defaults back, and does the same if none of the named buttons exists. The list has to hold at least one that works.
- A button from an app that isn't installed is dropped from the list, so install the helper before setting it.
- Between the boot logo and the Home screen Android shows "Tablet is starting" for a few seconds. That is the system's.
- `cmd package compile` on the apps made no real difference to speed. The CPU is the limit, not the GPU.

## Checked

`setup.sh`, then `--undo`, then `setup.sh` again, on one E800 from Windows with Git Bash (2026-12-25). The setup survives a restart. Not checked: a tablet fresh from the box since the script was rewritten, and Linux or macOS.
