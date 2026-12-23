#include <amxmodx>
#include <engine>
#include <fakemeta>
#include <reapi>

#define PLUGIN  "RePruning"
#define VERSION "v0.0.9 Beta Edition"
#define AUTHOR  "DeRoPEN_DEv"

#define LOG_ERROR   1
#define LOG_INFO    2
#define LOG_DEBUG   3

#define CLASS_BUYZONE       "func_buyzone"
#define CLASS_BOMB_TARGET   "func_bomb_target"
#define CLASS_BOMB_TARGET2  "info_bomb_target"
#define CLASS_HOSTAGE       "hostage_entity"
#define CLASS_HOSTAGE_RESC  "func_hostage_rescue"
#define CLASS_VIP_ZONE      "func_vip_safetyzone"
#define CLASS_VIP_START     "info_vip_start"
#define CLASS_WEAPONBOX     "weaponbox"
#define CLASS_WEAPON_C4     "weapon_c4"
#define CLASS_GRENADE       "grenade"

#define MSGH_ICON       0
#define MSGH_AUDIO      1
#define MSGH_CONSOLE    2
#define MSGH_CORPSE     3
#define MSGH_TE         4
#define MSGH_COUNT      5

#define TASK_CLEAN      3101
#define TASK_GUARD      3102
#define TASK_FLUSH      3103

#define GUARD_GRACE_SEC 8.0
#define LOG_FLUSH_SEC   60.0
#define LOG_RETRY_SEC   30

new g_pBuy, g_pBuyZoneRemove, g_pPlantZone, g_pBombRemove;
new g_pIcons, g_pRadio, g_pRadioWinSounds;
new g_pHostages, g_pVip;
new g_pEffects, g_pDecals;
new g_pCorpses, g_pConsole, g_pHints;
new g_pLogLevel;
new g_pRoundGuard;

new g_szLogPath[128];
new g_iErrCount, g_iWarnCount;
new g_iClientsConnected;
new g_iRounds;
new g_iGuardFired;
new g_iStartSystime;
new g_iUnflushed;
new g_iLastLogRetry;

new Trie:g_tLang;
new g_iLangCount, g_iLangKeys;
new g_pLang;
new Trie:g_tCfgSeen;
new g_hFwdReloaded, g_iFwdRet;
new g_hFwdModuleChanged;

new g_iMsgStatusIcon, g_iMsgSendAudio;
new g_iMsgTextMsg, g_iMsgClCorpse;
new g_iMsgHudText, g_iMsgHudTextPro, g_iMsgHudTextArgs;
new g_hMsg[MSGH_COUNT];
new g_hHud[3];
new bool:g_bMsgOn[MSGH_COUNT];
new g_hLogFile;
new bool:g_bReapi;

new g_iMod[14];

static const g_szCfgMain[][24] = {
    "pruning_buy", "pruning_buyzone_remove", "pruning_plantzone", "pruning_bomb_remove",
    "pruning_icons", "pruning_radio", "pruning_radio_winsounds", "pruning_hostages",
    "pruning_vip", "pruning_effects", "pruning_decals", "pruning_corpses",
    "pruning_console", "pruning_hints", "pruning_log_level", "pruning_lang",
    "pruning_round_guard"
};

new g_pModules[14];

static const g_szModuleNames[][] = { "buy", "buyzones", "plantzones", "C4", "HUD icons",
    "radio", "win sounds", "hostages", "VIP", "blood/effects", "decals", "corpses",
    "console msgs", "hints" };

static const g_szMsgCb[MSGH_COUNT][] = { "Message_StatusIcon", "Message_SendAudio",
    "Message_TextMsg", "Message_ClCorpse", "Message_TempEntity" };

enum
{
    RePruningModule_Buy = 0,
    RePruningModule_BuyZones,
    RePruningModule_PlantZones,
    RePruningModule_C4,
    RePruningModule_HudIcons,
    RePruningModule_Radio,
    RePruningModule_WinSounds,
    RePruningModule_Hostages,
    RePruningModule_Vip,
    RePruningModule_Effects,
    RePruningModule_Decals,
    RePruningModule_Corpses,
    RePruningModule_ConsoleMsgs,
    RePruningModule_Hints
};

