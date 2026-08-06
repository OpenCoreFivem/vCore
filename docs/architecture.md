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

## Database

Modules that need relational storage use `vCore.db`, a thin wrapper over oxmysql. On start, the core runs `sql/vcore.sql` so every table exists before modules load.

| Method | Description |
| --- | --- |
| `vCore.db.query(sql, params)` | rows |
| `vCore.db.single(sql, params)` | one row |
| `vCore.db.scalar(sql, params)` | one value |
| `vCore.db.insert(sql, params)` | insert id |
| `vCore.db.update(sql, params)` | affected rows |
| `vCore.db.prepare(sql, params)` | batched prepared query |

Access it from another resource with `exports.vcore:db()`.

## Secrets

Tokens, guild IDs, and webhook URLs live only in `config/server.lua`, which loads in `server_scripts` and never reaches clients. Module `config.lua` files are shared and must never hold a secret. Discord role to group mapping and webhook targets are configured there.

## Conventions

- No code comments. Names carry meaning.
- Use ox_lib for menus, notifications, callbacks, and cache.
- Modules never require each other directly. They depend on core exports and events.
- Persistence goes through the storage abstraction, never raw KVP or SQL in a module.

## Module Exports

Modules expose named exports on the `vcore` resource.

### trust (server)

| Export | Returns |
| --- | --- |
| `isTrusted(source)` | boolean; true for trusted groups or identifiers |

### discordlogs (server)

| Export | Description |
| --- | --- |
| `discordLog(category, data)` | posts an embed to the category webhook; `data` has `title`, `description`, `type`, `fields` |

### restraints (server)

| Export | Returns |
| --- | --- |
| `restrain(target, type, by)` | applies a restraint; `type` is `hard`, `soft`, `ziptie`, or `hostage` |
| `release(target)` | clears a restraint |
| `isRestrained(target)` | boolean |
| `getRestraint(target)` | the restraint table or nil |

The restraint state lives on the target ped's state bag and persists across reconnect through core storage. Cuffs, zipties, and hostage all build on this engine; they differ only in animation and escape policy.

### tags (server, client)

| Export | Side | Returns |
| --- | --- | --- |
| `getPlayerTags(source)` | server | the player's tag state |
| `refreshTags(source)` | server | rebuilds a player's default tags |
| `toggleTags(state)` | client | shows or hides all tags locally |

Headtags, gangtags, and chattags are one module driven by a single Tag System menu (`/tags`). Selections are gated by group and synced through server-id state bags.
