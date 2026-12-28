# Changelog

All notable changes to this project will be documented in this file.

## DEVELOPMENT VERSION

### Highlights

### Artifacts

### Removed Artifacts

### Fixed

- `live_response/system/bpftool.yaml`: Fixed an issue where most eBPF programs were not dumped because pin names, cut to 8 characters, were used as program names. Programs are now dumped by ID, including those that are not pinned [linux].

### Tools
