# API for other plugins

> Applies to RePruning **v0.0.8 Beta**.

The core plugin exposes a library called `repruning`. Put `repruning.inc` into
`addons/amxmodx/scripting/include/` and include it after `<amxmodx>`:

```cpp
#include <amxmodx>
#include <repruning>
```

Because of `#pragma library "repruning"` the plugin that includes the file only loads when the
core plugin is present — it refuses to load instead of half-working. Put such plugins AFTER
`repruning.amxx` in `plugins.ini`.

The file-check / ban-list / identifier API of 0.0.7 and older was removed in 0.0.8: the
`repruning_is_flagged`, `repruning_get_mismatches`, `repruning_clear_mismatches`,
`repruning_is_banned`, `repruning_add_ban`, `repruning_remove_ban`, `repruning_get_ban_expiry`,
`repruning_get_ban_count`, `repruning_get_ban_entry`, `repruning_is_immune`,
`repruning_get_identifier` natives and the `repruning_player_flagged` / `_banned` / `_unbanned`
forwards no longer exist. The API is now limited to the server state and the module switches.

## Natives

| Native | Description |
| :----- | :---------- |
| `repruning_server_info(output[], maxlen)` | Writes the full server report — the same output as `pruning_info`. Display only: the text is human-oriented and partly localized. |
| `repruning_server_data(output[], maxlen)` | Machine-readable server state — `key=value` lines, English keys only. The FIRST line is the protocol version: `api=2` since 0.0.8 (`api=1` parsers of 0.0.7 must not parse it). Keys: `version`, `map`, `log_level`, `lang`, `lang_count`, `lang_keys`, `clients`, `rounds`, `warnings`, `errors`. Returns `1` on success, `0` when the buffer is too small. |
| `repruning_get_stat(stat)` | Uptime counter, one of `RePruningStat_*`: `Warnings` (WARNINGs printed this uptime), `Errors`, `Clients`, `Rounds`. |
| `repruning_get_module_count()` | Number of modules RePruning manages (14) — the same list the `pruninginfo` command prints. |
| `repruning_get_module_state(module, name[], maxlen)` | Writes the module display name into `name[]` and returns its state: `1` enabled, `0` disabled, `-1` invalid index. Address modules with the `RePruningModule_*` constants from `repruning.inc` (`RePruningModule_Buy`, `RePruningModule_BuyZones`, ... `RePruningModule_Hints`). The indexes moved in 0.0.8: money, C4 give and dropped weapons are handled by ReGameDLL natively (`mp_maxmoney`, `mp_give_player_c4`, `mp_item_staytime`) and are no longer part of the enum. |

Module states are also plain cvars (`pruning_*`, 0/1) — read them with cvar natives if you
prefer; the natives above expose the same state by index.

## Forwards

| Forward | Description |
| :------ | :---------- |
| `repruning_config_reloaded()` | Called after `amx_pruning_reload` re-read `pruning.cfg` and the languages — re-read anything you cached from the core plugin. |
