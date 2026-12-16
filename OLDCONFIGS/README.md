# OLDCONFIGS

Archived on 2026-12-01 during the local-AI configuration cleanup. Nothing in
this directory is used by the current Strata/OpenCode launcher. No archived
file was deleted.

## Current configuration left in place

- Strata model config: `/home/rhy/Strata-HotRod/strata-qwen-iq3_s.json`
- VRAM reserve config: `/home/rhy/Strata-HotRod/vram-reserve.json`
- OpenCode config: `/home/rhy/.config/opencode/opencode.json`
- Desktop launcher: `/home/rhy/.local/share/applications/strata-opencode-starter.desktop`
- Launcher scripts: `/home/rhy/.local/bin/strata-opencode-menu` and
  `/home/rhy/.local/bin/strata-opencode-starter`

The active OpenCode provider is `strata`, using
`strata/qwen3.8-flash-next-iq3_s` at `127.0.0.1:8080`.

## Archive layout

- `strata/`: superseded single-GPU, split, peer, speculative-decoding, and
  backup JSON configurations, plus the old `run-iq3_s.sh` launcher.
- `opencode/backups/`: old OpenCode configuration files.
- `opencode/opencode.json.before-stale-provider-cleanup-20261201`: snapshot of
  the live OpenCode config before removing the obsolete `qwen38-local` and
  `qwen38-flash` provider definitions.
- `launchers/applications/`: obsolete desktop entries.
- `launchers/bin/`: obsolete llama.cpp launcher scripts and their backups.
- `launchers/share/qwen-opencode-launcher/`: the older Qwen stack launcher.

## Restore paths

Files under `strata/` came from `/home/rhy/Strata-HotRod/`. OpenCode backup
files came from `/home/rhy/.config/opencode/`. Launcher files preserve their
original subtrees beneath `launchers/`: `applications` maps to
`/home/rhy/.local/share/applications`, `bin` maps to `/home/rhy/.local/bin`,
and `share` maps to `/home/rhy/.local/share`.

To restore the two removed OpenCode provider definitions, first save the
current config, then copy
`opencode/opencode.json.before-stale-provider-cleanup-20261201` back to
`/home/rhy/.config/opencode/opencode.json`.
