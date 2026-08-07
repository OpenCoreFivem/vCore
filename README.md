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

## Roadmap

### Core
- [x] Modular core and registry
- [x] Discord role to ACE permissions
- [x] Storage abstraction (KVP or MySQL)
- [x] oxmysql database layer and schema
- [x] Trust and bypass system
- [x] Discord webhook logging

### Tags and chat
- [x] Unified tag system (headtags, gangtags, chattags, toggle)
- [ ] Custom chat (Twitter, VPN /anon, ads, staff, /me)

### Duty
- [ ] Department duty (clock on/off, callsigns, ranks)
- [ ] Auto loadouts on clock-in
- [ ] Synced on-duty blips
- [ ] Staff duty (temporary ACE)

### Police and gang tools
- [x] Restraint engine (cuffs, zipties, hostage)
- [ ] Drag, escort, vehicle seating
- [ ] Jail and community service (persistent)
- [ ] Tackle system
- [ ] Headbag
- [ ] Cuff lockpicking

### Crime systems
- [ ] Shot spotter
- [ ] VPN /anon and LEO trace
- [ ] 911 and 311 calls
- [ ] Security cameras

### Robberies
- [ ] Store and bank robbery
- [ ] Jewelry store robbery

### World and vehicles
- [ ] Greenzones and revive zones
- [x] Death screen (bleed-out, hold-to-respawn, EMS distress)
- [ ] Weapon sling, draw animations, trunk weapons
- [ ] Hands up
- [ ] Vehicle push, repair, and commands
- [ ] Auto-DV
- [ ] Speed, weapon, and vehicle restrictions
- [ ] Props, teleport, and blips
- [ ] Hit registration

### UI (Vue and Vite)
- [x] Component gallery harness
- [x] Announcement card
- [x] Modal with field types (text, number, dropdown, calendar, hex picker)
- [x] Duty modal
- [x] Notifications
- [x] Diamond, greenzone, location, player tag
- [x] HUD view
- [x] Watermark
- [x] Scoreboard
- [x] HUD settings and move mode
- [x] Death screen
- [ ] Interaction menu
- [ ] Rich presence and auto messages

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
