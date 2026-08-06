# vCore

A standalone roleplay framework for FiveM servers running vMenu. No ESX, no QBCore. vCore layers RP systems on top of base game features and keeps everything modular, so you enable only what you need.

## Requirements

- FiveM server (artifact 7290 or newer)
- [ox_lib](https://github.com/overextended/ox_lib)
- A Discord bot token and guild ID (for permission mapping)

## Install

1. Clone into your `resources` directory.
2. Add `ensure ox_lib` and `ensure vcore` to your `server.cfg`.
3. Set your convars (see `server.cfg.example`).
4. Map your Discord roles in `config/permissions.lua`.
5. Toggle modules in `config/modules.lua`.

## Modules

| Module | Description |
| --- | --- |
| headtags | Role tags rendered above players |
| gangtags | Opt-in gang identity tags |
| chattags | Tagged chat channels |
| duty | On-duty selection for departments and organizations |
| interaction | Context interaction menu |
| scoreboard | Player list with roles and ping |
| garage | Personal vehicle storage and trust |
| gunstore | Permission-gated weapon shops |
| robbery | Store and jewelry robberies |
| camera | Free and spectate camera |

## Configuration

Global settings live in `config/`. Each module owns its `config.lua` under `modules/<name>/`. Permissions map Discord roles to internal groups in `config/permissions.lua`.

## Developer API

vCore exposes a stable export surface. Core and every module publish named exports so other resources can consume them.

```lua
local core = exports.vcore:getCore()
local groups = exports.vcore:getPlayerGroups(source)
local isStaff = exports.vcore:hasGroup(source, 'staff')
```

See `docs/architecture.md` for the module system and full export reference.

## License

MIT
