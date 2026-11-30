# AFTERLAND Development Checklist

## Current survival foundation

- [x] Switch project startup to a survival-focused main menu
- [x] Add Wilderness Survival mode selection
- [x] Add Apocalypse Survival mode selection
- [x] Replace shooter controls with third-person movement and exploration
- [x] Hide the prototype blaster during survival gameplay
- [x] Add resource nodes and E-to-gather interaction
- [x] Add hunger, thirst, and health systems
- [x] Add food and water use
- [x] Add a basic bandage crafting recipe
- [x] Add basic shelter construction in both modes
- [x] Add local save/load for position, needs, health, inventory, and mode
- [x] Add mode-specific resource sets and simple environment dressing
- [x] Target the Forward+ renderer for visual-quality development
- [x] Update README and control instructions
- [x] Add a continuous 24-hour day/night cycle with changing sunlight and sky brightness
- [x] Add sprint stamina drain, recovery, HUD display, and save/load support
- [x] Add a toggleable inventory panel with live resource counts and recipe guidance
- [x] Add clickable inventory actions for eating, drinking, healing, crafting, shelter, and campfire
- [x] Expand wilderness forest dressing with procedural tree placement
- [x] Improve tree silhouettes with tapered trunks, branches, layered foliage, and natural color variation
- [x] Expand apocalypse scenery with procedural ruined structures
- [x] Add seeded scattered resource pickups across both maps
- [x] Add a guided first objective that tracks gathering and shelter construction
- [x] Rename the in-game project identity and main menu to AFTERLAND

## Still to build

- [ ] Rename the GitHub repository from LAST_SURVIVOR to AFTERLAND (repository settings action)
- [ ] Import and run the project in Godot 4 on the target PC
- [ ] Fix any Godot parser/runtime errors found during local testing
- [ ] Replace placeholder geometry with original high-quality art and animations
- [ ] Add proper terrain, paths, rivers, hills, interiors, and more distinct areas
- [ ] Expand crafting into a recipe/inventory interface
- [x] Add a buildable campfire with nearby stamina recovery bonus
- [x] Add a game-over screen with a return-to-menu action
- [ ] Add modular building pieces, doors, storage, and shelter upgrades
- [x] Add cycling clear, fog, and rain weather states with lightweight rain particles
- [ ] Add wildlife and non-violent environmental challenges
- [ ] Add scavenging locations, notes, and simple progression objectives in Apocalypse mode
- [ ] Add sound, music, accessibility, and quality settings
- [ ] Profile and optimize on the target PC
- [ ] Add additional save slots and robust save migration
- [ ] Create a Windows export build and test it

## Test status

The repository files have been updated and checked for expected file paths. The Godot editor/runtime is not available in this environment, so this is not a successful runtime test. The first required test is to import the repository into Godot 4 Standard and run the project. Capture any errors from the Output panel for correction.
