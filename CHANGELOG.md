# Changelog

All notable changes to RePruning are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Nothing yet.

### Fixed

- Nothing yet.

### Changed

- Nothing yet.

### Removed

- Nothing yet.

## [0.0.9] — 2026-12-22

### Fixed

- **Stuck (infinite) round.** With plant zones and C4 removed the round can only end by time,
  and under some plugin combinations the timer reached 0.00 with the round never ending. The
  new stuck-round guard (`pruning_round_guard`, on by default, ReAPI only) checks every 2 s:
  when the gameplay timer is 8 s past its end, the bomb is not planted and the round is not
  already terminating, the round ends the standard way (CT win, Target Saved). Guard firings
  are counted: `Guard: ... | guard fired: N` in the report, `guard_fired` in
  `repruning_server_data`, `RePruningStat_GuardFired` in the API.
- **Memory leaks.** The delayed round-cleanup task is deduplicated before scheduling (rapid
  `sv_restart` loops no longer pile up duplicate 1-second tasks); the log file handle is closed
  before every reopen at map load, and the open+close-per-line fallback churn is replaced with
  a throttled retry (once per 30 s) when the handle is lost; all periodic tasks are removed on
  plugin unload; the mode plugin guards its config task the same way.

### Added

- **Compatibility support for other plugins.** The new native `repruning_set_module(module,
  state)` lets a companion plugin switch any module at runtime (a shop plugin disables
  `pruning_buy` while its own buy menu is open, an admin-log plugin disables
  `pruning_console`, and so on), and the new forward `repruning_module_changed(module, state)`
  tells other plugins whenever a module is switched by any means — config, console cvar or the
  native. When a module is disabled its message handlers are unregistered entirely: RePruning
  no longer intercepts those messages at all, so other plugins' handlers run untouched.

### Changed

- **Performance / CPU.** The 14 module states are cached and refreshed by cvar hooks instead of
  a `get_pcvar_num` call on every intercepted message and hook (hottest paths: `SVC_TEMPENTITY`
  on every bullet, `StatusIcon`, `TextMsg`); message handlers are registered on demand — a
  disabled module costs zero; log lines are buffered and flushed every 60 s (warnings and
  errors still flush immediately). A dedicated server has no GPU — the client-side render load
  drops because pruned effects, decals and icons never reach the clients.

### Removed

- **Map support.** The mode plugin no longer auto-selects presets by map prefix: the built-in
  prefix table (`ze_`/`zm_` → zm, `dr_`/`deathrun_` → deathrun, ...), the `map <prefix>
  <preset>` rules and the `pruning_mode_auto` cvar are gone. A preset is applied only when the
  admin sets `pruning_mode` manually in `pruning_mode_settings.cfg`, identically on every map.
  Old `pruning_mode_auto` / `map` lines in the settings file are ignored with a log message.
  The presets themselves (zm, deathrun, csdm, dm, pub, lasers, custom) are unchanged.

## [0.0.8-beta] — 2026-12-12

### Removed

- **The ban system is gone entirely** — cvars `pruning_bans`, `pruning_bans_ttl`,
  `pruning_bans_cleanup`, `pruning_bans_max`, `pruning_files_bantime`, `pruning_ids`; the data
  file `repruning_bans.txt`; the configs `pruning_baning.cfg` and `pruning_immunity.cfg`; the
  commands `amx_pruning_bans_export`, `amx_pruning_bans_import`, `pruningid`, `pruning_ids`;
  the natives `repruning_is_banned`, `repruning_add_ban`, `repruning_remove_ban`,
  `repruning_get_ban_expiry`, `repruning_get_ban_count`, `repruning_get_ban_entry`,
  `repruning_is_immune`, `repruning_get_identifier`; the forwards `repruning_player_banned` /
  `repruning_player_unbanned`.
- **The MD5 file check is gone entirely** — cvars `pruning_files`, `pruning_files_kick`,
  `pruning_files_fix`, `pruning_files_maxfails`; the config `pruning_files.cfg`; the engine
  consistency registration (`force_unmodified`) and the `inconsistent_file` handler with its
  MOTD fix guide; the natives `repruning_is_flagged`, `repruning_get_mismatches`,
  `repruning_clear_mismatches`; the forward `repruning_player_flagged`.