public plugin_init()
{
    register_plugin(PLUGIN, VERSION, AUTHOR);

    register_cvar("repruning_version", VERSION, FCVAR_SERVER | FCVAR_SPONLY);

    g_pBuy            = create_cvar("pruning_buy",             "1", FCVAR_NONE,
        "Disable buying: buy menu, weapon/ammo commands, autobuy/rebuy", true, 0.0, true, 1.0);
    g_pBuyZoneRemove  = create_cvar("pruning_buyzone_remove",  "1", FCVAR_NONE,
        "Remove buy zones (func_buyzone)", true, 0.0, true, 1.0);
    g_pPlantZone      = create_cvar("pruning_plantzone",       "1", FCVAR_NONE,
        "Remove bomb sites (func_bomb_target / info_bomb_target)", true, 0.0, true, 1.0);
    g_pBombRemove     = create_cvar("pruning_bomb_remove",     "1", FCVAR_NONE,
        "Remove all C4 entities (inventory, dropped backpack, planted bomb) every round", true, 0.0, true, 1.0);
    g_pIcons          = create_cvar("pruning_icons",           "1", FCVAR_NONE,
        "Hide HUD icons (C4, buy zone, defuser, flashlight, nightvision)", true, 0.0, true, 1.0);
    g_pRadio          = create_cvar("pruning_radio",           "1", FCVAR_NONE,
        "Block radio commands and radio voice lines", true, 0.0, true, 1.0);
    g_pRadioWinSounds = create_cvar("pruning_radio_winsounds", "1", FCVAR_NONE,
        "Keep round win sounds (terwin/ctwin/rounddraw) when pruning_radio is enabled (0 = disable)", true, 0.0, true, 1.0);
    g_pHostages       = create_cvar("pruning_hostages",        "1", FCVAR_NONE,
        "Remove hostages and hostage rescue zones", true, 0.0, true, 1.0);
    g_pVip            = create_cvar("pruning_vip",             "1", FCVAR_NONE,
        "Disable VIP mode and remove VIP escape zones", true, 0.0, true, 1.0);
    g_pEffects        = create_cvar("pruning_effects",         "1", FCVAR_NONE,
        "Disable blood sprites, bullet impact smoke, sparks, and ricochets", true, 0.0, true, 1.0);
    g_pDecals         = create_cvar("pruning_decals",          "1", FCVAR_NONE,
        "Disable bullet holes and blood decals on walls", true, 0.0, true, 1.0);
    g_pCorpses        = create_cvar("pruning_corpses",         "1", FCVAR_NONE,
        "Remove player corpses on death", true, 0.0, true, 1.0);
    g_pConsole        = create_cvar("pruning_console",         "1", FCVAR_NONE,
        "Block default game messages and plugin prints in the client console", true, 0.0, true, 1.0);
    g_pHints          = create_cvar("pruning_hints",           "1", FCVAR_NONE,
        "Block popup game hints (HudText/HudTextPro/HudTextArgs)", true, 0.0, true, 1.0);
    g_pLogLevel       = create_cvar("pruning_log_level",       "2", FCVAR_NONE,
        "Logging: 0 = off, 1 = errors only, 2 = errors + actions, 3 = verbose (addons/amxmodx/logs/RePruning.log)",
        true, 0.0, true, 3.0);
    g_pLang           = create_cvar("pruning_lang",            "us", FCVAR_NONE,
        "Console language of plugin messages: folder code from data/repruning (us, ru, ua, kz, de, dk, fr, pl, se)");
    g_pRoundGuard     = create_cvar("pruning_round_guard",     "1", FCVAR_NONE,
        "Stuck-round guard: end the round ~8s after the round timer passed 0.00 if the game never ended it (requires ReAPI). 0 = disable",
        true, 0.0, true, 1.0);

    g_pModules[0] = g_pBuy;
    g_pModules[1] = g_pBuyZoneRemove;
    g_pModules[2] = g_pPlantZone;
    g_pModules[3] = g_pBombRemove;
    g_pModules[4] = g_pIcons;
    g_pModules[5] = g_pRadio;
    g_pModules[6] = g_pRadioWinSounds;
    g_pModules[7] = g_pHostages;
    g_pModules[8] = g_pVip;
    g_pModules[9] = g_pEffects;
    g_pModules[10] = g_pDecals;
    g_pModules[11] = g_pCorpses;
    g_pModules[12] = g_pConsole;
    g_pModules[13] = g_pHints;

    SyncModules();
    for (new i = 0; i < sizeof(g_pModules); i++)
        hook_cvar_change(g_pModules[i], "OnModuleCvar");

    static const szBuyCmds[][] = {
        "buy", "buyequip",
        "glock", "usp", "p228", "deagle", "elite", "fn57",
        "m3", "xm1014", "mac10", "tmp", "mp5navy", "ump45", "p90",
        "galil", "famas", "ak47", "m4a1", "sg552", "aug",
        "scout", "sg550", "g3sg1", "awp", "m249",
        "vest", "vesthelm", "flash", "hegren", "sgren",
        "defuser", "nvgs", "shield",
        "primammo", "secammo", "buyammo1", "buyammo2",
        "cl_autobuy", "cl_setautobuy", "cl_autorebuy", "cl_setrebuy"
    };
    for (new i = 0; i < sizeof(szBuyCmds); i++)
        register_clcmd(szBuyCmds[i], "ClCmd_Buy");

    register_clcmd("radio1", "ClCmd_Radio");
    register_clcmd("radio2", "ClCmd_Radio");
    register_clcmd("radio3", "ClCmd_Radio");

    if (is_module_loaded("reapi")) {
        g_bReapi = true;

        RegisterHookChain(RG_CBasePlayer_MakeVIP,         "OnMakeVIP_Pre",        false);
        RegisterHookChain(RG_CBasePlayer_Radio,           "OnRadio_Pre",          false);
        RegisterHookChain(RG_BuyItem,                     "OnBuyItem_Pre",        false);
        RegisterHookChain(RG_BuyWeaponByWeaponID,         "OnBuyWeapon_Pre",      false);
        RegisterHookChain(RG_BuyGunAmmo,                  "OnBuyGunAmmo_Pre",     false);

        RegisterHookChain(RG_CSGameRules_RestartRound,    "OnRestartRound_Post",  true);
        RegisterHookChain(RG_CSGameRules_CleanUpMap,      "OnCleanUpMap_Post",    true);
    } else {
        Pruning_Warn("reapi module is not loaded — hook-based features are disabled (buy hooks, VIP, radio hook, round-restart cleanup, round guard); message-based modules still work and the entity cleanup runs at map start only");
    }

    g_iMsgStatusIcon   = get_user_msgid("StatusIcon");
    g_iMsgSendAudio    = get_user_msgid("SendAudio");
    g_iMsgTextMsg      = get_user_msgid("TextMsg");
    g_iMsgClCorpse     = get_user_msgid("ClCorpse");
    g_iMsgHudText      = get_user_msgid("HudText");
    g_iMsgHudTextPro   = get_user_msgid("HudTextPro");
    g_iMsgHudTextArgs  = get_user_msgid("HudTextArgs");

    if (!g_iMsgStatusIcon) Pruning_Warn("game message 'StatusIcon' not found — module 'HUD icons' stays inactive");
    if (!g_iMsgSendAudio)  Pruning_Warn("game message 'SendAudio' not found — module 'radio' blocks commands only");
    if (!g_iMsgTextMsg)    Pruning_Warn("game message 'TextMsg' not found — module 'console msgs' stays inactive");
    if (!g_iMsgClCorpse)   Pruning_Warn("game message 'ClCorpse' not found — module 'corpses' stays inactive");

    if (!g_iMsgHudText && !g_iMsgHudTextPro && !g_iMsgHudTextArgs)
        Pruning_Warn("game messages 'HudText'/'HudTextPro'/'HudTextArgs' not found — module 'hints' stays inactive");

    UpdateMsgHooks();

    register_concmd("amx_pruning_reload", "ConCmd_Reload", ADMIN_CFG, " - reload pruning.cfg and languages");
    register_concmd("amx_pruning_upgrade", "ConCmd_Upgrade", ADMIN_CFG, " - append options missing from pruning.cfg with their current values");
    register_clcmd("pruninginfo", "ClCmd_PlayerInfo", 0, " - what is removed on this server");

    g_tLang = TrieCreate();
    g_tCfgSeen = TrieCreate();

    g_hFwdReloaded = CreateMultiForward("repruning_config_reloaded", ET_IGNORE);
    g_hFwdModuleChanged = CreateMultiForward("repruning_module_changed", ET_IGNORE, FP_CELL, FP_CELL);

    set_task(2.0, "Task_RoundGuard", TASK_GUARD, _, _, "b");
    set_task(LOG_FLUSH_SEC, "Task_LogFlush", TASK_FLUSH, _, _, "b");
}

