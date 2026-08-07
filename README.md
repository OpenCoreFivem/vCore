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

Every module is toggled in `config/modules.lua`. Status reflects the current build: Ready means shipped and enableable, Planned means on the roadmap.

### Core

| Module | Description | Status |
| --- | --- | --- |
| lib | Custom ox_lib layer (notify, input, alert dialogs) | Ready |
| trust | Trust and bypass system for gated actions | Ready |
| discordlogs | Discord webhook logging with categories | Ready |

### Tags and chat

| Module | Description | Status |
| --- | --- | --- |
| tags | Unified tag system (headtags, gangtags, chattags, toggle) | Ready |
| chat | Custom chat (Twitter, VPN /anon, ads, staff, /me) | Planned |

### Duty

| Module | Description | Status |
| --- | --- | --- |
| duty | Department duty (clock on/off, callsigns, ranks) | Planned |
| loadouts | Auto loadouts on clock-in | Planned |
| dutyblips | Synced on-duty blips | Planned |
| staffduty | Staff duty with temporary ACE | Planned |

### Police and gang tools

| Module | Description | Status |
| --- | --- | --- |
| restraints | Restraint engine (cuffs, zipties, hostage) | Ready |
| policetools | Drag, escort, and vehicle seating | Planned |
| gangtools | Gang utilities and headbag | Planned |
| tackle | Tackle system | Planned |
| jail | Jail and community service (persistent) | Planned |

### Crime systems

| Module | Description | Status |
| --- | --- | --- |
| shotspotter | Gunfire detection and dispatch | Planned |
| vpn | VPN /anon and LEO trace | Planned |
| calls | 911 and 311 calls | Planned |
| cameras | Security cameras | Planned |

### Robberies

| Module | Description | Status |
| --- | --- | --- |
| robbery | Store and bank robbery | Planned |
| jewelry | Jewelry store robbery | Planned |

### World and vehicles

| Module | Description | Status |
| --- | --- | --- |
| deathscreen | Death screen with bleed-out, respawn locations, EMS distress | Ready |
| greenzone | Greenzones and safe areas | Planned |
| revivezones | Revive zones | Planned |
| weaponsling | Weapon sling and holster | Planned |
| weaponanims | Weapon draw animations | Planned |
| trunkweapons | Trunk weapon storage | Planned |
| handsup | Hands up | Planned |
| vehiclepush | Vehicle push | Planned |
| vehiclerepair | Vehicle repair | Planned |
| vehiclecmds | Vehicle commands | Planned |
| autodv | Auto delete abandoned vehicles | Planned |
| speedlimits | Speed restrictions | Planned |
| weaponrestrict | Weapon restrictions | Planned |
| vehiclerestrict | Vehicle restrictions | Planned |
| props | Prop spawning | Planned |
| teleport | Teleport points | Planned |
| blips | Static map blips | Planned |
| hitreg | Hit registration | Planned |

### UI

| Module | Description | Status |
| --- | --- | --- |
| hud | HUD with speedometer, tags, seatbelt, move-mode settings | Ready |
| minimap | Square minimap with mask replacement and anchor setup | Ready |
| scoreboard | Player list with Discord avatars, roles, and ping | Ready |
| announcements | Server announcement cards | Ready |
| interaction | Context interaction menu | Planned |
| watermark | Server watermark overlay | Planned |
| richpresence | Discord rich presence | Planned |
| automessages | Timed auto messages | Planned |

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

HUD status fields are fed by other resources through client exports. Pass a value to show it, or `false` to hide it.

```lua
exports.vcore:setPeacetime('Peacetime 5m')
exports.vcore:setAOP('Blaine County')
exports.vcore:setPriorities({
    { label = 'Los Santos', value = 'Available', color = 'var(--vc-green)' },
    { label = 'Blaine County', value = 'Cooldown', color = 'var(--vc-red)' }
})
exports.vcore:setGreenzone('Greenzone')
```

See `docs/architecture.md` for the module system and full export reference.

## License

MIT
