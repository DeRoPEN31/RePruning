# Security Policy

## Supported versions

RePruning is in alpha. **Only the latest release is supported.** Older alphas do not receive
fixes — if you are on an older build, update first and check whether the problem is still there.

| Version | Supported |
| :--- | :--- |
| Latest release | ✅ |
| Older alphas | ❌ |

## Reporting a vulnerability

**Do not open a public issue.** Use one of:

- **Private vulnerability reporting** on the [Security tab](https://github.com/DeRoPEN31/RePruning/security) — preferred, keeps the report visible only to the maintainer.
- **[Telegram @DeRoPEN_DEv](https://t.me/DeRoPEN_DEv)** — direct, private.

Please include: the version, the server stack, what an attacker can achieve, and the steps or
config needed to reproduce. A log excerpt helps.

This is a one-person project maintained in free time. There is no response SLA, but every report
is read, and you will get an answer. If a fix takes time, you will be told rather than ignored.

## In scope

- Bypassing ban-key validation — anything that lets a shared or session-only identifier
  (`uid_*`, `STEAM_ID_LAN`, HLTV) reach the ban list or the engine `banid`, so an innocent client
  can be punished.
- Crashes or hangs triggered by a crafted config, language file, preset or ban file.
- Memory corruption — buffer overflows, stack corruption, out-of-bounds writes.
- Path handling in `amx_pruning_bans_export` / `amx_pruning_bans_import` — reading or writing
  outside the intended directories.
- Anything that makes the plugin execute commands, write files or open connections beyond what
  the documentation states.

## Out of scope

- Bugs in ReHLDS, ReGameDLL, ReAPI, Metamod or AMX Mod X themselves — report those upstream.
- Cheats, exploits and vulnerabilities of the game client.
- A server compromised through another plugin or through leaked credentials.
- Configuration mistakes: a wrong `pruning_files.cfg` entry kicking everyone is documented
  behaviour, warned about loudly on startup, not a vulnerability.

## Impersonation and tampered builds

Official sources are **only**:

- `https://github.com/DeRoPEN31`
- `https://dev.deropen.fun`

If you find a build elsewhere claiming to be RePruning — a mirror, a forum attachment, a repack
with a different name — report it. Builds from other sources are not supported and may contain
backdoors. Every official release ships with its `.sma` source so the binary can be verified.

## Disclosure

Report privately, give a reasonable time to fix, then publish if you want. Credit is given in the
changelog unless you prefer to stay anonymous.