public plugin_natives()
{
    register_library("repruning");

    register_native("repruning_server_info", "Native_ServerInfo");
    register_native("repruning_server_data", "Native_ServerData");
    register_native("repruning_get_stat", "Native_GetStat");
    register_native("repruning_get_module_count", "Native_GetModuleCount");
    register_native("repruning_get_module_state", "Native_GetModuleState");
    register_native("repruning_set_module", "Native_SetModule");
}

public plugin_cfg()
{
    set_task(0.1, "Task_Config");
}

public Task_Config()
{
    new szLogsDir[96], szFmt[192], szMsg[224];
    get_localinfo("amxx_logsdir", szLogsDir, charsmax(szLogsDir));
    formatex(g_szLogPath, charsmax(g_szLogPath), "%s/RePruning.log", szLogsDir);

    if (g_hLogFile) {
        fflush(g_hLogFile);
        fclose(g_hLogFile);
        g_hLogFile = 0;
    }
    g_hLogFile = fopen(g_szLogPath, "at");
    g_iLastLogRetry = 0;
    g_iStartSystime = get_systime();

    new szCfgDir[96], szCfgFile[128];
    get_localinfo("amxx_configsdir", szCfgDir, charsmax(szCfgDir));

    ExecConfig(szCfgDir, szCfgFile, charsmax(szCfgFile), "pruning.cfg");
    CfgCheckFile("pruning.cfg", g_szCfgMain, sizeof(g_szCfgMain), 0);

    PerformCleanup();
    LoadLanguages();

    Lang("INIT_1", szMsg, charsmax(szMsg));
    server_print("[RePruning] %s", szMsg);
    Lang("INIT_2", szMsg, charsmax(szMsg));
    server_print("[RePruning] %s", szMsg);
    Lang("INIT_3", szFmt, charsmax(szFmt));
    formatex(szMsg, charsmax(szMsg), szFmt, VERSION);
    server_print("[RePruning] %s", szMsg);
    server_print("[RePruning] API: 6 natives + 2 forwards registered — include <repruning.inc> (library repruning)");

    new szMap[48];
    get_mapname(szMap, charsmax(szMap));
    Pruning_Log(LOG_INFO, "===== RePruning %s | map %s | log level %d | languages %d | warnings %d =====",
        VERSION, szMap, get_pcvar_num(g_pLogLevel), g_iLangCount, g_iWarnCount);
    Pruning_Log(LOG_INFO, "api: 6 natives + 2 forwards registered (library repruning, source/repruning.inc)");
    Pruning_Log(LOG_INFO, "round guard: %s | ReAPI hooks: %s",
        get_pcvar_num(g_pRoundGuard) ? "armed" : "off", g_bReapi ? "active" : "inactive");
    Pruning_Log(LOG_INFO, "ReGameDLL handovers: C4 give -> mp_give_player_c4 | dropped weapons -> mp_item_staytime | money -> mp_maxmoney");
}

ExecConfig(const szDir[], szBuf[], iLen, const szName[])
{
    formatex(szBuf, iLen, "%s/%s", szDir, szName);

    if (file_exists(szBuf)) {
        server_cmd("exec %s", szBuf);
        server_exec();
        return 1;
    }

    if (CfgGenerate(szName, szBuf)) {
        server_cmd("exec %s", szBuf);
        server_exec();
        Pruning_Log(LOG_INFO, "configs/%s was missing — generated with the default values, safe to edit", szName);
        return 1;
    }

    Pruning_Warn("configs/%s not found and could not be generated — default values are used", szName);
    return 0;
}

SyncModules()
{
    for (new i = 0; i < sizeof(g_pModules); i++)
        g_iMod[i] = get_pcvar_num(g_pModules[i]) ? 1 : 0;
}

public OnModuleCvar(const iPcvar, const szOldValue[], const szNewValue[])
{
    for (new i = 0; i < sizeof(g_pModules); i++) {
        if (g_pModules[i] != iPcvar)
            continue;

        g_iMod[i] = str_to_num(szNewValue) ? 1 : 0;
        UpdateMsgHooks();
        ExecuteForward(g_hFwdModuleChanged, g_iFwdRet, i, g_iMod[i]);
        break;
    }
}

