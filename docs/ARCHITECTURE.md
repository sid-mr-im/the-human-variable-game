# Runtime boundaries

**Verified environment** — Ubuntu 24.04 WSL2, Windows Godot Standard 4.8.stable.official.6b1d9928d. The Bash launcher finds the console executable and converts the checkout using wslpath. The UNC path through wsl.localhost worked for import, headless tests and native development. Set GODOT_BIN to an absolute Bash path to disambiguate engines. Use ./tools/godot import after external edits if changes are missed. Keep LF and exact-case res:// paths. No mirror.

**Runtime ownership**

- scenes/world/main.tscn and scripts/core/main.gd own one live ArchiveOperation instance and coordinate opening, exploration and relay input. Opening completion and skip share one control handoff. Focus loss releases the pointer. Bindings are installed in InputMap on startup.
- scripts/world/vesper.gd builds a seeded metre-scale terrace and non-playable skyline at runtime. forms.gd holds mesh, batching and collision helpers. The editor scene tree is sparse until Play. scenes/characters/elias.tscn owns the CharacterBody3D, collision probe, camera and skinned figure.
- data/plans/archive.gd contains the authored catalogue. scripts/architect/archive_operation.gd validates selections, owns actor knowledge, transfer outcome, timestamps and event references, and returns history by value. Two ordered delivery windows preclude circular plans. Unmet conditions lapse without delivery. The UI keeps only drafts and submits validated transitions.
- scripts/ui/relay.gd presents separate decision views. The concluding ledger is for the player. Explicit replay creates a new operation. Director’s Cut adds browser checkpoints. See DIRECTOR_CUT.md.

**Ownership and evolution** — Keep reusable interface scenes in ui/, authored operations in data/, art in assets/, playable sound in audio/ and engine tests in tests/. Leave redundant empty assets/audio and assets/music dormant. builds/ is ignored. As operations grow, move shared facts and event history to the containing session, namespace IDs by operation and add versioned saves when needed. Keep each operation’s own rules. Keep operation order flexible. All gameplay state and rules run client-side.

## 002B ownership

Main suspends terrace collision and uses the same walker with a first-person camera for participant rooms. TransferRoom composes reusable surfaces, interactable stations and the booth door. The door's position is set before attachment. Its motion uses physics ticks. Space and elapsed cut completion share the handoff. Session decisions remain authoritative. TransferStory reads actor receipts and public facts. Adrian’s investigation runs within RESOLVED, appends its own events and leaves prior commitments intact. The relay holds drafts and presents the player-only review.

Soundscape owns the transport, ambience and effects. Audio starts after the entry gesture. Browser suspension pauses the players. The shell caches only digest-versioned pack and runtime responses in secure contexts. Storage failure falls back to the network. The campaign uses separate local storage keys. No service worker is required.

## Browser boundary

Windows hosts the editor and native debugging. Godot Web runs single-threaded with Compatibility, WebGL 2 and WebAssembly on desktop Chromium and Firefox. Review new code and shaders on both. Keep resources packaged under res:// and avoid native extensions, blocking work, thread assumptions and absolute runtime paths. No network service owns game state.

web/shell.html owns loading, support errors, the entry gesture, fullscreen, DOM pointer lock and focus pause. Main reads the browser state through JavaScriptBridge and gates the pausable player, world and interface. The relay owns the cursor during decisions. Keep keyboard and mouse controls, canvas resizing and browser Escape behaviour testable. The optional ?qa probe reports presentation and movement state without setters.

The character controller owns travel and braking. Figure derives stride from measured displacement. An AnimationTree blends keyed arm cycles independently of analytical two-link leg poses. The flat terrace is the contact plane. Directional shadows, environment lighting, fog, photographic maps, mesh instancing and shader-based facade detail avoid dependencies on advanced screen-space passes.

For future saves, version and validate user:// data, check persistence availability, handle denied access, corruption and quota errors. Keep the current in-memory session usable and disclose failed saves. Never use local storage for secrets. See DEPLOYMENT.md for the release boundary.
