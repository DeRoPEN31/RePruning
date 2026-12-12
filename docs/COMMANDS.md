# Commands

> Applies to RePruning **v0.0.8 Beta**.

| Command | Access | Description |
| :------ | :----- | :---------- |
| `pruninginfo` | everyone | Console command — two lists: what is removed on this server and what is left as is. |
| `amx_pruning_reload` | `ADMIN_CFG` | Reload `pruning.cfg` and the languages. |
| `amx_pruning_upgrade` | `ADMIN_CFG` | Append options missing from `pruning.cfg` (for example the ones added by a plugin update) with their current values — the original file is kept as `.bak`. |
| `amx_pruning_mode` | `ADMIN_CFG` | Show the active mode, its source and the available presets. |
| `amx_pruning_mode_reload` | `ADMIN_CFG` | Re-read `pruning_mode_settings.cfg` and re-apply the mode. |
| `pruning_info` | `ADMIN_CFG` | Full server report — modules, ReGameDLL handovers, warnings. Needs `pruning_info.amxx`. |
| `amx_pruning_status` | `ADMIN_CFG` | Alias of `pruning_info`. Needs `pruning_info.amxx`. |

The ban-list commands (`amx_pruning_bans_export` / `amx_pruning_bans_import`) and the
identifier commands (`pruningid` / `pruning_ids`) were removed in 0.0.8 together with the
ban system.

`pruning_info` and `amx_pruning_status` are provided by the optional `pruning_info.amxx`
plugin — add it to `plugins.ini` after `repruning`. The command only reads the server state:
no hooks, no tasks, nothing else — it is safe to enable or remove at any time.