SetMsgHook(iSlot, iMsgId, bool:bOn)
{
    if (!iMsgId)
        return;

    if (bOn && !g_bMsgOn[iSlot]) {
        g_hMsg[iSlot] = register_message(iMsgId, g_szMsgCb[iSlot]);
        g_bMsgOn[iSlot] = true;
    } else if (!bOn && g_bMsgOn[iSlot]) {
        unregister_message(iMsgId, g_hMsg[iSlot]);
        g_bMsgOn[iSlot] = false;
    }
}

SetHudHooks(bool:bOn)
{
    new iIds[3];
    iIds[0] = g_iMsgHudText;
    iIds[1] = g_iMsgHudTextPro;
    iIds[2] = g_iMsgHudTextArgs;

    for (new i = 0; i < 3; i++) {
        if (!iIds[i])
            continue;

        if (bOn && !g_hHud[i]) {
            g_hHud[i] = register_message(iIds[i], "Message_HudText");
        } else if (!bOn && g_hHud[i]) {
            unregister_message(iIds[i], g_hHud[i]);
            g_hHud[i] = 0;
        }
    }
}

UpdateMsgHooks()
{
    SetMsgHook(MSGH_ICON,    g_iMsgStatusIcon, bool:g_iMod[RePruningModule_HudIcons]);
    SetMsgHook(MSGH_AUDIO,   g_iMsgSendAudio,  bool:g_iMod[RePruningModule_Radio]);
    SetMsgHook(MSGH_CONSOLE, g_iMsgTextMsg,    bool:g_iMod[RePruningModule_ConsoleMsgs]);
    SetMsgHook(MSGH_CORPSE,  g_iMsgClCorpse,   bool:g_iMod[RePruningModule_Corpses]);
    SetMsgHook(MSGH_TE,      SVC_TEMPENTITY,   bool:(g_iMod[RePruningModule_Effects] || g_iMod[RePruningModule_Decals]));
    SetHudHooks(bool:g_iMod[RePruningModule_Hints]);
}

public ClCmd_Buy(id)
{
    return g_iMod[RePruningModule_Buy] ? PLUGIN_HANDLED : PLUGIN_CONTINUE;
}

public OnBuyItem_Pre(const id, iSlot)
{
    if (g_iMod[RePruningModule_Buy])
        return HC_SUPERCEDE;
    return HC_CONTINUE;
}

public OnBuyWeapon_Pre(const id, WeaponIdType:weaponID)
{
    if (g_iMod[RePruningModule_Buy]) {
        SetHookChainReturn(ATYPE_CLASSPTR, 0);
        return HC_SUPERCEDE;
    }
    return HC_CONTINUE;
}

public OnBuyGunAmmo_Pre(const id, const weaponEnt, const bool:blinkMoney)
{
    if (g_iMod[RePruningModule_Buy]) {
        SetHookChainReturn(ATYPE_BOOL, false);
        return HC_SUPERCEDE;
    }
    return HC_CONTINUE;
}

public OnRadio_Pre(const id, const szMsgId[], const szVerbose[], pitch, const bool:showIcon)
{
    if (g_iMod[RePruningModule_Radio])
        return HC_SUPERCEDE;
    return HC_CONTINUE;
}

public ClCmd_Radio(id)
{
    return g_iMod[RePruningModule_Radio] ? PLUGIN_HANDLED : PLUGIN_CONTINUE;
}

public Message_SendAudio(iMsgId, iDest, iEnt)
{
    new szSample[64];
    get_msg_arg_string(1, szSample, charsmax(szSample));

    if (szSample[0] != '!')
        return PLUGIN_CONTINUE;

    if (IsRoundWinSound(szSample))
        return g_iMod[RePruningModule_WinSounds] ? PLUGIN_CONTINUE : PLUGIN_HANDLED;

    if (g_iMod[RePruningModule_Radio])
        return PLUGIN_HANDLED;

    return PLUGIN_CONTINUE;
}

IsRoundWinSound(const szSample[])
{
    if (equal(szSample, "!MRAD_terwin") || equal(szSample, "!MRAD_ctwin"))
        return true;
    if (equal(szSample, "!MRAD_rounddraw"))
        return true;
    return false;
}

public Message_StatusIcon(iMsgId, iDest, iEnt)
{
    if (g_iMod[RePruningModule_HudIcons])
        return PLUGIN_HANDLED;
    return PLUGIN_CONTINUE;
}

public OnMakeVIP_Pre(const id)
{
    if (g_iMod[RePruningModule_Vip])
        return HC_SUPERCEDE;
    return HC_CONTINUE;
}

public OnRestartRound_Post()
{
    g_iRounds++;

    remove_task(TASK_CLEAN);
    set_task(1.0, "Task_DelayedClean", TASK_CLEAN);
}

public OnCleanUpMap_Post()
{
    PerformCleanup();
}

public Task_DelayedClean()
{
    PerformCleanup();
}

PerformCleanup()
{
    if (get_pcvar_num(g_pBuyZoneRemove))
        RemoveEntitiesByClass(CLASS_BUYZONE);

    if (get_pcvar_num(g_pPlantZone)) {
        RemoveEntitiesByClass(CLASS_BOMB_TARGET);
        RemoveEntitiesByClass(CLASS_BOMB_TARGET2);
    }

    if (get_pcvar_num(g_pHostages)) {
        RemoveEntitiesByClass(CLASS_HOSTAGE);
        RemoveEntitiesByClass(CLASS_HOSTAGE_RESC);
    }

    if (get_pcvar_num(g_pVip)) {
        if (g_bReapi)
            set_member_game(m_bMapHasVIPSafetyZone, 0);
        RemoveEntitiesByClass(CLASS_VIP_ZONE);
        RemoveEntitiesByClass(CLASS_VIP_START);
    }

    if (get_pcvar_num(g_pBombRemove)) {
        RemoveCarriedC4();
        RemoveBombEntities();
    }
}

