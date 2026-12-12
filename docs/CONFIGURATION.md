# Configuration

> Applies to RePruning **v0.0.8 Beta**.

Every plugin option is a switch — `0` disables the feature, `1` enables it. All of them live
in `addons/amxmodx/configs/pruning.cfg`. The cvars are registered with `create_cvar`
(AMX Mod X 1.10) with value bounds: the module switches clamp to 0..1, the log level to 0..3,
so an out-of-range value cannot break anything.

## ReGameDLL handovers (new in 0.0.8)

Three features are NOT plugin cvars anymore — ReGameDLL does them natively (cvar names
verified against the official ReGameDLL_CS README). Set them in `server.cfg` / `game.cfg`:

| Feature | Cvar | Description |
| :------ | :--- | :---------- |
| C4 give | `mp_give_player_c4 "0"` | No C4 is given to terrorists (replaces `pruning_bomb_give`). |
| Dropped weapons | `mp_item_staytime "1"` | Seconds before a dropped item is removed; 1 — it disappears almost immediately (replaces `pruning_dropweapons`). |
| Money | `mp_maxmoney "0"` | Player money stays at 0 (replaces `pruning_money`). The HUD keeps showing `$0` — ReGameDLL cannot hide it. |

These are ReGameDLL cvars: they are not affected by `amx_pruning_reload` and are not
registered by the plugin.

## Logging

All plugin events are written to `addons/amxmodx/logs/RePruning.log`. The detail level is set
with `pruning_log_level`:

| Level | What is logged |
| :---: | :------------- |
| `0` | Logging is off (WARNINGs still reach the console and `log_amx`) |
| `1` | Errors only |
| `2` | Errors and actions — the default |
| `3` | Verbose — every event |

## Cvars

| Cvar | Default | Description |
| :--- | :-----: | :---------- |
| **Logging** | | |
| `pruning_log_level` | `2` | Detail level of `addons/amxmodx/logs/RePruning.log`: `0` — off, `1` — errors only, `2` — errors and actions (default), `3` — verbose. Bounds: 0–3. |
| **Localization** | | |
| `pruning_lang` | `us` | Language of the plugin messages — the code of the folder in `addons/amxmodx/data/repruning/`: `us`, `ru`, `ua`, `kz`, `de`, `dk`, `fr`, `pl`, `se`. |
| **Buying & zones** | | |
| `pruning_buy` | `1` | Block buying: the `B` menu, all weapon / armour / grenade commands, autobuy and rebuy. |
| `pruning_buyzone_remove` | `1` | Remove buy zones (`func_buyzone`) from the map. The `$` icon disappears from the HUD as well. |
| **Bomb & plant zones** | | |
| `pruning_plantzone` | `1` | Remove bomb spots (`func_bomb_target` / `info_bomb_target`) from the map. |
| `pruning_bomb_remove` | `1` | Remove C4 entities every round: the C4 in the inventory, the dropped backpack and the planted bomb. Giving C4 is handled by ReGameDLL (`mp_give_player_c4`). |
| **HUD icons** | | |
| `pruning_icons` | `1` | Hide HUD icons: portable bomb, buy zone `$`, defuse kit, flashlight and night vision. The equipment itself keeps working. |
| **Radio & sounds** | | |
| `pruning_radio` | `1` | Block radio commands: the radio menu (`radio1/2/3`) and all voice lines ("Go go go!", "Fire in the hole!", etc.). |
| `pruning_radio_winsounds` | `1` | Keep the round-win sounds (`terwin` / `ctwin` / `rounddraw`). Set to `0` to remove them as well. |
| **Hostages & VIP** | | |
| `pruning_hostages` | `1` | Remove hostages and their rescue zones at the start of every round. For `cs_` maps. |
| `pruning_vip` | `1` | Disable the VIP logic: no VIP is assigned and the evacuation zones are removed. For `as_` maps. |
| **Effects & decals** | | |
| `pruning_effects` | `1` | Hide blood and blood sprites, bullet impact smoke, sparks, armour ricochets and debris. Gameplay effects are not touched. |
| `pruning_decals` | `1` | Do not draw bullet holes and blood decals on walls. |
| **Corpses** | | |
| `pruning_corpses` | `1` | Do not show the bodies of dead players — the `ClCorpse` message is not sent and the player disappears instantly on death. |
| **Console & hints** | | |
| `pruning_console` | `1` | Block the game messages that flood the client console. **This also blocks the console messages of other plugins.** |
| `pruning_hints` | `1` | Block the popup hints of the game (`HudText` / `HudTextPro` / `HudTextArgs`). Chat and centre messages are not affected. |
| **Modes** | | |
| `pruning_mode` | `""` | Active mode preset, set in `configs/pruning_mode_settings.cfg`. Belongs to the mode plugin. |
| `pruning_mode_auto` | `1` | Auto mode by map prefix. See Game modes. |

The plugin also registers the read-only cvars `repruning_version` and `repruning_mode_version`
with the version of the build.

Settings are applied on plugin load — edit the config and restart the server to apply them, or
use `amx_pruning_reload` to apply them without a restart.

## Important notes

- The plugin does not replace the stock cvars — it removes or disables the behaviour they
  control. The three ReGameDLL cvars in the table above are the ones it deliberately does NOT
  register anymore.
- `pruning_console` also silences the console output of other plugins. Keep it off if you rely
  on `client_print(id, print_console, ...)`.
- The ban system, the MD5 file checks and the identifier system were removed in 0.0.8 — their
  cvars, natives and configs no longer exist.
- `pruning.cfg` survives plugin updates: the old file is read as is, and the options it does
  not contain keep their default values. `amx_pruning_upgrade` appends the missing options to
  the file (the original is saved as `.bak`). A missing config is generated with defaults.
- Report problems and request features in the [issue tracker](https://github.com/DeRoPEN31/RePruning/issues).