- **The Steam Cloud fix guide is gone** — the MOTD instructions and the lang keys `MOTD_*`,
  `FILE_MISMATCH`, `FIX_OPEN` (they only existed as the MD5 mismatch reaction).
- **ReGameDLL duplicates handed over to the GameDLL** (cvar names verified against the
  official ReGameDLL_CS README): C4 give → `mp_give_player_c4`, dropped weapons →
  `mp_item_staytime`, money → `mp_maxmoney`. The cvars `pruning_bomb_give`,
  `pruning_dropweapons` and `pruning_money` no longer exist; 14 modules remain — the ones
  ReGameDLL has no cvar for.

### Added

- **WARNING instead of a crash.** Everything the plugin expects but cannot guarantee is
  checked: the reapi module, the game messages (`StatusIcon`, `SendAudio`, `TextMsg`,
  `ClCorpse`, `HudText*`), the config files and the language folder. A missing piece prints
  `[RePruning] WARNING: ...` to the console, writes a `[WARN]` line to the log (mirrored into
  `log_amx`) and the plugin keeps running without that one feature. Warnings are counted:
  `Warnings total` in the report, `RePruningStat_Warnings` in the API — and they are not
  muted by `pruning_log_level 0`.

### Changed

- **The public API shrank to 5 natives + 1 forward:** `repruning_server_info`,
  `repruning_server_data` (protocol raised to `api=2`), `repruning_get_stat` (new
  `RePruningStat`: Warnings / Errors / Clients / Rounds), `repruning_get_module_count`,
  `repruning_get_module_state` (new `RePruningModule` enum with 14 entries — the indexes
  shifted); the only forward left is `repruning_config_reloaded`.
- **AMXX 1.10 style:** every cvar is registered through `create_cvar` with a description and
  value bounds (0..1 for the modules, 0..3 for the log level) — manual range validation is
  gone.
- **Performance:** the death/drop hooks are removed together with the dropped-weapons module,
  message handlers are not registered for missing messages; the core binary is ~39% smaller
  (19.9 KB vs 32.6 KB in 0.0.7).
- `pruning.cfg` is rewritten (14 modules + a ReGameDLL cvar cheat-sheet block), the mode
  presets lost the removed cvar lines, the language files were cleaned (14 of 18 keys
  removed), and the stale `docs/FILE_CHECKS.md` is deleted.

## [0.0.7-beta] — 2026-12-02

### Added

- Public API extended to 16 natives + 4 forwards (`repruning.inc` updated):
  `repruning_get_ban_entry(index, steamid[], maxlen, &expires)` — enumerates the autonomous ban
  list (SteamID and absolute expiry by index); `repruning_clear_mismatches(id)` — clears the
  client's file-mismatch counter of this session (for example after an accepted appeal);
  `repruning_get_module_count()` and `repruning_get_module_state(module, name[], maxlen)` — the
  state and display name of any of the 17 modules, addressed by the new `RePruningModule_*`
  constants; the `repruning_config_reloaded()` forward fires after `amx_pruning_reload` so
  dependent plugins can re-read the state.

### Fixed

- Enabling `pruning_files 1` at runtime now registers the file checks immediately — before, the
  cvar changed but the checks silently stayed inactive until `amx_pruning_reload` or a map change.
- A client whose banned SteamID arrives later than `client_authorized` (STEAM_ID_PENDING — common
  on no-Steam servers) no longer slips past the ban list: the check is repeated on
  `client_putinserver`, guarded by a per-client flag (no double kick, no double counting).
- The version is no longer printed as `vv0.0.6` in the reports — a hardcoded `v` before `%s`
  collided with the `v` inside the version string.

### Changed

- Performance: the `SVC_TEMPENTITY` handler (the hottest hook — every shot and impact) no longer
  reads two cvars per message; the effects/decals states are cached and updated through
  `hook_cvar_change`, and the linear array scans are replaced with `switch`.
- Performance: the log file is kept open instead of an open/close per log line, flushed after
  every write.
- Performance: a round restart no longer runs the entity cleanup twice (`RestartRound` triggers
  `CleanUpMap` internally) — one pass remains, plus the delayed pass after 1 second.
