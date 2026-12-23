#include <amxmodx>

#define PLUGIN  "RePruning Mode Settings"
#define VERSION "v0.0.9 Beta Edition"
#define AUTHOR  "DeRoPEN_DEv"

#define TASK_MODECFG    3201

new g_pMode;
new g_iModes;
new g_szAppliedMode[32];

public plugin_init()
{
    register_plugin(PLUGIN, VERSION, AUTHOR);

    register_cvar("repruning_mode_version", VERSION, FCVAR_SERVER | FCVAR_SPONLY);

    g_pMode = register_cvar("pruning_mode", "");

    register_concmd("amx_pruning_mode",        "ConCmd_Mode",       ADMIN_CFG, " - show the active mode and available presets");
    register_concmd("amx_pruning_mode_reload", "ConCmd_ModeReload", ADMIN_CFG, " - re-read pruning_mode_settings.cfg and re-apply the mode");

    register_library("repruning_mode");
}

public plugin_cfg()
{
    set_task(0.1, "Task_ModeCfg", TASK_MODECFG);
}

public Task_ModeCfg()
{
    LoadModeSettings();
    DiscoverModes();
    ApplyMode();
}

LoadModeSettings()
{
    new szCfgDir[96], szPath[160];
    get_localinfo("amxx_configsdir", szCfgDir, charsmax(szCfgDir));
    formatex(szPath, charsmax(szPath), "%s/pruning_mode_settings.cfg", szCfgDir);

    new bool:bModeLine = false;

    new fp = fopen(szPath, "rt");
    if (!fp) {
        set_pcvar_string(g_pMode, "");
        server_print("[RePruning Mode] configs/pruning_mode_settings.cfg not found — pruning_mode is reset to its default (empty)");
        return;
    }

    new szLine[192], szKey[32], szArg1[48];

    while (!feof(fp)) {
        fgets(fp, szLine, charsmax(szLine));
        trim(szLine);

        if (!szLine[0] || szLine[0] == ';' || (szLine[0] == '/' && szLine[1] == '/'))
            continue;

        if (parse(szLine, szKey, charsmax(szKey), szArg1, charsmax(szArg1)) < 2)
            continue;

        if (equal(szKey, "pruning_mode")) {
            set_pcvar_string(g_pMode, szArg1);
            bModeLine = true;
        } else if (equal(szKey, "pruning_mode_auto") || equal(szKey, "map")) {
            log_amx("[RePruning Mode] '%s' was removed in 0.0.9 — the map support is gone, use pruning_mode instead (line ignored)", szKey);
        }
    }

    fclose(fp);

    if (!bModeLine)
        set_pcvar_string(g_pMode, "");
}

DiscoverModes()
{
    g_iModes = 0;

    new szCfgDir[96], szFile[64];
    get_localinfo("amxx_configsdir", szCfgDir, charsmax(szCfgDir));

    new dp = open_dir(szCfgDir, szFile, charsmax(szFile));
    if (!dp)
        return;

    while (next_file(dp, szFile, charsmax(szFile))) {
        if (containi(szFile, "pruning_mode_") != 0)
            continue;

        new szName[48];
        copy(szName, charsmax(szName), szFile[13]);

        new iLen = strlen(szName);
        if (iLen <= 4 || !equal(szName[iLen - 4], ".cfg"))
            continue;

        szName[iLen - 4] = EOS;
        if (equal(szName, "settings"))
            continue;

        g_iModes++;
    }
    close_dir(dp);
}

ModeNameValid(const szName[])
{
    for (new i = 0; szName[i] != EOS; i++) {
        new c = szName[i];
        if (c != '_' && (c < 'a' || c > 'z') && (c < '0' || c > '9'))
            return false;
    }
    return true;
}

ApplyMode()
{
    g_szAppliedMode[0] = 0;

    new szMode[32];
    get_pcvar_string(g_pMode, szMode, charsmax(szMode));
    trim(szMode);

    if (!szMode[0]) {
        server_print("[RePruning Mode] pruning_mode is empty — nothing applied");
        return;
    }

    if (!ModeNameValid(szMode)) {
        server_print("[RePruning Mode] invalid mode name ^"%s^" (allowed: a-z 0-9 _)", szMode);
        log_amx("[RePruning Mode] rejected invalid mode name ^"%s^"", szMode);
        return;
    }

    if (equal(szMode, "custom")) {
        server_print("[RePruning Mode] custom mode — no preset applied (manage configs/pruning.cfg manually)");
        return;
    }

    new szCfgDir[96], szCfgFile[160];
    get_localinfo("amxx_configsdir", szCfgDir, charsmax(szCfgDir));
    formatex(szCfgFile, charsmax(szCfgFile), "%s/pruning_mode_%s.cfg", szCfgDir, szMode);

    if (!file_exists(szCfgFile)) {
        server_print("[RePruning Mode] preset %s not found — nothing applied", szCfgFile);
        log_amx("[RePruning Mode] preset ^"%s^" not found", szCfgFile);
        return;
    }

    server_cmd("exec %s", szCfgFile);
    server_exec();

    copy(g_szAppliedMode, charsmax(g_szAppliedMode), szMode);

    server_print("[RePruning Mode] mode ^"%s^" applied (%s)", szMode, szCfgFile);
    log_amx("[RePruning Mode] mode ^"%s^" applied", szMode);
}

public ConCmd_Mode(id)
{
    new szMode[32];
    get_pcvar_string(g_pMode, szMode, charsmax(szMode));

    console_print(id, "----------- RePruning Mode Settings %s -----------", VERSION);
    console_print(id, "Configured mode: %s", szMode[0] ? szMode : "(empty)");
    console_print(id, "Active mode: %s", g_szAppliedMode[0] ? g_szAppliedMode : "(nothing applied)");
    console_print(id, "Auto mode by map prefix: removed in 0.0.9 — manual mode only");
    console_print(id, "Preset files found in configs/: %d", g_iModes);
    console_print(id, "Shipped presets: zm, deathrun, csdm, dm, pub, lasers");
    console_print(id, "Custom: set pruning_mode ^"custom^" and manage pruning.cfg by hand");
    console_print(id, "Own preset: create configs/pruning_mode_<name>.cfg and set pruning_mode ^"<name>^"");
    console_print(id, "The chosen preset is applied identically on every map");
    console_print(id, "Reload: amx_pruning_mode_reload");
    console_print(id, "----------------------------------------------------");
    return PLUGIN_HANDLED;
}

public ConCmd_ModeReload(id)
{
    remove_task(TASK_MODECFG);
    LoadModeSettings();
    DiscoverModes();
    ApplyMode();

    console_print(id, "[RePruning Mode] settings reloaded, active mode: %s",
        g_szAppliedMode[0] ? g_szAppliedMode : "(nothing applied)");
    return PLUGIN_HANDLED;
}

public plugin_end()
{
    remove_task(TASK_MODECFG);
}
