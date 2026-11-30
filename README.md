# LAST_SURVIVOR

An original third-person survival-shooter prototype built with Godot 4 and GDScript. The selected direction is third-person-only camera gameplay, realistic tactical presentation, and eventual solo and squad modes. This remains an in-progress prototype, not a finished battle-royale game.

## Current project systems

- Tactical main menu with Play Training, Settings, and Quit
- Persistent settings for frame-rate cap, fullscreen mode, and mouse sensitivity

- Godot 4 project using the Compatibility renderer
- Third-person camera with mouse look and adjustable pitch
- Tactical survivor placeholder with helmet, armored vest, pouches, backpack, knee pads, boots, and shoulder armor
- Third-person-visible placeholder blaster
- WASD movement, Shift sprinting, and Space jumping
- Camera-relative movement and character facing, using yaw-only movement direction so looking up/down does not alter horizontal movement speed
- Basic procedural limb movement for walking and sprinting
- Atmospheric distance fog in the training environment
- Hitscan practice firing with center-screen reticle
- Right-mouse over-shoulder aiming with a closer camera field of view
- Magazine and reserve ammunition, plus timed reload using R
- Three stationary practice targets with hit feedback
- One moving patrol target for tracking practice
- Training ground with solid cover obstacles, a walk-in training building, additional field-house structures, a lookout tower landmark, rock-cover clusters, original pine tree assets, shipping-container cover, and intersecting marked asphalt roads
- HUD with health, ammunition, match clock, safe-zone readout, and a tactical minimap
- Player health and elimination state
- Respawning ammunition and medkit pickups
- Medkit inventory with Q-key healing and health restoration
- A shrinking safe-zone training mechanic with a visible boundary and damage outside the safe area
- Escape opens the pause menu; resume, restart, return to main menu, or quit
- The HUD displays the main movement and aiming controls

## Requirements

- Godot 4.x Standard (non-.NET)
- Windows, Linux, or macOS

## Run

1. Download the repository ZIP and extract it.
2. Open Godot 4.
3. In Project Manager, choose **Import** and select the extracted folder's `project.godot`.
4. Open the project and press **F5** to run.
5. Choose **PLAY TRAINING** from the main menu.

## Controls

| Action | Control |
|---|---|
| Move | W A S D |
| Sprint | Shift |
| Jump | Space |
| Look | Mouse |
| Aim | Hold right mouse button |
| Fire | Left mouse button |
| Reload | R |
| Use medkit | Q |
| Release mouse | Escape |
| Recapture mouse | Left-click |

## Current testing status

The files have been committed to GitHub. A static integrity pass checked all 14 scene files: declared resource counts match and all external scene resource paths resolve to files in the repository. This is not a Godot parser or runtime test. This environment does not have the Godot editor/runtime available to launch the project, so gameplay behavior and performance still require a test on the target PC. Report any errors from Godot's Output panel so they can be fixed.

## Development roadmap

1. Stabilize and test the player controller, camera, and training range
2. Replace the procedural tactical character with a professional original model, rig, animations, and weapon presentation
3. Add weapon variety, aiming, sound, and feedback
4. Build an original island environment with buildings and interiors
5. Add loot, inventory, and equipment
6. Expand match flow, safe-zone behavior, and AI opponents
7. Build lobby, menus, settings, and audio
8. Research and implement solo/squad multiplayer architecture
9. Optimize, test, and prepare a Windows release

## Performance direction

The project uses Godot's Compatibility renderer as a starting point for modest PCs. Visual quality and frame rate must be profiled on the target computer before increasing asset complexity. The current character and weapon are simple placeholders, not final production assets.

All game code and art should be original or properly licensed. LAST_SURVIVOR is not affiliated with Garena or Free Fire.