RemoveCarriedC4()
{
    new ent = find_ent_by_class(-1, CLASS_WEAPON_C4);

    while (ent > 0) {
        new next = find_ent_by_class(ent, CLASS_WEAPON_C4);
        new owner = pev(ent, pev_owner);

        if (g_bReapi && owner >= 1 && owner <= get_maxplayers() && is_user_connected(owner))
            set_member(owner, m_bHasC4, false);

        engfunc(EngFunc_RemoveEntity, ent);
        ent = next;
    }
}

RemoveEntitiesByClass(const szClassname[])
{
    new ent = find_ent_by_class(-1, szClassname);

    while (ent > 0) {
        new next = find_ent_by_class(ent, szClassname);
        engfunc(EngFunc_RemoveEntity, ent);
        ent = next;
    }
}

RemoveBombEntities()
{
    new model[64], ent, next;

    ent = find_ent_by_class(-1, CLASS_WEAPONBOX);
    while (ent > 0) {
        next = find_ent_by_class(ent, CLASS_WEAPONBOX);
        pev(ent, pev_model, model, charsmax(model));
        if (containi(model, "w_backpack") != -1)
            engfunc(EngFunc_RemoveEntity, ent);
        ent = next;
    }

    ent = find_ent_by_class(-1, CLASS_GRENADE);
    while (ent > 0) {
        next = find_ent_by_class(ent, CLASS_GRENADE);
        pev(ent, pev_model, model, charsmax(model));
        if (containi(model, "w_c4") != -1)
            engfunc(EngFunc_RemoveEntity, ent);
        ent = next;
    }
}

public Message_TempEntity(iMsgId, iDest, iEnt)
{
    new iType = get_msg_arg_int(1);

    if (g_iMod[RePruningModule_Effects]) {
        switch (iType) {
            case TE_GUNSHOT, TE_SPARKS, TE_STREAK_SPLASH, TE_BLOODSTREAM, TE_BLOOD,
                 TE_ARMOR_RICOCHET, TE_BLOODSPRITE:
                return PLUGIN_HANDLED;
        }
    }

    if (g_iMod[RePruningModule_Decals]) {
        switch (iType) {
            case TE_GUNSHOTDECAL, TE_DECAL, TE_DECALHIGH, TE_WORLDDECAL, TE_WORLDDECALHIGH:
                return PLUGIN_HANDLED;
        }
    }

    return PLUGIN_CONTINUE;
}

public Message_ClCorpse(iMsgId, iDest, iEnt)
{
    if (g_iMod[RePruningModule_Corpses])
        return PLUGIN_HANDLED;
    return PLUGIN_CONTINUE;
}

public Message_TextMsg(iMsgId, iDest, iEnt)
{
    if (g_iMod[RePruningModule_ConsoleMsgs] && get_msg_arg_int(1) == print_console)
        return PLUGIN_HANDLED;
    return PLUGIN_CONTINUE;
}

public Message_HudText(iMsgId, iDest, iEnt)
{
    if (g_iMod[RePruningModule_Hints])
        return PLUGIN_HANDLED;
    return PLUGIN_CONTINUE;
}

public Task_RoundGuard()
{
    if (!get_pcvar_num(g_pRoundGuard) || !g_bReapi)
        return;

    if (get_member_game(m_bRoundTerminating) || get_member_game(m_bFreezePeriod))
        return;

    if (rg_is_bomb_planted())
        return;

    new iRoundTime = get_member_game(m_iRoundTime);
    if (iRoundTime <= 0)
        return;

    new Float:fElapsed = get_gametime() - Float:get_member_game(m_fRoundStartTime);
    if (fElapsed <= float(iRoundTime) + GUARD_GRACE_SEC)
        return;

    g_iGuardFired++;

    new iOver = floatround(fElapsed - float(iRoundTime));
    Pruning_Log(LOG_INFO, "round guard: round timer expired %ds ago but the round never ended — forcing the standard time-expiry end (CT win)", iOver);
    rg_round_end(0.5, WINSTATUS_CTS, ROUND_TARGET_SAVED);
}

LoadLanguages()
{
    TrieClear(g_tLang);
    g_iLangCount = 0;
    g_iLangKeys = 0;

    new szBase[96], szPath[192], szLine[640], szKey[64], szVal[512], szCc[16], szFlat[80];
    get_localinfo("amxx_datadir", szBase, charsmax(szBase));
    add(szBase, charsmax(szBase), "/repruning");

    if (!dir_exists(szBase)) {
        Pruning_Warn("language folder not found: %s — key names will be printed instead of texts", szBase);
        return;
    }

    new dp = open_dir(szBase, szCc, charsmax(szCc));
    if (!dp)
        return;

    while (next_file(dp, szCc, charsmax(szCc))) {
        if (szCc[0] == '.' || szCc[0] == '/')
            continue;

        formatex(szPath, charsmax(szPath), "%s/%s/repruning.txt", szBase, szCc);
        if (!file_exists(szPath))
            continue;

        new fp = fopen(szPath, "rt");
        if (!fp)
            continue;

        new iKeys;
        while (!feof(fp)) {
            fgets(fp, szLine, charsmax(szLine));
            trim(szLine);

            if (!szLine[0] || szLine[0] == ';' || (szLine[0] == '/' && szLine[1] == '/'))
                continue;

            new iPos = contain(szLine, "=");

            if (iPos < 1 || iPos >= sizeof(szKey)) {
                Pruning_Log(LOG_ERROR, "lang %s: malformed line ^"%s^"", szPath, szLine);
                continue;
            }

            copy(szKey, iPos, szLine);
            trim(szKey);
            copy(szVal, charsmax(szVal), szLine[iPos + 1]);
            trim(szVal);

            if (!szKey[0] || !szVal[0]) {
                Pruning_Log(LOG_ERROR, "lang %s: malformed line ^"%s^"", szPath, szLine);
                continue;
            }

            formatex(szFlat, charsmax(szFlat), "%s.%s", szCc, szKey);
            TrieSetString(g_tLang, szFlat, szVal);
            iKeys++;
        }
        fclose(fp);

        if (iKeys) {
            g_iLangCount++;
            g_iLangKeys += iKeys;
            Pruning_Log(LOG_INFO, "language loaded: %s — %d keys", szCc, iKeys);
        }
    }
    close_dir(dp);

    if (!g_iLangCount)
        Pruning_Warn("no languages loaded from %s — key names will be printed instead of texts", szBase);
}

