# Contributing to RePruning

RePruning is developed by one person, and help is welcome. The most useful contributions are
**bug reports**, **translations** and **mode presets** — you do not need to write code to help.

By contributing you agree that your contribution is released under the MIT License.

---

## Before you open an issue

1. **Take the latest release.** Older alphas are not maintained. For example, `0.0.5` had a crash
   on map change and a ban TTL bug — both fixed in `0.0.6`. Reports about old versions are usually
   already resolved.
2. **Search existing issues** — open and closed.
3. **One problem per issue.** Ten unrelated problems in one thread cannot be tracked.

---

## Reporting a bug

Set `pruning_log_level 3` in `pruning.cfg`, reproduce the problem, and attach the relevant part of
`addons/amxmodx/logs/RePruning.log`.

Please include:

```
Plugin version:      0.0.6
AMX Mod X:           1.10 build ...
Metamod-r:           1.3.0.149
ReHLDS:              3.15.0.896-dev
ReGameDLL:           5.30.0.814-dev
ReAPI:               5.29.0.359-dev
Map:                 de_dust2
plugins.ini order:   repruning / pruning_mode_settings / pruning_info
Active mode:         (output of amx_pruning_mode)

What I did:
What I expected:
What happened:
Reproducible:        always / sometimes / once

Log excerpt:
Configs:             pruning.cfg, pruning_baning.cfg (attach or paste)
```

Without the versions and the log, a report usually cannot be acted on.

### False positives in file checks

If a client is kicked or banned for a file that should be valid, also include:

- the exact path from `pruning_files.cfg`
- confirmation that the **reference file exists on the server** at that path
- the engine reason from the log line
- whether the client uses Steam Cloud (it can restore blocked files)

Remember: only individual SteamIDs can be banned. Clients without one, and shared authids
(`STEAM_ID_LAN`, HLTV), are kicked for the session only — this is intended, not a bug.

### Security problems

**Do not open a public issue for a vulnerability.** Write directly:
[Telegram @DeRoPEN_DEv](https://t.me/DeRoPEN_DEv).

---

## Translations

This is the easiest way to help. Language files live in:

```
addons/amxmodx/data/repruning/<code>/repruning.txt
```

Shipped codes: `us`, `ru`, `ua`, `kz`, `de`, `dk`, `fr`, `pl`, `se`.
A new folder with a valid file adds a new language — no code change needed.

Format, one entry per line:

```
KEY = translated text
```

Rules:

- **Keys must not exceed 63 characters.** Longer keys are rejected and logged.
- **UTF-8 without BOM.**
- **Do not rename, add or remove keys** — copy the `us` file and translate the values only.
- **Keep placeholders intact**: `%s`, `%d`, `%i` — same set, same order.
- Keep `^n` escapes if present.
- Do not translate cvar names, file paths, commands or SteamID formats.
- Comments start with `;` or `//`.
- Partial translations are fine: a missing key falls back to `us`, then to the key name.

Test with `pruning_lang <code>` and check the console, the chat messages and the MOTD.

---

## Mode presets

A preset is a plain config: `addons/amxmodx/configs/pruning_mode_<name>.cfg`.

- Lowercase name, no spaces: `pruning_mode_duel.cfg`.
- Only module cvars inside, each with a short inline comment explaining the choice.
- The preset is discovered automatically; `pruning_mode "<name>"` applies it.
- Say in the PR which game mode it targets and why the values are chosen.

Map-prefix rules live in `pruning_mode_settings.cfg` as `map <prefix> <preset>`; the longest
prefix wins and file rules override the built-ins.

---

## Code changes

- **Compile before submitting**, against the stack listed in the README. A `.sma` that does not
  compile is not a contribution.
- **Do not commit `.amxx` binaries.** Builds are attached to releases, not stored in the repository.
- Match the existing style: 4 spaces, `sz` prefix for strings, `i` for integers, `g_` for globals,
  `b` for booleans.
- One logical change per pull request.
- Add your change under `[Unreleased]` in `CHANGELOG.md`.
- **Do not bump the version or create tags** — releases are cut by the maintainer.

### What will not be accepted

- Anything that weakens ban-key validation. Only an individual SteamID may reach the ban list or
  the engine `banid`. This is a safety invariant, not a preference.
- Network calls, telemetry, external downloads or any data collection — the project promises none.
- ReAPI-only features in the classic `Pruning` repository.
- Obfuscated or generated code that cannot be read and reviewed.

---

## Questions

Anything unclear — ask before writing code, it saves both of us time:
[Issues](https://github.com/DeRoPEN31/RePruning/issues) · [Telegram](https://t.me/DeRoPEN_DEv) · [dev.deropen.fun](https://dev.deropen.fun)
