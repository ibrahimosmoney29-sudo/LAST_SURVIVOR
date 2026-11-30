# LAST_SURVIVOR — Master Development Checklist

Project direction selected:
- Camera: third-person only
- Visual style: realistic tactical
- Planned modes: solo and squads

Status key:
- [x] Code/art added to the repository (not automatically proof of testing)
- [ ] Not completed
- [!] Requires testing or review on the target PC

## Phase 1 — Project foundation
- [x] Create GitHub repository and Godot project
- [x] Configure Godot Compatibility renderer
- [x] Create main and player scenes
- [x] Add a third-person player controller
- [x] Add a training environment and cover
- [x] Audit player, HUD, settings, pickup, loot, opponent, and main-scene references
- [x] Fix camera-relative movement so looking up or down does not distort movement speed
- [x] Verify all 14 scene files have consistent declared resource counts and no missing external resource paths
- [!] Import and run the current project in Godot 4.7.2 on the target PC
- [ ] Fix any import, parser, or runtime errors discovered during the user's test

## Phase 2 — Player and camera
- [x] Basic WASD movement, sprint, and jump
- [x] Configurable InputMap actions created at runtime
- [x] Mouse-look third-person camera
- [x] Basic low-poly survivor assembled from meshes
- [x] Third-person-visible weapon placeholder
- [x] Improved tactical survivor silhouette with helmet, vest, pouches, backpack, knee pads, boots, and shoulder armor (procedural placeholder)
- [ ] Professional original character model and rig
- [x] Basic procedural limb movement for walking and sprinting
- [ ] Professional walk, run, jump, land, and idle animations
- [ ] Crouch and movement transitions
- [ ] Camera smoothing, collision, and shoulder positioning
- [ ] Character customization

## Phase 3 — Weapon and combat gameplay
- [x] Basic hitscan firing
- [x] Over-shoulder aim mode with camera zoom
- [x] Magazine and reserve ammunition
- [x] Timed reload
- [x] Target hit feedback
- [ ] Final original weapon models
- [ ] Refine aim/zoom behavior and add reticle feedback
- [x] Two-slot fictional weapon switching with separate ammunition stores
- [ ] Expand weapon categories and balance weapon roles
- [ ] Recoil, muzzle flash, impact feedback, and audio
- [ ] Reload and firing animations
- [ ] Weapon attachments and balancing

## Phase 4 — Survival systems
- [x] Player health
- [x] Player elimination state
- [x] Health and ammunition pickups
- [x] Randomized health/ammo pickup types at respawning spawn points
- [x] Shrinking safe-zone training mechanic
- [x] HUD health, ammo, match clock, and zone readout
- [x] Visible shrinking safe-zone boundary
- [x] Tactical minimap with player and safe-zone markers
- [ ] Match start and end flow
- [x] Basic respawning health/ammo loot spawning
- [x] Basic medkit inventory and healing item use
- [ ] Full loot inventory and equipment
- [ ] Equipment and healing item variety

## Phase 5 — World and environment
- [x] Basic training ground
- [x] Basic cover obstacles
- [x] First reusable walk-in training building prefab
- [x] Reusable shipping-container cover asset and map placement
- [ ] Original island terrain and landscape (current expanded range still uses a flat test ground)
- [x] Expanded training-range layout with additional field houses, lookout landmark, rock cover, and intersecting road placement
- [x] First reusable pine tree asset and perimeter tree placement
- [x] First marked asphalt road segment
- [x] Expanded perimeter tree placements and added rock-cover clusters
- [ ] Expand forests, vegetation, roads, and bridges
- [ ] Buildings, interiors, and landmarks
- [ ] Environment props and lighting polish
- [ ] Level-of-detail and occlusion optimization

## Phase 6 — Opponents and match flow
- [x] Simple moving patrol target for aim-tracking practice
- [x] First reusable training opponent with detection, approach, and timed game-damage behavior
- [x] Basic opponent decision loop (approach, hold range, line-of-sight attack)
- [ ] Navigation around complex obstacles and cover
- [ ] Match preparation and start sequence
- [ ] Aircraft/parachute entry sequence
- [ ] Solo match rules
- [ ] Squad match rules and teammate systems
- [ ] Spectating and results screens

## Phase 7 — Menus and presentation
- [x] Basic in-game pause menu with resume, restart, main menu, and quit
- [x] Tactical main menu with Play Training, Settings, and Quit
- [x] Persistent frame-rate, fullscreen, and mouse-sensitivity settings
- [ ] Full lobby and player profile
- [ ] Character and equipment screens
- [ ] Settings and graphics options
- [ ] Loading and results screens
- [ ] Original sound, music, and UI feedback
- [ ] Accessibility and control options

## Phase 8 — Multiplayer
- [ ] Choose networking architecture and hosting approach
- [ ] Server-authoritative match simulation
- [ ] Player movement and state synchronization
- [ ] Matchmaking and lobby flow
- [ ] Solo and squad session handling
- [ ] Reconnection and network failure handling
- [ ] Multiplayer security and load testing

## Phase 9 — Optimization and quality assurance
- [ ] Test on the target PC and record frame rate
- [ ] Profile CPU, GPU, and memory use
- [ ] Add quality presets for modest hardware
- [ ] Optimize models, materials, textures, and scene complexity
- [ ] Fix all known crashes and gameplay bugs
- [ ] Test complete matches repeatedly

## Phase 10 — Windows release
- [ ] Export a Windows build
- [ ] Test the exported build outside the Godot editor
- [ ] Package the complete game
- [ ] Prepare installation and update instructions

## Work that requires the user's PC
- [ ] Download and install Godot 4 Standard
- [ ] Import the project and run it
- [ ] Send screenshots or exact Output-panel errors
- [ ] Report FPS and performance on the PC
- [ ] Review controls, character look, and map design
- [ ] Test later builds and multiplayer with other players
- [ ] Arrange hosting/accounts if online multiplayer is approved

## Current milestone note

The repository contains a coded prototype for movement, camera, firing, two-slot weapon switching, separate weapon ammunition, a first basic training opponent, an upgraded tactical character placeholder, expanded landmark layout, targets, reload, health, pickups, a shrinking safe-zone mechanic, and a basic HUD. These systems have not yet been verified in the Godot runtime on the target PC. Do not mark them as fully tested until that check is complete.