Lang(const szKey[], szOut[], iMaxLen)
{
    new szCc[8], szFlat[80];
    get_pcvar_string(g_pLang, szCc, charsmax(szCc));
    if (!szCc[0])
        copy(szCc, charsmax(szCc), "us");

    formatex(szFlat, charsmax(szFlat), "%s.%s", szCc, szKey);
    if (!TrieGetString(g_tLang, szFlat, szOut, iMaxLen)) {
        formatex(szFlat, charsmax(szFlat), "us.%s", szKey);
        if (!TrieGetString(g_tLang, szFlat, szOut, iMaxLen)) {
            copy(szOut, iMaxLen, szKey);
            Pruning_Log(LOG_DEBUG, "lang key not found: %s", szKey);
        }
    }
}

Pruning_Log(iLevel, const szFmt[], any:...)
{
    new szMsg[384];
    vformat(szMsg, charsmax(szMsg), szFmt, 3);

    if (iLevel == LOG_ERROR)
        g_iErrCount++;

    if (get_pcvar_num(g_pLogLevel) < iLevel)
        return;

    static const szTag[][] = { "", "ERROR", "INFO", "DEBUG" };

    new szStamp[32];
    format_time(szStamp, charsmax(szStamp), "%m/%d/%y - %H:%M:%S");

    if (!g_hLogFile && get_systime() - g_iLastLogRetry >= LOG_RETRY_SEC) {
        g_iLastLogRetry = get_systime();
        g_hLogFile = fopen(g_szLogPath, "at");
    }

    if (g_hLogFile) {
        fprintf(g_hLogFile, "[%s] [%s] %s^n", szStamp, szTag[iLevel], szMsg);
        g_iUnflushed++;

        if (iLevel <= LOG_ERROR)
            fflush(g_hLogFile);
    } else {
        new fp = fopen(g_szLogPath, "at");
        if (fp) {
            fprintf(fp, "[%s] [%s] %s^n", szStamp, szTag[iLevel], szMsg);
            fclose(fp);
        }
    }

    if (iLevel == LOG_ERROR)
        log_amx("ERROR: %s", szMsg);
}

public Task_LogFlush()
{
    if (g_hLogFile && g_iUnflushed) {
        fflush(g_hLogFile);
        g_iUnflushed = 0;
    }
}

Pruning_Warn(const szFmt[], any:...)
{
    new szMsg[384];
    vformat(szMsg, charsmax(szMsg), szFmt, 2);

    g_iWarnCount++;

    server_print("[RePruning] WARNING: %s", szMsg);
    log_amx("WARNING: %s", szMsg);

    new szStamp[32];
    format_time(szStamp, charsmax(szStamp), "%m/%d/%y - %H:%M:%S");

    if (g_hLogFile) {
        fprintf(g_hLogFile, "[%s] [WARN] %s^n", szStamp, szMsg);
        fflush(g_hLogFile);
    } else {
        new fp = fopen(g_szLogPath, "at");
        if (fp) {
            fprintf(fp, "[%s] [WARN] %s^n", szStamp, szMsg);
            fclose(fp);
        }
    }
}

RepLine(szOut[], iLen, const szFmt[], any:...)
{
    new szMsg[224];
    vformat(szMsg, charsmax(szMsg), szFmt, 4);
    add(szOut, iLen, szMsg);
    add(szOut, iLen, "^n");
}

BuildServerReport(szOut[], iLen)
{
    new szMap[48], szUptime[16];
    get_mapname(szMap, charsmax(szMap));

    new iUp = get_systime() - g_iStartSystime;
    formatex(szUptime, charsmax(szUptime), "%02d:%02d:%02d", iUp / 3600, (iUp % 3600) / 60, iUp % 60);

    new szCc[8];
    get_pcvar_string(g_pLang, szCc, charsmax(szCc));

    szOut[0] = 0;
    RepLine(szOut, iLen, "--------------- RePruning %s ---------------", VERSION);
    RepLine(szOut, iLen, "Map: %s | Uptime: %s | Rounds: %d", szMap, szUptime, g_iRounds);
    RepLine(szOut, iLen, "Modules: buy=%d buyzone=%d plantzone=%d c4remove=%d icons=%d radio=%d",
        g_iMod[0], g_iMod[1], g_iMod[2], g_iMod[3], g_iMod[4], g_iMod[5]);
    RepLine(szOut, iLen, "         winsnd=%d hostages=%d vip=%d fx=%d decals=%d corpses=%d",
        g_iMod[6], g_iMod[7], g_iMod[8], g_iMod[9], g_iMod[10], g_iMod[11]);
    RepLine(szOut, iLen, "         console=%d hints=%d | clients=%d",
        g_iMod[12], g_iMod[13], g_iClientsConnected);
    RepLine(szOut, iLen, "Guard: %s | guard fired: %d | ReAPI: %s | Lang: %s (languages=%d keys=%d)",
        get_pcvar_num(g_pRoundGuard) ? "armed" : "off", g_iGuardFired,
        g_bReapi ? "active" : "inactive", szCc, g_iLangCount, g_iLangKeys);
    RepLine(szOut, iLen, "Perf: event-driven cleanup, cached module states, hooks on demand (off = unregistered)");
    RepLine(szOut, iLen, "ReGameDLL handovers: C4 give -> mp_give_player_c4 | dropped weapons -> mp_item_staytime | money -> mp_maxmoney");
    RepLine(szOut, iLen, "API: library repruning — 6 natives + 2 forwards (source/repruning.inc)");
    RepLine(szOut, iLen, "Warnings total: %d | Errors total: %d | Log level: %d | Log file: %s",
        g_iWarnCount, g_iErrCount, get_pcvar_num(g_pLogLevel), g_szLogPath);
    RepLine(szOut, iLen, "-------------------------------------------------------------");
}

