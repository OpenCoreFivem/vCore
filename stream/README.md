# Stream

Custom game assets streamed by vCore. Drop `.ydr` / `.ytd` / `.ytyp` files here and they load automatically.

## Restraint models

- Handcuffs use the base game prop `p_cs_cuffs_02_s`, which ships with GTA V and needs no streaming.
- The After Hours prop `ba_prop_battle_cuffs` is available as a base game prop and can be set as the ziptie model in `modules/restraints/config.lua`.
- To use a fully custom cuff or ziptie model, place its `.ydr` (and `.ytd` / `.ytyp` if it has them) in this folder, add a `data_file 'DLC_ITYP_REQUEST' 'stream/<name>.ytyp'` line to `fxmanifest.lua` if it ships a `.ytyp`, and set the model name in the restraints config.

Ziptie model reference and credit: FloatStreak, New Handcuffs / Cable Ties, https://www.gta5-mods.com/misc/new-handcuffs-cable-ties