- All comments are stripped from the `.sma` sources (the config files keep theirs); the binaries
  are built from the clean files.

### Removed

- Nothing.

## [0.0.6-alpha] — 2026-11-27

### Fixed

- Crash window on map changes — the whole configuration (configs, mode preset, languages,
  ban list, immunity list) is applied on the next frame after the map load instead of inside
  the map-load frame: `server_exec()` no longer flushes the engine command buffer mid-load.
- Stack corruption on a malformed language line — a `key = text` line with a key longer than
  63 characters overflowed a stack buffer; such lines are dropped with an `[ERROR]` entry now.
- Ban TTL clamp treated hours as minutes — `pruning_bans_ttl` shortened bans 60× below the
  ceiling; the same bug hit `amx_pruning_bans_import`. Both clamp in hours now.
- Auto mode state — `amx_pruning_mode` shows the really applied mode and its source (map
  prefix auto / configured mode / nothing applied); manual `pruning_mode` /
  `pruning_mode_auto` cvar edits no longer leak to the next maps — the settings file
  restores the configured values on every map load.
- The client counter is decremented on disconnect instead of growing forever.
- The startup server print reports the actual native count (12, was 7).

### Changed

- Nothing — no new features, cvars or options; pure stabilization, a drop-in replacement
  for 0.0.5.

## [0.0.5-alpha] — 2026-11-27

### Added

- Nothing. The feature set is identical to 0.0.4 — no new features, cvars or options.

### Changed

- The version of the build is reported as `0.0.5`.

### Fixed

- The 0.0.4 build failed on the target server stack: all three plugins are recompiled against
  the exact module versions the server runs (ReHLDS 3.15.0.896-dev + ReAPI v5.29.0.359-dev +
  ReGameDLL 5.30.0.814-dev), so they load and work there.

### Removed

- Nothing.

## [0.0.4-alpha] — 2026-11-22

### Added

- Public API — `repruning.inc` with 12 natives (`repruning_is_flagged`, `repruning_get_mismatches`,
  `repruning_is_banned`, `repruning_add_ban`, `repruning_remove_ban`, `repruning_get_identifier`,
  `repruning_server_info`, `repruning_server_data`, `repruning_get_ban_expiry`,
  `repruning_get_ban_count`, `repruning_get_stat`, `repruning_is_immune`) and 3 forwards (`repruning_player_flagged`,
  `repruning_player_banned`, `repruning_player_unbanned`), so other plugins can read the state of
  the plugin, manage the ban list and react to the bans. Machine-readable counterparts for
  programmatic consumers: `repruning_server_data` (versioned `key=value` lines),
  `repruning_get_ban_expiry`, `repruning_get_ban_count` and `repruning_get_stat`, while
  `repruning_server_info` stays the display report. Because of `#pragma library "repruning"` a
  plugin that uses the API only loads when the core plugin is present.
- Autonomous ban list — `pruning_bans`, `pruning_bans_ttl`, `pruning_bans_cleanup` and
  `pruning_bans_max`: the entries expire on their own, are cleaned up automatically and the
  list is capped.
- Ban file validation and conversion — malformed and expired entries in `repruning_bans.txt` are
  dropped with a log report; the 0.0.3 format (`steamid minutes added_unix`) converts to the new
  `steamid expiry_unix` format automatically, no manual editing.
- Loud warning when file checks are enabled — switching `pruning_files` to `1` prints a prominent
  multi-line warning to the server console and the log, so the kick/ban switch is never enabled
  by accident.
- Cvar validation — `pruning_files_maxfails`, `pruning_files_bantime`, `pruning_bans_ttl` and
  `pruning_bans_max` are checked on range and clamped.
- Game mode presets — `pruning_mode_settings.amxx` applies a ready set of modules for ZM,
  DeathRun, CSDM, DM, Pub or Lasers with one cvar. Six presets ship with the release, and any
  own preset can be added as `configs/pruning_mode_<name>.cfg`.
- Identifier system — `pruningid` shows your own identifier, `pruning_ids` prints the table of
  all connected players (uid, identifier, name, status). The identifier is the SteamID, or
  `uid_<userid>` when there is no SteamID yet — the same key the plugin uses for mismatch
  tracking and bans. Controlled by `pruning_ids`.