enum RePruningStat
{
    RePruningStat_Warnings = 0,
    RePruningStat_Errors,
    RePruningStat_Clients,
    RePruningStat_Rounds,
    RePruningStat_GuardFired
};

public Native_ServerInfo(iPlugin, iParams)
{
    new iLen = get_param(2), szReport[1280];
    BuildServerReport(szReport, charsmax(szReport));
    set_string(1, szReport, iLen);
    return 1;
}

public Native_ServerData(iPlugin, iParams)
{
    new iMax = get_param(2);
    new szBuf[1024], szMap[48], szLang[16];

    get_mapname(szMap, charsmax(szMap));
    get_pcvar_string(g_pLang, szLang, charsmax(szLang));

    new iLen = copy(szBuf, charsmax(szBuf), "api=2");
    iLen += formatex(szBuf[iLen], charsmax(szBuf) - iLen,
        "^nversion=%s^nmap=%s^nlog_level=%d^nlang=%s^nlang_count=%d^nlang_keys=%d^nclients=%d^nrounds=%d",
        VERSION, szMap, get_pcvar_num(g_pLogLevel), szLang, g_iLangCount, g_iLangKeys,
        g_iClientsConnected, g_iRounds);
    iLen += formatex(szBuf[iLen], charsmax(szBuf) - iLen,
        "^nwarnings=%d^nerrors=%d^nguard_fired=%d^nreapi=%d",
        g_iWarnCount, g_iErrCount, g_iGuardFired, g_bReapi ? 1 : 0);

    if (iLen >= iMax)
        return 0;

    set_string(1, szBuf, iMax);
    return 1;
}

public Native_GetStat(iPlugin, iParams)
{
    switch (RePruningStat:get_param(1))
    {
        case RePruningStat_Warnings:   return g_iWarnCount;
        case RePruningStat_Errors:     return g_iErrCount;
        case RePruningStat_Clients:    return g_iClientsConnected;
        case RePruningStat_Rounds:     return g_iRounds;
        case RePruningStat_GuardFired: return g_iGuardFired;
    }

    return 0;
}

public Native_GetModuleCount(iPlugin, iParams)
{
    return sizeof(g_pModules);
}

public Native_GetModuleState(iPlugin, iParams)
{
    new iIndex = get_param(1);

    if (iIndex < 0 || iIndex >= sizeof(g_pModules))
        return -1;

    set_string(2, g_szModuleNames[iIndex], get_param(3));
    return g_iMod[iIndex];
}

public Native_SetModule(iPlugin, iParams)
{
    new iIndex = get_param(1);

    if (iIndex < 0 || iIndex >= sizeof(g_pModules))
        return -1;

    set_pcvar_num(g_pModules[iIndex], get_param(2) ? 1 : 0);
    return g_iMod[iIndex];
}

public ClCmd_PlayerInfo(id)
{
    if (!is_user_connected(id))
        return PLUGIN_HANDLED;

    console_print(id, "-------------- RePruning %s --------------", VERSION);

    new szOn[384], szOff[384];
    BuildModuleLists(szOn, charsmax(szOn), szOff, charsmax(szOff));
    console_print(id, "Removed on this server: %s", szOff[0] ? szOff : "(none)");
    console_print(id, "Left as is: %s", szOn[0] ? szOn : "(none)");
    console_print(id, "Full server report: pruning_info (optional plugin pruning_info.amxx)");
    console_print(id, "------------------------------------------------");
    return PLUGIN_HANDLED;
}

BuildModuleLists(szOn[], iOnLen, szOff[], iOffLen)
{
    for (new i = 0; i < sizeof(g_pModules); i++) {
        if (g_iMod[i])
            AddListName(szOff, iOffLen, g_szModuleNames[i]);
        else
            AddListName(szOn, iOnLen, g_szModuleNames[i]);
    }
}

AddListName(szList[], iLen, const szName[])
{
    if (szList[0])
        add(szList, iLen, ", ");
    add(szList, iLen, szName);
}

public client_putinserver(id)
{
    g_iClientsConnected++;
    Pruning_Log(LOG_DEBUG, "client #%d connected", get_user_userid(id));
}

public client_disconnected(id)
{
    if (g_iClientsConnected > 0)
        g_iClientsConnected--;
}

public plugin_end()
{
    Pruning_Log(LOG_INFO, "RePruning unloaded (errors total: %d, warnings total: %d)", g_iErrCount, g_iWarnCount);

    remove_task(TASK_CLEAN);
    remove_task(TASK_GUARD);
    remove_task(TASK_FLUSH);

    if (g_hLogFile) {
        fflush(g_hLogFile);
        fclose(g_hLogFile);
        g_hLogFile = 0;
    }

    if (g_tLang != Invalid_Trie)
        TrieDestroy(g_tLang);

    if (g_tCfgSeen != Invalid_Trie)
        TrieDestroy(g_tCfgSeen);
}

