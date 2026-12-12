# Languages

> Applies to RePruning **v0.0.8 Beta**.

The plugin messages — the reload reply and the startup info — are loaded from language files.
The language is selected with the `pruning_lang` cvar:

```
pruning_lang "us"
```

The files live in `addons/amxmodx/data/repruning/<code>/repruning.txt` — one folder per
language:

| Code | Language | Code | Language |
| :--- | :------- | :--- | :------- |
| `us` | English | `ru` | Russian |
| `ua` | Ukrainian | `kz` | Kazakh |
| `de` | German | `pl` | Polish |
| `dk` | Danish | `se` | Swedish |
| `fr` | French | | |

Since 0.0.8 every file carries only four keys — the ban / file-check / Steam Cloud keys
(`BAN_REJECT`, `KICK_*`, `FILE_MISMATCH`, `FIX_OPEN`, `MOTD_*`) were removed together with
those systems:

```
INIT_1 = The plugin has been successfully initialized...
INIT_2 = The plugin has been successfully started
INIT_3 = The current version at the moment %s
RELOADED = Config reloaded: pruning.cfg and the languages.
```

Every file uses the same format — one `KEY = text` pair per line. If a key is missing in the
selected language, the plugin falls back to the English (`us`) file, and if it is missing
there as well, the key name itself is printed. To add your own language, create a folder with
the language code, copy the English file into it and translate the values.