- `pruning_info.amxx` — a standalone status command (`pruning_info` / `amx_pruning_status`)
  that only reads the state, without hooks and tasks.
- `pruninginfo` chat command — what is removed on this server, your file-check status and your
  identifier.
- `amx_pruning_reload` — reload of `pruning.cfg`, `pruning_baning.cfg`, the languages and the
  ban list.
- `BAN_REJECT` language key — the connect-time rejection reason with the auto-expiry date,
  translated into all nine languages.
- The configuration is split into `pruning.cfg` (modules, logging, language) and
  `pruning_baning.cfg` (file checks, bans, identifiers).
- Ban list export and import — `amx_pruning_bans_export [file]` writes the active entries to
  `configs/<file>` (default `repruning_bans_export.txt`), `amx_pruning_bans_import <file>` merges
  a file back with the same validation as the ban file itself: invalid and expired entries are
  skipped, `pruning_bans_ttl` and `pruning_bans_max` are applied, one save at the end.
- Immunity list — `configs/pruning_immunity.cfg`, one individual SteamID per line: a flagged
  client on the list is never added to the ban list and never passed to the engine `banid`, it is
  punished for the session only. Exposed to other plugins as `repruning_is_immune`, reloaded with
  `amx_pruning_reload`.
- Auto mode by map prefix — `pruning_mode_auto 1` (default) checks the map name on startup:
  `ze_`/`zm_` apply the zm preset, `dr_`/`deathrun_` deathrun, `dm_` dm, `csdm_` csdm,
  `de_`/`cs_`/`fy_`/`as_` pub. Own rules are `map <prefix> <preset>` lines in
  `configs/pruning_mode_settings.cfg` — the longest prefix wins, file rules override built-ins.
- The config files survive updates — the old `pruning.cfg` / `pruning_baning.cfg` is read as is,
  the options it does not contain keep their defaults and are listed in the log;
  `amx_pruning_upgrade` appends them to the file with their current values (the original is saved
  as `.bak`), and a missing config is generated with defaults.

### Changed

- The ban list stores the absolute expiry time (`steamid expiry_unix`) instead of the ban
  length, so the entries can expire on their own.
- The mode presets are read from `configs/pruning_mode_settings.cfg`, and the available presets
  are discovered automatically in `configs/`.
- `pruning_mode_settings.cfg` is parsed by the mode plugin (only `pruning_mode`,
  `pruning_mode_auto` and `map` commands) instead of being engine-executed — a `map` line can no
  longer be mistaken for the engine level-change command, and the same file now carries the map
  prefix rules.
- The `amx_pruning_status` command moved to the optional `pruning_info.amxx` plugin.
- The documentation is split — the README now holds only the description, download, installation
  and credits; the configuration, commands, modes, file checks, languages, API and repository
  structure moved to the topic files in `docs/`.
- The version of the build is reported as `0.0.4`.

### Fixed

- The dropped weapons are now removed immediately on the drop event, instead of waiting for the
  next background pass.
- The ban list and the engine `banid` only accept an individual SteamID (`STEAM_0:...`).
  Session-only identifiers (`uid_<userid>` — a client whose SteamID has not arrived yet) and
  shared pseudo-authids (`STEAM_ID_LAN`, `HLTV`) are never stored and never passed to the
  engine, so a server restart or a reused userid can never make the plugin punish an innocent
  client. A flagged client without a SteamID is punished for the session only, the log reports
  the skipped ban, and legacy ban-file entries with such keys are dropped as invalid on load.
- The core registers the `repruning` library in `plugin_natives()`, which AMXX calls at load
  time. It used to register in `plugin_init()`, which runs only after every plugin is already
  loaded, so plugins using the API failed with `bad load` — `Module/Library "repruning" required
  for plugin. Check modules.ini`. With the fix `pruning_info.amxx` loads correctly when placed
  after `repruning.amxx` in `plugins.ini`.

### Removed

- Nothing.

## [0.0.3-alpha] — 2026-11-19
### Added

- Localization — every message of the plugin is now loaded from language files in
  `addons/amxmodx/data/repruning/<code>/repruning.txt`, the language is selected with the
  `pruning_lang` cvar.