public ConCmd_Reload(id)
{
    new szCfgDir[96], szCfgFile[128];
    get_localinfo("amxx_configsdir", szCfgDir, charsmax(szCfgDir));

    ExecConfig(szCfgDir, szCfgFile, charsmax(szCfgFile), "pruning.cfg");
    CfgCheckFile("pruning.cfg", g_szCfgMain, sizeof(g_szCfgMain), 0);

    PerformCleanup();
    LoadLanguages();

    new szMsg[96];
    Lang("RELOADED", szMsg, charsmax(szMsg));
    console_print(id, "[RePruning] %s", szMsg);

    new szName[32];
    if (id > 0 && is_user_connected(id))
        get_user_name(id, szName, charsmax(szName));

    Pruning_Log(LOG_INFO, "config reloaded by admin %s (#%d)", szName,
        (id > 0 && is_user_connected(id)) ? get_user_userid(id) : 0);
    ExecuteForward(g_hFwdReloaded, g_iFwdRet);
    return PLUGIN_HANDLED;
}

AdminTag(id, szName[], iLen)
{
    if (id > 0 && is_user_connected(id)) {
        get_user_name(id, szName, iLen);
        return get_user_userid(id);
    }

    copy(szName, iLen, "server");
    return 0;
}

public ConCmd_Upgrade(id)
{
    new iAdded = CfgCheckFile("pruning.cfg", g_szCfgMain, sizeof(g_szCfgMain), 1);

    new szName[32], iUserid = AdminTag(id, szName, charsmax(szName));

    if (iAdded)
        console_print(id, "[RePruning] %d option(s) appended to pruning.cfg (original saved as .bak)", iAdded);
    else
        console_print(id, "[RePruning] nothing to add — pruning.cfg already contains every known option");

    Pruning_Log(LOG_INFO, "config upgrade by admin %s (#%d): %d option(s) appended", szName, iUserid, iAdded);
    return PLUGIN_HANDLED;
}

CfgCheckFile(const szName[], const szList[][], iCount, iWrite)
{
    new szCfgDir[96], szPath[160];
    get_localinfo("amxx_configsdir", szCfgDir, charsmax(szCfgDir));
    formatex(szPath, charsmax(szPath), "%s/%s", szCfgDir, szName);

    TrieClear(g_tCfgSeen);

    new fp = fopen(szPath, "rt");
    if (!fp) {
        Pruning_Warn("%s: cannot open for the option check", szName);
        return iCount;
    }

    new szLine[256], szKey[64];

    while (!feof(fp)) {
        fgets(fp, szLine, charsmax(szLine));
        trim(szLine);

        if (!szLine[0] || szLine[0] == ';' || szLine[0] == '#' || (szLine[0] == '/' && szLine[1] == '/'))
            continue;

        if (parse(szLine, szKey, charsmax(szKey)) >= 1)
            TrieSetCell(g_tCfgSeen, szKey, 1);
    }
    fclose(fp);

    new iMissing, szMiss[384], szItem[40];

    for (new i = 0; i < iCount; i++) {
        if (TrieKeyExists(g_tCfgSeen, szList[i]))
            continue;

        iMissing++;

        if (iMissing > 1)
            add(szMiss, charsmax(szMiss), ", ");

        formatex(szItem, charsmax(szItem), "%s", szList[i]);
        add(szMiss, charsmax(szMiss), szItem);
    }

    if (!iMissing) {
        Pruning_Log(LOG_INFO, "%s: all %d options present", szName, iCount);
        return 0;
    }

    if (!iWrite) {
        Pruning_Log(LOG_INFO, "%s: %d/%d options present — missing (defaults are used): %s", szName, iCount - iMissing, iCount, szMiss);
        return iMissing;
    }

    new szBak[176];
    formatex(szBak, charsmax(szBak), "%s.bak", szPath);
    CfgCopyFile(szPath, szBak);

    new fpw = fopen(szPath, "at");
    if (!fpw) {
        Pruning_Warn("%s: cannot append %d missing options — write failed", szName, iMissing);
        return iMissing;
    }

    fprintf(fpw, "^n// added by RePruning v%s (amx_pruning_upgrade) — options missing from this file, current values^n", VERSION);

    for (new i = 0; i < iCount; i++) {
        if (TrieKeyExists(g_tCfgSeen, szList[i]))
            continue;

        new szVal[64];
        CfgCurValue(szList[i], szVal, charsmax(szVal));
        fprintf(fpw, "%s %s^n", szList[i], szVal);
    }
    fclose(fpw);

    Pruning_Log(LOG_INFO, "%s: %d missing option(s) appended with their current values (backup: %s)", szName, iMissing, szBak);
    return iMissing;
}

CfgCurValue(const szName[], szVal[], iLen)
{
    new p = get_cvar_pointer(szName);

    if (p)
        get_pcvar_string(p, szVal, iLen);
    else
        copy(szVal, iLen, "?");
}

CfgGenerate(const szName[], const szPath[])
{
    if (!equal(szName, "pruning.cfg"))
        return 0;

    new fp = fopen(szPath, "wt");
    if (!fp)
        return 0;

    fprintf(fp, "// RePruning %s — generated automatically because the file was missing^n", szName);
    fprintf(fp, "// Every value is the current default. The file is safe to edit and safe to keep^n");
    fprintf(fp, "// on plugin updates — missing options are appended by amx_pruning_upgrade.^n^n");

    for (new i = 0; i < sizeof(g_szCfgMain); i++) {
        new szVal[64];
        CfgCurValue(g_szCfgMain[i], szVal, charsmax(szVal));
        fprintf(fp, "%s %s^n", g_szCfgMain[i], szVal);
    }

    fclose(fp);
    return 1;
}

CfgCopyFile(const szFrom[], const szTo[])
{
    new fpIn = fopen(szFrom, "rt");
    if (!fpIn)
        return 0;

    new fpOut = fopen(szTo, "wt");
    if (!fpOut) {
        fclose(fpIn);
        return 0;
    }

    new szLine[512];
    while (!feof(fpIn)) {
        fgets(fpIn, szLine, charsmax(szLine));
        fputs(fpOut, szLine);
    }

    fclose(fpIn);
    fclose(fpOut);
    return 1;
}
