//Name: RePruning v0.0.9 Beta Edition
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

#pragma library "repruning"

forward repruning_config_reloaded();

forward repruning_module_changed(module, state);

native repruning_server_info(output[], const maxlen);

native repruning_server_data(output[], const maxlen);

enum RePruningStat
{
    RePruningStat_Warnings = 0,     // WARNINGs printed this uptime (missing modules, messages, files)
    RePruningStat_Errors,           // errors logged this uptime
    RePruningStat_Clients,          // clients currently connected
    RePruningStat_Rounds,           // rounds played this map
    RePruningStat_GuardFired        // times the stuck-round guard ended a hung round (new in 0.0.9)
};

native repruning_get_stat(RePruningStat:stat);

native repruning_get_module_count();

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

native repruning_get_module_state(RePruningModule:module, name[], const maxlen);

native repruning_set_module(RePruningModule:module, state);
