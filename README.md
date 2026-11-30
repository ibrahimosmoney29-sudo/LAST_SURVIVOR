# LAST_SURVIVOR

A third-person survival game prototype made with Godot 4. The project now has two selectable survival settings: Wilderness Survival and Apocalypse Survival. The focus is exploration, gathering, crafting, managing survival needs, and building a shelter rather than shooting.

## Play

1. Open Godot 4 Standard (non-.NET).
2. Import this folder by selecting `project.godot`.
3. Open the project and press F5 (Run Project).
4. Choose a survival mode from the main menu.

## Modes

- **Wilderness Survival:** a forested environment with wood, stone, berries, and water to collect.
- **Apocalypse Survival:** an abandoned settlement with scrap, cloth, berries, and water to scavenge.

## Current playable systems

- Third-person player movement, mouse-look camera, sprinting, jumping, and stamina management
- Two-mode main menu
- Gathering resources by looking at them and pressing E
- Hunger, thirst, and health
- Eating berries (1) and drinking water (2)
- Crafting bandages (C), then using them to restore health (3)
- Building a basic shelter from separate floor, wall, and roof pieces (B)
- Building a campfire (V); resting nearby speeds up stamina recovery
- A guided first objective that tracks supplies gathered and shelter completion
- A game-over screen with a return-to-menu button when survival needs reach zero
- Save player position, needs, health, stamina, and inventory (F5)
- Toggle a detailed inventory with clickable food, water, healing, crafting, shelter, and campfire actions (I)
- Mode-specific resource types, scattered pickups, and environment dressing
- Continuous day/night cycle and dynamic weather (clear skies, fog, and rain) with changing sunlight and sky brightness
- Expanded procedural forest and abandoned-ruin scenery, including layered trees with tapered trunks, branches, and varied foliage tones
- High-fidelity Forward+ rendering with procedural sky, filmic tone mapping, screen-space ambient occlusion, screen-space indirect lighting, glow, volumetric fog, and enhanced directional shadows

## Controls

| Action | Control |
|---|---|
| Move | W A S D |
| Sprint (uses stamina; recovers while resting) | Shift |
| Jump | Space |
| Look | Mouse |
| Gather / interact | E |
| Inventory and recipe reference | I |
| Eat berries | 1 |
| Drink water | 2 |
| Craft bandage | C |
| Use bandage | 3 |
| Build shelter | B |
| Build campfire | V |
| Save | F5 |
| Release / capture mouse | Escape / left-click |

## Important status

This is a **playable foundation**, not a finished commercial game. The world props and character are still procedural assets; the forest tree shapes have been improved, but they are not yet final high-detail art. The two modes currently share the same core survival loop, with different scenery and resources. Advanced crafting trees, proper animated character models, detailed terrain, wildlife, story missions, sound, and expanded building are future work.

The files have been committed to GitHub, but this environment does not have the Godot editor/runtime available. The project has **not** been launched or runtime-tested here. Please import it into Godot and report any errors from the Output panel so they can be corrected.

## Performance

The project now targets Godot's Forward+ renderer and prioritises visual quality over low-end performance. This enables advanced lighting, ambient occlusion, indirect lighting, glow, volumetric fog, and higher-quality shadows. A Vulkan-capable graphics device is required; compatibility with the target PC still needs to be checked.

All game code and artwork should be original or properly licensed. LAST_SURVIVOR is an independent project and is not affiliated with any existing game publisher.
