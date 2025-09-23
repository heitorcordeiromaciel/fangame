# Pokémon Obsidian – Demo To-Do List
> Last updated: September 23, 2025  
> Covers **Jordmunn Cave demo** and its systems.  

---

## 1. Jordmunn Village (Hub Area)  
Central hub that evolves as the player explores the cave.  

### ✅ Done  
- [ ] Map base layout  
- [ ] Cave entrance connected to overworld  

### 🛠️ To Do  
- [ ] Add **bench system** (acts as heal/save point)  
- [ ] Add NPC rescue system (rescued NPCs move here)  
- [ ] Add starter NPC (elder/guide) with hints  
- [ ] Environmental polish (snow, fog, firepit, Nordic vibe)  

---

## 2. Holheimr Cave Structure  
Large interconnected cave with vertical and horizontal exploration layers.  

### 🛠️ To Do  

#### **Layer 1 – Gleymdvegur Cave (Forgotten Crossroads equivalent)**  
- **Main hub:** central tunnels  
- **Horizontal zones:**  
  - **Grønnsti** – “Green Path,” mossy forested tunnels with bug/grass Pokémon  
  - **Krystallfjell** – “Crystal Peak,” sparkling mineral tunnels with pushable boulders and gem collectibles  

#### **Layer 2 – Könnvatn Tunnels (Royal Waterways equivalent)**  
- **Main hub:** watery central tunnels  
- **Horizontal zone:**  
  - **Blátjörn** – “Blue Lake,” underground lake with islands, fishing/surfing sections, optional treasures  

#### **Layer 3 – Forntar Djúpr (Ancient Basin equivalent)**  
- Open basin, high ceilings, roots and stalactites  
- Place **first mini-boss** (Tera Boss)  
- Optional puzzles and hidden crafting materials  

#### **Layer 4 – Tómr Hald (Void equivalent)**  
- Eerie, minimal light, dark/psychic Pokémon  
- Optional **second mini-boss** (Mega or Max Boss)  
- Optional side puzzles, rare crafting materials, lore NPC  

- **End goal:** Dynamax Adventures entrance blocked until all 3 bosses are defeated  

---

## 3. Crafting & Progression  
Core mechanic for exploration.  

### 🛠️ To Do  
- [ ] Define 5–6 materials (Ore, Ember, Frost Shard, etc.)  
- [ ] Add recipes for cave progression items (Rope Bridge, Torch, Key, etc.)  
- [ ] Add recipes for optional/lore items  
- [ ] Place **craftsman NPC** to expand recipes once rescued  

---

## 4. NPC Rescue System  
Hollow Knight-inspired mechanic: NPCs trapped in the cave return to Jordmunn.  

### 🛠️ To Do  
- [ ] Add 5–7 NPC archetypes (merchant, tutor, craftsman, historian, ally trainer, etc.)  
- [ ] Script “rescue” event → NPC disappears → appears in village  
- [ ] Add village dialogue that evolves as more NPCs are rescued  

---

## 5. Boss Encounters  
Run via **Deluxe Battle Kit Raids plugin**.  

### 🛠️ To Do  
- [ ] Design 3 bosses:  
  - **Tera Boss** – first mini-boss (midbattle script: re-Terastallize phase, shield activation)  
  - **Max Boss** – second mini-boss (Dynamax, field-wide attack midbattle, shield activation)  
  - **Mega Warden** – final mini-boss (Mega transformation midbattle, healing/buff phase, shield activation)  
- [ ] Add intro animations and flavor text for bosses  
- [ ] Optional midbattle scripts to add cryptic Nordic/HK vibes  

---

## 6. Dynamax Adventures Entrance  
End goal of the demo.  

### 🛠️ To Do  
- [ ] Blocked door visible from Tómr Hald (hints at what lies beyond)  
- [ ] Door opens only after defeating all 3 bosses  
- [ ] Add “epic” door unlock animation (tiles vanishing, effects)  
- [ ] Placeholder adventure system (cutscene tease if not implemented yet)  

---

## 7. Lore & Atmosphere  
Nordic + Hollow Knight DNA.  

### 🛠️ To Do  
- [ ] Add ruins/lore tablets hinting at legendary Pokémon  
- [ ] Give cave and village somber music/atmosphere  
- [ ] Add subtle NPC lines tying rescued NPCs into lore  
- [ ] Optional: hidden lore rooms with crafted access  

---

## 8. Debugging & Tools  

### 🛠️ To Do  
- [ ] Add dev keybind to warp to any cave floor  
- [ ] Add item to spawn all crafting mats for testing  
- [ ] Console/log events for NPC rescues  
