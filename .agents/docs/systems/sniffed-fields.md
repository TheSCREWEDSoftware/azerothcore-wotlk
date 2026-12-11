# Sniffed fields

Columns holding a value the retail server sent to the client, so a parsed sniff shows it (WowPacketParser output for
3.3.5a/3.4.x, limited to columns in the AC world DB). Never change one without own or upstream sniff evidence, cited in
the PR; no evidence → fix the behaviour elsewhere (SAI, conditions, `*_addon`, core) or ask. How to judge and stamp
a change: "Sniffed template columns" in `templates.md`, `../retail-evidence.md`, `VerifiedBuild` in
`../sql-guidelines.md`.

The linter warns on every write to these columns (`SNIFFED_COLUMNS` in `apps/codestyle/codestyle-sql.py`): change that
list and this doc together.

## Query responses (client cache): immutable

- `creature_template`: `name`, `subname`, `IconName`, `type_flags`, `type`, `family`, `rank`, `KillCredit1-2`,
  `HealthModifier`, `ManaModifier`, `RacialLeader`, `movementId`.
- `creature_template_model` `CreatureDisplayID` (`Probability`: `templates.md`); `creature_questitem` and
  `gameobject_questitem` `ItemId`.
- `gameobject_template`: `type`, `displayId`, `name`, `IconName`, `castBarCaption`, `unk1`, `size`, `Data0`-`Data23`.
- `item_template`: every column except `ScriptName`, `DisenchantID`, `FoodType`, `minMoneyLoot`, `maxMoneyLoot`,
  `flagsCustom`.
- `quest_template`: every column. `quest_poi`, `quest_poi_points`.
- `page_text` `Text`, `NextPageID`; `npc_text` texts, `lang*`, `Probability*`, `em*`.
- `*_locale` tables: the same responses sniffed on a client in that language.

## Object updates: the value a spawned object showed

- `creature_template`: `minlevel`, `maxlevel`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `BaseAttackTime`,
  `RangeAttackTime`, `unit_class`, `unit_flags`, `unit_flags2`, `dynamicflags`, `VehicleId`, `HoverHeight`;
  `creature_template_model` `DisplayScale`; `creature_model_info` `BoundingRadius`, `CombatReach`.
- `creature_template_addon`, `creature_addon`: `mount`, `bytes1`, `bytes2`, `emote`, `auras`.
- `creature_equip_template` `ItemID1-3`; `gameobject_template_addon` `faction`, `flags`.
- `creature`: `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `equipment_id`, `position_*`, `orientation`,
  `npcflag`, `unit_flags`, `dynamicflags`, `CreateObject`.
- `gameobject`: `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `position_*`, `orientation`, `rotation0-3`,
  `animprogress`, `state`; `gameobject_addon` `parent_rotation0-3`.

## Other packets

- Gossip: `creature_template.gossip_menu_id`, `gossip_menu`, `gossip_menu_option` (every column but the keys),
  `points_of_interest`.
- Text: `creature_text` `Text`, `Type`, `Language`, `Emote`, `Sound`, `BroadcastTextId`; `broadcast_text`.
- `npc_vendor` `item`, `slot`, `maxcount`, `ExtendedCost`; `npc_trainer`, `trainer`, `trainer_spell`.
- Quest dialogs: `quest_details`, `quest_offer_reward`, `quest_request_items`, `quest_greeting`.
- `creature_template_spell` `Spell`, `spell_target_position`, `playercreateinfo` position.
- Derived by the parser from several packets, so check them against the sniff itself: `*_queststarter`,
  `*_questender`, `vehicle_template_accessory`, `npc_spellclick_spells`, `waypoint_data` positions.

## Not sniffed

- Parser placeholders, never evidence: `guid`, `spawntimesecs`, `wander_distance`, `MovementType`, `currentwaypoint`,
  `curhealth`, `curmana`, `path_id`, `creature_text` `GroupID`, `ID`, `Probability`, `Duration`, `TextRange`, `comment`.
- Server-side: `AIName`, `ScriptName`, `flags_extra`, `exp`, `dmgschool`, damage, armor and experience modifiers,
  variances, `speed_swim`, `speed_flight`, `detection_range`, loot ids, gold, `RegenHealth`, `CreatureImmunitiesId`,
  `difficulty_entry_*`, `npc_vendor.incrtime`, and whole tables such as `quest_template_addon`,
  `creature_template_movement`, `creature_movement_override`, `*_loot_template`, `smart_scripts`, `conditions`.
