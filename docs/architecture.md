# Architecture

vCore is one resource made of a shared core and independent modules. The core provides permissions, storage, and a module registry. Modules are self-contained features that register with the core and communicate only through exports and events.

## Layout

```
vcore/
  fxmanifest.lua
  config/
    shared.lua        global settings
    permissions.lua   discord role to group mapping
    modules.lua       per-module enable toggles
  core/
    shared/
      core.lua        vCore namespace and module registry
      utils.lua       logging and table helpers
    client/
      init.lua        client bootstrap and group cache
    server/
      init.lua        server bootstrap and version command
      permissions.lua discord to ACE resolution
      storage.lua     kvp or database persistence
  modules/
    <name>/
      config.lua      module settings
      client.lua      client logic
      server.lua      server logic
```

## Module Registry

A module registers itself once on load:

```lua
vCore.registerModule('headtags', {
    onStart = function() end,
    exports = { apply = apply }
})
```

`onStart` runs after the core is ready. Toggle state comes from `config/modules.lua`; a disabled module never starts.

Core exports:

| Export | Side | Returns |
| --- | --- | --- |
| `getCore()` | both | the vCore table |
| `getModule(name)` | both | a module definition |
| `isModuleEnabled(name)` | both | boolean |

## Permissions

Groups are resolved from Discord roles on connect. The mapping lives in `config/permissions.lua`. Each matched role contributes one or more groups, and each group maps to an ACE principal granted for the session.

Server exports:

| Export | Returns |
| --- | --- |
| `getPlayerGroups(source)` | array of group names |
| `hasGroup(source, group)` | boolean |
| `refreshPermissions(source)` | re-resolves and returns groups |

Client exports:

| Export | Returns |
| --- | --- |
| `getGroups()` | the local player's groups |
| `hasGroup(group)` | boolean |

Grant the resource `command.add_principal` and `command.remove_principal` in `server.cfg` so it can assign session principals.

## Storage

Storage is namespaced key-value persistence backed by KVP by default or a database when configured.

| Export | Description |
| --- | --- |
| `storageGet(namespace, key)` | read a decoded value |
| `storageSet(namespace, key, value)` | write a value |
| `storageDelete(namespace, key)` | remove a value |

Switch providers in `config/shared.lua` under `Config.Storage`.

## Conventions

- No code comments. Names carry meaning.
- Use ox_lib for menus, notifications, callbacks, and cache.
- Modules never require each other directly. They depend on core exports and events.
- Persistence goes through the storage abstraction, never raw KVP or SQL in a module.
