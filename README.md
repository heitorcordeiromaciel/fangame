# Pokémon Obsidian – Raid System To-Do List
> Last updated: June 26, 2025  
> Covers both **Tera Raids** and future **Max Raids**.

---

## 🧱 1. Raid Den System (Core Structure)
System that manages raid den spawns, data persistence, and initiation.

### ✅ Done
- [x] Each den has a 50% chance to spawn a raid daily
- [x] Spawn persists until the battle is started
- [x] All raid data stored in `$PokemonGlobal.raid_dens`
- [x] Den is cleared when the battle **starts**, not when it ends
- [x] Den data auto-generates once per map load (`Scene_Map` alias)
- [x] Interaction via `RaidSystem.start_raid_from_den(:DenX)`

### 🛠️ To Do
- [ ] Add a debug command to **force refresh** all dens
- [ ] Add **visual feedback** for active/inactive dens
- [ ] Add a **daily reset timer** or manual reset for debug

---

## 🔢 2. Raid Pokémon Generation
Dynamic and fair raid Pokémon generation based on star rating and BST.

### ✅ Done
- [x] Star rating chosen via weighted probabilities (1–5 stars)
- [x] Pokémon selected from BST-based pools
- [x] Filters: excludes legendaries, mythicals, UBs, and alt forms
- [x] Pools are cached for performance
- [x] Handles basic Pokémon setup (species, level, moves, etc.)

### 🛠️ To Do
- [ ] Add support for **event raids** (e.g. special boosted Pokémon)
- [ ] Add special rules like **Hidden Abilities** for higher stars
- [ ] Allow raid Pokémon overrides in map metadata

---

## 💎 3. Tera Raid Battle Rules
Special mechanics for Tera raids.

### ✅ Done
- [x] Random valid Tera Type assigned
- [x] Stored via `editWildPokemon`
- [x] Boss starts **Terastallized**
- [x] Prevents breaking Tera from HP threshold
- [x] Status immunities: :SLEEP, :FROZEN, :OHKO, :ATTRACT, etc.

### 🛠️ To Do
- [ ] Visual display for **Tera Type icon**
- [ ] Add Tera Type icon in battle/status bar
- [ ] Prevent player Terastallizing in raids
- [ ] Add Tera crystal **break animation**

---

## 🛡️ 4. Midbattle Raid Mechanics
Replicating Gen 8/9 boss mechanics.

### 🛠️ To Do
- [ ] **Shield Activation** below 50% HP
  - Reduces damage (e.g. 25% damage cap)
  - Optional: Breakable only with super-effective hits
- [ ] **Stat Reset** when shield goes up
- [ ] Add animations/messages for shield activation
- [ ] Optional: Second shield phase for 5★ raids

---

## ⏳ 5. Raid Turn Timer
Implements loss after turn limit is reached.

### 🛠️ To Do
- [ ] Track number of turns
- [ ] End battle with loss after 10 turns
- [ ] Show UI (`Turn: 7/10`) during battle
- [ ] Optional: Stricter turn caps at higher star levels

---

## 🎁 6. Raid Loot & Rewards
Post-battle rewards system based on star level.

### 🛠️ To Do
- [ ] Build loot tables for each star level (1–5★)
- [ ] Assign rarity percentages per item (Rare Candy, Bottle Cap, etc.)
- [ ] Display loot gain after battle via messages
- [ ] Add rare items (Tera Shards, Patches, Capsules)
- [ ] Optional: Chance to capture raid boss after battle

---

## 🖼️ 7. Den UI / Visual Interface
Replace text-based interface with proper UI scene.

### 🛠️ To Do
- [ ] Create `Scene_RaidDen` and UI scene
- [ ] Show:
  - Pokémon silhouette/sprite
  - Star rating (⭐️ icons)
  - Tera type icon
  - Raid type (Tera / Max)
  - Start/Back buttons
- [ ] Optional: Show suggested level / difficulty warnings

---

## ⚡ 8. Max Raid System (Future)
Structure for Dynamax boss raids.

### 🛠️ To Do
- [ ] Add `start_max_raid_from_den(:DenX)` method
- [ ] Dynamax via `:dynamax => true` in `editWildPokemon`
- [ ] Only boss Dynamaxes, player cannot
- [ ] Add Max Move support or equivalent effects
- [ ] Reuse shields, stat resets, and timer system

---

## 🧪 9. Debugging & Testing Tools
Dev tools to help with rapid testing.

### 🛠️ To Do
- [ ] Add `RaidSystem.debug_force_spawn_all`
- [ ] Add `RaidSystem.debug_start_random_tera_raid`
- [ ] Add debug keybinds or dev menu options
- [ ] Console printouts of current raid data

---

## 🎨 10. Visual Polish & Bonus Features
Optional but immersive extras.

### 🛠️ To Do
- [ ] Add NPC **ally trainers** for solo play
- [ ] Add raid **intro animation** (zoom, effects, etc.)
- [ ] Add glow/shader for Terastallized Pokémon
- [ ] Add **loss cutscene** if all players faint or timer ends
- [ ] Future: Framework for **multiplayer raids**

---
