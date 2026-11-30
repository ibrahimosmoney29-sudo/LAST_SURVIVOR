# LAST_SURVIVOR

An original third-person survival-shooter prototype built with Godot 4 and GDScript. The visual direction is grounded and tactical, with original project assets and code. This is an in-progress prototype, not a finished battle-royale game.

## Current playable prototype

- Godot 4 project scaffold using the Compatibility renderer
- Third-person camera with mouse look and adjustable pitch
- Low-poly survivor character assembled from 3D meshes
- WASD movement, Shift sprinting, and Space jumping
- Camera-relative movement with independent character facing
- Original, simple sci-fi blaster placeholder visible in the camera view
- Hitscan practice firing with a center-screen reticle
- Magazine and reserve ammunition, plus timed reload using R
- Three practice targets with hit feedback
- Basic training ground with solid cover obstacles
- On-screen ammunition and control HUD
- Escape releases the mouse; left-click recaptures it

## Requirements

- Godot 4.x Standard (non-.NET)
- Windows, Linux, or macOS

## Run

1. Download the repository ZIP and extract it.
2. Open Godot 4.
3. In Project Manager, choose **Import** and select the extracted folder's `project.godot`.
4. Open the project and press **F5** to run.

## Controls

| Action | Control |
|---|---|
| Move | W A S D |
| Sprint | Shift |
| Jump | Space |
| Look | Mouse |
| Fire | Left mouse button |
| Reload | R |
| Release mouse | Escape |
| Recapture mouse | Left-click |

## Development roadmap

1. Core third-person movement and training range
2. Target practice, ammunition, reload, and HUD
3. Improved character model, animation, and camera polish
4. Original weapon models, sound, and feedback
5. Loot, inventory, and equipment
6. Original island environment, terrain, and buildings
7. Match flow, safe zone, and computer-controlled opponents
8. Lobby, menus, audio, and optimization
9. Multiplayer architecture and implementation

## Performance direction

The project uses Godot's Compatibility renderer as a starting point for modest PCs. Visual quality and frame rate must be tested on the target computer before increasing asset complexity. The current character and weapon are simple placeholders; they are not final production assets.

All game code and art should be original or properly licensed. LAST_SURVIVOR is not affiliated with Garena or Free Fire.
