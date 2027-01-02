# Runtime boundaries

FieldStage owns one external camera for Elias, Mara, Nia and Adrian. It sweeps a sphere from the actor toward the shoulder boom and raises the camera in tight quarters. Reach is measured from the actor. Mobile staff rigs persist across room changes. The legacy prototype is no longer selectable via the public query string.

011 web campaign — scripts/architect/field.gd validates ordered events and reconstructs state. Field stage owns input and presentation, field film supplies history, field and transfer rooms supply spatial interactions. thv.field.1. isolates the journal from thv.bell.1. Keep replay writes separate.

## Permanent boundaries and migration

World events drive presentation. The 009/010 campaign uses scripts/architect/bell.gd, scripts/core/main.gd, scripts/world/transfer_room.gd and scripts/ui/bell_stage.gd. The shipped scene sequence, action buttons, waypoint travel and appointment draft describe existing behaviour. They are migration constraints, not design requirements. The archive relay described below is a separate regression path.

- One deterministic persistent simulation validates actions against actor knowledge, location, time, prerequisites and existing commitments. Record cause, actor, physical evidence, witnesses, relationships and resulting state. Propagate only what each observer could perceive or discover. Give NPC routines and intentions independent responses, including resistance.
- Keep interactive object affordances, evidence custody and inventory, strategic commitments and future revisions distinct. Commit once. Preserve completed history, delayed consequences and chapter differences. Expose reasons for blocked actions without disclosing secrets. Offer recoverable failures and multiple materially distinct routes.
- Coordinate perspective, cinematic camera and input independently of dialogue, HUD and audio management. A scene, notebook or dialogue tree can present world events. It cannot own the only path to planning or progress. Preserve public register versus private playback permissions.
- Persistence validates stable IDs and restores the same world with actor-specific knowledge. Preserve versioned checkpoints, prior-good recovery, in-memory fallback and isolated replay. Test old saves before changing formats. These are responsibility boundaries, not a request for eleven new subsystems. Extend tested code incrementally.

## Historical implementation and compatible browser constraints

**Verified environment** — Ubuntu 24.04 WSL2, Windows Godot Standard 4.8.stable.official.6b1d9928d. The Bash launcher finds the console executable and converts the checkout using wslpath. The UNC path through wsl.localhost worked for import, headless tests and native development. Set GODOT_BIN to an absolute Bash path to disambiguate engines. Use ./tools/godot import after external edits if changes are missed. Keep LF and exact-case res:// paths. No mirror.

**Runtime ownership**

- scenes/world/main.tscn and scripts/core/main.gd own one live ArchiveOperation instance and coordinate opening, exploration and relay input. Opening completion and skip share one control handoff. Focus loss releases the pointer. Bindings are installed in InputMap on startup.
- scripts/world/vesper.gd builds a seeded metre-scale terrace and non-playable skyline at runtime. forms.gd holds mesh, batching and collision helpers. The editor scene tree is sparse until Play. scenes/characters/elias.tscn owns the CharacterBody3D, collision probe, camera and skinned figure.
- data/plans/archive.gd contains the authored catalogue. scripts/architect/archive_operation.gd validates selections, owns actor knowledge, transfer outcome, timestamps and event references, and returns history by value. Two ordered delivery windows preclude circular plans. Unmet conditions lapse without delivery. The UI keeps only drafts and submits validated transitions.
- scripts/ui/relay.gd presents separate decision views. The concluding ledger is for the player. Explicit replay creates a new operation. Director’s Cut adds browser checkpoints. See DIRECTOR_CUT.md.

**Ownership and evolution** — Keep reusable interface scenes in ui/, authored operations in data/, art in assets/, playable sound in audio/ and engine tests in tests/. Leave redundant empty assets/audio and assets/music dormant. builds/ is ignored. As operations grow, move shared facts and event history to the containing session, namespace IDs by operation and add versioned saves when needed. Keep each operation’s own rules. Keep operation order flexible. All gameplay state and rules run client-side.

## 002B ownership

Historical prototype only — Main suspended terrace collision and used the same walker with a first-person camera for participant rooms. TransferRoom composes reusable surfaces, interactable stations and the booth door. The door's position is set before attachment. Its motion uses physics ticks. Space and elapsed cut completion share the handoff. Session decisions remain authoritative. TransferStory reads actor receipts and public facts. Adrian’s investigation runs within RESOLVED, appends its own events and leaves prior commitments intact. The relay holds drafts and presents the player-only review.

Soundscape owns the transport, ambience and effects. Audio starts after the entry gesture. Browser suspension pauses the players. The shell caches only digest-versioned pack and runtime responses in secure contexts. Storage failure falls back to the network. The campaign uses separate local storage keys. No service worker is required.

## Browser boundary

Windows hosts the editor and native debugging. Godot Web runs single-threaded with Compatibility, WebGL 2 and WebAssembly on desktop Chromium and Firefox. Review new code and shaders on both. Keep resources packaged under res:// and avoid native extensions, blocking work, thread assumptions and absolute runtime paths. No network service owns game state.

web/shell.html owns loading, support errors, the entry gesture, fullscreen, DOM pointer lock and focus pause. Main reads the browser state through JavaScriptBridge and gates the pausable player, world and interface. The relay owns the cursor during decisions. Keep keyboard and mouse controls, canvas resizing and browser Escape behaviour testable. The optional ?qa probe reports presentation and movement state without setters.

The character controller owns travel and braking. Figure derives stride from measured displacement. An AnimationTree blends keyed arm cycles independently of analytical two-link leg poses. The flat terrace is the contact plane. Directional shadows, environment lighting, fog, photographic maps, mesh instancing and shader-based facade detail avoid dependencies on advanced screen-space passes.

For future saves, version and validate user:// data, check persistence availability, handle denied access, corruption and quota errors. Keep the current in-memory session usable and disclose failed saves. Never use local storage for secrets. See DEPLOYMENT.md for the release boundary.