- Nine languages shipped with the release — `us`, `ru`, `ua`, `kz`, `de`, `dk`, `fr`, `pl`, `se`.
- Fallback to the English file when a key is missing in the selected language, and to the key
  name when it is missing everywhere.
- Ban memory — the banned clients are stored in `addons/amxmodx/data/repruning_bans.txt`, survive
  a restart of the server and are kicked right after the authorization.
- Drop cleanup on demand — the dropped weapons are removed immediately on the drop event,
  instead of waiting for the next background pass.

### Changed

- The platform of the plugin is ReHLDS.
- The version of the build is reported as `v0.0.3 V1`.

### Fixed

- The mixed Russian / English MOTD is gone — every text now comes from the language file.

### Removed

- Nothing.

## [0.0.2-alpha] — 2026-11-17

### Added

- Logging system with configurable levels (`pruning_log_level`), written to `addons/amxmodx/logs/RePruning.log`.
- `amx_pruning_status` command — status of the plugin, enabled modules, uptime, rounds, file checks, mismatches, kicks, bans and errors.
- File mismatch tracking per client by SteamID and user ID.
- Automatic temporary bans for repeated mismatches (`pruning_files_maxfails`, `pruning_files_bantime`).
- Steam Cloud / MD5 fix guide sent to clients with mismatched files — chat message and in-game MOTD (`pruning_files_fix`).
- Validation of `pruning_files.cfg` — malformed entries, unknown commands and missing reference files are detected and logged.
- Runtime statistics — file checks, connected clients, rounds, mismatches, kicks, bans and errors.

### Changed

- File integrity checking has been significantly expanded.
- `pruning_files.cfg` now expects paths relative to the `cstrike` folder.
- File-check errors are logged instead of failing silently.
- Startup output now includes the current map, the log level and the active file checks.

### Fixed

- Missing `pruning.cfg` is handled correctly.
- Invalid entries in `pruning_files.cfg` are skipped and reported.
- Missing reference files during the MD5 check no longer break the check.
- Steam Cloud / MD5 troubleshooting for clients with mismatched files.
- Various internal cleanup and stability improvements.

### Removed

- Nothing.

## [0.0.1-alpha] — 2026-11-16

### Added

- Buying & money — block buying, remove buy zones, zero and hide the money.
- Bomb & plant zones — remove bomb spots, block the C4 handover, remove C4 entities.
- HUD icons — hide the bomb, buy zone, defuse kit, flashlight and night vision icons.
- Radio & sounds — block the radio menu and voice lines, optionally keep round-win sounds.
- Hostages & VIP — remove hostages, disable the VIP logic.
- Effects & decals — hide blood, impact smoke, sparks, debris and wall decals.
- Corpses — hide the bodies of dead players.
- Dropped weapons — clean up dropped guns and defuse kits.
- Console & hints — silence noisy console messages and HUD hint popups.
- File checks — verify client files by MD5 against a server-side list.
- `pruning.cfg` with all options documented inline.
- `pruning_files.cfg` — template for the client file check list.

### Fixed

- Nothing yet — first alpha release.

### Changed

- Nothing yet.

### Removed

- Nothing yet.

[Unreleased]: https://github.com/DeRoPEN31/RePruning/compare/0.0.8...HEAD
[0.0.9-beta]: https://github.com/DeRoPEN31/RePruning/releases/tag/0.0.9
[0.0.8-beta]: https://github.com/DeRoPEN31/RePruning/releases/tag/0.0.8
[0.0.7-beta]: https://github.com/DeRoPEN31/RePruning/releases/tag/0.0.7
[0.0.6-alpha]: https://github.com/DeRoPEN31/RePruning/releases/tag/0.0.6
[0.0.5-alpha]: https://github.com/DeRoPEN31/RePruning/releases/tag/0.0.5
[0.0.4-alpha]: https://github.com/DeRoPEN31/RePruning/releases/tag/0.0.4
[0.0.3-alpha]: https://github.com/DeRoPEN31/RePruning/releases/tag/0.0.3
[0.0.2-alpha]: https://github.com/DeRoPEN31/RePruning/releases/tag/0.0.2
[0.0.1-alpha]: https://github.com/DeRoPEN31/RePruning/releases/tag/0.0.1
