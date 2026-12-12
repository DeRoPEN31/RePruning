//Name: RePruning v0.0.8 Beta Edition
//Author: DeRoPEN_DEv
//Platform: ReHLDS
//Mandatory: ReHLDS 3.15.0.896-dev + ReAPI v5.29.0.359-dev + Metamod-R 1.3.0.149 + AMXModX 1.10+ + ReGameDLL 5.30.0.814-dev
//Description: Public API include for RePruning — natives and forwards for other plugins
//Reminder: #include <repruning.inc> after <amxmodx>; the library name is "repruning"
//Sites: github.com/DeRoPEN31 and dev.deropen.fun

#if defined _repruning_included
    #endinput
#endif
#define _repruning_included

// Runtime dependency: a plugin that includes this file only loads when the repruning core
// plugin is present (put pruning_info.amxx / your plugin AFTER repruning.amxx in plugins.ini).
#pragma library "repruning"

// The file-check / ban-list / identifier API of 0.0.7 and older was removed in 0.0.8:
// repruning_is_flagged, repruning_get_mismatches, repruning_clear_mismatches,
// repruning_is_banned, repruning_add_ban, repruning_remove_ban, repruning_get_ban_expiry,
// repruning_get_ban_count, repruning_get_ban_entry, repruning_is_immune,
// repruning_get_identifier and the forwards repruning_player_flagged / _banned / _unbanned
// no longer exist. The API is now limited to the server state and the module switches.

// Called after amx_pruning_reload re-read pruning.cfg and the languages — re-read anything
// you cached from the core plugin in this forward.
forward repruning_config_reloaded();

// Writes the full server report (the pruning_info output, multi-line, ^n-separated) into output[].
// Returns 1 on success. This is what the optional pruning_info.amxx plugin prints.
// DISPLAY ONLY: the text is human-oriented and partly localized — parse repruning_server_data()
// instead. Module states are plain cvars (pruning_*) — read them with cvar natives.
native repruning_server_info(output[], const maxlen);

// Machine-readable server state — key=value lines, English keys only. The FIRST line is the
// protocol version: api=2 since 0.0.8 (api=1 parsers of 0.0.7 must not parse this — the file,
// ban and identifier keys are gone). Keys: version, map, log_level, lang, lang_count,
// lang_keys, clients, rounds, warnings, errors. Returns 1 on success, 0 when the buffer
// is too small.
native repruning_server_data(output[], const maxlen);

// Runtime counters for repruning_get_stat().
enum RePruningStat
{
    RePruningStat_Warnings = 0,     // WARNINGs printed this uptime (missing modules, messages, files)
    RePruningStat_Errors,           // errors logged this uptime
    RePruningStat_Clients,          // clients currently connected
    RePruningStat_Rounds            // rounds played this map
};

// Uptime counter of the plugin, one of RePruningStat_*.
native repruning_get_stat(RePruningStat:stat);

// Number of modules RePruning manages (14) — the same list the pruninginfo command prints.
native repruning_get_module_count();

// Module index constants for repruning_get_module_state(). The indexes moved in 0.0.8:
// the money, C4 give and dropped weapons modules are handled by ReGameDLL natively
// (mp_maxmoney, mp_give_player_c4, mp_item_staytime) and are no longer part of this enum.
enum RePruningModule
{
    RePruningModule_Buy = 0,        // pruning_buy
    RePruningModule_BuyZones,       // pruning_buyzone_remove
    RePruningModule_PlantZones,     // pruning_plantzone
    RePruningModule_C4,             // pruning_bomb_remove
    RePruningModule_HudIcons,       // pruning_icons
    RePruningModule_Radio,          // pruning_radio
    RePruningModule_WinSounds,      // pruning_radio_winsounds
    RePruningModule_Hostages,       // pruning_hostages
    RePruningModule_Vip,            // pruning_vip
    RePruningModule_Effects,        // pruning_effects
    RePruningModule_Decals,         // pruning_decals
    RePruningModule_Corpses,        // pruning_corpses
    RePruningModule_ConsoleMsgs,    // pruning_console
    RePruningModule_Hints           // pruning_hints
};

// Writes the module display name (the same name the pruninginfo command prints) into name[] and
// returns its state: 1 = enabled, 0 = disabled, -1 = invalid index.
native repruning_get_module_state(RePruningModule:module, name[], const maxlen);
