# Repository layout and plugins

> Applies to RePruning **v0.0.8 Beta**.

## Repository layout

```
addons/amxmodx/configs/pruning.cfg                — main configuration (14 modules + logging + language)
addons/amxmodx/configs/pruning_mode_settings.cfg  — mode selector and map prefix rules
addons/amxmodx/configs/pruning_mode_*.cfg         — mode presets
addons/amxmodx/data/repruning/<lang>/             — language files, one folder per language
source/repruning.sma                              — core plugin source
source/pruning_mode_settings.sma                  — mode presets source
source/pruning_info.sma                           — status report plugin source
source/repruning.inc                              — public API for other plugins
```

The `pruning_baning.cfg`, `pruning_files.cfg` and `pruning_immunity.cfg` files of 0.0.7 were
removed in 0.0.8 together with the ban system and the MD5 file checks.

## Plugins

| Plugin | File | Required | Description |
| :----- | :--- | :------: | :---------- |
| RePruning | `repruning.amxx` | yes | The core plugin — the 14 pruning modules, the ReGameDLL handovers and the public API. |
| RePruning Mode Settings | `pruning_mode_settings.amxx` | no | Applies a ready preset for ZM, DeathRun, CSDM, DM, Pub or Lasers — manually with one cvar or automatically by the map prefix. |
| RePruning Info | `pruning_info.amxx` | no | Adds the `pruning_info` / `amx_pruning_status` command with the full server report. |

The load order in `plugins.ini` matters — `repruning` first, the optional plugins after it. The
mode plugin applies its preset on `plugin_cfg`, so it has to be loaded after the core one.
