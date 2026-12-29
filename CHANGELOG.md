# Changelog

All notable changes to this project will be documented in this file.

## DEVELOPMENT VERSION

### Highlights

### Artifacts

- `files/applications/ai_tools/aider.yaml`: Added collection of Aider configuration, history files and user directory [linux, macos].
- `files/applications/ai_tools/windsurf.yaml`: Added collection of Windsurf / Devin Desktop data, settings, logs and Devin extension manifests [linux, macos].
- `files/applications/ai_tools/zed.yaml`: Added collection of Zed configuration, agent threads, conversations, prompts, databases, external agents and logs [linux, macos].
- `files/packages/brew.yaml`: Added collection of Homebrew installation receipts for formulae and casks in the default Apple Silicon and Intel locations [macos].
- `live_response/packages/brew.yaml`: Added a report listing all installed Homebrew formulae and casks with their versions. The existing report for formulae with multiple versions is unchanged [macos].

### Removed Artifacts

### Fixed

- `--start-date` and `--end-date` now use local midnight for the inclusive start and exclusive end of the collection period. Both options accept today's date.
- UAC now rejects invalid calendar dates and no longer reports a numeric comparison error when `--end-date` is used alone.
- `live_response/system/bpftool.yaml`: Fixed an issue where most eBPF programs were not dumped because pin names, cut to 8 characters, were used as program names. Programs are now dumped by ID, including those that are not pinned [linux].
- `--artifacts list` and `uac.log` now report zero when no artifacts match the selected operating system.
- `files/applications/photos.yaml`: Fixed an issue where the Photos database was not collected due to the unquoted space in `Photos Library.photoslibrary` [macos].

### Tools
